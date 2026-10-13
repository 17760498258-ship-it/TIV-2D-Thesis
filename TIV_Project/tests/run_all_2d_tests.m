function results = run_all_2d_tests()
testDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testDir);
addpath(genpath(fullfile(projectRoot,'src')),'-begin');

fprintf('========================================\n');
fprintf('  ALL 2D BACKEND TESTS\n');
fprintf('========================================\n');
results = struct(); allPass = true;

% NL-0
try
    r = test_nl0_linear_foundations();
    results.NL0 = r.allPass;
    fprintf('NL0: %s\n', iif_str(r.allPass,'PASS','FAIL'));
    allPass = allPass && r.allPass;
catch ME
    results.NL0 = false;
    fprintf('NL0: ERROR %s\n', ME.message);
    allPass = false;
end

% Mindlin Static
try
    r = test_mindlin_static_ssss();
    results.Static = r.passed;
    fprintf('Static: %s\n', iif_str(r.passed,'PASS','FAIL'));
    allPass = allPass && r.passed;
catch ME
    results.Static = false;
    fprintf('Static: ERROR %s\n', ME.message);
    allPass = false;
end

% Mindlin Modes
try
    r = test_mindlin_modes_ssss();
    results.Modes = r.passed;
    fprintf('Modes: %s\n', iif_str(r.passed,'PASS','FAIL'));
    allPass = allPass && r.passed;
catch ME
    results.Modes = false;
    fprintf('Modes: ERROR %s\n', ME.message);
    allPass = false;
end

% VK
try
    r = test_vk_linear_limit();
    results.VK = r.passed;
    fprintf('VK: %s\n', iif_str(r.passed,'PASS','FAIL'));
    allPass = allPass && r.passed;
catch ME
    results.VK = false;
    fprintf('VK: ERROR %s\n', ME.message);
    allPass = false;
end

% Free expansion
try
    r = test_uniform_free_thermal_expansion();
    results.FreeExp = r.passed;
    fprintf('FreeExp: %s\n', iif_str(r.passed,'PASS','FAIL'));
    allPass = allPass && r.passed;
catch ME
    results.FreeExp = false;
    fprintf('FreeExp: ERROR %s\n', ME.message);
    allPass = false;
end

% Pipeline
try
    p.geometry.Lx=1; p.geometry.Ly=0.5; p.geometry.h=0.005;
    p.geometry.nx=6; p.geometry.ny=3; p.geometry.BC='cantilever';
    p.material.E=8e9; p.material.rho=1800; p.material.nu=0.3;
    p.material.alpha=40e-6; p.material.k=0.6; p.material.c=1000;
    p.material.epsilon=0.7; p.material.zeta=0.03;
    p.thermal.heat_mode='ramp'; p.thermal.I_max=1400;
    p.thermal.tau_r=8; p.thermal.sun_angle=60; p.thermal.T0=293;
    p.solver.dt=0.1; p.solver.t_end=3;
    R = run_tiv_2d_case(p);
    ok = strcmp(R.status,'OK') && R.dyn.identity_residual_max < 1e-10;
    results.Pipeline = ok;
    fprintf('Pipeline: %s (DAF=%.3f f1=%.2fHz)\n', iif_str(ok,'PASS','FAIL'), R.DAF.point, R.modal.f1);
    allPass = allPass && ok;
catch ME
    results.Pipeline = false;
    fprintf('Pipeline: ERROR %s\n', ME.message);
    allPass = false;
end

% Theory-logic curves
try
    test_tiv_curve_logic();
    results.CurveLogic = true;
    fprintf('CurveLogic: PASS\n');
catch ME
    results.CurveLogic = false;
    fprintf('CurveLogic: ERROR %s\n',ME.message);
    allPass = false;
end

% Project path bootstrap
try
    test_path_bootstrap();
    results.PathBootstrap = true;
    fprintf('PathBootstrap: PASS\n');
catch ME
    results.PathBootstrap = false;
    fprintf('PathBootstrap: ERROR %s\n',ME.message);
    allPass = false;
end

fprintf('\n========================================\n');
fprintf('  OVERALL: %s\n', iif_str(allPass,'ALL TESTS PASS','SOME TESTS FAILED'));
fprintf('========================================\n');
results.allPassed = allPass;
if ~allPass
    error('TIV2D:TestSuiteFailed', ...
        'One or more 2D backend tests failed. Inspect the report above.');
end
end

function s = iif_str(c,t,f), if c, s=t; else, s=f; end; end
