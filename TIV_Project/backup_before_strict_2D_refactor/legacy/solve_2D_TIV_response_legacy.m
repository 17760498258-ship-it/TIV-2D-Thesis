function results = run_tiv_2d_case(caseDef)
% run_tiv_2d_case — 二维板热致振动统一求解入口 (M0: 重命名 solve_2D_TIV_response→run_tiv_2d_case)
%
% 输入 params (统一结构):
%   params.geometry  — Lx, Ly, h, nx, ny, BC
%   params.material  — E, rho, nu, alpha, k, c, epsilon, zeta
%   params.thermal   — heat_mode, I_max, tau_r, sun_angle, T0
%   params.solver     — dt, t_end, coupled
%
% 输出 results (统一结构):
%   results.time, results.q_t, results.T_field, results.W_field
%   results.w_center, results.w_max, results.dynamic_amplitude
%   results.steady_deflection, results.total_displacement_max
%   results.frequency, results.fft_amplitude, results.summary
%
% 理论简化假设 (在当前版本):
%   1. 梁网格法 (grillage): 板弯曲用正交梁网格近似
%      - 刚度略偏刚, 收敛性已验证 (见 TIV_2D_Plate_Design.md)
%   2. 温度场: 集中热容模型 + 稳态板厚温差
%      - 无面内热传导 (节点温度独立)
%   3. 热-结构耦合: 单向 (温度→热弯矩→位移)
%      - 未包含位移→角度变化→热流变化的反馈
%   4. 当前仅支持矩形薄板, 边界条件: cantilever/simply_supported/clamped/cfcf

fprintf('  [solve_2D_TIV_response] Starting...\n');
tic;

%% ── Step 0: 向后兼容 (flat params → nested) ─────────────────────────
if ~isfield(params, 'geometry')
    % 旧版扁平 params → 新版嵌套格式
    p = params;
    clear params;
    params.geometry.Lx = p.Lx; params.geometry.Ly = p.Ly;
    params.geometry.h  = p.h;  params.geometry.nx = p.nx;
    params.geometry.ny = p.ny; params.geometry.BC = p.BC;
    params.material.E  = p.E;  params.material.rho = p.rho;
    params.material.nu = p.nu; params.material.alpha = p.alpha;
    params.material.k  = p.k;  params.material.c   = p.c;
    params.material.epsilon = p.epsilon;
    params.material.zeta = p.zeta;
    params.thermal.heat_mode = p.heat_mode;
    params.thermal.I_max   = p.I_max;
    params.thermal.tau_r   = p.tau_r;
    params.thermal.sun_angle = p.sun_angle;
    params.thermal.T0      = p.T0;
    params.solver.dt    = p.dt;
    params.solver.t_end = p.t_end;
    params.solver.coupled = p.coupled;
end

%% ── Step 1: 参数转换 (params → pp) ──────────────────────────────────
g  = params.geometry;
m  = params.material;
th = params.thermal;
s  = params.solver;

pp = plate_params(...
    'Lx', g.Lx, 'Ly', g.Ly, 'h', g.h, 'nx', g.nx, 'ny', g.ny, ...
    'BC',  g.BC, ...
    'E',   m.E,   'rho', m.rho, 'nu', m.nu, 'alpha', m.alpha, ...
    'k',   m.k,   'c',   m.c,   'epsilon', m.epsilon, 'zeta', m.zeta, ...
    'dt',  s.dt,  't_end', s.t_end, 'T0', th.T0, ...
    'I_max', th.I_max, 'heat_mode', th.heat_mode);

%% ── Step 2: 时间向量 + 热流 ─────────────────────────────────────────
t_vec = 0:pp.solver.dt:pp.solver.t_end;
sun_angle = th.sun_angle;
[I_sun_t, sun_info] = plate_heat_flux(t_vec, pp, sun_angle);

