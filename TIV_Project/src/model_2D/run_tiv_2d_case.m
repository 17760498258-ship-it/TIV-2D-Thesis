%% run_tiv_2d_case.m — 二维板热致振动统一求解入口 (M4 重写)
%  调用链: validate → mesh → thermal_assembly → thermal_transient →
%          plate_assembly → thermal_load → dynamics → postprocess
%  主模型: Q4 Mindlin-Reissner 板 + 2.5D 双表面热 FEM

function result = run_tiv_2d_case(caseDef)
fprintf('\n══════════════════════════════════════════════\n');
fprintf('  run_tiv_2d_case — Mindlin Plate + Thermal FEM\n');
fprintf('══════════════════════════════════════════════\n');
tic_total = tic;

%% ── [1/8] 输入验证 ───────────────────────────────────────────────────
if nargin < 1, error('run_tiv_2d_case: caseDef required'); end
result = struct();
result.status = 'INIT';
result.caseDef = caseDef;

% 向后兼容: 接受旧 params 格式
if isfield(caseDef,'geometry')
    cd = caseDef;
else
    cd = convert_legacy_params(caseDef);
    result.caseDef = cd;
end

% 单位审计
if isfield(cd,'material') && isfield(cd.material,'E')
    audit = audit_units_tiv(cd);
    if ~audit.ok
        result.status = 'FAILED';
        result.failures = audit.failures;
        return;
    end
end

%% ── [2/8] 网格生成 ───────────────────────────────────────────────────
fprintf('  [2/8] Mesh generation...\n');
nx = cd.mesh.nx; ny = cd.mesh.ny;
Lx = cd.geometry.Lx; Ly = cd.geometry.Ly; h = cd.geometry.h;
mesh = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);
result.mesh = mesh;

%% ── [3/8] 热系统组装 ─────────────────────────────────────────────────
fprintf('  [3/8] Thermal assembly...\n');
mat = cd.material;
material_th = struct('h',h,'rho',mat.rho,'cp',mat.cp,...
    'kx',mat.kx,'ky',mat.ky,'kz',mat.kz,'E',mat.E,'nu',mat.nu);
surf_th = cd.surface;

hf_init.q_solar = cd.heatFlux.qMax;
th_opts.radiationModel = cd.solver.radiationModel;
th_opts.T_space = 4; th_opts.T_ref = cd.thermal.T0;
thermal_sys = assemble_thermal_2d(mesh, material_th, surf_th, hf_init, 0, th_opts);
result.thermal_sys = thermal_sys;

%% ── [4/8] 热瞬态求解 ─────────────────────────────────────────────────
fprintf('  [4/8] Thermal transient (%s)...\n', cd.heatFlux.temporalModel);
dt = cd.solver.dt; t_end = cd.solver.tEnd;
t_vec = 0:dt:t_end;
nSteps = length(t_vec);

% 热流函数句柄
qMax      = cd.heatFlux.qMax;
t0        = cd.heatFlux.startTime;
tauRise   = cd.heatFlux.riseTime;
modelType = cd.heatFlux.temporalModel;
sunAngle  = cd.heatFlux.sunAngleDeg;

% 太阳角效应: cos(θ) for normal incidence, θ=0 → max
cos_factor = max(cosd(sunAngle), 0);
if strcmp(modelType,'STEP'), tauRise = 0; end

hf_func = @(t) struct('q_solar', heat_flux_value(t, qMax, t0, tauRise, modelType, cos_factor));

sol_opts = struct('theta',0.5,'maxNewtonIter',10,'newtonTol',1e-4,...
    'T0',cd.thermal.T0,'verbose',true);
thermal = solve_transient_heat_2d(thermal_sys, t_vec, hf_func, sol_opts);
result.thermal = thermal;

% 存储热流时间历程 (供 GUI/plotting 使用)
result.heatFluxTimeHistory = arrayfun(@(t) heat_flux_value(t,qMax,t0,tauRise,modelType,cos_factor), t_vec);

if strcmp(thermal.status,'FAILED')
    result.status = 'FAILED';
    result.failures = {'Thermal solver failed to converge'};
    return;
end

%% ── [5/8] 结构系统组装 ───────────────────────────────────────────────
fprintf('  [5/8] Structural assembly (MINDLIN)...\n');
material_st = struct('E',mat.E,'nu',mat.nu,'rho',mat.rho,'h',h);
sys = assemble_plate_system(mesh, material_st, 'MINDLIN');
result.sys = sys;

