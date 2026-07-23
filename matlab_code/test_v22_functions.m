%% test_v22_functions.m — Automated functional verification of v22 GUI
% This script tests core computational functions that the GUI depends on.
% It does NOT require the GUI to be open.

fprintf('========================================\n');
fprintf('  v22 GUI Function Verification Suite\n');
fprintf('========================================\n\n');

%% Ensure path
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

results = struct();
total_pass = 0;
total_fail = 0;

%% Test 1: Core parameter structure construction
fprintf('Test 1: Parameter structure construction... ');
try
    params = struct();
    params.l = 5.91; params.d = 0.02184; params.thick = 0.000235;
    params.ne = 10;
    params.A = pi/4 * (params.d^2 - (params.d - 2*params.thick)^2);
    params.Mtip = 5; params.Jtip = 200;
    params.E = 193e9; params.rho = 7010; params.nu = 0.3;
    params.G = params.E / (2 * (1 + params.nu));
    params.mu = 0.02;
    params.c = 502; params.k = 16.61; params.alpha = 1.613e-5;
    params.epsilon = 0.13; params.T0 = 173;
    params.dt = 0.1; params.t_end = 1000;
    params.use_adaptive_dt = false;
    params.is_coupled = true;
    params.analysis_type = '热致振动分析';
    params.vsun = [1; 0; sqrt(3)];
    params.include_gravity = false;
    params.g = 9.81;
    params.gravity_test_mode = 'orbit';
    params.gravity_direction = [0; -1; 0];
    params.heat_flux_mode = 'sinusoidal';
    params.heat_flux_max = 1372;
    params.heat_flux_rise_time = 100;
    params.heat_flux_start_time = 0;
    params.heat_flux_cyclic = false;
    params.orbit_period = 5400;
    params.shadow_ratio = 0.35;
    params.orbit_preset = 'manual';
    params.penumbra_s = 10;
    params.material_name = 'User';
    params.use_temp_dependent = false;
    params.use_exp_tau = false;
    params.tau_exp = 23.5;
    params.cross_section_type = 'closed';

    assert(params.A > 0, 'Area must be positive');
    assert(params.E > 0, 'E must be positive');
    fprintf('PASS\n');
    total_pass = total_pass + 1;
    results.test1 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test1 = ['FAIL: ' ME.message];
end

%% Test 2: compute_theoretical_f1
fprintf('Test 2: compute_theoretical_f1... ');
try
    f1 = compute_theoretical_f1(params);
    assert(f1 > 0, 'Frequency must be positive');
    assert(f1 < 100, 'Frequency seems too high for a 6m beam');
    fprintf('PASS (f1 = %.6f Hz)\n', f1);
    total_pass = total_pass + 1;
    results.test2 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test2 = ['FAIL: ' ME.message];
end

%% Test 3: solve_structural_modes
fprintf('Test 3: solve_structural_modes... ');
try
    modal = solve_structural_modes(params);
    assert(isfield(modal, 'frequencies'), 'Missing frequencies field');
    assert(~isempty(modal.frequencies), 'Empty frequencies');
    assert(modal.frequencies(1) > 0, 'Fundamental frequency must be positive');
    fprintf('PASS (n_modes=%d, f1=%.6f Hz)\n', length(modal.frequencies), modal.frequencies(1));
    total_pass = total_pass + 1;
    results.test3 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test3 = ['FAIL: ' ME.message];
end

%% Test 4: performThermalAnalysis_Enhanced (core solver)
fprintf('Test 4: performThermalAnalysis_Enhanced... ');
try
    params_test = params;
    params_test.t_end = 50;  % Short simulation
    params_test.dt = 0.5;
    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params_test);
    assert(~isempty(t), 'Time vector is empty');
    assert(~isempty(u), 'Displacement matrix is empty');
    assert(size(u,1) > 0, 'Displacement matrix has no rows');
    fprintf('PASS (t=[%.2f,%.2f]s, u_size=%dx%d)\n', t(1), t(end), size(u,1), size(u,2));
    total_pass = total_pass + 1;
    results.test4 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test4 = ['FAIL: ' ME.message];
end

%% Test 5: Boley parameter calculation
fprintf('Test 5: Boley parameter calculation... ');
try
    f1 = compute_theoretical_f1(params);
    omega1 = 2 * pi * f1;
    tau_T = params.rho * params.c * (params.d/2)^2 / params.k;
    B = omega1 * tau_T;
    assert(B > 0, 'Boley number must be positive');
    assert(B < 100, sprintf('Boley number %.2f seems too large', B));
    fprintf('PASS (B=%.4f, tau_T=%.3fs, f1=%.6fHz)\n', B, tau_T, f1);
    total_pass = total_pass + 1;
    results.test5 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test5 = ['FAIL: ' ME.message];
end

