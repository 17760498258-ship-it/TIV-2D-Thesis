%% test_modal_frequency.m — Frequency convergence and validation (v21)
restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('=== Frequency Convergence Test (v21 Unified Model) ===\n\n');

%% Default params
params = struct();
params.l = 5.91; params.d = 0.02184; params.thick = 0.000235;
params.ne = 10; params.E = 193e9; params.rho = 7010; params.nu = 0.3;
params.Mtip = 5; params.Jtip = 200;
params.A = pi*params.d*params.thick;  % (will be recomputed internally)

%% Convergence: ne = [5, 10, 20, 40]
ne_list = [5, 10, 20, 40];
n_tests = length(ne_list);

fprintf('%-6s %-12s %-12s %-12s %-12s %-10s\n', 'ne', 'f1(Hz)', 'f2(Hz)', 'f3(Hz)', 'A(mm²)', 'Iy(mm⁴)');
fprintf('%s\n', repmat('-', 1, 70));

results = zeros(n_tests, 5);

for i = 1:n_tests
    opt.ne = ne_list(i);
    opt.n_modes = min(5, ne_list(i)*2 - 2);
    opt.use_tip_mass = true;

    modal = solve_structural_modes(params, opt);

    results(i,1) = ne_list(i);
    results(i,2) = modal.frequencies(1);
    if length(modal.frequencies) >= 2
        results(i,3) = modal.frequencies(2);
    else
        results(i,3) = NaN;
    end
    if length(modal.frequencies) >= 3
        results(i,4) = modal.frequencies(3);
    else
        results(i,4) = NaN;
    end
    results(i,5) = modal.residuals(1);

    fprintf('%-6d %-12.6f %-12.6f %-12.6f %-12.4f %-10.2e\n', ...
        ne_list(i), modal.frequencies(1), results(i,3), results(i,4), ...
        modal.A*1e6, modal.Iy*1e12);
end

%% Convergence metrics
f1_ref = results(end, 2);  % ne=40 as reference
fprintf('\n--- Convergence (ref: ne=40, f1=%.6f Hz) ---\n', f1_ref);
fprintf('%-6s %-12s %-10s\n', 'ne', 'f1(Hz)', '|err|%');
for i = 1:n_tests
    err_pct = abs(results(i,2) - f1_ref) / f1_ref * 100;
    fprintf('%-6d %-12.6f %-10.4f\n', ne_list(i), results(i,2), err_pct);
end

%% Compare with old compute_theoretical_f1
fprintf('\n--- Comparison with old compute_theoretical_f1 ---\n');
f1_old = compute_theoretical_f1(params);
f1_new = results(2,2);  % ne=10
fprintf('Old f1 (ne=10): %.6f Hz\n', f1_old);
fprintf('New f1 (ne=10): %.6f Hz\n', f1_new);
fprintf('Difference:     %.6f Hz (%.4f%%)\n', abs(f1_old-f1_new), abs(f1_old-f1_new)/f1_old*100);

%% Cross-section comparison
A_old = pi * params.d * params.thick;
A_new = pi/4 * (params.d^2 - (params.d-2*params.thick)^2);
fprintf('\n--- Cross-section formulas ---\n');
fprintf('A_thin  = pi*D*t     = %.8e m²\n', A_old);
fprintf('A_exact = pi/4*(D²-Di²) = %.8e m²\n', A_new);
fprintf('Relative diff: %.4f%%\n', abs(A_old-A_new)/A_new*100);

%% Export
T = array2table(results, 'VariableNames', {'ne', 'f1_Hz', 'f2_Hz', 'f3_Hz', 'Residual_f1'});
writetable(T, fullfile(workDir, 'frequency_validation.csv'));
fprintf('\nExported frequency_validation.csv\n');

%% Check: does the unified model satisfy [v21] requirement (err < 1%)?
err_ne10 = abs(results(2,2) - f1_ref) / f1_ref * 100;
if err_ne10 < 1.0
    fprintf('\n[PASS] ne=10 convergence error %.4f%% < 1%%\n', err_ne10);
else
    fprintf('\n[WARN] ne=10 convergence error %.4f%% >= 1%% — consider increasing ne\n', err_ne10);
end

fprintf('\n=== Test complete ===\n');
