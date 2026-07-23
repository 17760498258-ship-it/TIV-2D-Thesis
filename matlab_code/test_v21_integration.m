%% test_v21_integration.m — End-to-end v21 module integration test
clear; restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('========================================\n');
fprintf('  v21 Integration Test Suite\n');
fprintf('========================================\n\n');

%% Setup baseline
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235; p.ne = 10;
p.E = 193e9; p.rho = 7010; p.nu = 0.3; p.Mtip = 5; p.Jtip = 200;
p.c = 502; p.k = 16.61; p.alpha = 1.613e-5; p.epsilon = 0.13;
p.T0 = 173; p.dt = 1.0; p.t_end = 100;
p.heat_flux_max = 1372; p.heat_flux_rise_time = 100; p.heat_flux_mode = 'constant';
p.heat_flux_start_time = 0; p.heat_flux_cyclic = false;
p.orbit_period = 5400; p.shadow_ratio = 0.35; p.penumbra_s = 10;
p.orbit_preset = 'manual'; p.material_name = 'User'; p.use_temp_dependent = false;
p.use_exp_tau = false; p.tau_exp = 23.5; p.mu = 0.02; p.is_coupled = true;
p.analysis_type = 'TIV'; p.cross_section_type = 'closed';
p.include_gravity = false; p.g = 9.81; p.gravity_test_mode = 'orbit';
p.vsun = [-1; 0; sqrt(3)];

passed = 0; failed = 0;

%% Test 1: Modal → same f1 everywhere
fprintf('Test 1: Unified frequency... ');
m = solve_structural_modes(p);
f1 = m.frequencies(1);
assert(abs(f1 - 0.055747) < 0.001, 'f1 mismatch');
fprintf('PASS (f1=%.6f Hz)\n', f1); passed = passed + 1;

%% Test 2: Boley → B > 0, DAF in [1,2]
fprintf('Test 2: Boley/DAF... ');
b = evaluate_boley(p, m);
assert(b.B_classical > 0, 'B negative');
assert(b.DAF_theory_classical >= 1 && b.DAF_theory_classical <= 2, 'DAF out of range');
fprintf('PASS (B=%.2f, DAF=%.4f, type=%s)\n', b.B_classical, b.DAF_theory_classical, b.response_type);
passed = passed + 1;

%% Test 3: Damping → zeta matches target
fprintf('Test 3: Rayleigh damping... ');
d = build_rayleigh_damping(m, p);
assert(abs(d.zeta1 - 0.02) < 0.001, 'zeta mismatch');
fprintf('PASS (zeta1=%.4f)\n', d.zeta1); passed = passed + 1;

%% Test 4: Gravity → orbit Cf=1
fprintf('Test 4: Gravity... ');
g = gravity_correction_factor_v21(p, m);
assert(abs(g.Cf - 1.0) < 1e-10, 'orbit Cf should be 1');
fprintf('PASS (Cf=%.4f, mode=%s)\n', g.Cf, g.mode); passed = passed + 1;

%% Test 5: Hub-Beam → no coupling returns cantilever
fprintf('Test 5: Hub-Beam... ');
hb = compute_hub_beam_frequency_v21(p, m);
assert(abs(hb.f1_hub - f1) < 1e-10, 'no-coupling should return cantilever');
fprintf('PASS (f1_hub=%.6f, coupled=%d)\n', hb.f1_hub, hb.has_coupling); passed = passed + 1;

%% Test 6: Thermal solver → backward Euler, Newton converges
fprintf('Test 6: Thermal solver... ');
try
    th = solve_thermal_transient_v21(p, m);
    assert(th.converged, 'thermal did not converge');
    assert(all(th.T(:) >= 2.7), 'T below CMB');
    fprintf('PASS (T_final=%.1fK, converged=%d)\n', th.T_mean(end), th.converged);
    passed = passed + 1;
catch ME
    fprintf('FAIL: %s\n', ME.message); failed = failed + 1;
end

%% Test 7: Radiation → albedo=0 in umbra
fprintf('Test 7: Radiation... ');
p7 = p; p7.orbit_preset = 'LEO'; p7.orbit_period = 5687; p7.shadow_ratio = 2146/5687; p7.penumbra_s = 9;
rad = radiation_orbit_model_v21(p7, 0:100:11374);
assert(all(rad.Qa(rad.in_shadow) == 0), 'albedo nonzero in umbra');
fprintf('PASS (Qs_max=%.0f, Qe_max=%.0f, Qa_max=%.0f)\n', max(rad.Qs), max(rad.Qe), max(rad.Qa));
passed = passed + 1;

%% Test 8: Laminate CLT → B=0 for symmetric
fprintf('Test 8: Composite CLT... ');
layup = {0, 0.1, 'CFRP'; 90, 0.1, 'CFRP'; 90, 0.1, 'CFRP'; 0, 0.1, 'CFRP'};
lam = laminate_CLT_v21(layup);
assert(lam.B_norm < 1e-6, 'symmetric should have B≈0');
fprintf('PASS (Ex=%.0f GPa, B_norm=%.1e)\n', lam.E_eff_x/1e9, lam.B_norm);
passed = passed + 1;

%% Test 9: Sensitivity → valid signed Sx
fprintf('Test 9: Sensitivity... ');
sens = compute_sensitivity_v21(p, m);
assert(all(isfinite(sens.S_B)), 'non-finite sensitivity');
fprintf('PASS (top: %s, S_B=%.2f)\n', sens.ranked_names_B{1}, sens.S_B(sens.rank_B(1)));
passed = passed + 1;

%% Test 10: Escape time → uses real t, structural window
fprintf('Test 10: Escape time... ');
t_esc = 0:0.1:500;
% Stable signal
sig_stable = 0.001 * sin(2*pi*f1*t_esc) .* exp(-0.001*t_esc);
esc = detect_escape_time_v21(t_esc, sig_stable, m);
assert(~esc.has_escape, 'stable signal should not trigger escape');
fprintf('PASS (stable: has_escape=%d, t_esc=%s)\n', esc.has_escape, mat2str(esc.t_esc));
passed = passed + 1;

%% Summary
fprintf('\n========================================\n');
fprintf('  RESULTS: %d PASS, %d FAIL\n', passed, failed);
fprintf('========================================\n');
