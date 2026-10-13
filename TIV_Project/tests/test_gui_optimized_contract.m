function test_gui_optimized_contract()
% Regression checks for the GUI-facing canonical case contract.

testDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testDir);
addpath(genpath(fullfile(projectRoot,'src')),'-begin');

fprintf('=== test_gui_optimized_contract ===\n');
p = base_case();

% T0 must also be the stress-free thermal reference.  With no net heat
% exchange, changing T0 away from 293 K must not create a thermal load.
p.thermal.T0 = 350;
p.thermal.T_initial = 350;
p.thermal.T_ref = 350;
p.thermal.T_space = 350;
p.heatFlux.qMax = 0;
r0 = run_tiv_2d_case(p);
assert(strcmp(r0.status,'OK'),'Reference-temperature case failed.');
assert(max(abs(r0.thermal.T_field(:)-350))<1e-8,...
    'Uniform equilibrium temperature was not preserved.');
assert(norm(r0.F_T_history(:,1))<1e-8,...
    'A spurious initial thermal load remains when T0=T_ref.');
fprintf('PASS: user T0 propagates to the stress-free reference.\n');

% A simply supported case must use the center rather than a constrained
% corner for DAF and FFT diagnostics.
p = base_case();
p.boundary.type = 'SSSS_MOVABLE';
p.heatFlux.riseTime = 1;
p.solver.dt = 0.02;
p.solver.tEnd = 2;
r1 = run_tiv_2d_case(p);
assert(strcmp(r1.status,'OK'),'SSSS case failed.');
assert(r1.observation.primaryObs==r1.observation.centerNode,...
    'SSSS primary observation is not the plate center.');
wDof = 5*(r1.observation.primaryObs-1)+3;
assert(~ismember(wDof,r1.bc.fixedDOF),...
    'SSSS primary observation is a constrained transverse DOF.');
assert(isfinite(r1.DAF.point),...
    'SSSS DAF is not finite at the boundary-aware primary point.');
assert(all(diff(r1.modal.frequencies)>0),...
    'Modal frequencies are not strictly sorted.');
fprintf('PASS: boundary-aware observation and sorted modes.\n');

% Rayleigh coefficients should reproduce the requested damping at modes 1
% and 2 (within floating-point tolerance).
omega = 2*pi*r1.modal.frequencies(1:2);
a0 = r1.dyn.damping.a0;
a1 = r1.dyn.damping.a1;
zetaActual = 0.5*(a0./omega+a1.*omega);
assert(max(abs(zetaActual-p.damping.zeta))<1e-10,...
    'Rayleigh damping does not match the GUI damping target.');
fprintf('PASS: GUI damping target is active at modes 1 and 2.\n');

% Sudden gravity must start with the equilibrium-consistent acceleration,
% while preserving U_total = U_qs + U_dyn + U_gravity.
p = base_case();
p.thermal.T_space = p.thermal.T0;
p.heatFlux.qMax = 0;
p.gravity.enabled = true;
p.gravity.g_value = 9.81;
p.solver.tEnd = 0.5;
r2 = run_tiv_2d_case(p);
assert(strcmp(r2.status,'OK'),'Gravity case failed.');
assert(norm(r2.dyn.A_total(:,1))>0,...
    'Initial acceleration was not initialized for sudden gravity.');
assert(r2.dyn.identity_residual_max<1e-10,...
    'Gravity decomposition identity is not satisfied.');
fprintf('PASS: sudden-gravity initialization and decomposition.\n');

% Heat-flux definitions and thermal statistics must be explicit.  The
% default optical properties produce net cooling at T0 even though the top
% face is illuminated: 1400*cos(60)*0.5 < two-sided radiation at 293 K.
p = base_case();
p.solver.dt = 0.02;
p.solver.tEnd = 2;
r3 = run_tiv_2d_case(p);
assert(strcmp(r3.status,'OK'),'Heat-flux audit case failed.');
assert(abs(r3.heatFluxAudit.plateauProjected-700)<1e-10,...
    'Projected incident heat flux is incorrect.');
