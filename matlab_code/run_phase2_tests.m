%% Phase 2: Modal + Boley combined tests
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');

pass = 0; fail = 0;

%% === TEST 1: No-tip-mass cantilever vs theory ===
fprintf('=== T1: Cantilever theory ===\n');
pp = struct(); pp.l=5.91; pp.d=0.02184; pp.thick=0.000235; pp.ne=10;
pp.E=193e9; pp.rho=7010; pp.nu=0.3; pp.Mtip=0; pp.Jtip=0;
[pp, ~] = validate_and_complete_params_v21(pp);
mm = solve_structural_modes(pp);
f1_fem = mm.frequencies(1);
lambda1 = 1.87510406871196;
f1_theory = lambda1^2/(2*pi) * sqrt(pp.E*mm.Iy/(pp.rho*mm.A*pp.l^4));
err = abs(f1_fem-f1_theory)/f1_theory*100;
fprintf('  f1_FEM=%.6f Hz, f1_theory=%.6f Hz, err=%.4f%%\n', f1_fem, f1_theory, err);
if err < 1.0; fprintf('  PASS\n'); pass=pass+1; else; fprintf('  FAIL\n'); fail=fail+1; end

%% TEST 2: Tip mass reduces frequency
fprintf('\n=== T2: Tip mass effect ===\n');
pp2 = pp; pp2.Mtip=5; pp2.Jtip=200;
[pp2, ~] = validate_and_complete_params_v21(pp2);
mm2 = solve_structural_modes(pp2);
f1_tip = mm2.frequencies(1);
fprintf('  No tip: %.6f Hz, With tip: %.6f Hz\n', f1_fem, f1_tip);
if f1_tip < f1_fem; fprintf('  PASS\n'); pass=pass+1; else; fprintf('  FAIL\n'); fail=fail+1; end

%% TEST 3: Mesh convergence
fprintf('\n=== T3: Mesh convergence ===\n');
pp3 = pp; pp3.Mtip=5; pp3.Jtip=200;
[pp3, ~] = validate_and_complete_params_v21(pp3);
f1_prev = 0; all_decreasing = true;
for ne = [5, 10, 20, 40]
    opt.ne = ne;
    mm3 = solve_structural_modes(pp3, opt);
    f1 = mm3.frequencies(1);
    if f1_prev > 0
        e = abs(f1-f1_prev)/f1_prev*100;
        fprintf('  ne=%2d: f1=%.8f Hz, |delta|=%.4f%%, residual=%.1e\n', ne, f1, e, mm3.residuals(1));
        if e > abs(f1-f1_old)/f1_old*100 && f1_prev > 0
            all_decreasing = false;
        end
    else
        fprintf('  ne=%2d: f1=%.8f Hz, residual=%.1e\n', ne, f1, mm3.residuals(1));
    end
    f1_old = f1_prev; f1_prev = f1;
end
err_ref = abs(f1_prev-f1_fem)/f1_fem*100;
fprintf('  ne=10 vs ne=40 error: %.6f%%\n', err_ref);
if err_ref < 1.0; fprintf('  PASS\n'); pass=pass+1; else; fprintf('  FAIL\n'); fail=fail+1; end

%% TEST 4: Boley tau_r=0 limit
fprintf('\n=== T4: Boley tau_r->0 ===\n');
pp4 = pp3; pp4.c=502; pp4.k=16.61; pp4.alpha=1.613e-5; pp4.epsilon=0.13; pp4.T0=173;
pp4.heat_flux_max=1372; pp4.heat_flux_mode='constant'; pp4.vsun=[-1;0;sqrt(3)];
pp4.material_name='User'; pp4.use_temp_dependent=false;
pp4.heat_flux_rise_time=100; pp4.heat_flux_start_time=0;
[pp4, ~] = validate_and_complete_params_v21(pp4);
mm4 = solve_structural_modes(pp4);
bb0 = evaluate_boley(pp4, mm4);
pp4z = pp4; pp4z.heat_flux_rise_time = 1e-6;
bbz = evaluate_boley(pp4z, mm4);
fprintf('  B_cla=%.3f, B_eff(tau_r=0)=%.3f\n', bbz.B_classical, bbz.B_effective_analytical);
if abs(bbz.B_effective_analytical - bbz.B_classical) < 0.1
    fprintf('  PASS\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% TEST 5: Boley monotonic
fprintf('\n=== T5: Boley monotonicity ===\n');
tau_list = [1, 5, 10, 50, 100, 500, 2000];
Bv = zeros(size(tau_list)); Dv = zeros(size(tau_list));
for i = 1:length(tau_list)
    qq = pp4; qq.heat_flux_rise_time = tau_list(i);
    bb = evaluate_boley(qq, mm4);
    Bv(i) = bb.B_effective_analytical; Dv(i) = bb.DAF_theory_analytical;
end
fprintf('  tau_r=[%s]\n', strjoin(cellstr(num2str(tau_list')'), ' '));
fprintf('  B_eff=[%s]\n', strjoin(cellstr(num2str(round(Bv,1)')'), ' '));
if all(diff(Bv) > 0); fprintf('  PASS: B_eff monotonic\n'); pass=pass+1; else; fprintf('  FAIL\n'); fail=fail+1; end
if all(diff(Dv) < 0); fprintf('  PASS: DAF decreasing\n'); pass=pass+1; else; fprintf('  FAIL\n'); fail=fail+1; end

%% SUMMARY
fprintf('\n========================================\n');
fprintf('  Phase 2: %d PASS, %d FAIL\n', pass, fail);
fprintf('========================================\n');