%% ── Step 3+4: 温度场 + 结构动力学 (统一求解) ────────────────────────
% plate_solver_2D 内部包含瞬态板厚温度求解 + 梁网格动力学
solver_result = plate_solver_2D(pp, I_sun_t, t_vec);

%% ── Step 5: 后处理 ──────────────────────────────────────────────────
post = postprocess_2D_response(t_vec, solver_result.W_field, solver_result.T_field, pp, pp.solver.dt);

%% ── Step 6: 打包统一输出 ────────────────────────────────────────────
elapsed = toc;

results = struct();
results.time        = t_vec;
results.q_t         = I_sun_t;                           % 热流时间历程 (W/m²)
results.T_field     = solver_result.T_field;             % 温度场 (nNodes × nSteps, K)
results.W_field     = solver_result.W_field;             % 位移场 (nNodes × nSteps, m)
results.w_center    = post.w_center;                     % 中心点位移 (mm)
results.w_corner    = post.w_corner;                     % 角点位移 (mm)
results.w_mid       = post.w_mid;                        % 边中点位移 (mm)
results.w_max       = post.w_max;                        % 全场最大位移时程 (mm)
results.dynamic_amplitude     = post.dyn_amp;            % 动态振动幅值 (mm)
results.steady_deflection     = post.qs_corner;          % 稳态热挠度 (mm)
results.total_displacement_max = post.max_total;          % 最大总位移 (mm)
results.frequency    = post.f_main;                      % FFT 主频 (Hz)
results.f1_FEM       = solver_result.f1_FEM;              % FEM 基频 (Hz, from solver)
results.fft_freq     = post.f_fft;                       % FFT 频率向量
results.fft_amplitude = post.P1;                         % FFT 单边振幅谱
results.T_max        = post.T_max;                       % 全场最高温度 (K)
results.elapsed      = elapsed;                          % 计算用时 (s)
results.params       = params;                           % 输入参数 (回传)
results.pp           = pp;                               % 内部 pp 结构体
results.sun_info     = sun_info;                         % 太阳信息

%% ── Step 7: Summary ─────────────────────────────────────────────────
results.summary = sprintf([ ...
    '=== 2D Plate TIV Results ===\n' ...
    'Geometry: %.2f x %.2f m, h=%.3f mm, mesh: %d x %d, BC: %s\n' ...
    'Material: E=%.0f GPa, rho=%.0f kg/m3, zeta=%.3f\n' ...
    'Thermal: I_max=%.0f W/m2, mode=%s, sun_angle=%.0f deg\n' ...
    'Solver: dt=%.4f s, t_end=%.1f s, DOF=%d\n' ...
    '---\n' ...
    'Steady deflection (qs): %.4f mm\n' ...
    'Dynamic amplitude (dyn): %.4f mm\n' ...
    'Max total displacement: %.4f mm\n' ...
    'FFT main frequency: %.4f Hz (FEM f1: %.4f Hz)\n' ...
    'Max temperature: %.1f K\n' ...
    'Compute time: %.2f s\n' ...
    '---\n' ...
    'Assumptions: grillage method, lumped thermal capacity,\n' ...
    '  steady through-thickness gradient, one-way coupling.\n'], ...
    pp.geom.Lx, pp.geom.Ly, pp.geom.h*1000, pp.geom.nx, pp.geom.ny, pp.bc.type, ...
    pp.matl.E/1e9, pp.matl.rho, pp.matl.zeta, ...
    pp.thermal.I_max, pp.thermal.heat_mode, sun_angle, ...
    pp.solver.dt, pp.solver.t_end, pp.geom.nDOF, ...
    post.qs_corner, post.dyn_amp, post.max_total, ...
    post.f_main, post.f1_FEM, post.T_max, elapsed);

fprintf('  [solve_2D_TIV_response] Done. qs=%.4f mm, dyn=%.4f mm, f_main=%.4f Hz, t=%.2f s\n', ...
    post.qs_corner, post.dyn_amp, post.f_main, elapsed);
end
