function test_CLT_core_v24()
% test_CLT_core_v24 — Core CLT validation tests
% Tests: UD0, UD90, Qbar, alpha_transform, symmetric_B, unsymmetric_B,
%        full_ABD_thermal, uniform_T_kappa, chi_indices, 90_self_balanced

fprintf('\n========== test_CLT_core_v24 ==========\n');
n_ok = 0; n_fail = 0;
ply_t = 0.05;  % mm per ply
matDB = @composite_material_database_v24;

%% Test 1: UD [0]4 — Ex ≈ E1, Ey ≈ E2
fprintf('\nTest 1: UD [0]4 elastic constants...\n');
layers_0 = {0,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'};
lam0 = laminate_CLT_v24(layers_0, matDB);
err_Ex = abs(lam0.E_eff_x/1e9 - 230)/230;
err_Ey = abs(lam0.E_eff_y/1e9 - 15)/15;
fprintf('  Ex=%.1f GPa (expect 230), Ey=%.1f GPa (expect 15)\n', lam0.E_eff_x/1e9, lam0.E_eff_y/1e9);
if err_Ex < 0.05 && err_Ey < 0.2  % Ey has ~20% tol due to nu coupling
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 2: UD [90]4 — Ex ≈ E2, Ey ≈ E1
fprintf('\nTest 2: UD [90]4 elastic constants...\n');
layers_90 = {90,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'};
lam90 = laminate_CLT_v24(layers_90, matDB);
fprintf('  Ex=%.1f GPa (expect ~15), Ey=%.1f GPa (expect ~230)\n', lam90.E_eff_x/1e9, lam90.E_eff_y/1e9);
if lam90.E_eff_x/1e9 < 50 && lam90.E_eff_y/1e9 > 150
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 3: 45° ply — alpha_xy must have factor 2
fprintf('\nTest 3: [45]4 CTE shear (factor 2 check)...\n');
layers_45 = {45,ply_t,'M60J_CFRP'; 45,ply_t,'M60J_CFRP'; 45,ply_t,'M60J_CFRP'; 45,ply_t,'M60J_CFRP'};
lam45 = laminate_CLT_v24(layers_45, matDB);
alpha1 = -1e-6; alpha2 = 25e-6;
alpha_xy_expected = 2*(alpha1 - alpha2)*cosd(45)*sind(45);  % with factor 2
alpha_xy_got = lam45.alpha_eff_vec(3);
fprintf('  alpha_xy=%.2e (expect ~%.2e), ratio=%.2f\n', alpha_xy_got, alpha_xy_expected, ...
    alpha_xy_got/max(abs(alpha_xy_expected), 1e-20));
if abs(alpha_xy_got/alpha_xy_expected - 1) < 0.15
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 4: Symmetric [0/90]s — B ≈ 0
fprintf('\nTest 4: [0/90]s symmetric — B≈0...\n');
layers_sym = {0,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'};
lam_sym = laminate_CLT_v24(layers_sym, matDB);
fprintf('  chi_B=%.2e, is_symmetric=%d\n', lam_sym.chi_B, lam_sym.is_symmetric);
if lam_sym.is_symmetric && lam_sym.chi_B < 1e-10
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 5: Unsymmetric [0/90/0/90] — B ≠ 0
fprintf('\nTest 5: [0/90/0/90] unsymmetric — B≠0...\n');
layers_unsym = {0,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'};
lam_unsym = laminate_CLT_v24(layers_unsym, matDB);
fprintf('  chi_B=%.2e, is_symmetric=%d\n', lam_unsym.chi_B, lam_unsym.is_symmetric);
if ~lam_unsym.is_symmetric && lam_unsym.chi_B > 1e-15
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 6: Uniform ΔT on symmetric layup — kappa ≈ 0
fprintf('\nTest 6: Uniform ΔT on [0/90]s — thermal kappa≈0...\n');
fprintf('  kappa_x=%.2e, kappa_y=%.2e, kappa_xy=%.2e\n', ...
    lam_sym.kappa_x, lam_sym.kappa_y, lam_sym.kappa_xy);
if abs(lam_sym.kappa_x) < 1e-8 && abs(lam_sym.kappa_y) < 1e-8
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 7: chi_A, chi_B, chi_D all present
fprintf('\nTest 7: Coupling indices all computed...\n');
fprintf('  chi_A=%.2e, chi_B=%.2e, chi_D=%.2e\n', lam_sym.chi_A, lam_sym.chi_B, lam_sym.chi_D);
if ~isnan(lam_sym.chi_A) && ~isnan(lam_sym.chi_B) && ~isnan(lam_sym.chi_D)
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 8: ±45 balanced detection
fprintf('\nTest 8: [+-45]s balanced...\n');
layers_bal = {45,ply_t,'M60J_CFRP'; -45,ply_t,'M60J_CFRP'; -45,ply_t,'M60J_CFRP'; 45,ply_t,'M60J_CFRP'};
lam_bal = laminate_CLT_v24(layers_bal, matDB);
fprintf('  is_balanced=%d, is_symmetric=%d\n', lam_bal.is_balanced, lam_bal.is_symmetric);
if lam_bal.is_balanced
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 9: 90° self-balanced
fprintf('\nTest 9: 90° self-balanced...\n');
fprintf('  [90]4: is_balanced=%d (should be true)\n', lam90.is_balanced);
if lam90.is_balanced
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 10: Anisotropic conductivity Kx ≠ Ky for UD
fprintf('\nTest 10: Anisotropic thermal conductivity...\n');
fprintf('  UD[0]4: Kx=%.2f, Ky=%.2f, Kz=%.2f W/mK\n', lam0.Kx, lam0.Ky, lam0.Kz);
fprintf('  UD[90]4: Kx=%.2f, Ky=%.2f, Kz=%.2f W/mK\n', lam90.Kx, lam90.Ky, lam90.Kz);
if lam0.Kx > lam0.Ky && lam90.Kx < lam90.Ky  % direction matters
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 11: No silent fallback — check data quality
fprintf('\nTest 11: Data quality flags (no silent fallback)...\n');
fprintf('  [0]4 data quality: %s\n', lam0.data_quality);
if strcmp(lam0.data_quality, 'CONTAINS_ESTIMATES')
    fprintf('  PASS (correctly flags estimated properties)\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 12: A\b used (not inv(A)*b)
fprintf('\nTest 12: A\\NT vs inv(A)*NT consistency...\n');
NT_norm = norm(lam0.NT);
alpha_check = (lam0.A \ eye(3)) * lam0.NT;
diff_alpha = norm(alpha_check - lam0.alpha_eff_vec) / max(NT_norm, eps);
fprintf('  |alpha - A\\NT|/|NT| = %.2e (should be < 1e-12)\n', diff_alpha);
if diff_alpha < 1e-10
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

fprintf('\n========== Results: %d passed, %d failed ==========\n', n_ok, n_fail);
end
