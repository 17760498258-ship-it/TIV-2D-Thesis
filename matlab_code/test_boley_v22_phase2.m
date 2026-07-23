%% test_boley_v22_phase2.m — Regression and validation tests for Boley v22
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

fprintf('=== Boley v22 Phase 2-6 Verification ===\n\n');
n_pass = 0; n_fail = 0;

%% Build default params
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235; p.ne = 10;
p.A = pi/4 * (p.d^2 - (p.d - 2*p.thick)^2);
p.Mtip = 5; p.Jtip = 200;
p.E = 193e9; p.rho = 7010; p.nu = 0.3;
p.G = p.E / (2 * (1 + p.nu)); p.mu = 0.02;
p.c = 502; p.k = 16.61; p.alpha = 1.613e-5;
p.epsilon = 0.13; p.T0 = 173;
p.dt = 0.1; p.t_end = 1000; p.is_coupled = true;
p.analysis_type = 'therm_vib';
p.vsun = [1; 0; sqrt(3)]; p.vsun = p.vsun / norm(p.vsun);
p.include_gravity = false; p.g = 9.81;
p.gravity_test_mode = 'orbit'; p.gravity_direction = [0; -1; 0];
p.heat_flux_mode = 'sinusoidal'; p.heat_flux_max = 1372;
p.heat_flux_rise_time = 100; p.heat_flux_start_time = 0;
p.heat_flux_cyclic = false; p.orbit_period = 5400;
p.shadow_ratio = 0.35; p.orbit_preset = 'manual';
p.penumbra_s = 10; p.material_name = 'User';
p.use_temp_dependent = false; p.use_exp_tau = false;
p.tau_exp = 23.5; p.cross_section_type = 'closed';

%% Test R1: Regression — classical values must match
fprintf('R1: Regression — classical values... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',50));
    % Check against known baseline (from Phase 1 audit)
    assert(abs(result.modal.f1_hz - 0.055747) < 1e-5, 'f1 mismatch');
    assert(abs(result.tau_cond - 25.2637) < 0.001, 'tau_cond mismatch');
    assert(abs(result.B_classical - 8.8492) < 0.001, 'B_classical mismatch');
    assert(abs(result.DAF_classical - 1.1123) < 0.001, 'DAF_classical mismatch');
    fprintf('PASS (f1=%.6f, tau_cond=%.4f, B=%.4f, DAF=%.6f)\n', ...
        result.modal.f1_hz, result.tau_cond, result.B_classical, result.DAF_classical);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R2: RSS engineering values
fprintf('R2: RSS engineering current case... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',50));
    assert(result.current.available, 'Current case not available');
    assert(abs(result.current.B_RSS_eng - 36.1277) < 0.01, 'B_RSS_eng mismatch');
    assert(abs(result.current.DAF_RSS_eng - 1.0277) < 0.001, 'DAF_RSS_eng mismatch');
    fprintf('PASS (B_RSS_eng=%.4f, DAF_RSS_eng=%.6f)\n', ...
        result.current.B_RSS_eng, result.current.DAF_RSS_eng);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R3: Critical boundary
fprintf('R3: B_RSS_eng=10 critical boundary... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',50));
    assert(strcmp(result.critical_status, 'FINITE_POSITIVE_BOUNDARY'), 'wrong status');
    assert(abs(result.tau_r_crit - 13.2968) < 0.01, sprintf('tau_r_crit=%.4f ≠ 13.2968', result.tau_r_crit));
    fprintf('PASS (tau_r_crit=%.4f s)\n', result.tau_r_crit);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R4: Step limit (tau_r=0)
fprintf('R4: Step limit convergence... ');
try
    p_step = p; p_step.heat_flux_rise_time = 0; p_step.heat_flux_mode = 'constant';
    result = compute_boley_screening_v22(p_step, struct('n_dense',50));
    assert(abs(result.current.B_RSS_eng - result.B_classical) < 1e-6, ...
        'Step limit must converge to B_classical');
    fprintf('PASS (B_RSS_eng at tau_r=0 = %.6f = B_classical)\n', result.current.B_RSS_eng);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R5: Modal audit
