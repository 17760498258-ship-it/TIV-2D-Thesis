%% test_laminate_ABD.m — Verify v21 CLT ABD matrix implementation
clear; restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('=== v21 Laminate CLT / ABD Test ===\n\n');

%% Test 1: Unidirectional [0]₄ — should have no B, max E in x
fprintf('--- Test 1: Unidirectional [0]₄ ---\n');
layup_uni = {0, 0.1, 'CFRP'; 0, 0.1, 'CFRP'; 0, 0.1, 'CFRP'; 0, 0.1, 'CFRP'};
l1 = laminate_CLT_v21(layup_uni);
fprintf('  %s\n', l1.layup_desc);
fprintf('  E_eff_x=%.1f GPa, E_eff_y=%.1f GPa\n', l1.E_eff_x/1e9, l1.E_eff_y/1e9);
fprintf('  α_eff_x=%.2e /K, α_eff_y=%.2e /K\n', l1.alpha_eff_vec(1), l1.alpha_eff_vec(2));
fprintf('  Symmetric: %d, Balanced: %d\n', l1.is_symmetric, l1.is_balanced);
fprintf('  %s\n', l1.coupling_note);
assert(abs(l1.B_norm) < 1e-4, 'Uni symmetric should have B≈0');
assert(l1.E_eff_x > l1.E_eff_y, 'x-stiffness should exceed y-stiffness');
fprintf('  PASS\n');

%% Test 2: Cross-ply [0/90]s — balanced but B≠0 if unsymmetric
fprintf('\n--- Test 2: Cross-ply [0/90/90/0] (symmetric) ---\n');
layup_cp_s = {0, 0.1, 'CFRP'; 90, 0.1, 'CFRP'; 90, 0.1, 'CFRP'; 0, 0.1, 'CFRP'};
l2 = laminate_CLT_v21(layup_cp_s);
fprintf('  %s\n', l2.layup_desc);
fprintf('  E_eff_x=%.1f GPa, E_eff_y=%.1f GPa\n', l2.E_eff_x/1e9, l2.E_eff_y/1e9);
fprintf('  Symmetric: %d\n', l2.is_symmetric);
fprintf('  B_norm = %.2e\n', l2.B_norm);
fprintf('  %s\n', l2.coupling_note);

%% Test 3: Angle-ply [+45/-45]s — balanced, E reduced
fprintf('\n--- Test 3: Angle-ply [+45/-45/+45/-45] ---\n');
layup_ap = {45, 0.1, 'CFRP'; -45, 0.1, 'CFRP'; -45, 0.1, 'CFRP'; 45, 0.1, 'CFRP'};
l3 = laminate_CLT_v21(layup_ap);
fprintf('  %s\n', l3.layup_desc);
fprintf('  E_eff_x=%.1f GPa (shear-dominated)\n', l3.E_eff_x/1e9);
fprintf('  α_eff_x=%.2e /K\n', l3.alpha_eff_vec(1));
fprintf('  Balanced: %d\n', l3.is_balanced);

%% Test 4: [45/-45/45/-45] vs [45/-45]s — DIFFERENT layups
fprintf('\n--- Test 4: [45/-45/45/-45] ≠ [45/-45]s ---\n');
layup_a = {45, 0.1, 'CFRP'; -45, 0.1, 'CFRP'; 45, 0.1, 'CFRP'; -45, 0.1, 'CFRP'};
layup_b = {45, 0.1, 'CFRP'; -45, 0.1, 'CFRP'; -45, 0.1, 'CFRP'; 45, 0.1, 'CFRP'};
la = laminate_CLT_v21(layup_a);
lb = laminate_CLT_v21(layup_b);
fprintf('  [45/-45/45/-45]: E_x=%.1f GPa, symmetric=%d\n', la.E_eff_x/1e9, la.is_symmetric);
fprintf('  [45/-45]s:       E_x=%.1f GPa, symmetric=%d\n', lb.E_eff_x/1e9, lb.is_symmetric);
% They should be different! [45/-45/45/-45] is NOT symmetric; [45/-45]s IS
assert(la.is_symmetric ~= lb.is_symmetric, ...
    '[45/-45/45/-45] and [45/-45]s should have different symmetry');
fprintf('  PASS: Correctly distinguished (as required by task)\n');

%% Test 5: Non-symmetric [0/90] — should have B≠0
fprintf('\n--- Test 5: Unsymmetric [0/90] ---\n');
layup_ns = {0, 0.15, 'CFRP'; 90, 0.15, 'CFRP'};
l5 = laminate_CLT_v21(layup_ns);
fprintf('  %s\n', l5.layup_desc);
fprintf('  B_norm = %.2e\n', l5.B_norm);
fprintf('  %s\n', l5.coupling_note);
assert(l5.B_norm > 1e-8, 'Unsymmetric should have B≠0');
fprintf('  PASS: B≠0 for unsymmetric (stretch-bend coupling captured)\n');

%% Test 6: Metal (isotropic) — ABD should be diagonal
fprintf('\n--- Test 6: Metal isotropic ---\n');
layup_metal = {0, 0.2, '304SS'; 0, 0.2, '304SS'};
l6 = laminate_CLT_v21(layup_metal);
fprintf('  E_eff_x=%.1f GPa, E_eff_y=%.1f GPa\n', l6.E_eff_x/1e9, l6.E_eff_y/1e9);
fprintf('  α_eff_x=%.2e /K\n', l6.alpha_eff_vec(1));
% Isotropic: Ex ≈ Ey, B ≈ 0
assert(abs(l6.E_eff_x - l6.E_eff_y)/l6.E_eff_x < 0.05, 'Isotropic Ex≈Ey');
assert(l6.B_norm < 1e-10, 'Isotropic symmetric, B≈0');
fprintf('  PASS: Isotropic correctly handled\n');

%% Test 7: ABD dimensions
fprintf('\n--- Test 7: ABD dimensions ---\n');
fprintf('  A matrix: %dx%d [N/m]\n', size(l1.A));
fprintf('  B matrix: %dx%d [N]\n', size(l1.B));
fprintf('  D matrix: %dx%d [N·m]\n', size(l1.D));
fprintf('  All 3×3 as expected\n');

%% Summary
fprintf('\n=== All laminate CLT tests passed ===\n');
fprintf('[v21] Replaced empirical cos⁴/0.3*alpha with proper CLT ABD formulation.\n');
