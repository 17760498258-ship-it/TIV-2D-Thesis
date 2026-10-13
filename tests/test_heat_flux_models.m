function tests = test_heat_flux_models
%TEST_HEAT_FLUX_MODELS Regression tests for the scalar solar heat-flux module.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
projectRoot = fileparts(fileparts(mfilename('fullpath')));
matlabDir = fullfile(projectRoot, 'matlab_code');
addpath(matlabDir, '-begin');

expectedEntry = fullfile(matlabDir, 'compute_heat_flux_profile.m');
testCase.verifyEqual(localCanonicalPath(which('compute_heat_flux_profile')), ...
    localCanonicalPath(expectedEntry), ...
    'The public heat-flux entry point is shadowed on the MATLAB path.');

testCase.TestData.matlabDir = matlabDir;
testCase.TestData.qmax = 800;
testCase.TestData.tr = 10;
testCase.TestData.t0 = 0;
end

function teardownOnce(testCase)
rmpath(testCase.TestData.matlabDir);
end

function testEndpointsMonotonicityAndNormalization(testCase)
qmax = testCase.TestData.qmax;
tr = testCase.TestData.tr;
t = unique([-1, linspace(0, tr, 1001), tr + 1]);
modes = {'step','linear','half_cosine','raised_cosine','exponential'};

for k = 1:numel(modes)
    mode = modes{k};
    [q, info] = compute_heat_flux_profile(t, localParams(mode, qmax, tr));
    i0 = find(t == 0, 1);
    itr = find(t == tr, 1);

    if strcmp(mode, 'step')
        testCase.verifyEqual(q(i0), qmax, 'AbsTol', 1e-12);
        expectedDuration = 0;
    else
        testCase.verifyEqual(q(i0), 0, 'AbsTol', 1e-12);
        expectedDuration = tr;
    end
    testCase.verifyEqual(q(itr), qmax, 'AbsTol', 1e-10);
    testCase.verifyGreaterThanOrEqual(min(q), -1e-12);
    testCase.verifyLessThanOrEqual(max(q), qmax + 1e-10);
    testCase.verifyGreaterThanOrEqual(min(diff(q)), -1e-10);
    testCase.verifyEqual(info.units, 'W/m^2');
    testCase.verifyEqual(info.transition_duration_s, expectedDuration, ...
        'AbsTol', 1e-12);
    testCase.verifyEqual(info.qmax_requested_W_m2, qmax, 'AbsTol', 1e-12);
    testCase.verifyNotEmpty(info.profile_definition);
end
end

function testContinuityAndStepDiscontinuity(testCase)
qmax = testCase.TestData.qmax;
tr = testCase.TestData.tr;
h = tr * 1e-7;
t = [-h, 0, h, tr-h, tr, tr+h];
smoothModes = {'linear','half_cosine','raised_cosine','exponential'};

for k = 1:numel(smoothModes)
    q = compute_heat_flux_profile(t, localParams(smoothModes{k}, qmax, tr));
    testCase.verifyEqual(q(2), 0, 'AbsTol', 1e-12);
    testCase.verifyLessThan(abs(q(3)-q(2)), qmax*1e-5);
    testCase.verifyEqual(q(5), qmax, 'AbsTol', 1e-10);
    testCase.verifyLessThan(abs(q(5)-q(4)), qmax*1e-5);
    testCase.verifyEqual(q(6), qmax, 'AbsTol', 1e-10);
end

qStep = compute_heat_flux_profile(t, localParams('step', qmax, tr));
testCase.verifyEqual(qStep(1), 0, 'AbsTol', 1e-12);
testCase.verifyEqual(qStep(2), qmax, 'AbsTol', 1e-12);
end

function testTransitionDurationUsesInputParameter(testCase)
qmax = testCase.TestData.qmax;
t = [0, 4, 8];
[qShort, infoShort] = compute_heat_flux_profile(t, localParams('linear', qmax, 4));
[qLong, infoLong] = compute_heat_flux_profile(t, localParams('linear', qmax, 8));

testCase.verifyEqual(qShort(2), qmax, 'AbsTol', 1e-12);
testCase.verifyEqual(qLong(2), 0.5*qmax, 'AbsTol', 1e-12);
testCase.verifyEqual(infoShort.transition_duration_s, 4, 'AbsTol', 1e-12);
testCase.verifyEqual(infoLong.transition_duration_s, 8, 'AbsTol', 1e-12);
end

function testAnalyticDefinitionsAndDerivatives(testCase)
qmax = testCase.TestData.qmax;
tr = testCase.TestData.tr;
x = [0, 0.25, 0.5, 0.75, 1];
t = tr*x;
lambda = 4;

expected = struct();
expected.step = qmax*ones(size(x));
expected.linear = qmax*x;
expected.half_cosine = 0.5*qmax*(1-cos(pi*x));
expected.raised_cosine = expected.half_cosine;
expected.exponential = qmax*(1-exp(-lambda*x))/(1-exp(-lambda));

modes = fieldnames(expected);
for k = 1:numel(modes)
    q = compute_heat_flux_profile(t, localParams(modes{k}, qmax, tr));
    testCase.verifyEqual(q, expected.(modes{k}), 'AbsTol', 1e-10);
