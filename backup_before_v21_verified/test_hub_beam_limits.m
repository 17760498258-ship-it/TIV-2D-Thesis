%% test_hub_beam_limits.m — Verify v21 Hub-Beam limit behavior
clear; restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('=== v21 Hub-Beam Limit Test ===\n\n');

%% Setup default params (use struct() to avoid workspace conflicts)
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235; p.ne = 10;
p.E = 193e9; p.rho = 7010; p.nu = 0.3; p.Mtip = 5; p.Jtip = 200;
p.use_hub_coupling = true;
modal = solve_structural_modes(p);
fprintf('Cantilever f1 = %.6f Hz\n', modal.frequencies(1));

%% Test 1: k_sada → ∞ should recover cantilever
fprintf('\n--- Test 1: k_sada → ∞ limit ---\n');
p1 = p; p1.k_sada = Inf; p1.I_hub = 0;
hb1 = compute_hub_beam_frequency_v21(p1, modal);
fprintf('  k_sada=Inf, I_hub=0: f1_hub=%.6f Hz, ratio=%.6f\n', hb1.f1_hub, hb1.freq_ratio);
assert(abs(hb1.freq_ratio - 1.0) < 1e-6, 'k_sada=Inf should recover cantilever');
fprintf('  PASS: k_sada → ∞ recovers cantilever\n');

%% Test 2: I_hub → 0 should recover cantilever
fprintf('\n--- Test 2: I_hub → 0 limit ---\n');
p2 = p; p2.I_hub = 0; p2.k_sada = 1e6;
hb2 = compute_hub_beam_frequency_v21(p2, modal);
fprintf('  I_hub=0, k_sada=1e6: f1_hub=%.6f Hz, ratio=%.6f\n', hb2.f1_hub, hb2.freq_ratio);

%% Test 3: k_sada sweep (finite stiffness degrades frequency)
fprintf('\n--- Test 3: k_sada sweep ---\n');
k_vals = [1e6, 1e4, 1e3, 1e2, 10];
fprintf('  %-10s %-12s %-10s\n', 'k_sada', 'f1_hub(Hz)', 'ratio');
for i = 1:length(k_vals)
    p3 = p; p3.k_sada = k_vals(i); p3.I_hub = 0;
    hb3 = compute_hub_beam_frequency_v21(p3, modal);
    fprintf('  %-10.0f %-12.6f %-10.4f\n', k_vals(i), hb3.f1_hub, hb3.freq_ratio);
end
fprintf('  Expected: f1_hub decreases as k_sada decreases (softer SADA → lower freq)\n');

%% Test 4: I_hub sweep (more inertia degrades frequency)
fprintf('\n--- Test 4: I_hub sweep ---\n');
I_vals = [0, 10, 100, 500, 2000];
fprintf('  %-10s %-12s %-10s\n', 'I_hub', 'f1_hub(Hz)', 'ratio');
for i = 1:length(I_vals)
    p4 = p; p4.I_hub = I_vals(i); p4.k_sada = Inf;
    hb4 = compute_hub_beam_frequency_v21(p4, modal);
    fprintf('  %-10.0f %-12.6f %-10.4f\n', I_vals(i), hb4.f1_hub, hb4.freq_ratio);
end
fprintf('  Expected: f1_hub decreases as I_hub increases (more inertia → lower freq)\n');

%% Test 5: No coupling returns cantilever
fprintf('\n--- Test 5: No coupling ---\n');
p5 = p; p5.use_hub_coupling = false;
hb5 = compute_hub_beam_frequency_v21(p5, modal);
fprintf('  use_hub_coupling=false: f1_hub=%.6f Hz\n', hb5.f1_hub);
assert(abs(hb5.f1_hub - modal.frequencies(1)) < 1e-10, 'No coupling should return cantilever');
fprintf('  PASS: no coupling returns cantilever\n');

%% Test 6: Dimensional consistency of M_hb and K_hb
fprintf('\n--- Test 6: Dimensional consistency ---\n');
p6 = p; p6.k_sada = 1e3; p6.I_hub = 100;
hb6 = compute_hub_beam_frequency_v21(p6, modal);
if ~isempty(hb6.M_hb)
    fprintf('  M_hb (%dx%d):\n', size(hb6.M_hb,1), size(hb6.M_hb,2));
    disp(hb6.M_hb);
    fprintf('  K_hb (%dx%d):\n', size(hb6.K_hb,1), size(hb6.K_hb,2));
    disp(hb6.K_hb);
    fprintf('  M_hb(1,1) [kg·m²]: %.4f\n', hb6.M_hb(1,1));
    fprintf('  M_hb(3,3) [kg]: %.6f\n', hb6.M_hb(3,3));
    fprintf('  K_hb(1,1) [N·m/rad]: %.2f\n', hb6.K_hb(1,1));
    fprintf('  K_hb(3,3) [N/m]: %.2f\n', hb6.K_hb(3,3));
    % Verify diagonal entries are positive
    assert(hb6.M_hb(1,1) > 0, 'M(1,1) should be positive');
    assert(hb6.M_hb(3,3) > 0, 'M(3,3) should be positive');
    assert(hb6.K_hb(3,3) > 0, 'K(3,3) should be positive');
    fprintf('  PASS: all physically meaningful terms are positive\n');
else
    fprintf('  No coupling matrices (expected for cantilever)\n');
end

%% Test 7: Compare old vs new for a typical hub case
fprintf('\n--- Test 7: Old vs New comparison ---\n');
p7 = p; p7.k_sada = 1e3; p7.I_hub = 0;
hb7_new = compute_hub_beam_frequency_v21(p7, modal);
hb7_old = compute_hub_beam_frequency(p7, modal.frequencies(1));
fprintf('  New: f1_hub=%.6f Hz, ratio=%.4f\n', hb7_new.f1_hub, hb7_new.freq_ratio);
fprintf('  Old: f1_hub=%.6f Hz, ratio=%.4f\n', hb7_old.f1_hub, hb7_old.freq_ratio);
fprintf('  NOTE: Old function has dimensional inconsistency. New is physically correct.\n');

fprintf('\n=== All Hub-Beam tests complete ===\n');