assert(abs(r3.heatFluxAudit.plateauAbsorbed-350)<1e-10,...
    'Absorbed heat flux is incorrect.');
assert(r3.heatFluxAudit.netAtInitialTemperature<0,...
    'The default case should be identified as net cooling at T0.');
assert(r3.thermal.T_avg_peak_max>=r3.thermal.T_avg_final_max,...
    'History maximum and final maximum are conflated.');
assert(abs(r3.thermal.T_avg_peak_max-293)<1e-10,...
    'Cooling-case history maximum should be the initial temperature.');
assert(r3.thermal.dT_peak_max>=r3.thermal.dT_final_max-1e-12,...
    'Thickness-gradient history peak is smaller than the final value.');
assert(r3.thermal.maxEnergyResidual<1e-7,...
    'Thermal energy balance is not sufficiently closed.');
assert(r3.dyn.energy.maxRelativeResidual<5e-5,...
    'Mechanical energy-work balance is not sufficiently closed.');
assert(r3.physicsAudit.allPassed,...
    'The result-level physics-curve audit failed.');
expectedReference = 1 + r3.boley.transitionFilter*r3.boley.gradientFilter;
assert(abs(r3.boley.DAF_firstModeReference-expectedReference)<1e-12, ...
    'First-mode screening factors are inconsistent.');
assert(strcmp(r3.frequency.amplitudeUnit,'mm'),...
    'FFT amplitude unit is not explicit/correct.');
fprintf('PASS: heat-flux audit, peak/final statistics, energy and FFT units.\n');

% A prescribed half-plate illumination must preserve the area-integrated
% power and activate the in-plane part of the thermal model.
p = base_case();
p.heatFlux.spatialModel = 'HALF_X';
p.heatFlux.riseTime = 0.1;
p.solver.dt = 0.01;
p.solver.tEnd = 0.4;
r4 = run_tiv_2d_case(p);
assert(strcmp(r4.status,'OK'),'Spatial illumination case failed.');
assert(abs(r4.heatFluxAudit.spatialAreaFactor-0.5)<1e-12, ...
    'Half-plate illumination does not integrate to half the plate area.');
assert(abs(r4.heatFluxAudit.plateauProjected-350)<1e-10, ...
    'Area-average projected flux is incorrect for half illumination.');
assert(r4.physicsAudit.spatialTemperatureSpreadMax_K>1e-8, ...
    'Nonuniform illumination did not create an in-plane temperature field.');
assert(r4.physicsAudit.allPassed, ...
    'Spatial case failed the result-level physics audit.');
fprintf('PASS: consistent nonuniform 2D heat-flux mapping.\n');

fprintf('ALL OPTIMIZED CONTRACT TESTS PASSED.\n');
end

function p = base_case()
p.geometry = struct('Lx',1.0,'Ly',0.5,'h',0.005);
p.mesh = struct('nx',6,'ny',3);
p.material = struct('E',8e9,'rho',1800,'nu',0.3,'alpha',40e-6,...
    'kx',0.6,'ky',0.6,'kz',0.6,'cp',1000,'epsilon',0.7);
p.surface.top = struct('absorptivity',0.5,'emissivity',0.7);
p.surface.bottom = struct('absorptivity',0,'emissivity',0.7);
p.thermal = struct('T0',293,'T_initial',293,'T_ref',293,'T_space',4);
p.heatFlux = struct('temporalModel','RAMP','qMax',1400,...
    'startTime',0,'riseTime',8,'sunAngleDeg',60, ...
    'spatialModel','UNIFORM');
p.boundary = struct('type','CFFF');
p.solver = struct('dt',0.05,'tEnd',2,'radiationModel','NONLINEAR_T4');
p.damping = struct('type','RAYLEIGH','model','RAYLEIGH','zeta',0.03);
p.gravity = struct('enabled',false,'g_value',0);
end
