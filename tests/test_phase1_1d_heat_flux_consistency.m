function tests = test_phase1_1d_heat_flux_consistency
%TEST_PHASE1_1D_HEAT_FLUX_CONSISTENCY Production-chain interface tests.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
projectRoot = fileparts(fileparts(mfilename('fullpath')));
matlabDir = fullfile(projectRoot, 'matlab_code');
addpath(matlabDir, '-begin');
testCase.TestData.matlabDir = matlabDir;
testCase.TestData.projectRoot = projectRoot;
end

function teardownOnce(testCase)
rmpath(testCase.TestData.matlabDir);
end

function testProductionSymbolsResolveUniquely(testCase)
symbols = {'ThermalResponseAnalysisSystem_v22_optimized', ...
    'performThermalAnalysis_Enhanced', ...
    'compute_heat_flux_profile', 'compute_heat_flux_profile_v25'};
for k = 1:numel(symbols)
    resolved = cellstr(which(symbols{k}, '-all'));
    testCase.verifyNumElements(resolved, 1, ...
        sprintf('%s has a path-shadowing conflict.', symbols{k}));
    testCase.verifyTrue(startsWith(localCanonicalPath(resolved{1}), ...
        localCanonicalPath(testCase.TestData.matlabDir), ...
        'IgnoreCase', true));
end
end

function testGuiConsumesBackendHistoryWithoutLocalFallback(testCase)
guiFile = fullfile(testCase.TestData.matlabDir, ...
    'ThermalResponseAnalysisSystem_v22_optimized.m');
source = fileread(guiFile);
testCase.verifyNotEmpty(regexp(source, ...
    'tm_res\(i\)\.flux\s*=\s*extra_out\.heat_flux_info\.history', ...
    'once'));
testCase.verifyNotEmpty(regexp(source, ...
    'res\(i\)\.flux\s*=\s*extra_out\.heat_flux_info\.history', ...
    'once'));
testCase.verifyEmpty(regexp(source, ...
    'res\(i\)\.flux\s*=\s*base_params\.heat_flux_max', 'once'), ...
    'GUI still contains a second heat-flux implementation.');
end

function testTimeMustBeStrictlyIncreasing(testCase)
params = localProductionParams('linear');
testCase.verifyError(@() compute_heat_flux_profile([0 0 1], params), ...
    'TIV:HeatFlux:InvalidTime');
testCase.verifyError(@() compute_heat_flux_profile([0 2 1], params), ...
    'TIV:HeatFlux:InvalidTime');
testCase.verifyError(@() compute_heat_flux_profile(0, params), ...
    'TIV:HeatFlux:InvalidTime');
testCase.verifyError(@() compute_heat_flux_profile([0 NaN 1], params), ...
    'TIV:HeatFlux:InvalidTime');
end

function testWrapperAndGeneratorDefaultsAgree(testCase)
t = linspace(0, 2, 21);
params = struct('heat_flux_max',800,'heat_flux_start_time',0.5, ...
    'heat_flux_rise_time',1.5,'heat_flux_cyclic',false, ...
    'orbit_preset','manual','flux_semantics','applied_boundary_flux', ...
    'use_multi_radiation',false);
[qPublic, infoPublic] = compute_heat_flux_profile(t, params);
[qV25, infoV25] = compute_heat_flux_profile_v25(t, params);
testCase.verifyEqual(qPublic, qV25, 'AbsTol', 0);
testCase.verifyEqual(infoPublic.type, 'constant');
testCase.verifyEqual(infoV25.mode, 'constant');
end

function testFourProductionModesReachSolverUnchanged(testCase)
modes = {'constant','linear','sinusoidal','exponential'};
for k = 1:numel(modes)
    params = localProductionParams(modes{k});
    [t, ~, ~, ~, extra] = performThermalAnalysis_Enhanced(params);
    qDirect = compute_heat_flux_profile(t, params);
    qBackend = extra.heat_flux_info.history;
    qSolverInput = extra.heat_flux_info.solver_input_history;
    qGui = qBackend; % The GUI contract verified above reads this exact field.

    testCase.verifyEqual(qBackend, qDirect, 'AbsTol', 0);
    testCase.verifyEqual(qSolverInput, qDirect, 'AbsTol', 0);
    testCase.verifyEqual(qGui, qSolverInput, 'AbsTol', 0);
    testCase.verifyEqual(extra.heat_flux_info.solver_time, t, 'AbsTol', 0);
    testCase.verifyEqual(extra.heat_flux_info.units, 'W/m^2');
    testCase.verifyTrue(all(isfinite(qSolverInput)));
end
end

function params = localProductionParams(mode)
params = struct();
params.l = 5.91;
params.d = 0.02184;
params.thick = 0.000235;
params.ne = 2;
params.A = pi/4 * (params.d^2 - (params.d-2*params.thick)^2);
params.Mtip = 5;
params.Jtip = 200;
params.E = 193e9;
params.rho = 7010;
params.nu = 0.3;
params.G = params.E/(2*(1+params.nu));
params.mu = 0.02;
params.c = 502;
params.k = 16.61;
params.alpha = 1.613e-5;
params.epsilon = 0.13;
params.T0 = 173;
params.dt = 0.1;
params.t_end = 5;
params.is_coupled = false;
params.vsun = [1;0;sqrt(3)];
params.include_gravity = false;
params.heat_flux_mode = mode;
params.heat_flux_max = 800;
params.heat_flux_start_time = 0.5;
params.heat_flux_rise_time = 1.5;
params.heat_flux_cyclic = false;
params.orbit_preset = 'manual';
params.flux_semantics = 'applied_boundary_flux';
params.use_multi_radiation = false;
params.use_temp_dependent = false;
params.material_name = 'User';
if strcmp(mode, 'constant')
    params.heat_flux_rise_time = 0;
end
end

function p = localCanonicalPath(p)
p = char(java.io.File(p).getCanonicalPath());
end
