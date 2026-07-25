%% test_heat_transient_through_thickness.m — 板厚方向瞬态导热验证 (M2)
%  解析参考: 一维瞬态热传导 τ_th = ρ·cp·(h/2)²/kz
%  物理: 顶面阶跃加热, 底面绝热, 验证热特征时间和稳态温差

function results = test_heat_transient_through_thickness()
fprintf('\n══════════════════════════════════════════════\n');
fprintf('  test_heat_transient_through_thickness\n');
fprintf('══════════════════════════════════════════════\n');

%% ── 参数 ─────────────────────────────────────────────────────────────
Lx=0.1; Ly=0.1; h=0.002; nx=2; ny=2;  % 小网格, 单节点测试
E=70e9; nu=0.33; rho=2700; cp=900;
kx=237; ky=237; kz=237;  % 铝

mesh = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);

material = struct('h',h,'rho',rho,'cp',cp,'kx',kx,'ky',ky,'kz',kz,'E',E,'nu',nu);
surface.top.absorptivity = 0.5;
surface.top.emissivity = 0.0;    % 无辐射, 纯导热测试
surface.bottom.absorptivity = 0;
surface.bottom.emissivity = 0.0;

q_solar = 1372;  % W/m²
heatFlux.q_solar = q_solar;

options.radiationModel = 'LINEARIZED';
options.T_space = 4;
options.T_ref = 293;

thermal_sys = assemble_thermal_2d(mesh, material, surface, heatFlux, 0, options);

dt = 0.001;
t_end = 0.5;
t_vec = 0:dt:t_end;

hf_func = @(t) struct('q_solar', q_solar);

solver_opt = struct('theta',0.5,'maxNewtonIter',5,'newtonTol',1e-4,'T0',293,'verbose',false);
thermal = solve_transient_heat_2d(thermal_sys, t_vec, hf_func, solver_opt);

%% ── 验证 ─────────────────────────────────────────────────────────────
% 热特征时间: τ_th = ρ·cp·(h/2)²/kz
tau_th = rho * cp * (h/2)^2 / kz;
fprintf('  τ_th = %.6f s\n', tau_th);

% 稳态温差: ΔT_ss = α_s·q_solar·(h/2)/kz
% 顶面吸收 α_s·q_solar, 通过 h/2 传导到底面
dT_ss_theory = 0.5 * q_solar * (h/2) / kz;
fprintf('  ΔT_ss (theory) = %.4f K\n', dT_ss_theory);

% 数值结果
T_center = thermal.T_avg(ceil(end/2), :);  % 中心节点平均温度
dT_end = thermal.T_diff(ceil(end/2), end);  % 末端温差
fprintf('  ΔT_FEM (t=%.2f) = %.4f K\n', t_vec(end), dT_end);

% 时间常数: t=τ_th 时温差应达到稳态的 ~63% (1-1/e)
[~, idx_tau] = min(abs(t_vec - tau_th));
dT_at_tau = thermal.T_diff(ceil(end/2), idx_tau);
ratio = dT_at_tau / max(abs(dT_end), eps);
fprintf('  ΔT(t=τ_th)/ΔT_ss = %.3f (theory: 0.632)\n', ratio);

%% ── 判定 ─────────────────────────────────────────────────────────────
results = struct();
results.tau_th = tau_th;
results.dT_ss_theory = dT_ss_theory;
results.dT_FEM = dT_end;
results.thermal = thermal;
results.T_max = thermal.T_max;
results.maxEnergyResidual = thermal.maxEnergyResidual;

% 时间常数误差 < 20% (粗网格)
pass_tau = abs(ratio - 0.632) < 0.20;
% 稳态温差误差 < 10% (粗网格)
pass_ss  = abs(dT_end - dT_ss_theory) / max(abs(dT_ss_theory), eps) < 0.10;

if pass_tau && pass_ss
    fprintf('\n  ✅ PASS: 时间常数合理 (%.3f), 稳态温差接近理论\n', ratio);
    results.passed = true;
else
    fprintf('\n  ❌ FAIL: tau_ratio=%.3f, dT_ss=%.4f vs theory %.4f\n', ratio, dT_end, dT_ss_theory);
    results.passed = false;
end
end
