%% test_04: Boley parameter limits and consistency
restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
fprintf('=== Test 04: Boley limits ===\n\n');

p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.E=193e9; p.rho=7010; p.nu=0.3; p.Mtip=5; p.Jtip=200;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.heat_flux_start_time=0;
p.heat_flux_mode='constant'; p.vsun=[-1;0;sqrt(3)];
p.material_name='User'; p.use_temp_dependent=false;
p = validate_and_complete_params_v21(p);
m = solve_structural_modes(p);
b0 = evaluate_boley(p, m);

%% 1. tau_r=0 → B_eff should equal B_classical
fprintf('Test 4a: tau_r=0 limit...\n');
p1 = p; p1.heat_flux_rise_time = 1e-6; % near-zero
b1 = evaluate_boley(p1, m);
fprintf('  B_classical=%.3f, B_eff_RSS=%.3f\n', b1.B_classical, b1.B_effective_analytical);
if abs(b1.B_effective_analytical - b1.B_classical) < 0.01
    fprintf('  PASS: B_eff ≈ B_cla when tau_r→0\n');
else
    fprintf('  FAIL: B_eff != B_cla\n');
end

%% 2. tau_r increases → B_eff_RSS monotonically increases
fprintf('\nTest 4b: Monotonic B_eff with tau_r...\n');
tau_vals = [1, 5, 10, 50, 100, 500, 2000];
B_eff_vals = zeros(size(tau_vals));
DAF_vals = zeros(size(tau_vals));
for i = 1:length(tau_vals)
    p2 = p; p2.heat_flux_rise_time = tau_vals(i);
    b2 = evaluate_boley(p2, m);
    B_eff_vals(i) = b2.B_effective_analytical;
    DAF_vals(i) = b2.DAF_theory_analytical;
    fprintf('  tau_r=%5d: B_eff=%8.2f, DAF=%.4f\n', tau_vals(i), B_eff_vals(i), DAF_vals(i));
end
if all(diff(B_eff_vals) > 0)
    fprintf('  PASS: B_eff strictly increases with tau_r\n');
else
    fprintf('  FAIL: B_eff not monotonic\n');
end
if all(diff(DAF_vals) < 0)
    fprintf('  PASS: DAF strictly decreases with B (as theory predicts)\n');
else
    fprintf('  FAIL: DAF not monotonic\n');
end

%% 3. DAF → 1 as B → inf
fprintf('\nTest 4c: DAF→1 limit...\n');
fprintf('  DAF(B=%.0f)=%.6f (should approach 1.0)\n', B_eff_vals(end), DAF_vals(end));
if DAF_vals(end) < 1.01
    fprintf('  PASS: DAF→1 for large B\n');
end

%% 4. B=1 is transition reference, NOT flutter threshold
fprintf('\nTest 4d: B=1 semantics...\n');
% For B=1: DAF = 1+1/sqrt(2) ≈ 1.707
fprintf('  B=1 gives DAF=1+1/sqrt(2)=%.4f\n', 1+1/sqrt(2));
fprintf('  B=1: transition reference between strong-dynamic and transitional.\n');
fprintf('  B=1 is NOT a thermal flutter threshold.\n');
fprintf('  PASS (documentation check)\n');

%% 5. Output field completeness
fprintf('\nTest 4e: Output fields...\n');
required = {'B_classical','B_effective_analytical','B_effective_fem',...
    'DAF_theory_classical','DAF_theory_analytical','DAF_fem_extracted',...
    'tau_th_classical','tau_eff_analytical','tau_eff_fem','response_type'};
for i = 1:length(required)
    if isfield(b0, required{i})
        fprintf('  OK: %s\n', required{i});
    else
        fprintf('  MISSING: %s\n', required{i});
    end
end

fprintf('\n=== Boley tests complete ===\n');