% 边界条件
bc = define_plate_boundary(mesh.nodeCoords, Lx, Ly, cd.boundary.type, 5);
result.bc = bc;

%% ── [6/8] 热载荷映射 ─────────────────────────────────────────────────
fprintf('  [6/8] Thermal load mapping...\n');
F_T_history = zeros(sys.nDOF, nSteps);
pp_struct = struct('geom',struct('h',h),'matl',struct('E',mat.E,'nu',mat.nu,'alpha',mat.alpha));

for n = 1:nSteps
    F_T_history(:, n) = assemble_thermal_load_global(mesh, pp_struct, ...
        thermal.T_top, thermal.T_bot, n);
end
result.F_T_history = F_T_history;

%% ── [7/8] 结构动力学 ─────────────────────────────────────────────────
fprintf('  [7/8] Structural dynamics...\n');
dyn_opts.verbose = true;

% Rayleigh 阻尼
if isfield(cd,'damping') && isfield(cd.damping,'a0')
    dyn_opts.damping = cd.damping;
end

% 重力
if isfield(cd,'gravity') && cd.gravity.enabled
    F_grav = zeros(sys.nDOF, 1);
    g_val = cd.gravity.g_value;
    for eid = 1:mesh.nElem
        nodes = mesh.elemConn(eid,:); xy = mesh.nodeCoords(nodes,:);
        Fe = consistent_gravity_load_element(xy, h, mat.rho, g_val);
        edof = zeros(1,20);
        for k=1:4; nd=nodes(k);
            for d=1:5; edof(5*(k-1)+d)=5*(nd-1)+d; end
        end
        F_grav(edof) = F_grav(edof) + Fe;
    end
    dyn_opts.F_gravity = F_grav;
end

dyn = solve_plate_transient(sys, bc, F_T_history, t_vec, dyn_opts);
result.dyn = dyn;

%% ── [8/8] 后处理 ─────────────────────────────────────────────────────
fprintf('  [8/8] Post-processing...\n');

% 结构模态
modal = solve_plate_modes(sys.K, sys.M, bc.freeDOF, 6);
result.modal = modal;

% Boley 指标
tau_th = mat.rho * mat.cp * (h/2)^2 / mat.kz;
boley.B_classical = 2*pi*modal.f1 * tau_th;
boley.B_effective = 2*pi*modal.f1 * sqrt(tau_th^2 + max(tauRise,eps)^2);
boley.DAF_theoretical = 1 + 1/sqrt(1 + boley.B_effective^2);
boley.tau_th = tau_th;
boley.f1 = modal.f1;
result.boley = boley;

% DAF
result.DAF = struct('point',dyn.DAF_point,'field',dyn.DAF_field,...
    'modal',dyn.DAF_modal,'theoretical',boley.DAF_theoretical);

% 频域
w_dyn_corner = dyn.W_dyn(end, :);
w_dyn_center = dyn.W_dyn(ceil(mesh.nNodes/2), :);
[fft_freq, fft_amp, f_main] = compute_fft_spectrum(w_dyn_corner, dt);
result.frequency = struct('freq',fft_freq,'amplitude',fft_amp,'f_main',f_main);

% 汇总
t_elapsed = toc(tic_total);
result.elapsed = t_elapsed;
result.t_vec = t_vec;
result.status = 'OK';
result.summary = sprintf([...
    '=== TIV 2D Analysis Summary ===\n' ...
    'Model: Q4 Mindlin-Reissner + 2.5D Thermal FEM\n' ...
    'Geometry: %.2f x %.2f m, h=%.2f mm, mesh: %d x %d\n' ...
    'BC: %s, DOF: %d, Thermal DOF: %d\n' ...
    'Heat flux: %s, qMax=%.0f W/m2, tauR=%.1f s\n' ...
    '---\n' ...
    'f1=%.3f Hz, tau_th=%.4f s, Boley=%.2f\n' ...
    'DAF_point=%.3f, DAF_field=%.3f, DAF_theory=%.3f\n' ...
    'T_max=%.1f K, dT_max=%.3f K\n' ...
    'Energy residual max=%.2e\n' ...
    'Identity residual max=%.2e\n' ...
    'Elapsed: %.2f s\n'], ...
    Lx, Ly, h*1000, nx, ny, ...
    cd.boundary.type, sys.nDOF, thermal_sys.nThermalDOF, ...
    modelType, qMax, tauRise, ...
    modal.f1, tau_th, boley.B_effective, ...
    dyn.DAF_point, dyn.DAF_field, boley.DAF_theoretical, ...
    thermal.T_max, thermal.dT_max, ...
    thermal.maxEnergyResidual, dyn.identity_residual_max, t_elapsed);