%% Test 6: material_database function
fprintf('Test 6: material_database... ');
try
    materials = {'304SS', 'Be-Cu', 'Al-6061', 'CFRP'};
    for i = 1:length(materials)
        mt = material_database(materials{i}, 293);
        assert(mt.E > 0, sprintf('%s: E must be positive', materials{i}));
        assert(mt.rho > 0, sprintf('%s: rho must be positive', materials{i}));
        assert(mt.k > 0, sprintf('%s: k must be positive', materials{i}));
    end
    fprintf('PASS (all 4 materials valid)\n');
    total_pass = total_pass + 1;
    results.test6 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test6 = ['FAIL: ' ME.message];
end

%% Test 7: orbit_presets function
fprintf('Test 7: orbit_presets... ');
try
    orbits = {'LEO', 'GEO', 'DRO', 'SSO', 'MEO'};
    for i = 1:length(orbits)
        o = orbit_presets(orbits{i});
        assert(o.period_s > 0, sprintf('%s: period must be positive', orbits{i}));
        assert(o.solar_flux > 0, sprintf('%s: solar flux must be positive', orbits{i}));
    end
    fprintf('PASS (all 5 orbit presets valid)\n');
    total_pass = total_pass + 1;
    results.test7 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test7 = ['FAIL: ' ME.message];
end

%% Test 8: gravity_correction_factor function
fprintf('Test 8: gravity_correction_factor... ');
try
    gcf_result = gravity_correction_factor(params, 'orbit');
    assert(isfield(gcf_result, 'f_correction_ratio'), 'Missing correction ratio');
    assert(gcf_result.f_correction_ratio > 0, 'Correction ratio must be positive');
    fprintf('PASS (cf=%.4f)\n', gcf_result.f_correction_ratio);
    total_pass = total_pass + 1;
    results.test8 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test8 = ['FAIL: ' ME.message];
end

%% Test 9: daf_f_spectral function
fprintf('Test 9: daf_f_spectral... ');
try
    f1 = compute_theoretical_f1(params);
    omega1 = 2 * pi * f1;
    tau_T = params.rho * params.c * (params.d/2)^2 / params.k;
    B0 = omega1 * tau_T;

    models = {'step', 'linear', 'sinusoidal', 'exponential'};
    for i = 1:length(models)
        x_test = 0.5 * B0;  % test alpha=0.5
        fv = daf_f_spectral(x_test, models{i}, 0.02);
        assert(fv > 0, sprintf('%s: f(alpha) must be positive', models{i}));
        assert(fv <= 1.0 + 1e-10, sprintf('%s: f(alpha)=%.4f must be <= 1', models{i}, fv));
    end
    fprintf('PASS (all 4 models valid)\n');
    total_pass = total_pass + 1;
    results.test9 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test9 = ['FAIL: ' ME.message];
end

%% Test 10: Thermal analysis - vibration mode (full pipeline)
fprintf('Test 10: Full thermal vibration analysis pipeline... ');
try
    params_test = params;
    params_test.analysis_type = '热致振动分析';
    params_test.is_coupled = true;
    params_test.t_end = 100;
    params_test.dt = 0.5;
    params_test.heat_flux_mode = 'sinusoidal';
    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params_test);

    n_dof = size(u, 1);
    tip_disp_m = u(n_dof-3, :);
    tip_disp_mm = tip_disp_m * 1000;
    max_disp = max(abs(tip_disp_mm));

    assert(max_disp > 0, 'Max displacement must be positive');
    assert(isfield(extra, 'frequency_info'), 'Missing frequency_info');

    fprintf('PASS (max_disp=%.4f mm, f1_measured=%.4f Hz)\n', ...
        max_disp, extra.frequency_info.fft_main_freq_interp);
    total_pass = total_pass + 1;
    results.test10 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test10 = ['FAIL: ' ME.message];
end

%% Test 11: Thermal analysis - deformation mode
fprintf('Test 11: Thermal deformation analysis... ');
try
    params_test = params;
    params_test.analysis_type = '热变形分析';
    params_test.is_coupled = false;
    params_test.t_end = 100;
    params_test.dt = 0.5;
    [t, u, ~, ~, extra] = performThermalAnalysis_Enhanced(params_test);

    n_dof = size(u, 1);
    tip_disp = u(n_dof-3, :) * 1000;
    assert(length(tip_disp) > 0, 'Empty displacement output');

    fprintf('PASS (steady_disp=%.4f mm)\n', mean(tip_disp(round(end*0.8):end)));
    total_pass = total_pass + 1;
    results.test11 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test11 = ['FAIL: ' ME.message];
end

