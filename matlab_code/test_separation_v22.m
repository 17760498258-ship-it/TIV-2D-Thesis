%% test_separation_v22.m — Unit tests for compute_separation_metrics v22
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
pass = 0; fail = 0;

%% T1: Pure quasi-static constant
fprintf('=== T1: Pure quasi-static ===\n');
t = (0:0.1:100)'; u_qs = 0.2 * ones(size(t)); u_dyn = zeros(size(t));
u_total = u_qs + u_dyn;
opts.f1 = 1.0;
s = compute_separation_metrics(u_total, u_qs, t, NaN, opts);
fprintf('  RMS_static=%.6e, RMS_dynamic=%.6e, valid=%d\n', s.transient.RMS_static, s.transient.RMS_dynamic, s.transient.metric_valid);
fprintf('  static_fraction=%.4f, dynamic_fraction=%.4f\n', s.transient.disp_sq_static_fraction, s.transient.disp_sq_dynamic_fraction);
if abs(s.transient.disp_sq_static_fraction - 1.0) < 0.01 && s.transient.RMS_dynamic < 1e-10
    fprintf('  PASS\n'); pass = pass + 1;
else; fprintf('  FAIL\n'); fail = fail + 1; end

%% T2: Pure dynamic sine (zero static)
fprintf('\n=== T2: Pure dynamic ===\n');
u_qs2 = zeros(size(t)); u_dyn2 = 0.01 * sin(2*pi*0.5*t);
u_total2 = u_qs2 + u_dyn2;
s2 = compute_separation_metrics(u_total2, u_qs2, t, NaN, opts);
fprintf('  RMS_ratio=%.4f, ratio_valid=%d, DAF_extracted=%.4f, daf_valid=%d\n', ...
    s2.transient.RMS_ratio, s2.transient.ratio_valid, s2.transient.DAF_extracted, s2.transient.daf_valid);
if isnan(s2.transient.RMS_ratio) && ~s2.transient.ratio_valid
    fprintf('  PASS: NaN for zero-static (not Inf, not 0)\n'); pass = pass + 1;
else; fprintf('  FAIL\n'); fail = fail + 1; end

%% T3: Small dynamic on large static
fprintf('\n=== T3: Small dynamic on large static ===\n');
u_qs3 = 0.2 * ones(size(t)); u_dyn3 = 0.002 * sin(2*pi*0.5*t);
u_total3 = u_qs3 + u_dyn3;
s3 = compute_separation_metrics(u_total3, u_qs3, t, NaN, opts);
fprintf('  RMS_static=%.6f, RMS_dynamic=%.6f\n', s3.transient.RMS_static, s3.transient.RMS_dynamic);
fprintf('  dynamic_fraction=%.6f (should be ~0.0001)\n', s3.transient.disp_sq_dynamic_fraction);
fprintf('  energy_dynamic=%.6f%% (backward compat)\n', s3.energy_dynamic);
if s3.energy_dynamic > 0.001 && s3.energy_dynamic < 1.0
    fprintf('  PASS: small but non-zero dynamic share\n'); pass = pass + 1;
else; fprintf('  FAIL: dynamic share = %.6f%%\n', s3.energy_dynamic); fail = fail + 1; end

%% T4: Verify transient > steady for decaying vibration
fprintf('\n=== T4: Decaying vibration (transient > steady) ===\n');
t4 = (0:0.05:200)';
u_qs4 = 0.01 * (1 - exp(-t4/30));
u_dyn4 = 0.005 * sin(2*pi*0.3*t4) .* exp(-t4/50);
u_total4 = u_qs4 + u_dyn4;
opts4 = opts; opts4.f1 = 0.3; opts4.heat_flux_start_time = 0; opts4.heat_flux_rise_time = 10;
s4 = compute_separation_metrics(u_total4, u_qs4, t4, NaN, opts4);
fprintf('  Transient dynamic RMS=%.6e, Steady dynamic RMS=%.6e\n', ...
    s4.transient.RMS_dynamic, s4.steady.RMS_dynamic);
fprintf('  Transient dyn fraction=%.6f, Steady dyn fraction=%.6f\n', ...
    s4.transient.disp_sq_dynamic_fraction, s4.steady.disp_sq_dynamic_fraction);
if s4.transient.RMS_dynamic > s4.steady.RMS_dynamic
    fprintf('  PASS: transient > steady\n'); pass = pass + 1;
else; fprintf('  FAIL\n'); fail = fail + 1; end

%% T5: NaN handling — insufficient data
fprintf('\n=== T5: Insufficient data ===\n');
t5 = (1:5)'; u5 = ones(5,1);
try
    s5 = compute_separation_metrics(u5, u5*0.5, t5, NaN);
    fprintf('  FAIL: should have errored\n'); fail = fail + 1;
catch ME
    if contains(ME.message, 'samples')
        fprintf('  PASS: correctly errors on insufficient data\n'); pass = pass + 1;
    else; fprintf('  FAIL: wrong error: %s\n', ME.message); fail = fail + 1; end
end

%% T6: energy_ fields never 0/100 when invalid
fprintf('\n=== T6: energy_ fields when invalid ===\n');
% Re-use T2 result (zero static)
fprintf('  energy_static=%.4f, energy_dynamic=%.4f\n', s2.energy_static, s2.energy_dynamic);
if isnan(s2.energy_static) && isnan(s2.energy_dynamic)
    fprintf('  PASS: NaN when invalid (not 0/100)\n'); pass = pass + 1;
else; fprintf('  FAIL: should be NaN\n'); fail = fail + 1; end

%% T7: Check version field
fprintf('\n=== T7: Version field ===\n');
fprintf('  version = %s\n', s.version);
if contains(s.version, 'v22')
    fprintf('  PASS\n'); pass = pass + 1;
else; fprintf('  FAIL\n'); fail = fail + 1; end

%% SUMMARY
fprintf('\n========================================\n');
fprintf('  Separation Tests: %d PASS, %d FAIL\n', pass, fail);
fprintf('========================================\n');
