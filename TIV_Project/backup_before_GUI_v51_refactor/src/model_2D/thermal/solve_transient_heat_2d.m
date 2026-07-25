%% solve_transient_heat_2d.m — Crank-Nicolson 瞬态热求解器 (M2)
%  C_T·Tdot + K_T·T + R_rad(T) = Q_abs(t)
%  Crank-Nicolson (θ=0.5) 或 广义-θ 法

function thermal = solve_transient_heat_2d(thermal_sys, t_vec, heatFlux_func, options)
% solve_transient_heat_2d — 瞬态热场求解
%
% 输入:
%   thermal_sys   — assemble_thermal_2d 输出
%   t_vec         — 时间向量 (1×nSteps, s)
%   heatFlux_func — 热流函数句柄 @(t) struct('q_solar', val)
%   options       — .theta (默认 0.5), .maxNewtonIter, .newtonTol, .T0, .verbose
%
% 输出 thermal:
%   .T_field       — (2*nNodes × nSteps, K)
%   .T_top, .T_bot — (nNodes × nSteps, K)
%   .T_avg, .T_diff — 平均温度, 板厚温差
%   .energyBalance — 能量平衡记录
%   .status        — 'OK' | 'FAILED'
%   .diagnostic    — 诊断信息

if nargin < 4, options = struct(); end
if ~isfield(options,'theta'),         options.theta = 0.5; end
if ~isfield(options,'maxNewtonIter'), options.maxNewtonIter = 10; end
if ~isfield(options,'newtonTol'),     options.newtonTol = 1e-4; end
if ~isfield(options,'T0'),            options.T0 = 293; end
if ~isfield(options,'verbose'),       options.verbose = true; end

theta  = options.theta;
nSteps = length(t_vec);
dt     = t_vec(2) - t_vec(1);
nDOF   = thermal_sys.nThermalDOF;
nNodes = nDOF / 2;

C_T   = thermal_sys.C_T;
K_T   = thermal_sys.K_T;
R_func = thermal_sys.R_rad_func;
Q_abs_ref = thermal_sys.Q_abs;  % 单位热流 (q_solar=1 W/m²) 的吸收载荷

% 初始化
T = ones(nDOF, nSteps) * options.T0;
T(:,1) = options.T0;

% 能量平衡记录
energy = struct();
energy.E_absorbed     = zeros(1, nSteps);
energy.E_radiated_top = zeros(1, nSteps);
energy.E_radiated_bot = zeros(1, nSteps);
energy.E_stored       = zeros(1, nSteps);
energy.residual       = zeros(1, nSteps);

status = 'OK';
newton_iters = zeros(1, nSteps);

if options.verbose
    fprintf('  [solve_transient_heat_2d] θ=%.1f, %d steps, dt=%.4fs, %d DOF\n', ...
        theta, nSteps, dt, nDOF);
end

%% ── Crank-Nicolson 时间推进 ──────────────────────────────────────────
%  (C_T/dt + θ·K_T)·T_{n+1} = (C_T/dt - (1-θ)·K_T)·T_n + Q_eff + R_eff
%  Q_eff = θ·Q_{n+1} + (1-θ)·Q_n
%  R_eff: 非线性辐射需 Newton 迭代

% 预分解左侧矩阵 (假设 K_T 不变, 辐射线性化部分已在 K_T 中)
A_lhs = C_T / dt + theta * K_T;

