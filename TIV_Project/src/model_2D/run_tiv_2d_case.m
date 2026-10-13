%% run_tiv_2d_case.m — 二维板热致振动统一求解入口 (NL-5 重写)
%  调用链: validate → mesh → thermal_assembly → thermal_transient →
%          plate_assembly → thermal_load → dynamics → postprocess
%  主模型: Q4 Mindlin-Reissner 板 + 2.5D 双表面热 FEM
%  NL-5: 支持 LINEAR_MINDLIN / VON_KARMAN_MINDLIN 分派

function result = run_tiv_2d_case(caseDef)
[projectRoot, dependencyAudit] = bootstrap_solver_dependencies();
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
if isfield(cd,'boundary') && isfield(cd.boundary,'type')
    cd.boundary.type = normalize_boundary_type(cd.boundary.type);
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
        if contains(hm,'ramp') || contains(hm,'linear')
            cd.heatFlux.temporalModel = 'RAMP';
        elseif contains(hm,'sin')
            cd.heatFlux.temporalModel = 'SINUSOIDAL';
        elseif contains(hm,'exp')
            cd.heatFlux.temporalModel = 'EXPONENTIAL';
        else
            cd.heatFlux.temporalModel = 'STEP';
        end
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
if ~isfield(cd.heatFlux,'spatialModel')
    cd.heatFlux.spatialModel = 'UNIFORM';
end
cd.heatFlux.spatialModel = upper(char(cd.heatFlux.spatialModel));

% Normalize thermal reference/environment fields.  T_ref must follow the
% user-selected initial stress-free temperature; a fixed 293 K reference
% creates a spurious thermal load whenever T0 is changed in the GUI.
if ~isfield(cd,'thermal'), cd.thermal = struct(); end
if ~isfield(cd.thermal,'T0')
    if isfield(cd.thermal,'T_initial')
        cd.thermal.T0 = cd.thermal.T_initial;
    else
        cd.thermal.T0 = 293;
    end
end
if ~isfield(cd.thermal,'T_initial'), cd.thermal.T_initial = cd.thermal.T0; end
if ~isfield(cd.thermal,'T_ref'), cd.thermal.T_ref = cd.thermal.T0; end
if ~isfield(cd.thermal,'T_space'), cd.thermal.T_space = 4; end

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
if isfield(cd,'mesh')
    nx=cd.mesh.nx;
    ny=cd.mesh.ny;
elseif isfield(cd,'geometry')
    nx=cd.geometry.nx;
    ny=cd.geometry.ny;
else
    error('run_tiv_2d_case: nx/ny not found in caseDef');
end
Lx = cd.geometry.Lx; Ly = cd.geometry.Ly; h = cd.geometry.h;
mesh = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);
result.mesh = mesh;
spatialMask = build_spatial_flux_mask( ...
    mesh.nodeCoords,Lx,Ly,cd.heatFlux.spatialModel);

%% ── [3/8] 热系统组装 ─────────────────────────────────────────────────
fprintf('  [3/8] Thermal assembly...\n');
mat = cd.material;
material_th = struct('h',h,'rho',mat.rho,'cp',mat.cp,...
    'kx',mat.kx,'ky',mat.ky,'kz',mat.kz,'E',mat.E,'nu',mat.nu);
surf_th = cd.surface;

hf_init.q_solar = cd.heatFlux.qMax;
th_opts.radiationModel = cd.solver.radiationModel;
th_opts.T_space = cd.thermal.T_space;
th_opts.T_ref = cd.thermal.T_ref;
thermal_sys = assemble_thermal_2d(mesh, material_th, surf_th, hf_init, 0, th_opts);
result.thermal_sys = thermal_sys;
spatialAreaFactor = full(sum(thermal_sys.H_surface*spatialMask))/(Lx*Ly);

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

hf_func = @(t) struct('q_solar',spatialMask*heat_flux_value( ...
    t,qMax,t0,tauRise,modelType,cos_factor));
% Note: heat_flux_value now in src/common/ (NL-0.6 standalone)