fprintf('\n%s\n', result.summary);
fprintf('  Status: %s | Elapsed: %.2f s\n', result.status, t_elapsed);
end

%% ── 热流时间函数 ────────────────────────────────────────────────────
function q = heat_flux_value(t, qMax, t0, tauRise, modelType, cos_factor)
tau = max(t - t0, 0);
switch upper(modelType)
    case 'STEP'
        q = qMax * (tau >= 0) * cos_factor;
    case {'LINEAR','RAMP'}
        q = qMax * min(max(tau/tauRise, 0), 1) * cos_factor;
    case 'SINUSOIDAL'
        q = qMax * sin(min(max(tau/tauRise, 0), 1) * pi/2) * cos_factor;
    case 'EXPONENTIAL'
        tauC = -tauRise / log(1 - 0.982);
        q = qMax * (1 - exp(-tau/tauC)) * cos_factor * (tau < tauRise) + qMax * cos_factor * (tau >= tauRise);
    otherwise
        q = qMax * min(max(tau/tauRise,0),1) * cos_factor;
end
end

%% ── FFT 频谱 ─────────────────────────────────────────────────────────
function [freq, amp, f_main] = compute_fft_spectrum(signal, dt)
nS = length(signal);
signal_dt = signal - mean(signal);
signal_dt = signal_dt .* hann(nS)';
nFFT = max(4096, 2^nextpow2(nS*8));
Y = fft(signal_dt, nFFT);
P2 = abs(Y/nS); P1 = P2(1:floor(nFFT/2)+1); P1(2:end-1) = 2*P1(2:end-1);
Fs = 1/dt; freq = Fs*(0:floor(nFFT/2))/nFFT;
[~,pk] = max(P1(2:end)); f_main = freq(pk+1); amp = P1;
end

%% ── 向后兼容 ─────────────────────────────────────────────────────────
function cd = convert_legacy_params(p)
cd.geometry.Lx = iif(p,'Lx',1.0); cd.geometry.Ly = iif(p,'Ly',0.5);
cd.geometry.h  = iif(p,'h',0.005);
cd.mesh.nx = iif(p,'nx',8); cd.mesh.ny = iif(p,'ny',4);
cd.material.E = iif(p,'E',8e9); cd.material.nu = iif(p,'nu',0.3);
cd.material.rho = iif(p,'rho',1800); cd.material.alpha = iif(p,'alpha',40e-6);
cd.material.kx = iif(p,'k',0.6); cd.material.ky = iif(p,'k',0.6);
cd.material.kz = iif(p,'k',0.6); cd.material.cp = iif(p,'c',1000);
cd.surface.top.absorptivity = iif(p,'a_sr',0.5);
cd.surface.top.emissivity = iif(p,'epsilon',0.7);
cd.surface.bottom.absorptivity = 0; cd.surface.bottom.emissivity = iif(p,'epsilon',0.7);
cd.boundary.type = iif_s(p,'BC','cantilever');
cd.thermal.T0 = iif(p,'T0',293);
cd.heatFlux.temporalModel = iif_s(p,'heat_mode','ramp');
cd.heatFlux.qMax = iif(p,'I_max',1400);
cd.heatFlux.startTime = 0; cd.heatFlux.riseTime = iif(p,'tau_r',8);
cd.heatFlux.sunAngleDeg = iif(p,'sun_angle',60);
cd.solver.dt = iif(p,'dt',0.05); cd.solver.tEnd = iif(p,'t_end',25);
cd.solver.radiationModel = 'NONLINEAR_T4';
cd.gravity.enabled = false;
end
function v=iif(p,f,d); if isfield(p,f), v=p.(f); else v=d; end; end
function v=iif_s(p,f,d); if isfield(p,f), v=p.(f); else v=d; end; end

function r = audit_units_tiv(cd)
r.ok = true; r.failures = {};
if cd.geometry.Lx < 0.01 || cd.geometry.Lx > 100, r.ok=false; r.failures{end+1}='Lx out of range'; end
if cd.material.E < 1e6 || cd.material.E > 1e12, r.ok=false; r.failures{end+1}='E out of range'; end
end
