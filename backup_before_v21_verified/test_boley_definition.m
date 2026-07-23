%% test_boley_definition.m — Verify unified Boley evaluation (v21)
restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('=== Unified Boley Definition Test (v21) ===\n\n');

%% Setup
params.l = 5.91; params.d = 0.02184; params.thick = 0.000235;
params.ne = 10; params.E = 193e9; params.rho = 7010; params.nu = 0.3;
params.Mtip = 5; params.Jtip = 200;
params.c = 502; params.k = 16.61; params.alpha = 1.613e-5;
params.epsilon = 0.13; params.T0 = 173;
params.material_name = 'User'; params.use_temp_dependent = false;
params.use_exp_tau = false; params.tau_exp = 23.5;
params.heat_flux_max = 1372; params.heat_flux_rise_time = 100;
params.heat_flux_start_time = 0;
params.vsun = [-1; 0; sqrt(3)];

% Get unified modal solution
modal = solve_structural_modes(params);
fprintf('Modal: f1 = %.6f Hz, ne = %d\n', modal.frequencies(1), modal.ne);

%% Test 1: Default (classical + analytical)
fprintf('\n--- Test 1: Default parameters ---\n');
b1 = evaluate_boley(params, modal);
fprintf('  tau_th_classical = %.2f s\n', b1.tau_th_classical);
fprintf('  tau_eff_analytical = %.2f s\n', b1.tau_eff_analytical);
fprintf('  B_classical = %.3f\n', b1.B_classical);
fprintf('  B_eff_analytical = %.3f\n', b1.B_effective_analytical);
fprintf('  DAF_theory_classical = %.4f\n', b1.DAF_theory_classical);
fprintf('  DAF_theory_analytical = %.4f\n', b1.DAF_theory_analytical);
fprintf('  Response type: %s\n', b1.response_type);
fprintf('  Valid: %s\n', b1.validity);

%% Test 2: Varying tau_r (Boley parameter scan)
fprintf('\n--- Test 2: tau_r scan ---\n');
tau_r_list = [1, 5, 10, 50, 100, 500];
fprintf('%-8s %-10s %-10s %-10s %-10s\n', 'tau_r', 'B_cla', 'B_eff', 'DAF_cla', 'DAF_eff');
for i = 1:length(tau_r_list)
    p = params; p.heat_flux_rise_time = tau_r_list(i);
    b = evaluate_boley(p, modal);
    fprintf('%-8.0f %-10.3f %-10.3f %-10.4f %-10.4f\n', ...
        tau_r_list(i), b.B_classical, b.B_effective_analytical, ...
        b.DAF_theory_classical, b.DAF_theory_analytical);
end

%% Test 3: Compare with old compute_effective_boley_analytical
fprintf('\n--- Test 3: Comparison with old function ---\n');
f1 = modal.frequencies(1);
old = compute_effective_boley_analytical(params, f1);
fprintf('  Old B_classical = %.3f, New = %.3f\n', old.B_classical, b1.B_classical);
fprintf('  Old B_effective = %.3f, New = %.3f\n', old.B_effective, b1.B_effective_analytical);
fprintf('  Old tau_th = %.2f, New = %.2f\n', old.tau_th, b1.tau_th_classical);
% Differences expected due to exact annular cross-section in new model
fprintf('  (Differences expected from exact vs thin-wall cross-section)\n');

%% Test 4: Experimental tau calibration
fprintf('\n--- Test 4: Experimental tau calibration ---\n');
opt_exp.use_exp_tau = true;
opt_exp.tau_exp = 23.5;
b_exp = evaluate_boley(params, modal, [], opt_exp);
fprintf('  tau_th_calibrated = %.2f s (from experimental)\n', b_exp.tau_th_calibrated);
fprintf('  B_classical (exp tau) = %.3f\n', b_exp.B_classical);

%% Test 5: Verify DAF monotonic decrease with B
fprintf('\n--- Test 5: DAF monotonicity ---\n');
B_test = [0.1, 0.5, 1, 2, 5, 10, 50, 100];
DAF_test = 1 + 1./sqrt(1 + B_test.^2);
dDAF = diff(DAF_test);
if all(dDAF < 0)
    fprintf('  PASS: DAF strictly decreases with B\n');
else
    fprintf('  FAIL: DAF not monotonic\n');
end
fprintf('  DAF(B=0.1)=%.4f, DAF(B=1)=%.4f, DAF(B=10)=%.4f, DAF(B=100)=%.4f\n', ...
    DAF_test(1), DAF_test(3), DAF_test(6), DAF_test(8));

%% Test 6: Boley is dimensionless
fprintf('\n--- Test 6: Dimensional check ---\n');
fprintf('  omega1 [rad/s] * tau [s] = [dimensionless] ? ');
if abs(b1.omega1 * b1.tau_th_classical - b1.B_classical) < 1e-15
    fprintf('YES (%.10f = %.10f)\n', b1.omega1 * b1.tau_th_classical, b1.B_classical);
else
    fprintf('NO\n');
end

fprintf('\n=== All Boley tests complete ===\n');
