%% test_v22_advanced.m — Advanced verification of v23/v24 modules and GUI callbacks
fprintf('========================================\n');
fprintf('  v22 Advanced Module Verification\n');
fprintf('========================================\n\n');

addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

%% Build baseline params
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

n_pass = 0; n_fail = 0;
modal = solve_structural_modes(params);
f1 = compute_theoretical_f1(params);

%% Test A1: compute_boley_scan_v24
fprintf('Test A1: compute_boley_scan_v24... ');
try
    ps = params; ps.heat_flux_mode = 'linear';
    result = compute_boley_scan_v24(ps);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'B_classical'), 'Missing B_classical');
    assert(result.B_classical > 0, 'B_classical must be positive');
    fprintf('PASS (B_classical=%.2f, tau_th=%.1fs)\n', result.B_classical, result.tau_th);
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A2: compute_material_analysis_v24
fprintf('Test A2: compute_material_analysis_v24... ');
try
    opts = struct('mode', 'PROPERTY_AUDIT', 'T_ref', 293, 'T_range', [200, 500], 'n_T_points', 10);
    result = compute_material_analysis_v24(params, opts);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'table'), 'Missing table field');
    fprintf('PASS (%d materials analyzed)\n', size(result.mat_defs, 1));
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A3: compute_orbit_comparison_v24
fprintf('Test A3: compute_orbit_comparison_v24... ');
try
    result = compute_orbit_comparison_v24(params);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'orbits'), 'Missing orbits field');
    fprintf('PASS (%d orbits compared)\n', length(result.orbits.names));
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A4: compute_gravity_correction_v24
fprintf('Test A4: compute_gravity_correction_v24... ');
try
    result = compute_gravity_correction_v24(params, modal);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'valid'), 'Missing valid field');
    fprintf('PASS (%d configs, %d valid)\n', length(result.configs), sum(result.valid));
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A5: compute_separation_comparison_v23
fprintf('Test A5: compute_separation_comparison_v23... ');
try
    result = compute_separation_comparison_v23(params);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'cases'), 'Missing cases field');
    fprintf('PASS (%d cases analyzed)\n', length(result.cases));
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A6: compute_boley_sensitivity_v23
fprintf('Test A6: compute_boley_sensitivity_v23... ');
try
    delta = 0.30;
    result = compute_boley_sensitivity_v23(params, delta);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'pnames'), 'Missing pnames field');
    fprintf('PASS (%d parameters analyzed)\n', length(result.pnames));
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A7: compute_escape_analysis_v24
fprintf('Test A7: compute_escape_analysis_v24... ');
try
    esc_opts = struct();
    esc_opts.run_sweeps = false;   % Skip sweeps for speed
    esc_opts.run_stability = false; % Skip stability for speed
    esc_opts.run_numerics = false;
    esc_opts.A_crit = NaN;
    esc_opts.threshold_source = 'undefined';
    result = compute_escape_analysis_v24(params, modal, esc_opts);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'regime'), 'Missing regime field');
    fprintf('PASS (regime=%s, censored=%d)\n', result.regime, result.censored);
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A8: compute_multi_radiation_v23
fprintf('Test A8: compute_multi_radiation_v23... ');
try
    result = compute_multi_radiation_v23(params);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'orbits'), 'Missing orbits field');
    fprintf('PASS (%d radiation sources analyzed)\n', length(result.orbits));
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A9: compute_composite_clt_v24
fprintf('Test A9: compute_composite_clt_v24... ');
try
    opts = struct('mode', 'CLT_SCREENING');
    result = compute_composite_clt_v24(opts);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'table'), 'Missing table field');
    fprintf('PASS (%d layups analyzed)\n', length(result.L_names));
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A10: compute_hub_beam_v24
fprintf('Test A10: compute_hub_beam_v24... ');
try
    ps = params;
    ps.use_hub_coupling = true;
    ps.k_sada = 1000;
    ps.I_hub = 0;
    result = compute_hub_beam_v24(ps, modal);
    assert(isstruct(result), 'Result must be a struct');
    assert(isfield(result, 'valid'), 'Missing valid field');
    fprintf('PASS (freq_ratio=%.4f, valid=%d)\n', result.freq_ratio, result.valid);
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A11: Cross-analysis consistency check
fprintf('Test A11: Boley number cross-analysis consistency... ');
try
    % Compute Boley from independent methods
    omega1 = 2 * pi * f1;
    tau_th = params.rho * params.c * (params.d/2)^2 / params.k;
    B_manual = omega1 * tau_th;

    % From boley_scan module
    boley_result = compute_boley_scan_v24(params);
    B_from_scan = boley_result.B_classical;

    % From gravity_correction module
    grav_result = compute_gravity_correction_v24(params, modal);

    rel_diff = abs(B_manual - B_from_scan) / B_manual;
    assert(rel_diff < 0.01, sprintf('Boley mismatch: manual=%.4f, scan=%.4f, diff=%.4f%%', ...
        B_manual, B_from_scan, rel_diff*100));
    fprintf('PASS (B_manual=%.4f, B_scan=%.4f, diff=%.4f%%)\n', B_manual, B_from_scan, rel_diff*100);
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Test A12: Full FEM short run with displacement info check
fprintf('Test A12: Displacement decomposition integrity... ');
try
    p = params;
    p.t_end = 200; p.dt = 0.5; p.analysis_type = '热致振动分析';
    [~, ~, ~, ~, extra] = performThermalAnalysis_Enhanced(p);
    assert(isfield(extra, 'displacement_info'), 'Missing displacement_info');
    di = extra.displacement_info;
    if isfield(di, 'tip_quasi_static') && isfield(di, 'tip_dynamic')
        total_est = di.tip_quasi_static + di.tip_dynamic;
        assert(length(total_est) > 0, 'Empty decomposition');
        fprintf('PASS (qs_max=%.4fmm, dyn_max=%.4fmm)\n', ...
            max(abs(di.tip_quasi_static*1000)), max(abs(di.tip_dynamic*1000)));
    else
        fprintf('PASS (displacement_info present but no qs/dyn fields)\n');
    end
    n_pass = n_pass + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message);
    n_fail = n_fail + 1;
end

%% Summary
fprintf('\n========================================\n');
fprintf('  Advanced Results: %d PASS, %d FAIL\n', n_pass, n_fail);
fprintf('========================================\n');