sol_opts = struct('theta',0.5,'maxNewtonIter',12,'newtonTol',1e-8,...
    'T0',cd.thermal.T0,'verbose',true);
thermal = solve_transient_heat_2d(thermal_sys, t_vec, hf_func, sol_opts);
result.thermal = thermal;

% 热流口径审计。qMax 是太阳方向名义入射值；结构热场真正接收的是
% q_abs=(alpha_top+alpha_bottom)*qMax*cos(theta)*g(t)。
q_nominal = arrayfun(@(t) heat_flux_value( ...
    t,qMax,t0,tauRise,modelType,1),t_vec);
q_projected_unmasked = arrayfun(@(t) heat_flux_value( ...
    t,qMax,t0,tauRise,modelType,cos_factor),t_vec);
q_projected = spatialAreaFactor*q_projected_unmasked;
q_abs_top = surf_th.top.absorptivity*q_projected;
q_abs_bottom = surf_th.bottom.absorptivity*q_projected;
q_abs_total = q_abs_top+q_abs_bottom;
result.heatFluxTimeHistory = q_projected;
areaPlate = Lx*Ly;
q_rad_interval = (thermal.energyBalance.E_radiated_top + ...
    thermal.energyBalance.E_radiated_bot)/(areaPlate*dt);
q_rad_interval(1) = (surf_th.top.emissivity+surf_th.bottom.emissivity)* ...
    5.67e-8*(cd.thermal.T0^4-cd.thermal.T_space^4);
q_net_interval = q_abs_total-q_rad_interval;
q_rad_at_T0 = (surf_th.top.emissivity+surf_th.bottom.emissivity)* ...
    5.67e-8*(cd.thermal.T0^4-cd.thermal.T_space^4);
q_abs_plateau = (surf_th.top.absorptivity+surf_th.bottom.absorptivity)* ...
    qMax*cos_factor*spatialAreaFactor;
epsSum = surf_th.top.emissivity+surf_th.bottom.emissivity;
if epsSum>0
    T_equilibrium = (q_abs_plateau/(epsSum*5.67e-8) + ...
        cd.thermal.T_space^4)^0.25;
else
    T_equilibrium = NaN;
end
result.heatFluxAudit = struct( ...
    'nominalIncident',q_nominal, ...
    'projectedIncident',q_projected, ...
    'absorbedTop',q_abs_top, ...
    'absorbedBottom',q_abs_bottom, ...
    'absorbedTotal',q_abs_total, ...
    'radiatedIntervalAverage',q_rad_interval, ...
    'netIntervalAverage',q_net_interval, ...
    'spatialModel',cd.heatFlux.spatialModel, ...
    'spatialMask',spatialMask, ...
    'spatialAreaFactor',spatialAreaFactor, ...
    'nodalProjectedPlateau',qMax*cos_factor*spatialMask, ...
    'cosineFactor',cos_factor, ...
    'plateauProjected',qMax*cos_factor*spatialAreaFactor, ...
    'plateauAbsorbed',q_abs_plateau, ...
    'radiationAtInitialTemperature',q_rad_at_T0, ...
    'netAtInitialTemperature',q_abs_plateau-q_rad_at_T0, ...
    'radiativeEquilibriumTemperature',T_equilibrium, ...
    'definition',['nominal source -> cos(theta_n) -> spatial mask -> ' ...
    'area-average projected incident -> absorbed by alpha_solar']);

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
observation = select_observation_nodes_2d(mesh,cd.boundary.type,Lx,Ly);
result.observation = observation;

%% ── [6/8] 热载荷映射 ─────────────────────────────────────────────────
fprintf('  [6/8] Thermal load mapping...\n');
F_T_history = zeros(sys.nDOF, nSteps);
pp_struct = struct('geom',struct('h',h),'matl',struct('E',mat.E,'nu',mat.nu,'alpha',mat.alpha));

for n = 1:nSteps
    F_T_history(:, n) = assemble_thermal_load_global(mesh, pp_struct, ...
        thermal.T_top, thermal.T_bot, n, cd.thermal.T_ref);
