function test_tiv_curve_logic()
% Theory-limit checks for curves exposed by TIV_2D_GUI.

testDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testDir);
addpath(genpath(fullfile(projectRoot,'src')),'-begin');

fprintf('=== test_tiv_curve_logic ===\n');

% First-mode transition references: instantaneous thermal forcing tends to
% 2, slow through-thickness diffusion tends to 1, and a one-period linear
% ramp has zero undamped residual in the direct-load limit.
mFast = compute_tiv_screening_metrics(0,2,0,'STEP');
mSlow = compute_tiv_screening_metrics(1e4,2,0,'STEP');
mOnePeriod = compute_tiv_screening_metrics(0,2,0.5,'RAMP');
assert(abs(mFast.DAF_firstModeReference-2)<1e-12, ...
    'Instantaneous-load DAF reference does not tend to 2.');
assert(abs(mSlow.DAF_firstModeReference-1)<1e-4, ...
    'Slow-thermal DAF reference does not tend to 1.');
assert(abs(mOnePeriod.DAF_firstModeReference-1)<1e-12, ...
    'One-period ramp cancellation is not recovered.');
fprintf('PASS: first-mode time-scale limiting behavior.\n');

% Uniform two-surface thermal network without radiation has an analytical
% mean temperature and through-thickness difference for a top step flux.
mesh = build_rectangular_plate_mesh(1,0.5,2,1,5);
material = struct('h',0.01,'rho',1000,'cp',1000, ...
    'kx',100,'ky',100,'kz',100,'E',1,'nu',0.3);
surface.top = struct('absorptivity',1,'emissivity',0);
surface.bottom = struct('absorptivity',0,'emissivity',0);
options = struct('radiationModel','NONLINEAR_T4','T_space',0,'T_ref',300);
thermalSystem = assemble_thermal_2d(mesh,material,surface, ...
    struct('q_solar',100),0,options);
time = 0:0.001:0.5;
heatFlux = @(~)struct('q_solar',100);
solution = solve_transient_heat_2d(thermalSystem,time,heatFlux, ...
    struct('theta',0.5,'maxNewtonIter',4,'newtonTol',1e-10, ...
    'T0',300,'verbose',false));
tauGradient = material.rho*material.cp*material.h^2/(4*material.kz);
expectedMean = 300 + 100*time(end)/(material.rho*material.cp*material.h);
expectedDifference = 100*material.h/(2*material.kz)* ...
    (1-exp(-time(end)/tauGradient));
assert(max(abs(solution.T_avg(:,end)-expectedMean))<2e-8, ...
    'Mean-temperature curve violates the lumped energy solution.');
assert(max(abs(solution.T_diff(:,end)-expectedDifference))<2e-8, ...
    'Thickness-gradient curve violates the analytical two-surface solution.');
fprintf('PASS: mean-temperature and thickness-gradient analytical curves.\n');

% In the linear thermoelastic branch, displacement is exactly proportional
% to CTE because the temperature solution is independent of CTE.
p = compact_case();
p.material.alpha = 20e-6;
rA = run_tiv_2d_case(p);
p.material.alpha = 40e-6;
rB = run_tiv_2d_case(p);
assert(strcmp(rA.status,'OK') && strcmp(rB.status,'OK'), ...
    'CTE proportionality cases failed.');
referenceNorm = max(abs(rB.dyn.W_total(:)));
relativeLinearity = max(abs(rB.dyn.W_total(:)-2*rA.dyn.W_total(:))) / ...
    max(referenceNorm,eps);
assert(relativeLinearity<1e-10, ...
    'Displacement sensitivity is not linear in CTE (error %.3e).', ...
    relativeLinearity);
fprintf('PASS: CTE sensitivity follows linear thermoelastic theory.\n');

fprintf('ALL CURVE-LOGIC TESTS PASSED.\n');
end

function p = compact_case()
p.geometry = struct('Lx',1,'Ly',0.5,'h',0.005);
p.mesh = struct('nx',4,'ny',2);
p.material = struct('E',8e9,'rho',1800,'nu',0.3,'alpha',40e-6, ...
    'kx',0.6,'ky',0.6,'kz',0.6,'cp',1000,'epsilon',0.7);
p.surface.top = struct('absorptivity',0.5,'emissivity',0.7);
p.surface.bottom = struct('absorptivity',0,'emissivity',0.7);
p.thermal = struct('T0',293,'T_initial',293,'T_ref',293,'T_space',4);
p.heatFlux = struct('temporalModel','RAMP','spatialModel','UNIFORM', ...
    'qMax',1400,'startTime',0,'riseTime',0.1,'sunAngleDeg',60);
p.boundary = struct('type','CFFF');
p.solver = struct('dt',0.01,'tEnd',0.4,'radiationModel','NONLINEAR_T4');
p.damping = struct('type','RAYLEIGH','zeta',0.03);
p.gravity = struct('enabled',false,'g_value',0);
end
