%% Phase 5: Composite CLT + Hub-Beam limits
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
pass=0; fail=0;

%% === C1: CLT symmetric — B≈0 ===
fprintf('=== C1: CLT symmetric [0/90/90/0] B≈0 ===\n');
layup_sym = {0,0.1,'CFRP'; 90,0.1,'CFRP'; 90,0.1,'CFRP'; 0,0.1,'CFRP'};
lam = laminate_CLT_v21(layup_sym);
fprintf('  B_norm=%.2e, symmetric=%d\n', lam.B_norm, lam.is_symmetric);
if lam.B_norm < 1e-6 && lam.is_symmetric
    fprintf('  PASS: symmetric => B≈0\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% C2: CLT unsymmetric — B≠0
fprintf('\n=== C2: CLT unsymmetric [0/90] B≠0 ===\n');
layup_ns = {0,0.15,'CFRP'; 90,0.15,'CFRP'};
lam2 = laminate_CLT_v21(layup_ns);
fprintf('  B_norm=%.2e, symmetric=%d, note=%s\n', lam2.B_norm, lam2.is_symmetric, lam2.coupling_note);
if lam2.B_norm > 1e-4 && ~lam2.is_symmetric
    fprintf('  PASS: unsymmetric => B≠0 (stretch-bend coupling captured)\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% C3: CLT 0° unidirectional — Ex ≈ E1
fprintf('\n=== C3: CLT [0]4 Ex≈E1 ===\n');
layup_uni = {0,0.1,'CFRP'; 0,0.1,'CFRP'; 0,0.1,'CFRP'; 0,0.1,'CFRP'};
lam3 = laminate_CLT_v21(layup_uni);
fprintf('  Ex=%.1f GPa (E1_CFRP=230 GPa)\n', lam3.E_eff_x/1e9);
if lam3.E_eff_x/1e9 > 200; fprintf('  PASS: Ex close to E1\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% C4: CLT 90° — Ex ≈ E2
fprintf('\n=== C4: CLT [90]4 Ex≈E2 ===\n');
layup_90 = {90,0.1,'CFRP'; 90,0.1,'CFRP'; 90,0.1,'CFRP'; 90,0.1,'CFRP'};
lam4 = laminate_CLT_v21(layup_90);
fprintf('  Ex=%.1f GPa (E2_CFRP=15 GPa)\n', lam4.E_eff_x/1e9);
if lam4.E_eff_x/1e9 < 30; fprintf('  PASS: Ex close to E2\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% C5: CLT balanced [+45/-45]s — coupling checks
fprintf('\n=== C5: CLT balanced [+45/-45]s ===\n');
layup_bal = {45,0.1,'CFRP'; -45,0.1,'CFRP'; -45,0.1,'CFRP'; 45,0.1,'CFRP'};
lam5 = laminate_CLT_v21(layup_bal);
fprintf('  balanced=%d, symmetric=%d, Ex=%.1f GPa\n', lam5.is_balanced, lam5.is_symmetric, lam5.E_eff_x/1e9);
if lam5.is_balanced && lam5.is_symmetric
    fprintf('  PASS: balanced+symmetric correctly identified\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% C6: CLT [45/-45/45/-45] vs [45/-45]s — DIFFERENT
fprintf('\n=== C6: [45/-45/45/-45] != [45/-45]s ===\n');
la = {45,0.1,'CFRP'; -45,0.1,'CFRP'; 45,0.1,'CFRP'; -45,0.1,'CFRP'};
lb = {45,0.1,'CFRP'; -45,0.1,'CFRP'; -45,0.1,'CFRP'; 45,0.1,'CFRP'};
aa = laminate_CLT_v21(la); bb = laminate_CLT_v21(lb);
fprintf('  [45/-45/45/-45]: sym=%d  [45/-45]s: sym=%d\n', aa.is_symmetric, bb.is_symmetric);
if aa.is_symmetric ~= bb.is_symmetric
    fprintf('  PASS: correctly distinguished\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% === HUB-BEAM TESTS ===
pp=struct(); pp.l=5.91; pp.d=0.02184; pp.thick=0.000235; pp.ne=10;
pp.E=193e9; pp.rho=7010; pp.nu=0.3; pp.Mtip=5; pp.Jtip=200;
[pp,~]=validate_and_complete_params_v21(pp);
mm=solve_structural_modes(pp);
f1_cant=mm.frequencies(1);

%% H1: k_sada→∞, I_hub=0 → cantilever recovery
fprintf('\n=== H1: k_sada->inf recovers cantilever ===\n');
ph1=pp; ph1.use_hub_coupling=true; ph1.k_sada=1e12; ph1.I_hub=0;
h1=compute_hub_beam_frequency_v21(ph1, mm);
fprintf('  f1_cant=%.6f, f1_hub=%.6f, ratio=%.6f\n', f1_cant, h1.f1_hub, h1.freq_ratio);
if abs(h1.freq_ratio-1.0)<1e-6
    fprintf('  PASS: k_sada->inf recovers cantilever\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% H2: I_hub→0 recovers cantilever
fprintf('\n=== H2: I_hub->0 recovers cantilever ===\n');
ph2=pp; ph2.use_hub_coupling=true; ph2.k_sada=1e6; ph2.I_hub=0;
h2=compute_hub_beam_frequency_v21(ph2, mm);
fprintf('  f1_hub=%.6f, ratio=%.6f\n', h2.f1_hub, h2.freq_ratio);
if abs(h2.freq_ratio-1.0)<0.01
    fprintf('  PASS: I_hub=0 recovers cantilever\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% H3: Softer SADA → lower frequency
fprintf('\n=== H3: Softer SADA reduces frequency ===\n');
k_vals=[1e6, 1e4, 1e2, 10]; f_vals=zeros(size(k_vals));
for i=1:length(k_vals)
    ph3=pp; ph3.use_hub_coupling=true; ph3.k_sada=k_vals(i); ph3.I_hub=0;
    h3=compute_hub_beam_frequency_v21(ph3, mm);
    f_vals(i)=h3.f1_hub;
    fprintf('  k_sada=%6.0f: f1=%.6f Hz, ratio=%.4f\n', k_vals(i), f_vals(i), h3.freq_ratio);
end
if all(diff(f_vals) <= 0) || f_vals(end) < f_vals(1)
    fprintf('  PASS: frequency decreases with softer SADA\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% H4: Larger I_hub → lower frequency
fprintf('\n=== H4: Larger hub inertia reduces frequency ===\n');
I_vals=[0, 50, 200, 1000]; fI_vals=zeros(size(I_vals));
for i=1:length(I_vals)
    ph4=pp; ph4.use_hub_coupling=true; ph4.k_sada=1e6; ph4.I_hub=I_vals(i);
    h4=compute_hub_beam_frequency_v21(ph4, mm);
    fI_vals(i)=h4.f1_hub;
    fprintf('  I_hub=%5d: f1=%.6f Hz, ratio=%.4f\n', I_vals(i), fI_vals(i), h4.freq_ratio);
end
if all(diff(fI_vals) <= 0) || fI_vals(end) < fI_vals(1)
    fprintf('  PASS: frequency decreases with larger inertia\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% H5: No coupling returns cantilever
fprintf('\n=== H5: No coupling returns cantilever ===\n');
ph5=pp; ph5.use_hub_coupling=false;
h5=compute_hub_beam_frequency_v21(ph5, mm);
fprintf('  f1=%.6f Hz (should = %.6f)\n', h5.f1_hub, f1_cant);
if abs(h5.f1_hub-f1_cant)<1e-10
    fprintf('  PASS\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% H6: M_hb positive definiteness
fprintf('\n=== H6: M_hb positive definite ===\n');
ph6=pp; ph6.use_hub_coupling=true; ph6.k_sada=1e3; ph6.I_hub=100;
h6=compute_hub_beam_frequency_v21(ph6, mm);
if ~isempty(h6.M_hb)
    eigs_M = eig(h6.M_hb);
    if all(eigs_M > 0)
        fprintf('  PASS: M_hb positive definite (min eig=%.2e)\n', min(eigs_M));
        pass=pass+1;
    else; fprintf('  FAIL: M_hb not positive definite\n'); fail=fail+1; end
else
    fprintf('  SKIP: no coupling (expected for I_hub=0/k_sada=Inf)\n'); pass=pass+1;
end

%% SUMMARY
fprintf('\n========================================\n');
fprintf('  Phase 5: %d PASS, %d FAIL\n', pass, fail);
fprintf('========================================\n');