end

xc = 0.4;
tc = tr*xc;
h = tr*1e-6;
derivativeExpected = struct( ...
    'linear', qmax/tr, ...
    'half_cosine', pi*qmax/(2*tr)*sin(pi*xc), ...
    'raised_cosine', pi*qmax/(2*tr)*sin(pi*xc), ...
    'exponential', lambda*qmax*exp(-lambda*xc)/(tr*(1-exp(-lambda))));
derivativeModes = fieldnames(derivativeExpected);
for k = 1:numel(derivativeModes)
    mode = derivativeModes{k};
    q = compute_heat_flux_profile([tc-h, tc, tc+h], localParams(mode, qmax, tr));
    dqdt = (q(3)-q(1))/(2*h);
    testCase.verifyEqual(dqdt, derivativeExpected.(mode), 'RelTol', 1e-8);
end
end

function testNumericalIntegrals(testCase)
qmax = testCase.TestData.qmax;
tr = testCase.TestData.tr;
t = linspace(0, tr, 10001);
lambda = 4;
expectedFactor = struct( ...
    'step', 1, ...
    'linear', 0.5, ...
    'half_cosine', 0.5, ...
    'raised_cosine', 0.5, ...
    'exponential', 1/(1-exp(-lambda)) - 1/lambda);
modes = fieldnames(expectedFactor);

for k = 1:numel(modes)
    mode = modes{k};
    [q, info] = compute_heat_flux_profile(t, localParams(mode, qmax, tr));
    expectedEnergy = qmax*tr*expectedFactor.(mode);
    testCase.verifyEqual(trapz(t, q), expectedEnergy, 'RelTol', 1e-7);
    testCase.verifyEqual(info.total_energy, trapz(t, q), 'RelTol', 1e-12);
end
end

function testNoUnjustifiedModelCoincidence(testCase)
qmax = testCase.TestData.qmax;
tr = testCase.TestData.tr;
t = linspace(0, tr, 201);
distinctModes = {'step','linear','half_cosine','exponential'};
profiles = cell(size(distinctModes));
for k = 1:numel(distinctModes)
    profiles{k} = compute_heat_flux_profile(t, ...
        localParams(distinctModes{k}, qmax, tr));
end
for i = 1:numel(profiles)-1
    for j = i+1:numel(profiles)
        testCase.verifyGreaterThan(max(abs(profiles{i}-profiles{j})), 0.01*qmax);
    end
end

[qHalf, infoHalf] = compute_heat_flux_profile(t, ...
    localParams('half_cosine', qmax, tr));
[qRaised, infoRaised] = compute_heat_flux_profile(t, ...
    localParams('raised_cosine', qmax, tr));
testCase.verifyEqual(qHalf, qRaised, 'AbsTol', 1e-12);
testCase.verifyEqual(infoHalf.intentional_alias_group, ...
    'half_cosine/raised_cosine');
testCase.verifyEqual(infoRaised.intentional_alias_group, ...
    'half_cosine/raised_cosine');

qQuarterSine = compute_heat_flux_profile(t, ...
    localParams('sinusoidal', qmax, tr));
testCase.verifyEqual(qQuarterSine, qmax*sin(0.5*pi*t/tr), 'AbsTol', 1e-10);
testCase.verifyGreaterThan(max(abs(qQuarterSine-qHalf)), 0.01*qmax);
end

function testExponentialHasNoInitialJumpAndReachesQmaxAtTr(testCase)
qmax = testCase.TestData.qmax;
tr = testCase.TestData.tr;
h = tr*1e-8;
t = [-h, 0, h, tr-h, tr, tr+h];
q = compute_heat_flux_profile(t, localParams('exponential', qmax, tr));

testCase.verifyEqual(q(1), 0, 'AbsTol', 1e-12);
testCase.verifyEqual(q(2), 0, 'AbsTol', 1e-12);
testCase.verifyLessThan(q(3), qmax*1e-6);
testCase.verifyEqual(q(5), qmax, 'AbsTol', 1e-10);
testCase.verifyEqual(q(6), qmax, 'AbsTol', 1e-10);
end

function testPublicEntryAndV25ImplementationAgree(testCase)
qmax = testCase.TestData.qmax;
tr = testCase.TestData.tr;
t = linspace(-1, tr+1, 301);
modes = {'step','linear','half_cosine','raised_cosine', ...
    'exponential','exponential_continuous'};

for k = 1:numel(modes)
    params = localParams(modes{k}, qmax, tr);
    qPublic = compute_heat_flux_profile(t, params);
    qV25 = compute_heat_flux_profile_v25(t, params);
    testCase.verifyEqual(qPublic, qV25, 'AbsTol', 1e-12);
end
end

function params = localParams(mode, qmax, tr)
params = struct();
params.heat_flux_mode = mode;
params.heat_flux_max = qmax;
params.heat_flux_rise_time = tr;
params.heat_flux_start_time = 0;
params.heat_flux_cyclic = false;
params.orbit_preset = 'manual';
params.flux_semantics = 'applied_boundary_flux';
params.use_multi_radiation = false;
end

function p = localCanonicalPath(p)
p = char(java.io.File(p).getCanonicalPath());
end