fprintf('R5: Modal frequency audit... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',50));
    assert(result.modal.success, 'Modal not successful');
    assert(result.modal.f1_hz > 0, 'f1 not positive');
    assert(result.modal.omega1_rad_s > 0, 'omega1 not positive');
    assert(result.modal.beam_mass > 0, 'beam mass not positive');
    assert(result.modal.tip_mass_ratio > 0, 'tip mass ratio not positive');
    assert(result.modal.frequency_error_pct >= 0, 'freq error negative');
    fprintf('PASS (f1=%.6f, f1_anal=%.6f, err=%.2f%%, mass_ratio=%.2f, I_ratio=%.2f)\n', ...
        result.modal.f1_hz, result.modal.f1_analytical, ...
        result.modal.frequency_error_pct, result.modal.tip_mass_ratio, result.modal.tip_inertia_ratio);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R6: Thermal time structure
fprintf('R6: Thermal time data structure... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',50));
    assert(strcmp(result.thermal.source, 'CLASSICAL_CONDUCTION'), 'wrong source');
    assert(result.thermal.diffusivity > 0, 'diffusivity not positive');
    assert(result.thermal.characteristic_length > 0, 'L_th not positive');
    fprintf('PASS (diffusivity=%.4e, L_th=%.6f, source=%s)\n', ...
        result.thermal.diffusivity, result.thermal.characteristic_length, result.thermal.source);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R7: Engineering formula source label
fprintf('R7: Engineering formula source labels... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',50));
    assert(strcmp(result.engineering.formula_source, 'CODE_DEFINED_ENGINEERING_APPROXIMATION'), ...
        'wrong formula source label');
    assert(~result.engineering.validated, 'engineering should not be marked validated');
    assert(result.provenance.is_code_defined, 'RSS must be marked code-defined');
    assert(~result.provenance.is_fem_extracted, 'must not claim FEM');
    fprintf('PASS (all source labels correct)\n');
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R8: Monotonicity audit
fprintf('R8: Numerical audit... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',200));
    assert(result.audit.passed, 'Audit must pass');
    assert(result.audit.B_monotonic, 'B must be monotonic');
    assert(result.audit.DAF_monotonic, 'DAF must be monotonic');
    fprintf('PASS (all %d checks passed)\n', 6);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R9: DAF bounds
fprintf('R9: DAF within [1,2] bounds... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',401));
    assert(all(result.DAF_RSS_eng_dense >= 1-1e-12), 'DAF below 1');
    assert(all(result.DAF_RSS_eng_dense <= 2+1e-12), 'DAF above 2');
    fprintf('PASS (DAF_RSS_eng in [%.6f, %.6f])\n', ...
        min(result.DAF_RSS_eng_dense), max(result.DAF_RSS_eng_dense));
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R10: Large tip inertia warning
fprintf('R10: Large tip inertia warning... ');
try
    p_big = p; p_big.Jtip = 100000;
    result = compute_boley_screening_v22(p_big, struct('n_dense',50));
    assert(~isempty(result.modal.warning), 'Should have warning for large J_tip');
    fprintf('PASS (warning: %s)\n', result.modal.warning);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R11: Radiation correction
fprintf('R11: Radiation correction... ');
try
    opts_rad = struct('n_dense',50, 'include_linearized_radiation',true, 'T_rad_ref',293);
    result = compute_boley_screening_v22(p, opts_rad);
    assert(~isnan(result.tau_cond_rad), 'tau_cond_rad should be computed');
    assert(result.tau_cond_rad < result.tau_cond, 'Radiation should reduce TCT');
    assert(contains(result.thermal.validity_note, '附近有效'), 'Missing validity note');
    fprintf('PASS (tau_cond=%.3f, tau_cond+rad=%.3f)\n', result.tau_cond, result.tau_cond_rad);
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Test R12: Table conversion safety
fprintf('R12: Table cell conversion... ');
try
    result = compute_boley_screening_v22(p, struct('n_dense',50));
    % Verify table has expected columns
    expected_cols = {'tau_r_s','alpha','tau_cond_s','tau_base_s','tau_RSS_eng_s',...
        'B_classical','B_RSS_eng','DAF_screening','DAF_RSS_eng','ScreeningRegion','CurrentCase'};
    for i = 1:numel(expected_cols)
        assert(ismember(expected_cols{i}, result.table.Properties.VariableNames), ...
            ['Missing column: ' expected_cols{i}]);
    end
    fprintf('PASS (table has %d columns, %d rows)\n', width(result.table), height(result.table));
    n_pass = n_pass + 1;
catch ME, fprintf('FAIL: %s\n', ME.message); n_fail = n_fail + 1; end

%% Summary
fprintf('\n=== Results: %d PASS, %d FAIL ===\n', n_pass, n_fail);
if n_fail == 0
    fprintf('Regression baseline preserved. All Boley v22 tests pass.\n');
end
