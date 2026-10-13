function tests = test_phase2_structural_baseline
%TEST_PHASE2_STRUCTURAL_BASELINE Structural-only Phase 2 gate.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'matlab_code'));
addpath(fullfile(root,'tools'));
testCase.TestData.truth = tiv_phase2_structural_truth();
end

function testBareCantileverAgainstIndependentAnalytical(testCase)
[p,~] = local_params(testCase.TestData.truth, 0, 0);
fem = solve_structural_modes(p, struct('n_modes',10));
ana = tiv_cantilever_analytical_modes(p,10);
err = 100*abs(fem.frequencies(1)-ana.frequencies(1))/ana.frequencies(1);
verifyLessThanOrEqual(testCase, err, ...
    testCase.TestData.truth.tolerance.analytical_relative_percent);
end

function testTipMassAgainstIndependentAnalytical(testCase)
[p,~] = local_params(testCase.TestData.truth, ...
    testCase.TestData.truth.published.tip_mass_kg, 0);
fem = solve_structural_modes(p, struct('n_modes',10));
ana = tiv_cantilever_analytical_modes(p,10);
err = 100*abs(fem.frequencies(1)-ana.frequencies(1))/ana.frequencies(1);
verifyLessThanOrEqual(testCase, err, ...
    testCase.TestData.truth.tolerance.analytical_relative_percent);
end

function testPublishedGravityFreeFrequency(testCase)
[p,~] = local_params(testCase.TestData.truth, ...
    testCase.TestData.truth.published.tip_mass_kg, 0);
fem = solve_structural_modes(p, struct('n_modes',10));
target = testCase.TestData.truth.published.frequency_gravity_free_fem_Hz;
err = 100*abs(fem.frequencies(1)-target)/target;
verifyLessThanOrEqual(testCase, err, ...
    testCase.TestData.truth.tolerance.published_gravity_free_relative_percent);
end

function testMatricesAndRanks(testCase)
[p,~] = local_params(testCase.TestData.truth, ...
    testCase.TestData.truth.published.tip_mass_kg, 0);
fem = solve_structural_modes(p, struct('n_modes',10));
symM = norm(fem.M-fem.M','fro')/max(norm(fem.M,'fro'),eps);
symK = norm(fem.K-fem.K','fro')/max(norm(fem.K,'fro'),eps);
verifyLessThanOrEqual(testCase,symM,testCase.TestData.truth.tolerance.symmetry_relative);
verifyLessThanOrEqual(testCase,symK,testCase.TestData.truth.tolerance.symmetry_relative);
verifyEqual(testCase,rank(fem.M),size(fem.M,1));
verifyEqual(testCase,rank(fem.K),size(fem.K,1));
verifyLessThanOrEqual(testCase,max(fem.residuals), ...
    testCase.TestData.truth.tolerance.eigen_residual_relative);
end

function testTipMassAndRotaryInertiaDofs(testCase)
truth = testCase.TestData.truth;
[pa,~] = local_params(truth,0,0);
[pb,~] = local_params(truth,truth.published.tip_mass_kg,0);
[pc,~] = local_params(truth,truth.published.tip_mass_kg,truth.default.gui_tip_rotational_inertia);
a = solve_structural_modes(pa,struct('n_modes',10));
b = solve_structural_modes(pb,struct('n_modes',10));
c = solve_structural_modes(pc,struct('n_modes',10));
dMass = b.M_full-a.M_full;
dInertia = c.M_full-b.M_full;
expectedMass = zeros(size(dMass)); expectedMass(end-1,end-1)=truth.published.tip_mass_kg;
expectedInertia = zeros(size(dInertia)); expectedInertia(end,end)=truth.default.gui_tip_rotational_inertia;
verifyEqual(testCase,dMass,expectedMass,'AbsTol',1e-12);
verifyEqual(testCase,dInertia,expectedInertia,'AbsTol',1e-12);
end

function [p, derived] = local_params(truth, Mtip, Jtip)
p = struct('l',truth.published.L_m,'d',truth.published.Do_m, ...
    'thick',truth.published.thickness_m,'ne',truth.published.element_number, ...
    'E',truth.published.E_Pa,'rho',truth.published.rho_kg_m3, ...
    'nu',truth.assumed.nu,'Mtip',Mtip,'Jtip',Jtip);
derived = truth.derived;
end