end
result.F_T_history = F_T_history;

%% ── [7/8] 结构动力学 ─────────────────────────────────────────────────
fprintf('  [7/8] Structural dynamics...\n');
dyn_opts.verbose = true;

% Rayleigh damping.  solve_plate_transient calibrates a0/a1 from zeta at
% the first two elastic modes when zeta is supplied.
if isfield(cd,'damping')
    dyn_opts.damping = cd.damping;
    if ~isfield(dyn_opts.damping,'type')
        dyn_opts.damping.type = 'RAYLEIGH';
    end
end
dyn_opts.observationNode = observation.primaryObs;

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
if ~strcmp(dyn.status,'OK')
    result.status = 'FAILED';
    if isfield(dyn,'failureMessage') && ~isempty(dyn.failureMessage)
        result.failures = {dyn.failureMessage};
    else
        result.failures = {'Structural transient solver failed'};
    end
    return;
end

%% ── [8/8] 后处理 ─────────────────────────────────────────────────────
fprintf('  [8/8] Post-processing...\n');

% 结构模态
modal = solve_plate_modes(sys.K, sys.M, bc.freeDOF, 6);
result.modal = modal;

% 热/结构时间尺度。文献中的 Boley 参数存在 t_T/t_S 与其平方根两种
% 记号约定，因此同时保存原始时间比、平方根形式和 omega*tau。
% 对有限斜坡，下面的 filterIndex/DAF_screening 只作为低阶筛选指标，
% 不是本 2D FEM 的“理论解”；最终判据应使用计算所得 DAF。
tau_th = mat.rho * mat.cp * (h/2)^2 / mat.kz;
boley = compute_tiv_screening_metrics( ...
    tau_th,modal.f1,tauRise,modelType);
T1 = boley.T1;
result.boley = boley;

% DAF
result.DAF = struct('point',dyn.DAF_point,'field',dyn.DAF_field,...
    'modal',dyn.DAF_modal,'screening',boley.DAF_screening,...
    'theoretical',boley.DAF_theoretical);

% 频域
w_dyn_primary = dyn.W_dyn(observation.primaryObs, :)*1000; % mm
[fft_freq, fft_amp, f_main] = compute_fft_spectrum(w_dyn_primary, dt);
result.frequency = struct('freq',fft_freq,'amplitude',fft_amp, ...
    'amplitudeUnit','mm','f_main',f_main);

% 汇总
t_elapsed = toc(tic_total);
result.elapsed = t_elapsed;
result.t_vec = t_vec;
result.status = 'OK';
result.physicsAudit = audit_result_physics(result);
result.summary = sprintf([...
    '=== TIV 2D Analysis Summary ===\n' ...
    'Model: Q4 Mindlin-Reissner + 2.5D Thermal FEM\n' ...
    'Geometry: %.2f x %.2f m, h=%.2f mm, mesh: %d x %d\n' ...
    'BC: %s, DOF: %d, Thermal DOF: %d\n' ...
    'Primary observation: %s (node %d)\n' ...
    'Heat flux: %s/%s, nominal=%.0f, area-avg projected=%.1f, absorbed=%.1f W/m2, tauR=%.1f s\n' ...
    'Initial radiation=%.1f W/m2, initial net=%.1f W/m2, Teq=%.1f K\n' ...
    '---\n' ...
    'f1=%.3f Hz, T1=%.4f s, tau_th=%.4f s\n' ...
    'timeRatio=tau_th/T1=%.2f, B_sqrt=%.2f, omegaTau=%.2f\n' ...
    'Response ratio point=%.3f, field=%.3f, first-mode reference=%.3f\n' ...
    'Tavg final=%.1f~%.1f K, Tavg global=%.1f~%.1f K, dT_peak=%.3f K\n' ...
    'Thermal/mechanical energy residual max=%.2e / %.2e\n' ...
    'Identity residual max=%.2e\n' ...
    'Physics curve audit: %s\n' ...
    'Elapsed: %.2f s\n'], ...
    Lx, Ly, h*1000, nx, ny, ...
    cd.boundary.type, sys.nDOF, thermal_sys.nThermalDOF, ...
    observation.primaryLabel, observation.primaryObs, ...
    modelType,cd.heatFlux.spatialModel,qMax, ...
    qMax*cos_factor*spatialAreaFactor,q_abs_plateau,tauRise, ...
    q_rad_at_T0, q_abs_plateau-q_rad_at_T0, T_equilibrium, ...
    modal.f1, T1, tau_th, ...
    boley.timeRatio, boley.B_sqrt, boley.omegaTau, ...
    dyn.DAF_point, dyn.DAF_field, boley.DAF_screening, ...
    thermal.T_avg_final_min, thermal.T_avg_final_max, ...
    thermal.T_avg_peak_min, thermal.T_avg_peak_max, thermal.dT_peak_max, ...
    thermal.maxEnergyResidual,dyn.energy.maxRelativeResidual, ...
    dyn.identity_residual_max,result.physicsAudit.status,t_elapsed);

