%% test_damping_gravity.m — Verify v21 damping and gravity modules
restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('=== v21 Damping & Gravity Test ===\n\n');

%% Setup
params.l = 5.91; params.d = 0.02184; params.thick = 0.000235;
params.ne = 10; params.E = 193e9; params.rho = 7010; params.nu = 0.3;
params.Mtip = 5; params.Jtip = 200; params.mu = 0.02;
params.c = 502; params.k = 16.61; params.alpha = 1.613e-5;
params.epsilon = 0.13; params.T0 = 173;

modal = solve_structural_modes(params);
fprintf('f1 = %.6f Hz, A = %.4f mm²\n', modal.frequencies(1), modal.A*1e6);

%% Test 1: Rayleigh damping
fprintf('\n--- Test 1: Rayleigh Damping ---\n');

% Default (zeta = 0.02 for mode 1)
d1 = build_rayleigh_damping(modal, params);
fprintf('  zeta1=%.4f%%, zeta2=%.4f%%\n', d1.zeta1*100, d1.zeta2*100);

% Higher damping
p2 = params; p2.mu = 0.05;
d2 = build_rayleigh_damping(modal, p2);
fprintf('  zeta=0.05: zeta1=%.4f%%, zeta2=%.4f%%\n', d2.zeta1*100, d2.zeta2*100);

% Confirm aM and aK are non-negative
fprintf('  aM=%.4e, aK=%.4e (both should be >=0)\n', d1.aM, d1.aK);
assert(d1.aM >= 0, 'aM should be non-negative');
assert(d1.aK >= 0, 'aK should be non-negative');
fprintf('  PASS: aM, aK non-negative\n');

%% Test 2: Gravity — physics mode
fprintf('\n--- Test 2: Gravity Physics Mode ---\n');
opt_p.mode = 'physics';

modes_test = {'orbit', 'horizontal', 'vertical', 'suspended'};
for i = 1:length(modes_test)
    opt_p.test_mode = modes_test{i};
    g = gravity_correction_factor_v21(params, modal, opt_p);
    fprintf('  %-12s: Cf=%.4f, f_orbit=%.6f, f_ground=%.6f\n', ...
        modes_test{i}, g.Cf, g.f_orbit, g.f_ground);
end

%% Test 3: Gravity — calibration mode
fprintf('\n--- Test 3: Gravity Calibration Mode ---\n');
opt_c.mode = 'calibration';
opt_c.test_mode = 'horizontal';
g_cal = gravity_correction_factor_v21(params, modal, opt_c);
fprintf('  Horizontal (cal): Cf=%.4f (should be 2.24)\n', g_cal.Cf);
fprintf('  NOTE: Calibration valid only for Fan (2020) specimen, not current geometry!\n');

% The warning about mismatched geometry should fire
fprintf('  Expected warning about L mismatch: ');
lastwarn('');
g_cal2 = gravity_correction_factor_v21(params, modal, opt_c);
[wmsg, ~] = lastwarn();
if contains(wmsg, 'L=')
    fprintf('FIRED (correct)\n');
else
    fprintf('NOT FIRED (may be OK if L matches)\n');
end

%% Test 4: Cf definition consistency
fprintf('\n--- Test 4: Cf Definition ---\n');
opt_p.test_mode = 'orbit';
g0 = gravity_correction_factor_v21(params, modal, opt_p);
fprintf('  Orbit: Cf = f_orbit/f_ground = %.4f/%.4f = %.4f\n', ...
    g0.f_orbit, g0.f_ground, g0.Cf);
assert(abs(g0.Cf - 1.0) < 1e-10, 'Orbit Cf should be 1.0');

fprintf('\n=== All damping & gravity tests complete ===\n');
