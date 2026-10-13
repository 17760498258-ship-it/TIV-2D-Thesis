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
if ~isfield(options,'newtonTol'),     options.newtonTol = 1e-8; end
if ~isfield(options,'T0'),            options.T0 = 293; end
if ~isfield(options,'verbose'),       options.verbose = true; end

theta  = options.theta;
nSteps = length(t_vec);
if nSteps < 2
    error('solve_transient_heat_2d:TimeVector', ...
        't_vec must contain at least two time instants.');
end
dt     = t_vec(2) - t_vec(1);
if dt <= 0 || any(abs(diff(t_vec)-dt) > 100*eps(max(abs(t_vec))))
    error('solve_transient_heat_2d:TimeVector', ...
        't_vec must be strictly increasing and uniformly spaced.');
end
if theta < 0.5 || theta > 1
    error('solve_transient_heat_2d:Theta', ...
        'theta must lie in [0.5, 1] for this solver.');
end
nDOF   = thermal_sys.nThermalDOF;

C_T   = thermal_sys.C_T;
K_T   = thermal_sys.K_T;
Q_abs_ref = thermal_sys.Q_abs;  % 单位热流 (q_solar=1 W/m²) 的吸收载荷

% 初始化；失败后的未计算时刻保留 NaN，避免误当作有效温度。
T = nan(nDOF, nSteps);
if isscalar(options.T0)
    T(:,1) = options.T0;
elseif isvector(options.T0) && numel(options.T0)==nDOF
    T(:,1) = options.T0(:);
else
    error('solve_transient_heat_2d:InitialTemperature', ...
        'T0 must be a scalar or an nThermalDOF-vector.');
end

% 能量平衡记录
energy = struct();
energy.E_absorbed     = zeros(1, nSteps);
energy.E_radiated_top = zeros(1, nSteps);
energy.E_radiated_bot = zeros(1, nSteps);
energy.E_conducted     = zeros(1, nSteps);
energy.E_stored       = zeros(1, nSteps);
energy.residual       = zeros(1, nSteps);

status = 'OK';
newton_iters = zeros(1, nSteps);
newton_residuals = zeros(1, nSteps);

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
    Q_n   = map_incident_flux_to_power(thermal_sys,Q_abs_ref,q_n);
    Q_np1 = map_incident_flux_to_power(thermal_sys,Q_abs_ref,q_np1);

    % 右侧: (C_T/dt - (1-θ)·K_T)·T_n + θ·Q_{n+1} + (1-θ)·Q_n
    b_linear = (C_T/dt - (1-theta)*K_T) * T_n + theta*Q_np1 + (1-theta)*Q_n;

    % ── Newton 迭代处理非线性辐射 ─────────────────────────────────────
    T_guess = T_n;
    converged = false;
    [R_n, ~] = radiation_residual_jacobian_q4( ...
        T_n, thermal_sys.rad_params);

    for iter = 1:options.maxNewtonIter
        [R_val, J_rad] = radiation_residual_jacobian_q4( ...
            T_guess, thermal_sys.rad_params);
        R_eff  = theta * R_val + (1-theta) * R_n;

        % 总 Jacobian: A_lhs + θ·J_rad
        A_total = A_lhs + theta * J_rad;

        % 无量纲残差。旧式 norm(resid)/norm(T) 的量纲为 W/K，
        % 会随温标与网格改变，不能作为可靠的 Newton 收敛判据。
        resid = A_lhs * T_guess - b_linear + R_eff;
        residualScale = max([norm(A_lhs*T_guess), norm(b_linear), ...
            norm(R_eff), 1]);
        resid_norm = norm(resid) / residualScale;

        if resid_norm < options.newtonTol
            converged = true;
            break;
        end

        % Newton 修正
        dT = A_total \ (-resid);
        T_guess = T_guess + dT;
        if any(T_guess < 0.5) || any(T_guess > 5000), warning('T out of range [%.1f,%.1f] K at step %d',min(T_guess),max(T_guess),n); end
    end

    newton_iters(n+1) = iter;
    newton_residuals(n+1) = resid_norm;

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
    T_theta = theta*T(:,n+1) + (1-theta)*T_n;
    Q_eff = theta*Q_np1 + (1-theta)*Q_n;
    R_eff = theta*R_val + (1-theta)*R_n;
    energy.E_absorbed(n+1) = sum(Q_eff) * dt;
    energy.E_radiated_top(n+1) = sum(R_eff(1:2:end)) * dt;
    energy.E_radiated_bot(n+1) = sum(R_eff(2:2:end)) * dt;
    energy.E_conducted(n+1) = sum(K_T*T_theta) * dt;

    % 储存能量: ΔE = Σ (C_T·(T_{n+1} - T_n) / dt)
    dT_vec = T(:, n+1) - T_n;
    P_stored = sum(C_T * dT_vec) / dt; energy.E_stored(n+1) = P_stored * dt;

    % 残差
    E_total = energy.E_absorbed(n+1) - energy.E_radiated_top(n+1) ...
              - energy.E_radiated_bot(n+1) ...
              - energy.E_conducted(n+1) - energy.E_stored(n+1);
    % Normalize by total energy throughput, not only absorbed solar energy.
    % The old denominator produced arbitrarily large "relative" residuals
    % in eclipse/equilibrium cases where E_absorbed≈0.
    energyScale = abs(energy.E_absorbed(n+1)) + ...
        abs(energy.E_radiated_top(n+1)) + ...
        abs(energy.E_radiated_bot(n+1)) + ...
        abs(energy.E_conducted(n+1)) + ...
        abs(energy.E_stored(n+1));
    if energyScale < 1e-10
        energy.residual(n+1) = 0;
    else
        energy.residual(n+1) = abs(E_total)/energyScale;
    end
