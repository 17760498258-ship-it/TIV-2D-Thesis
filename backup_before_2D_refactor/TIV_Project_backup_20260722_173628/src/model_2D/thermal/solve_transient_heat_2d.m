%% solve_transient_heat_2d.m — 二维瞬态板厚温度场求解器
%  提取自: plate_solver_2D_robust.m Block 1
%  物理模型: 两节点板厚瞬态热模型 (顶面+底面)
%
%  控制方程:
%    顶面: C_half · dT_top/dt = α_s·I_sun − εσ(T_top⁴ − T_space⁴) − k/h·(T_top − T_bot)
%    底面: C_half · dT_bot/dt =            − εσ(T_bot⁴ − T_space⁴) + k/h·(T_top − T_bot)
%    其中 C_half = ρ·c·h/2 (半板厚单位面积热容, J/(m²·K))
%
%  参考文献:
%    Hamza-Cherif & Houmat (2012): 二维热传导模型
%    Boley (1956): 热致振动基础理论

function thermal = solve_transient_heat_2d(pp, I_sun_t, t_vec, options)
% solve_transient_heat_2d — 瞬态板厚温度场求解
%
% 输入:
%   pp      — plate_params 输出结构体
%   I_sun_t — 有效热流时间历程 (1×nSteps, W/m²)
%   t_vec   — 时间向量 (s)
%   options — 选项结构体:
%     .enable_inplane   — 面内热传导开关 (默认 true)
%     .enable_radiation — 辐射散热开关 (默认 true)
%     .verbose          — 详细输出 (默认 true)
%
% 输出 thermal 结构体:
%   .T_top, .T_bot — 顶面/底面温度场 (nNodes × nSteps, K)
%   .T_avg          — 平均温度场 (nNodes × nSteps, K)
%   .T_diff         — 板厚温差 (nNodes × nSteps, K), T_top − T_bot
%   .T_max, .T_min  — 末端最高/最低平均温度 (K)
%   .tau_th         — 热特征时间 (s), τ_th = ρ·c·(h/2)²/k
%   .nan_flag       — 是否触发 NaN 回退

if nargin < 4, options = struct(); end
if ~isfield(options, 'enable_inplane'),   options.enable_inplane  = true; end
if ~isfield(options, 'enable_radiation'), options.enable_radiation = true; end
if ~isfield(options, 'verbose'),          options.verbose = true; end

%% ── 参数提取 ────────────────────────────────────────────────────────
g  = pp.geom;   m  = pp.matl;   th = pp.thermal;   s  = pp.solver;
h  = g.h;       dx = g.dx;      dy = g.dy;
nx = g.nx;      ny = g.ny;
nNodes  = g.nNodes;
nSteps  = length(t_vec);
dt_s    = s.dt;
nNodesX = nx + 1;   nNodesY = ny + 1;

sigma_SB = 5.67e-8;   % Stefan-Boltzmann 常数
T_sp     = 4;         % 空间背景温度 (K)

% 半板厚单位面积热容
C_half = m.rho * m.c * (h / 2);   % J/(m²·K)
% 板厚方向导热系数
k_cond = m.k / h;                  % W/(m²·K)

%% ── CFL 稳定性自适应子步 ────────────────────────────────────────────
alpha_diff = m.k / (m.rho * m.c);
dt_CFL = 0.2 * min(dx^2, dy^2) / max(alpha_diff, 1e-10);
nSub = max(1, ceil(dt_s / dt_CFL));
nSub = min(nSub, 200);
dt_sub = dt_s / nSub;

if options.verbose
    fprintf('  [solve_transient_heat_2d] CFL check: dt=%.4fs, dt_CFL=%.4fs, nSub=%d\n', ...
        dt_s, dt_CFL, nSub);
end

%% ── 热特征时间 ──────────────────────────────────────────────────────
tau_th = m.rho * m.c * (h / 2)^2 / m.k;   % s

%% ── 初始化 ──────────────────────────────────────────────────────────
T_top  = ones(nNodes, nSteps) * th.T0;
T_bot  = ones(nNodes, nSteps) * th.T0;
T_avg  = ones(nNodes, nSteps) * th.T0;
T_diff = zeros(nNodes, nSteps);
nan_flag = false;

