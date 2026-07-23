%% test_01 modal: Cantilever without tip mass — theory comparison
% Theory: f1 = (1.875104^2)/(2*pi) * sqrt(E*Iy/(rho*A*L^4))
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
fprintf('=== Test 01: No-tip-mass cantilever vs theory ===\n');

params = struct(); params.l=5.91; params.d=0.02184; params.thick=0.000235; params.ne=10;
p.E=193e9; p.rho=7010; p.nu=0.3; p.Mtip=0; p.Jtip=0;
p = validate_and_complete_params_v21(p);

m = solve_structural_modes(p);
f1_fem = m.frequencies(1);

% Theory (Euler-Bernoulli cantilever, no tip mass)
lambda1 = 1.87510406871196;
f1_theory = lambda1^2/(2*pi) * sqrt(p.E*m.Iy/(p.rho*m.A*p.l^4));

err_pct = abs(f1_fem - f1_theory)/f1_theory*100;
fprintf('f1_FEM    = %.6f Hz\n', f1_fem);
fprintf('f1_theory = %.6f Hz\n', f1_theory);
fprintf('Error     = %.4f%%\n', err_pct);

if err_pct < 1.0
    fprintf('PASS: error %.4f%% < 1%%\n', err_pct);
else
    fprintf('FAIL: error %.4f%% >= 1%%\n', err_pct);
end

%% Test 01b: With tip mass + inertia
p2 = p; p2.Mtip = 5; p2.Jtip = 200;
p2 = validate_and_complete_params_v21(p2);
m2 = solve_structural_modes(p2);
f1_tip = m2.frequencies(1);
fprintf('\nWith Mtip=5kg, Jtip=200kg.m2: f1=%.6f Hz (should be < %.6f Hz)\n', f1_tip, f1_fem);
if f1_tip < f1_fem
    fprintf('PASS: Tip mass correctly reduces frequency\n');
else
    fprintf('FAIL: Tip mass did not reduce frequency\n');
end

%% Test 01c: Jtip sensitivity
fprintf('\nJtip sensitivity:\n');
for Jt = [0, 50, 200, 500, 2000]
    p3 = p; p3.Mtip = 5; p3.Jtip = Jt;
    p3 = validate_and_complete_params_v21(p3);
    m3 = solve_structural_modes(p3);
    fprintf('  Jtip=%5d: f1=%.6f Hz\n', Jt, m3.frequencies(1));
end
fprintf('Expect: f1 decreases as Jtip increases (more rotary inertia)\n');