end

%% ── 提取 T_top, T_bot, T_avg, T_diff ─────────────────────────────────
T_top  = T(1:2:end, :);   % nNodes × nSteps
T_bot  = T(2:2:end, :);
T_avg  = (T_top + T_bot) / 2;
T_diff = T_top - T_bot;

lastValid = find(all(isfinite(T),1),1,'last');
if isempty(lastValid), lastValid = 1; end
T_avg_final_max = max(T_avg(:,lastValid));
T_avg_final_min = min(T_avg(:,lastValid));
dT_final_max = max(abs(T_diff(:,lastValid)));

[T_avg_peak_max,idxTmax] = max(T_avg(:),[],'omitnan');
[T_avg_peak_min,idxTmin] = min(T_avg(:),[],'omitnan');
[dT_peak_max,idxDTmax] = max(abs(T_diff(:)),[],'omitnan');
[nodeTmax,timeTmax] = ind2sub(size(T_avg),idxTmax);
[nodeTmin,timeTmin] = ind2sub(size(T_avg),idxTmin);
[nodeDTmax,timeDTmax] = ind2sub(size(T_diff),idxDTmax);

max_energy_residual = max(energy.residual(2:lastValid),[],'omitnan');
if isempty(max_energy_residual), max_energy_residual = 0; end

%% ── 打包输出 ─────────────────────────────────────────────────────────
thermal = struct();
thermal.T_field  = T;
thermal.T_top    = T_top;
thermal.T_bot    = T_bot;
thermal.T_avg    = T_avg;
thermal.T_diff   = T_diff;
% Unambiguous statistics.  The short legacy names now mean full-history
% extrema; use the explicit *_final fields for the last valid time instant.
thermal.T_avg_final_max = T_avg_final_max;
thermal.T_avg_final_min = T_avg_final_min;
thermal.dT_final_max = dT_final_max;
thermal.T_avg_peak_max = T_avg_peak_max;
thermal.T_avg_peak_min = T_avg_peak_min;
thermal.dT_peak_max = dT_peak_max;
thermal.T_max = T_avg_peak_max;
thermal.T_min = T_avg_peak_min;
thermal.dT_max = dT_peak_max;
thermal.peakLocation = struct( ...
    'TmaxNode',nodeTmax,'TmaxTimeIndex',timeTmax,'TmaxTime',t_vec(timeTmax), ...
    'TminNode',nodeTmin,'TminTimeIndex',timeTmin,'TminTime',t_vec(timeTmin), ...
    'dTNode',nodeDTmax,'dTTimeIndex',timeDTmax,'dTTime',t_vec(timeDTmax));
thermal.energyBalance = energy;
thermal.maxEnergyResidual = max_energy_residual;
thermal.status   = status;
thermal.newton_iters = newton_iters;
thermal.newton_residuals = newton_residuals;
thermal.nSteps   = nSteps;
thermal.lastValidStep = lastValid;
thermal.dt       = dt;
thermal.theta    = theta;

if options.verbose
    fprintf(['  [solve_transient_heat_2d] Tavg(final): %.1f~%.1f K | ' ...
        'Tavg(global): %.1f~%.1f K | dT_peak=%.3f K | '], ...
        T_avg_final_min,T_avg_final_max,T_avg_peak_min,T_avg_peak_max,dT_peak_max);
    fprintf('E_resid=%.2e | status=%s\n', max_energy_residual, status);
end
end

%% ── Q4 radiation residual + Jacobian (single consistent integration) ───
function [R_rad,J_rad] = radiation_residual_jacobian_q4(T, rad_params)
nDOF = length(T);
R_rad = zeros(nDOF,1);
J_rad = sparse(nDOF, nDOF);
if strcmp(rad_params.model, 'LINEARIZED'), return; end
T_top = T(1:2:end);
T_bot = T(2:2:end);
[R_top, J_top, ~] = assemble_surface_radiation_q4(rad_params.mesh, T_top, rad_params.eps_top, rad_params.sigma_SB, rad_params.T_space);
[R_bot, J_bot, ~] = assemble_surface_radiation_q4(rad_params.mesh, T_bot, rad_params.eps_bot, rad_params.sigma_SB, rad_params.T_space);
R_rad(1:2:end) = R_top;
R_rad(2:2:end) = R_bot;
J_rad(1:2:end, 1:2:end) = J_top;
J_rad(2:2:end, 2:2:end) = J_bot;
end

function Q = map_incident_flux_to_power(thermalSys,QUniformReference,qIncident)
if isscalar(qIncident)
    Q = QUniformReference*qIncident;
    return;
end
if ~isfield(thermalSys,'Q_abs_matrix')
    error('solve_transient_heat_2d:SpatialFluxUnsupported', ...
        'The thermal system does not contain a spatial heat-flux map.');
end
qIncident = qIncident(:);
if numel(qIncident) ~= size(thermalSys.Q_abs_matrix,2)
    error('solve_transient_heat_2d:SpatialFluxSize', ...
        'Spatial heat flux has %d nodes; expected %d.', ...
        numel(qIncident),size(thermalSys.Q_abs_matrix,2));
end
if any(~isfinite(qIncident)) || any(qIncident<0)
    error('solve_transient_heat_2d:SpatialFluxValue', ...
        'Spatial incident heat flux must be finite and nonnegative.');
end
Q = thermalSys.Q_abs_matrix*qIncident;
end
