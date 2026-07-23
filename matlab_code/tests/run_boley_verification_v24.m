% run_boley_verification_v24 — End-to-end Boley module verification
fprintf('\n========== BOLEY v24 VERIFICATION ==========\n');

% Setup
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath(genpath(pwd));

% Build test params
params = struct();
params.l = 5.91; params.d = 0.02184; params.thick = 0.000235; params.ne = 10;
params.E = 193e9; params.rho = 7010; params.nu = 0.3; params.Mtip = 5; params.Jtip = 200;
params.c = 502; params.k = 16.61; params.alpha = 1.613e-5; params.epsilon = 0.13;
params.T0 = 173; params.dt = 0.1; params.t_end = 100;
params.heat_flux_max = 1372; params.heat_flux_rise_time = 100;
params.heat_flux_mode = 'linear'; params.heat_flux_start_time = 0;
params.material_name = 'User'; params.use_temp_dependent = false;
params.use_exp_tau = false; params.mu = 0.02;
params.vsun = [-1; 0; sqrt(3)]; params.is_coupled = true;
params.cross_section_type = 'closed'; params.include_gravity = false;
params.g = 9.81;

n_pass = 0; n_fail = 0;

%% Test 1: compute_boley_scan_v24 runs
fprintf('\nTest 1: compute_boley_scan_v24...\n');
try
    result = compute_boley_scan_v24(params);
    fprintf('  tau_th=%.2f s, B_classical=%.2f, omega1=%.4f rad/s, f1=%.6f Hz\n', ...
        result.tau_th, result.B_classical, result.omega1, result.f1);
    assert(~isnan(result.tau_th), 'tau_th NaN');
    assert(result.B_classical > 0, 'B_classical <= 0');
    assert(result.omega1 > 0, 'omega1 <= 0');
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 2: Dense scan has 100 points
fprintf('\nTest 2: Dense scan 100 points...\n');
try
    assert(length(result.tau_r_dense) == 100, 'tau_r_dense not 100 pts');
    assert(length(result.tau_eff_dense) == 100, 'tau_eff_dense not 100 pts');
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 3: Marker points include refinement
fprintf('\nTest 3: Marker points...\n');
try
    assert(length(result.tau_r_mark) == 11, 'tau_r_mark not 11 pts');
    assert(result.tau_r_mark(1) == 1, 'first marker not 1');
    assert(result.tau_r_mark(end) == 500, 'last marker not 500');
    fprintf('  PASS (11 marker points)\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 4: alpha dimension computed
fprintf('\nTest 4: alpha dimension...\n');
try
    assert(length(result.alpha_dense) == 100, 'alpha_dense not 100');
    assert(abs(result.alpha_mark(1) - 1/result.tau_th) < 1e-10, ...
        'alpha_mark(1) != 1/tau_th');
    fprintf('  alpha_dense range: [%.3f, %.1f]\n', result.alpha_dense(1), result.alpha_dense(end));
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 5: B consistency check (omega1 used, not f1)
fprintf('\nTest 5: omega1 vs f1 consistency...\n');
try
    B_from_omega = result.omega1 * result.tau_th;
    B_from_f1 = 2*pi*result.f1 * result.tau_th;
    assert(abs(B_from_omega - result.B_classical) < 1e-10, 'B_classical mismatch');
    assert(abs(B_from_omega - B_from_f1) < 1e-10, 'omega vs f1 mismatch');
    fprintf('  B_classical=%.4f from omega1, B_from_f1=%.4f — CONSISTENT\n', ...
        result.B_classical, B_from_f1);
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 6: DAF consistency
fprintf('\nTest 6: DAF consistency...\n');
try
    DAF_check = 1 + 1/sqrt(1 + result.B_classical^2);
    assert(abs(DAF_check - result.DAF_classical) < 1e-10, 'DAF_classical mismatch');
    for i = 1:length(result.tau_r_mark)
        DAF_i = 1 + 1/sqrt(1 + result.B_eff_mark(i)^2);
        assert(abs(DAF_i - result.DAF_eff_mark(i)) < 1e-10, ...
            sprintf('DAF_eff mismatch at mark %d', i));
    end
    fprintf('  PASS (all DAFs self-consistent)\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 7: Table has 12 columns
fprintf('\nTest 7: Table structure...\n');
try
    T = result.table;
    assert(size(T,2) == 12, sprintf('Table has %d cols, expected 12', size(T,2)));
    fprintf('  PASS (12 columns)\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 8: tau_r_crit computed (if B_eff crosses 10)
fprintf('\nTest 8: Critical tau_r (B_eff=10)...\n');
try
    if ~isnan(result.tau_r_crit)
        B_at_crit = interp1(result.tau_r_dense, result.B_eff_dense, result.tau_r_crit, 'pchip');
        fprintf('  tau_r_crit = %.1f s, B_eff at crit = %.2f\n', result.tau_r_crit, B_at_crit);
        assert(abs(B_at_crit - 10) < 0.5, 'B at crit not ~10');
    else
        fprintf('  tau_r_crit = NaN (B_eff never crosses 10 in scan range)\n');
    end
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 9: Monotonicity checks
fprintf('\nTest 9: Monotonicity...\n');
try
    assert(all(diff(result.tau_eff_dense) > 0), 'tau_eff not monotonic');
    assert(all(diff(result.B_eff_dense) > 0), 'B_eff not monotonic');
    assert(all(diff(result.DAF_eff_dense) < 0), 'DAF_eff not monotonic decreasing');
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 10: SCI figure export
fprintf('\nTest 10: SCI figure export...\n');
try
    out_dir = fullfile(pwd, 'results', 'v22_verified', 'boley');
    plot_boley_sci_v24(result, out_dir);
    % Verify files exist
    figs = {'boley_B_vs_risetime', 'boley_DAF_vs_risetime', 'boley_tau_vs_risetime', 'boley_DAF_vs_alpha'};
    all_ok = true;
    for k = 1:length(figs)
        fp = fullfile(out_dir, 'figures', [figs{k} '.png']);
        if exist(fp, 'file')
            fprintf('  %s: OK\n', [figs{k} '.png']);
        else
            fprintf('  %s: MISSING\n', [figs{k} '.png']);
            all_ok = false;
        end
    end
    if all_ok, fprintf('  PASS\n'); n_pass = n_pass + 1;
    else, fprintf('  PARTIAL\n'); n_fail = n_fail + 1; end
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 11: CSV export
fprintf('\nTest 11: CSV export...\n');
try
    csv_dir = fullfile(out_dir, 'csv');
    if ~exist(csv_dir, 'dir'), mkdir(csv_dir); end
    T = cell2table(result.table, 'VariableNames', ...
        {'tau_r_s','tau_th_s','tau_eff_s','alpha','B_classical','B_eff','DAF_classical','DAF_eff','DAF_FEM','Error_DAF_pct','Region','Status'});
    writetable(T, fullfile(csv_dir, 'boley_results.csv'));
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 12: MAT export
fprintf('\nTest 12: MAT export...\n');
try
    mat_dir = fullfile(out_dir, 'mat');
    if ~exist(mat_dir, 'dir'), mkdir(mat_dir); end
    save(fullfile(mat_dir, 'boley_results.mat'), 'result');
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 13: Summary export
fprintf('\nTest 13: Summary export...\n');
try
    fid = fopen(fullfile(out_dir, 'boley_summary.txt'), 'w');
    for i = 1:length(result.summary_cn)
        fprintf(fid, '%s\n', result.summary_cn{i});
    end
    fclose(fid);
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 14: Table-figure consistency
fprintf('\nTest 14: Table-figure consistency...\n');
try
    for i = 1:length(result.tau_r_mark)
        tbl_B = result.table{i, 6};
        if ischar(tbl_B) || isstring(tbl_B), tbl_B = str2double(tbl_B); end
        fig_B = result.B_eff_mark(i);
        assert(abs(tbl_B - fig_B) < 1e-8, ...
            sprintf('B_eff mismatch at mark %d: table=%.4f, figure=%.4f', i, tbl_B, fig_B));
    end
    fprintf('  PASS (all table values match figure data)\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

fprintf('\n========== RESULTS: %d passed, %d failed ==========\n', n_pass, n_fail);