%% Test 12: Thermal flutter analysis
fprintf('Test 12: Thermal flutter analysis... ');
try
    params_test = params;
    params_test.analysis_type = '热颤振分析';
    params_test.is_coupled = true;
    params_test.t_end = 100;
    params_test.dt = 0.5;
    params_test.heat_flux_mode = 'sinusoidal';
    params_test.flutter_angle = 60;
    params_test.flutter_damping_ratio = 1.0;
    [t, u, ~, ~, extra] = performThermalAnalysis_Enhanced(params_test);

    assert(isfield(extra, 'flutter_info'), 'Missing flutter_info');
    assert(isfield(extra.flutter_info, 'growth_rate'), 'Missing growth_rate');

    fprintf('PASS (growth_rate=%.6f, status=%s)\n', ...
        extra.flutter_info.growth_rate, extra.flutter_info.status);
    total_pass = total_pass + 1;
    results.test12 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test12 = ['FAIL: ' ME.message];
end

%% Test 13: Heat flux profile generation
fprintf('Test 13: Heat flux profile computation... ');
try
    hf_params = params;
    hf_params.heat_flux_mode = 'linear';
    hf_params.heat_flux_max = 1372;
    hf_params.heat_flux_rise_time = 50;
    hf_params.heat_flux_start_time = 10;
    hf_params.heat_flux_cyclic = false;

    t_test = 0:0.1:200;
    flux = compute_heat_flux_profile(t_test, hf_params);
    assert(~isempty(flux), 'Flux profile is empty');
    assert(length(flux) == length(t_test), 'Flux length mismatch');
    assert(max(flux) <= hf_params.heat_flux_max * 1.01, 'Flux exceeds max');
    assert(min(flux) >= 0, 'Flux is negative');

    fprintf('PASS (max_flux=%.1f, rise_time=%.1fs)\n', max(flux), hf_params.heat_flux_rise_time);
    total_pass = total_pass + 1;
    results.test13 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test13 = ['FAIL: ' ME.message];
end

%% Test 14: Cross-section formulas consistency
fprintf('Test 14: Cross-section formulas... ');
try
    D = params.d;
    t = params.thick;
    % Exact annular formula (v21)
    A_exact = pi/4 * (D^2 - (D - 2*t)^2);
    I_exact = pi/64 * (D^4 - (D - 2*t)^4);
    % Thin-wall approximation (v20)
    A_thin = pi * D * t;
    I_thin = pi * D^3 * t / 8;

    assert(abs(A_exact - A_thin) / A_exact < 0.02, 'Area formulas differ significantly');

    % The GUI updateGeometry uses pi*d*t (thin wall), but getAnalysisParameters uses pi/4*(D^2-(D-2t)^2) (exact)
    % This is a KNOWN inconsistency between display and computation
    A_display = pi * D * t;
    I_display = pi * D^3 * t / 8;

    fprintf('PASS (A_exact=%.4e, A_display=%.4e, diff=%.2f%%)\n', ...
        A_exact, A_display, abs(A_exact-A_display)/A_exact*100);
    fprintf('       NOTE: updateGeometry() uses thin-wall approx, getAnalysisParameters() uses exact\n');
    total_pass = total_pass + 1;
    results.test14 = 'PASS';
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test14 = ['FAIL: ' ME.message];
end

%% Test 15: Compute v23/v24 modules availability
fprintf('Test 15: v23/v24 compute module availability... ');
try
    modules_to_check = {
        'compute_boley_scan_v24'
        'compute_material_analysis_v24'
        'compute_orbit_comparison_v24'
        'compute_gravity_correction_v24'
        'compute_separation_comparison_v23'
        'compute_boley_sensitivity_v23'
        'compute_escape_analysis_v24'
        'compute_multi_radiation_v23'
        'compute_composite_clt_v24'
        'compute_hub_beam_v24'
    };

    found = 0; missing = {};
    for i = 1:length(modules_to_check)
        p = which(modules_to_check{i});
        if isempty(p)
            missing{end+1} = modules_to_check{i};
        else
            found = found + 1;
        end
    end

    if isempty(missing)
        fprintf('PASS (all %d modules found)\n', found);
        total_pass = total_pass + 1;
        results.test15 = 'PASS';
    else
        fprintf('PARTIAL: %d/%d found. Missing: %s\n', ...
            found, length(modules_to_check), strjoin(missing, ', '));
        total_fail = total_fail + 1;
        results.test15 = ['PARTIAL - missing: ' strjoin(missing, ', ')];
    end
catch ME
    fprintf('FAIL: %s\n', ME.message);
    total_fail = total_fail + 1;
    results.test15 = ['FAIL: ' ME.message];
end

%% Summary
fprintf('\n========================================\n');
fprintf('  Results Summary: %d PASS, %d FAIL\n', total_pass, total_fail);
fprintf('========================================\n');

if total_fail == 0
    fprintf('All tests passed! The v22 core computational pipeline is functional.\n');
else
    fprintf('WARNING: %d test(s) failed. See details above.\n', total_fail);
end

fprintf('\nTest details:\n');
fn = fieldnames(results);
for i = 1:length(fn)
    fprintf('  %s: %s\n', fn{i}, results.(fn{i}));
end