% P0 provenance
result.provenance.thermalAssemblyFile    = which('assemble_thermal_2d');
result.provenance.radiationAssemblyMethod = 'Q4_CONSISTENT_GAUSS_2X2';
result.provenance.codeVersion            = 'v5.5_LITERATURE_PHYSICS_AUDIT';
result.provenance.projectRoot            = projectRoot;
result.provenance.dependencyAudit        = dependencyAudit;
fprintf('\n%s\n', result.summary);
fprintf('  Status: %s | Elapsed: %.2f s | Radiation: %s\n', result.status, t_elapsed, result.provenance.radiationAssemblyMethod);

%% Backward compatibility: old field names for legacy GUI showAll()
result.time.t = t_vec;
result.heatFlux.q_t = result.heatFluxTimeHistory;
result.displacement.w_corner = dyn.W_total(observation.primaryObs,:) * 1000;
result.displacement.w_center = dyn.W_total(observation.centerNode,:) * 1000;
result.displacement.w_max = max(abs(dyn.W_total),[],1) * 1000;
result.displacement.W_field = dyn.W_total;
result.quasiStatic.qs_corner = mean(dyn.W_qs(observation.primaryObs,...
    max(1,round(nSteps*0.4)):end)) * 1000;
result.DAF.DAF_corner = dyn.DAF_point;
result.DAF.DAF_center = dyn.DAF_point;
result.temperature.T_avg = thermal.T_avg;
result.temperature.T_max = thermal.T_max;
result.temperature.dT_max = thermal.dT_max;
result.temperature.T_avg_final_max = thermal.T_avg_final_max;
result.temperature.T_avg_final_min = thermal.T_avg_final_min;
result.temperature.dT_final_max = thermal.dT_final_max;
result.Boley.B = boley.B_sqrt;
result.Boley.tau_th = boley.tau_th;
result.Boley.filterIndex = boley.filterIndex;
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
if isfield(dyn,'damping') && isfield(dyn.damping,'zetaTarget')
    result.modal.dampingRatio = dyn.damping.zetaTarget;
else
    result.modal.dampingRatio = NaN;
end
result.energy.energyRatio_response_near_f1 = 0;
end

% heat_flux_value moved to src/common/heat_flux_value.m (NL-0.6: STEP t<t0 fix)

function [projectRoot, audit] = bootstrap_solver_dependencies()
solverFile = mfilename('fullpath');
if isempty(solverFile)
    error('run_tiv_2d_case:PathBootstrap', ...
        'Cannot determine the full path of run_tiv_2d_case.m.');
end

solverDir = fileparts(solverFile);
srcRoot = fileparts(solverDir);
projectRoot = fileparts(srcRoot);
if ~isfolder(srcRoot)
    error('run_tiv_2d_case:PathBootstrap', ...
        'Project source directory was not found: %s', srcRoot);
end

