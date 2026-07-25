%% run_tiv_2d_case.m — 二维板热致振动统一求解入口 (NL-5 重写)
%  调用链: validate → mesh → thermal_assembly → thermal_transient →
%          plate_assembly → thermal_load → dynamics → postprocess
%  主模型: Q4 Mindlin-Reissner 板 + 2.5D 双表面热 FEM
%  NL-5: 支持 LINEAR_MINDLIN / VON_KARMAN_MINDLIN 分派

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
end

% Normalize legacy material fields (c→cp, k→kx/ky/kz)
if isfield(cd,'material')
    if ~isfield(cd.material,'cp') && isfield(cd.material,'c')
        cd.material.cp = cd.material.c; end
    if ~isfield(cd.material,'kx') && isfield(cd.material,'k')
        cd.material.kx = cd.material.k; cd.material.ky = cd.material.k; cd.material.kz = cd.material.k; end
    if ~isfield(cd,'surface')
        cd.surface.top.absorptivity = 0.5; cd.surface.top.emissivity = cd.material.epsilon;
        cd.surface.bottom.absorptivity = 0; cd.surface.bottom.emissivity = cd.material.epsilon;
    end
end
% Normalize legacy geometry fields
if isfield(cd,'geometry') && ~isfield(cd,'boundary')
    if isfield(cd.geometry,'BC'), cd.boundary.type = cd.geometry.BC; end
end
% Normalize mesh fields (may be under geometry in legacy format)
if ~isfield(cd,'mesh')
    if isfield(cd,'geometry')
        cd.mesh.nx = cd.geometry.nx; cd.mesh.ny = cd.geometry.ny;
    else
        cd.mesh.nx = 8; cd.mesh.ny = 4;
    end
end
% Normalize legacy heat flux fields (thermal→heatFlux)
if isfield(cd,'thermal') && ~isfield(cd,'heatFlux')
    cd.heatFlux.temporalModel = 'RAMP';
    if isfield(cd.thermal,'heat_mode')
        hm = lower(cd.thermal.heat_mode);
        if contains(hm,'ramp')||contains(hm,'linear'), cd.heatFlux.temporalModel='RAMP';
        elseif contains(hm,'sin'), cd.heatFlux.temporalModel='SINUSOIDAL';
        elseif contains(hm,'exp'), cd.heatFlux.temporalModel='EXPONENTIAL';
        else, cd.heatFlux.temporalModel='STEP'; end
    end
    cd.heatFlux.qMax = iif(cd.thermal,'I_max',1400);
    cd.heatFlux.startTime = 0;
    cd.heatFlux.riseTime = iif(cd.thermal,'tau_r',8);
    cd.heatFlux.sunAngleDeg = iif(cd.thermal,'sun_angle',60);
end
% Normalize solver fields
if isfield(cd,'solver') && ~isfield(cd.solver,'radiationModel')
    cd.solver.radiationModel = 'NONLINEAR_T4';
    if ~isfield(cd.solver,'tEnd') && isfield(cd.solver,'t_end')
        cd.solver.tEnd = cd.solver.t_end; end
end
if ~isfield(cd,'gravity'), cd.gravity.enabled = false; end

% Update caseDef in result with normalized copy
result.caseDef = cd;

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
if isfield(cd,'mesh'), nx=cd.mesh.nx; ny=cd.mesh.ny;
elseif isfield(cd,'geometry'), nx=cd.geometry.nx; ny=cd.geometry.ny;
else, error('run_tiv_2d_case: nx/ny not found in caseDef'); end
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
% Note: heat_flux_value now in src/common/ (NL-0.6 standalone)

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

% P0 provenance
result.provenance.thermalAssemblyFile    = which('assemble_thermal_2d');
result.provenance.radiationAssemblyMethod = 'Q4_CONSISTENT_GAUSS_2X2';
result.provenance.codeVersion            = 'v5.1_P0_CLOSURE';
fprintf('\n%s\n', result.summary);
fprintf('  Status: %s | Elapsed: %.2f s | Radiation: %s\n', result.status, t_elapsed, result.provenance.radiationAssemblyMethod);

%% Backward compatibility: old field names for legacy GUI showAll()
result.time.t = t_vec;
result.heatFlux.q_t = result.heatFluxTimeHistory;
result.displacement.w_corner = dyn.W_total(end,:) * 1000;
result.displacement.w_center = dyn.W_total(ceil(mesh.nNodes/2),:) * 1000;
result.displacement.w_max = max(abs(dyn.W_total),[],1) * 1000;
result.displacement.W_field = dyn.W_total;
result.quasiStatic.qs_corner = mean(dyn.W_total(end,round(nSteps*0.4):end)) * 1000;
result.DAF.DAF_corner = dyn.DAF_point;
result.DAF.DAF_center = dyn.DAF_point;
result.temperature.T_avg = thermal.T_avg;
result.temperature.T_max = thermal.T_max;
result.temperature.dT_max = thermal.dT_max;
result.Boley.B = boley.B_effective;
result.Boley.tau_th = boley.tau_th;
result.fft.freq = result.frequency.freq;
result.fft.P1 = result.frequency.amplitude;
result.fft.f_main = result.frequency.f_main;
result.params_used = cd;
result.mesh.Lx = Lx;
result.mesh.Ly = Ly;
result.elapsed_total = result.elapsed;
result.criterion.regimeID = 0;
result.criterion.regimeNameCN = 'N/A';
result.criterion.mainMechanism = '';
result.criterion.isTIVDominated = 0;
result.criterion.isQuasiStaticDominated = 0;
result.criterion.warningMessage = '';
result.criterion.explanationText = 'Backward compat stub';
if length(modal.frequencies)>=3, result.frequency.naturalFreqs=modal.frequencies(1:3)';
else, result.frequency.naturalFreqs=[modal.f1,NaN,NaN]; end
result.modal.dampingRatio = 0;
result.energy.energyRatio_response_near_f1 = 0;
end

% heat_flux_value moved to src/common/heat_flux_value.m (NL-0.6: STEP t<t0 fix)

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
