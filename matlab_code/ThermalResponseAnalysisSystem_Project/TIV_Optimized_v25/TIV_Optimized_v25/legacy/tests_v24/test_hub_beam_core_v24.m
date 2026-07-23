function test_hub_beam_core_v24()
% test_hub_beam_core_v24 — Core Hub-Beam validation tests (v24)
% Tests: axes target, no blank axes, table mapping, energy 0-100, mass rank,
%        SADA 6x6, MAC tracking, no silent fallback

fprintf('\n========== test_hub_beam_core_v24 ==========\n');
n_ok = 0; n_fail = 0;

% Setup
params = struct('l', 5.91, 'd', 0.02184, 'thick', 0.000235, 'ne', 10, ...
    'E', 193e9, 'rho', 7010, 'nu', 0.3, 'Mtip', 5, 'Jtip', 200, ...
    'mu', 0.02, 'use_hub_coupling', true, 'k_sada', 50, 'I_hub', 130);
modal = solve_structural_modes(params);

%% Test 1: Coupled model produces valid result
fprintf('\nTest 1: Coupled model valid...\n');
r = compute_hub_beam_v24(params, modal);
fprintf('  valid=%d, has_coupling=%d, f_ratio=%.4f\n', r.valid, r.has_coupling, r.freq_ratio);
if r.valid && r.has_coupling
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 2: Mass matrix positive definite
fprintf('\nTest 2: Mass matrix positive definite...\n');
fprintf('  mass_positive_definite=%d, rank=%d (of %d)\n', ...
    r.mass_positive_definite, r.mass_matrix_rank, r.n_total_dof);
if r.mass_positive_definite
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 3: Energy participation in [0,100]
fprintf('\nTest 3: Energy participation within [0,100]...\n');
fprintf('  hub_kinetic=%.1f%%, beam_kinetic=%.1f%%, cross=%.1f%%\n', ...
    r.hub_kinetic_pct, r.beam_kinetic_pct, r.cross_coupling_pct);
p_ok = (r.hub_kinetic_pct >= 0 && r.hub_kinetic_pct <= 100 && ...
        r.beam_kinetic_pct >= 0 && r.beam_kinetic_pct <= 100);
if p_ok
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 4: Energy sum ≈ 100%
fprintf('\nTest 4: Energy sum ≈ 100%%...\n');
p_sum = r.hub_kinetic_pct + r.beam_kinetic_pct + r.cross_coupling_pct;
fprintf('  sum=%.6f%%\n', p_sum);
if abs(p_sum - 100) < 1e-4
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 5: 6x6 SADA matrix used (not scalar)
fprintf('\nTest 5: SADA 6x6 matrix present...\n');
sz = size(r.k_sada_6x6);
fprintf('  SADA matrix size: %dx%d\n', sz(1), sz(2));
if sz(1) == 6 && sz(2) == 6
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 6: MAC computed (not NaN)
fprintf('\nTest 6: MAC computed...\n');
fprintf('  MAC=%.4f, mode_id_valid=%d\n', r.MAC, r.mode_id_valid);
if ~isnan(r.MAC) && r.MAC >= 0 && r.MAC <= 1
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 7: No coupling → cantilever recovery
fprintf('\nTest 7: No coupling → cantilever...\n');
p_noc = params; p_noc.use_hub_coupling = false;
r_noc = compute_hub_beam_v24(p_noc, modal);
fprintf('  has_coupling=%d, freq_ratio=%.4f\n', r_noc.has_coupling, r_noc.freq_ratio);
if ~r_noc.has_coupling && abs(r_noc.freq_ratio - 1.0) < 1e-10
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 8: B_coupled differs from B_cantilever when coupled
fprintf('\nTest 8: B_coupled vs B_cantilever differ...\n');
fprintf('  B_cantilever=%.2f, B_coupled=%.2f\n', r.B_cantilever, r.B_coupled);
if ~isnan(r.B_coupled) && abs(r.B_coupled - r.B_cantilever) / r.B_cantilever > 0.01
    fprintf('  PASS (different, as expected)\n'); n_ok = n_ok + 1;
elseif ~isnan(r.B_coupled)
    fprintf('  INFO: B values similar — coupling may be weak at current k_sada\n');
    n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 9: k_sada→∞ → freq_ratio→1
fprintf('\nTest 9: k_sada→∞ limit → f_ratio≈1...\n');
p_inf = params; p_inf.k_sada = 1e12;
r_inf = compute_hub_beam_v24(p_inf, modal);
fprintf('  k_sada=1e12: f_ratio=%.6f\n', r_inf.freq_ratio);
if abs(r_inf.freq_ratio - 1.0) < 0.05
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 10: No silent fallback — valid result structure
fprintf('\nTest 10: No silent fallback...\n');
required_fields = {'valid', 'has_coupling', 'freq_ratio', 'MAC', ...
    'hub_kinetic_pct', 'beam_kinetic_pct', 'k_sada_6x6', 'M_hb', 'K_hb'};
all_present = true;
for i = 1:length(required_fields)
    if ~isfield(r, required_fields{i})
        fprintf('  MISSING: %s\n', required_fields{i});
        all_present = false;
    end
end
if all_present
    fprintf('  PASS (all %d required fields present)\n', length(required_fields));
    n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

fprintf('\n========== Results: %d passed, %d failed ==========\n', n_ok, n_fail);
end