requiredFunctions = { ...
    'build_rectangular_plate_mesh', ...
    'assemble_thermal_2d', ...
    'solve_transient_heat_2d', ...
    'assemble_plate_system', ...
    'define_plate_boundary', ...
    'select_observation_nodes_2d', ...
    'assemble_thermal_load_global', ...
    'solve_plate_transient', ...
    'solve_plate_modes', ...
    'heat_flux_value', ...
    'compute_tiv_screening_metrics'};

% A user may call restoredefaultpath/rmpath between GUI runs. Reapply the
% source tree at each public solver entry so the solver does not depend on
% path side effects from the GUI or from a startup script.
addpath(genpath(srcRoot), '-begin');
rehash path;

audit = struct('srcRoot', srcRoot, 'resolved', struct(), ...
    'missing', {{}}, 'foreign', {{}});
for dependencyIdx = 1:numel(requiredFunctions)
    dependencyName = requiredFunctions{dependencyIdx};
    dependencyFile = which(dependencyName);
    audit.resolved.(dependencyName) = dependencyFile;
    if isempty(dependencyFile)
        audit.missing{end+1} = dependencyName;
    elseif ~startsWith(dependencyFile, [srcRoot filesep], ...
            'IgnoreCase', true)
        audit.foreign{end+1} = sprintf('%s -> %s', ...
            dependencyName, dependencyFile);
    end
end

if ~isempty(audit.missing)
    error('run_tiv_2d_case:MissingDependency', ...
        ['Required solver functions are unavailable: %s\n' ...
         'Expected source root: %s'], ...
        strjoin(audit.missing, ', '), srcRoot);
end
if ~isempty(audit.foreign)
    error('run_tiv_2d_case:ForeignDependency', ...
        ['Another TIV copy is shadowing this solver:\n%s\n' ...
         'Expected source root: %s'], ...
        strjoin(audit.foreign, newline), srcRoot);
end
end

%% ── FFT 频谱 ─────────────────────────────────────────────────────────
function mask = build_spatial_flux_mask(nodeCoords,Lx,Ly,spatialModel)
x = nodeCoords(:,1);
y = nodeCoords(:,2);
switch upper(spatialModel)
    case 'UNIFORM'
        mask = ones(size(x));
    case 'GRADIENT_X'
        mask = min(max(x/max(Lx,eps),0),1);
    case 'GRADIENT_Y'
        mask = min(max(y/max(Ly,eps),0),1);
    case 'HALF_X'
        mask = double(x>Lx/2);
        mask(abs(x-Lx/2)<1e-12*max(Lx,1)) = 0.5;
    case 'HALF_Y'
        mask = double(y>Ly/2);
        mask(abs(y-Ly/2)<1e-12*max(Ly,1)) = 0.5;
    otherwise
        error('run_tiv_2d_case:SpatialHeatFlux', ...
            'Unknown spatial heat-flux model "%s".',spatialModel);
end
end

function audit = audit_result_physics(result)
hf = result.heatFluxAudit;
thermal = result.thermal;
dyn = result.dyn;
scaleQ = max([max(abs(hf.nominalIncident)),1]);
tolQ = 1e-10*scaleQ;

checks = struct();
checks.heatFluxNonnegative = all(hf.projectedIncident>=-tolQ) && ...
    all(hf.absorbedTotal>=-tolQ);
checks.projectionOrdering = all( ...
    hf.projectedIncident<=hf.nominalIncident+tolQ);
checks.absorptionOrdering = all( ...
    hf.absorbedTotal<=hf.projectedIncident+tolQ);
checks.temperaturePhysical = all(isfinite(thermal.T_field(:))) && ...
    all(thermal.T_field(:)>0);
checks.thermalEnergyBalance = thermal.maxEnergyResidual<1e-7;
checks.mechanicalEnergyBalance = dyn.energy.maxRelativeResidual<5e-5;
checks.decompositionIdentity = dyn.identity_residual_max<1e-10;
responseRatioApplicable = max(abs(dyn.W_qs(:)))> ...
    1e-12*max(max(abs(dyn.W_total(:))),1);
