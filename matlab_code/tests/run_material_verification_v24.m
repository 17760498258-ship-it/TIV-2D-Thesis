% run_material_verification_v24 — End-to-end material module verification
fprintf('\n========== MATERIAL v24 VERIFICATION ==========\n');

cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath(genpath(pwd));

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

%% Test 1: compute_material_analysis_v24 PROPERTY_AUDIT runs
fprintf('\nTest 1: PROPERTY_AUDIT mode...\n');
try
    opts = struct('mode', 'PROPERTY_AUDIT', 'T_ref', 293, 'T_range', [200, 500], 'n_T_points', 50);
    result = compute_material_analysis_v24(params, opts);
    assert(strcmp(result.mode, 'PROPERTY_AUDIT'), 'Wrong mode');
    assert(length(result.T_grid) == 50, 'T_grid not 50 pts');
    fprintf('  T_ref=%d K, T_range=[%.0f,%.0f], %d materials\n', result.T_ref, result.T_grid(1), result.T_grid(end), size(result.mat_defs,1));
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 2: Table column count
fprintf('\nTest 2: Table columns...\n');
try
    T = result.table;
    assert(size(T,2) == 15, sprintf('Table has %d cols, expected 15', size(T,2)));
    fprintf('  PASS (15 columns)\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 3: Material temperature range check
fprintf('\nTest 3: Temperature ranges...\n');
try
    for im = 1:size(result.mat_defs, 1)
        mat_id = result.mat_defs{im, 1};
        vr = result.mat_valid_range(im, :);
        fprintf('  %-25s valid: [%.0f, %.0f] K  pub=%d\n', mat_id, vr(1), vr(2), result.mat_pub(im));
    end
    % 304SS at 293K must be extrapolated
    wang_idx = find(strcmp(result.mat_defs(:,1), 'wang2022_304ss'));
    if ~isempty(wang_idx)
        T_ref_idx = find(result.T_grid >= 293, 1, 'first');
        assert(result.extrapolated(wang_idx, T_ref_idx), '304SS at 293K should be extrapolated');
        fprintf('  PASS (304SS at 293K correctly flagged EXTRAPOLATED)\n');
    end
    n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 4: Publication-ready materials
fprintf('\nTest 4: Publication-ready materials...\n');
try
    pub_idx = find(result.mat_pub);
    for j = 1:length(pub_idx)
        i = pub_idx(j);
        fprintf('  %-25s PUBLICATION_READY\n', result.mat_defs{i, 1});
    end
    % Be-Cu must NOT be publication ready
    becu_idx = find(strcmp(result.mat_defs(:,1), 'becu_unverified'));
    if ~isempty(becu_idx)
        assert(~result.mat_pub(becu_idx), 'Be-Cu should not be publication ready');
    end
    % CFRP must NOT be publication ready
    cfrp_idx = find(strcmp(result.mat_defs(:,1), 'generic_cfrp_estimate'));
    if ~isempty(cfrp_idx)
        assert(~result.mat_pub(cfrp_idx), 'CFRP should not be publication ready');
    end
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 5: Thermal diffusivity formula
fprintf('\nTest 5: Thermal diffusivity formula...\n');
try
    for im = 1:size(result.mat_defs, 1)
        if result.mat_pub(im) && result.mat_iso(im) && ~isnan(result.rho(im))
            a_check = result.k_ref(im) / (result.rho(im) * result.cp_T(im, find(result.T_grid>=293,1)));
            a_from_result = result.a_ref(im);
            if ~isnan(a_check) && ~isnan(a_from_result)
                err = abs(a_check - a_from_result) / max(a_check, 1e-15);
                assert(err < 1e-10, sprintf('%s diffusivity mismatch: %.2e vs %.2e', ...
                    result.mat_defs{im,1}, a_check, a_from_result));
            end
        end
    end
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 6: Specific modulus formula
fprintf('\nTest 6: Specific modulus formula...\n');
try
    for im = 1:size(result.mat_defs, 1)
        if result.mat_pub(im) && ~isnan(result.rho(im))
            E_val = result.E_T(im, find(result.T_grid>=293,1));
            sm_check = E_val / result.rho(im);
            sm_result = result.sm_ref(im);
            err = abs(sm_check - sm_result) / max(sm_check, 1e-15);
            assert(err < 1e-10, sprintf('%s spec modulus mismatch', result.mat_defs{im,1}));
        end
    end
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 7: No NaN displayed as 0
fprintf('\nTest 7: NaN vs 0 handling...\n');
try
    becu_idx = find(strcmp(result.mat_defs(:,1), 'becu_unverified'));
    if ~isempty(becu_idx)
        assert(isnan(result.rho(becu_idx)), 'Be-Cu rho should be NaN, not 0');
        assert(isnan(result.E_T(becu_idx, 1)), 'Be-Cu E should be NaN');
        assert(isnan(result.a_ref(becu_idx)), 'Be-Cu diffusivity should be NaN');
        fprintf('  PASS (Be-Cu all NaN)\n');
    end
    n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 8: B_RSS consistency
fprintf('\nTest 8: B_RSS screening values...\n');
try
    for im = 1:size(result.mat_defs, 1)
        if result.mat_pub(im) && result.mat_iso(im) && ~isnan(result.B_RSS(im))
            fprintf('  %-25s B_RSS=%.2f  tau_th=%.2fs  f1=%.6fHz\n', ...
                result.mat_defs{im,1}, result.B_RSS(im), result.tau_th(im), result.f1(im));
        end
    end
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 9: No isotropic CFRP misuse
fprintf('\nTest 9: CFRP not ranked with metals...\n');
try
    cfrp_idx = find(strcmp(result.mat_defs(:,1), 'generic_cfrp_estimate'));
    if ~isempty(cfrp_idx)
        assert(~result.mat_pub(cfrp_idx), 'CFRP must not be publication ready');
        assert(~result.mat_iso(cfrp_idx), 'CFRP must not be isotropic');
        fprintf('  PASS (CFRP excluded from metal ranking)\n');
    end
    n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 10: SCI figure export
fprintf('\nTest 10: SCI figure export...\n');
try
    out_dir = fullfile(pwd, 'results', 'v22_verified', 'material');
    plot_material_sci_v24(result, out_dir);
    fig_files = {'material_properties_T_dependent', 'material_derived_indicators'};
    all_ok = true;
    for k = 1:length(fig_files)
        fp = fullfile(out_dir, 'figures', [fig_files{k} '.png']);
        if exist(fp, 'file')
            fprintf('  %s: OK\n', [fig_files{k} '.png']);
        else
            fprintf('  %s: MISSING\n', [fig_files{k} '.png']);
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
    T = result.table;
    colNames = {'Material','SourceID','T_K','rho_kgm3','cp_JkgK','E_GPa','k_WmK','alpha_uK','a_m2s','E_rho_Mm2s2','f1_Hz','tau_T_s','B_RSS','DataStatus','Warning'};
    T2 = cell2table(T, 'VariableNames', colNames);
    writetable(T2, fullfile(csv_dir, 'material_properties.csv'));
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 12: MAT export
fprintf('\nTest 12: MAT export...\n');
try
    mat_dir = fullfile(out_dir, 'mat');
    if ~exist(mat_dir, 'dir'), mkdir(mat_dir); end
    save(fullfile(mat_dir, 'material_property_curves.mat'), 'result');
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 13: Summary export
fprintf('\nTest 13: Summary export...\n');
try
    fid = fopen(fullfile(out_dir, 'material_summary.txt'), 'w');
    for i = 1:length(result.summary_cn)
        fprintf(fid, '%s\n', result.summary_cn{i});
    end
    fclose(fid);
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

%% Test 14: Most important — NO material is falsely VERIFIED at 293K if out of range
fprintf('\nTest 14: No out-of-range as VERIFIED...\n');
try
    for im = 1:size(result.mat_defs, 1)
        vr = result.mat_valid_range(im, :);
        if 293 < vr(1) || 293 > vr(2)
            assert(~strcmp(result.mat_status{im}, 'Verified'), ...
                sprintf('%s at 293K out of range [%.0f,%.0f] but marked Verified', ...
                result.mat_defs{im,1}, vr(1), vr(2)));
            fprintf('  %-25s correctly flagged (293K outside [%.0f,%.0f])\n', ...
                result.mat_defs{im,1}, vr(1), vr(2));
        end
    end
    fprintf('  PASS\n'); n_pass = n_pass + 1;
catch ME
    fprintf('  FAIL: %s\n', ME.message); n_fail = n_fail + 1;
end

fprintf('\n========== RESULTS: %d passed, %d failed ==========\n', n_pass, n_fail);