%% ── 显式 Euler 时间推进 (主子步循环) ─────────────────────────────────
for ti = 2:nSteps
    Tt = T_top(:, ti - 1);
    Tb = T_bot(:, ti - 1);
    I_cur = I_sun_t(ti);

    if any(isnan(Tt)) || any(isnan(Tb))
        nan_flag = true; break;
    end

    for sub = 1:nSub
        Tt_safe = max(min(Tt, 1000), 1);
        Tb_safe = max(min(Tb, 1000), 1);

        % 顶面: 吸收 − 辐射 − 传导
        Q_abs = th.a_sr * I_cur;
        if options.enable_radiation
            Q_rad_top = m.epsilon * sigma_SB * (Tt_safe.^4 - T_sp^4);
            Q_rad_bot = m.epsilon * sigma_SB * (Tb_safe.^4 - T_sp^4);
        else
            Q_rad_top = 0; Q_rad_bot = 0;
        end
        Q_cond = k_cond * (Tt - Tb);

        % 面内热传导 (5 点 Laplacian, 仅当 enable_inplane=true)
        lap_Tt = zeros(nNodes, 1); lap_Tb = zeros(nNodes, 1);
        if options.enable_inplane
            Tt2D = reshape(Tt, nNodesX, nNodesY)';
            Tb2D = reshape(Tb, nNodesX, nNodesY)';
            for iy = 2:nNodesY - 1
                for ix = 2:nNodesX - 1
                    nid = (iy - 1) * nNodesX + ix;
                    lap_Tt(nid) = (Tt2D(iy, ix+1) + Tt2D(iy, ix-1) - 2*Tt2D(iy, ix)) / dx^2 ...
                                + (Tt2D(iy+1, ix) + Tt2D(iy-1, ix) - 2*Tt2D(iy, ix)) / dy^2;
                    lap_Tb(nid) = (Tb2D(iy, ix+1) + Tb2D(iy, ix-1) - 2*Tb2D(iy, ix)) / dx^2 ...
                                + (Tb2D(iy+1, ix) + Tb2D(iy-1, ix) - 2*Tb2D(iy, ix)) / dy^2;
                end
            end
        end
        Q_cond_xy_t = m.k * lap_Tt;
        Q_cond_xy_b = m.k * lap_Tb;

        dT_top = (Q_abs - Q_rad_top - Q_cond + h * Q_cond_xy_t) * dt_sub / C_half;
        dT_bot = (-Q_rad_bot + Q_cond + h * Q_cond_xy_b) * dt_sub / C_half;

        Tt = Tt + dT_top;
        Tb = Tb + dT_bot;
        Tt = max(min(Tt, 2000), 1);
        Tb = max(min(Tb, 2000), 1);
    end

    if nan_flag, break; end
    T_top(:, ti) = Tt;
    T_bot(:, ti) = Tb;
    T_avg(:, ti) = (Tt + Tb) / 2;
    T_diff(:, ti) = Tt - Tb;
end

%% ── NaN 回退 (简化模式: 无面内传导) ──────────────────────────────────
if nan_flag
    warning('solve_transient_heat_2d: 温度场出现 NaN, 回退到简化模式 (无面内传导)');
    T_top = ones(nNodes, nSteps) * th.T0;
    T_bot = ones(nNodes, nSteps) * th.T0;
    T_avg = ones(nNodes, nSteps) * th.T0;
    T_diff = zeros(nNodes, nSteps);
    for ti = 2:nSteps
        Tt = T_top(:, ti - 1); Tb = T_bot(:, ti - 1); I_cur = I_sun_t(ti);
        Tt_s = max(min(Tt, 1000), 1); Tb_s = max(min(Tb, 1000), 1);
        Q_abs = th.a_sr * I_cur;
        if options.enable_radiation
            Q_rt = m.epsilon * sigma_SB * (Tt_s.^4 - T_sp^4);
            Q_rb = m.epsilon * sigma_SB * (Tb_s.^4 - T_sp^4);
        else, Q_rt = 0; Q_rb = 0; end
        Q_cd = k_cond * (Tt - Tb);
        Tt = Tt + (Q_abs - Q_rt - Q_cd) * dt_s / C_half;
        Tb = Tb + (-Q_rb + Q_cd) * dt_s / C_half;
        Tt = max(min(Tt, 2000), 1); Tb = max(min(Tb, 2000), 1);
        T_top(:, ti) = Tt; T_bot(:, ti) = Tb;
        T_avg(:, ti) = (Tt + Tb) / 2; T_diff(:, ti) = Tt - Tb;
    end
end

%% ── 诊断输出 ────────────────────────────────────────────────────────
T_max = max(T_avg(:, end));
T_min = min(T_avg(:, end));
T_diff_max = max(T_diff(:, end));
T_diff_min = min(T_diff(:, end));

if options.verbose
    fprintf('  [solve_transient_heat_2d] T_avg: max=%.2f K, min=%.2f K | ΔT: %.4f ~ %.4f K\n', ...
        T_max, T_min, T_diff_min, T_diff_max);
    fprintf('    τ_th = %.4f s (ρ·c·(h/2)²/k)\n', tau_th);
end

%% ── 打包输出 ────────────────────────────────────────────────────────
thermal = struct();
thermal.T_top      = T_top;
thermal.T_bot      = T_bot;
thermal.T_avg      = T_avg;
thermal.T_diff     = T_diff;
thermal.T_max      = T_max;
thermal.T_min      = T_min;
thermal.T_diff_max = T_diff_max;
thermal.T_diff_min = T_diff_min;
thermal.tau_th     = tau_th;
thermal.nan_flag   = nan_flag;
thermal.nSub       = nSub;
end