for n = 1:nSteps-1
    T_n = T(:, n);

    % 当前和下一时刻的热流
    hf_n   = heatFlux_func(t_vec(n));
    hf_np1 = heatFlux_func(t_vec(n+1));

    q_n   = hf_n.q_solar;
    q_np1 = hf_np1.q_solar;

    % 缩放 Q_abs (Q_abs_ref = 单位热流下的吸收, 乘以实际 q_solar)
    Q_n   = Q_abs_ref * q_n;
    Q_np1 = Q_abs_ref * q_np1;

    % 右侧: (C_T/dt - (1-θ)·K_T)·T_n + θ·Q_{n+1} + (1-θ)·Q_n
    b_linear = (C_T/dt - (1-theta)*K_T) * T_n + theta*Q_np1 + (1-theta)*Q_n;

    % ── Newton 迭代处理非线性辐射 ─────────────────────────────────────
    T_guess = T_n;
    converged = false;

    for iter = 1:options.maxNewtonIter
        R_val  = R_func(T_guess);
        R_eff  = theta * R_val + (1-theta) * R_func(T_n);

        % Jacobian of radiation: dR/dT (对角, 每节点 4·ε·σ·T³·A)
        J_rad = radiation_jacobian(T_guess, thermal_sys.rad_params, thermal_sys.A_node);

        % 总 Jacobian: A_lhs + θ·J_rad
        A_total = A_lhs + theta * J_rad;

        % 残差
        resid = A_lhs * T_guess - b_linear + R_eff;
        resid_norm = norm(resid) / max(norm(T_guess), eps);

        if resid_norm < options.newtonTol
            converged = true;
            break;
        end

        % Newton 修正
        dT = stable_linear_solve(A_total, -resid);
        T_guess = T_guess + dT;
        if any(T_guess < 0.5) || any(T_guess > 5000), warning('T out of range [%.1f,%.1f] K at step %d',min(T_guess),max(T_guess),n); end
    end

    newton_iters(n+1) = iter;

    if ~converged
        status = 'FAILED';
        if options.verbose
            warning('solve_transient_heat_2d: Newton failed at step %d, resid=%.2e', n, resid_norm);
        end
        T(:, n+1) = NaN; break;  % P0-1.4: mark FAILED, stop
    else
        T(:, n+1) = T_guess;
    end

    % ── 能量平衡 ─────────────────────────────────────────────────────
    T_avg_n = (T_n + T(:, n+1)) / 2;  % 半步均值

    % 吸收能量
    Q_abs_avg = (Q_n + Q_np1) / 2;
    energy.E_absorbed(n+1) = sum(Q_abs_avg) * dt;

    % 辐射能量 (顶面+底面)
    R_n = R_func(T_avg_n);
    energy.E_radiated_top(n+1) = sum(R_n(1:2:end)) * dt;
    energy.E_radiated_bot(n+1) = sum(R_n(2:2:end)) * dt;

    % 储存能量: ΔE = Σ (C_T·(T_{n+1} - T_n) / dt)
    dT_vec = T(:, n+1) - T_n;
    P_stored = sum(C_T * dT_vec) / dt; energy.E_stored(n+1) = P_stored * dt;

    % 残差
    E_total = energy.E_absorbed(n+1) - energy.E_radiated_top(n+1) ...
              - energy.E_radiated_bot(n+1) - energy.E_stored(n+1);
    energy.residual(n+1) = abs(E_total) / max(abs(energy.E_absorbed(n+1)), eps);
end

%% ── 提取 T_top, T_bot, T_avg, T_diff ─────────────────────────────────
T_top  = T(1:2:end, :);   % nNodes × nSteps
T_bot  = T(2:2:end, :);
T_avg  = (T_top + T_bot) / 2;
T_diff = T_top - T_bot;

T_max_val = max(T_avg(:, end));
T_min_val = min(T_avg(:, end));
dT_max_val = max(abs(T_diff(:, end)));

max_energy_residual = max(energy.residual(2:end));

%% ── 打包输出 ─────────────────────────────────────────────────────────
thermal = struct();
thermal.T_field  = T;
thermal.T_top    = T_top;
thermal.T_bot    = T_bot;
thermal.T_avg    = T_avg;
thermal.T_diff   = T_diff;
thermal.T_max    = T_max_val;
thermal.T_min    = T_min_val;
thermal.dT_max   = dT_max_val;
thermal.energyBalance = energy;
thermal.maxEnergyResidual = max_energy_residual;
thermal.status   = status;
thermal.newton_iters = newton_iters;
thermal.nSteps   = nSteps;
thermal.dt       = dt;
thermal.theta    = theta;

if options.verbose
    fprintf('  [solve_transient_heat_2d] T: %.1f~%.1f K | dT_max=%.3f K | ', ...
        T_min_val, T_max_val, dT_max_val);
    fprintf('E_resid=%.2e | status=%s\n', max_energy_residual, status);
end
end

%% ── 辐射 Jacobian ────────────────────────────────────────────────────
function J_rad = radiation_jacobian(T, rad_params, A_node)
nDOF = length(T);
J_rad = sparse(nDOF, nDOF);

if strcmp(rad_params.model, 'LINEARIZED')
    return;  % 已在 K_T 中
end

sigma_SB = rad_params.sigma_SB;
eps_top  = rad_params.eps_top;
eps_bot  = rad_params.eps_bot;
nNodes   = rad_params.nNodes;

for i = 1:nNodes
    dof_top = 2*(i-1) + 1;
    dof_bot = 2*(i-1) + 2;
    Tt = max(T(dof_top), 1);
    Tb = max(T(dof_bot), 1);
    J_rad(dof_top, dof_top) = 4 * eps_top * sigma_SB * Tt^3 * A_node;
    J_rad(dof_bot, dof_bot) = 4 * eps_bot * sigma_SB * Tb^3 * A_node;
end
end