audit.responseRatioApplicable = responseRatioApplicable;
checks.finiteResponseRatio = ...
    (responseRatioApplicable && isfinite(dyn.DAF_point) && ...
     isfinite(dyn.DAF_field) && dyn.DAF_point>=0 && dyn.DAF_field>=0) || ...
    (~responseRatioApplicable && isnan(dyn.DAF_point) && isnan(dyn.DAF_field));

spatialSpread = max(max(thermal.T_avg,[],1)-min(thermal.T_avg,[],1));
temperatureScale = max(max(abs(thermal.T_avg(:))),1);
audit.spatialTemperatureSpreadMax_K = spatialSpread;
if strcmp(hf.spatialModel,'UNIFORM')
    checks.uniformHeatingGivesUniformTemperature = ...
        spatialSpread<1e-9*temperatureScale;
else
    checks.nonuniformHeatingResolvedInPlane = spatialSpread>1e-10;
end

if max(hf.absorbedTop)>tolQ && ...
        max(hf.absorbedBottom)<max(hf.absorbedTop)-tolQ
    checks.topHeatingGradientSign = max(thermal.T_diff(:))>=-1e-10;
else
    checks.topHeatingGradientSign = true;
end

names = fieldnames(checks);
values = false(size(names));
for idx = 1:numel(names)
    values(idx) = logical(checks.(names{idx}));
end
audit.checks = checks;
audit.failedChecks = names(~values);
audit.allPassed = all(values);
if audit.allPassed
    audit.status = 'PASS';
else
    audit.status = 'FAIL';
end
end

function [freq, amp, f_main] = compute_fft_spectrum(signal, dt)
nS = length(signal);
signal_dt = double(signal(:)') - mean(signal);
if nS > 1
    win = 0.5 - 0.5*cos(2*pi*(0:nS-1)/(nS-1));
else
    win = 1;
end
nFFT = max(4096, 2^nextpow2(nS*8));
Y = fft(signal_dt.*win, nFFT);
P1 = 2*abs(Y(1:floor(nFFT/2)+1))/max(sum(win),eps);
P1(1) = P1(1)/2;
if rem(nFFT,2)==0, P1(end)=P1(end)/2; end
Fs = 1/dt; freq = Fs*(0:floor(nFFT/2))/nFFT;
if max(P1(2:end)) <= 10*eps
    f_main = NaN;
else
    [~,pk] = max(P1(2:end));
    f_main = freq(pk+1);
end
amp = P1;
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
cd.heatFlux.spatialModel = 'UNIFORM';
cd.solver.dt = iif(p,'dt',0.05); cd.solver.tEnd = iif(p,'t_end',25);
cd.solver.radiationModel = 'NONLINEAR_T4';
cd.gravity.enabled = false;
end
function v=iif(p,f,d)
if isfield(p,f)
    v=p.(f);
else
    v=d;
end
end

function v=iif_s(p,f,d)
if isfield(p,f)
    v=p.(f);
else
    v=d;
end
end

function bc = normalize_boundary_type(bc)
switch upper(strtrim(bc))
    case {'CANTILEVER','CFFF'}
        bc = 'CFFF';
    case {'SIMPLY_SUPPORTED','SSSS','SSSS_MOVABLE'}
        bc = 'SSSS_MOVABLE';
    case {'SSSS_IMMOVABLE'}
        bc = 'SSSS_IMMOVABLE';
    case {'CLAMPED','CCCC','CCCC_MOVABLE_INPLANE'}
        bc = 'CCCC_MOVABLE_INPLANE';
    case {'CCCC_IMMOVABLE'}
        bc = 'CCCC_IMMOVABLE';
    case {'CFCF'}
        bc = 'CFCF';
    otherwise
        error('run_tiv_2d_case:UnknownBoundary',...
            'Unknown boundary type "%s".',bc);
end
end

function r = audit_units_tiv(cd)
r.ok = true; r.failures = {};
if cd.geometry.Lx < 0.01 || cd.geometry.Lx > 100, r.ok=false; r.failures{end+1}='Lx out of range'; end
if cd.material.E < 1e6 || cd.material.E > 1e12, r.ok=false; r.failures{end+1}='E out of range'; end
end
