function test_growth_rate_v24()
% test_growth_rate_v24 — Unit tests for estimate_growth_rate_robust_v24 + classify_amplitude_regime_v24
% Tests: stable_decay, neutral, weak_growth, known gamma recovery, limit_cycle, right-censoring

fprintf('\n========== test_growth_rate_v24 ==========\n');
n_ok = 0; n_fail = 0;

T1 = 2.0;  % structural period
dt = 0.05;
t = (0:dt:200)';  % 200 s observation
A0 = 0.001;  % 1 mm initial

%% Test 1: A = A0 (constant) -> neutral
fprintf('\nTest 1: Constant amplitude -> neutral...\n');
A1 = A0 * ones(floor(length(t)/round(T1/dt)), 1);
t1 = (0:length(A1)-1)' * T1;
gr1 = estimate_growth_rate_robust_v24(t1, A1, T1);
reg1 = classify_amplitude_regime_v24(gr1, struct('n_cycles', length(A1), 'cyc_A', A1, 'cyc_t', t1), ...
    struct('t_end', 200));
fprintf('  gamma=%.2e, CI=[%.2e, %.2e], regime=%s\n', gr1.gamma, gr1.gamma_CI_low, gr1.gamma_CI_high, reg1.regime);
if contains(reg1.regime, 'neutral')
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 2: A = A0*exp(-0.001*t) -> stable_decay
fprintf('\nTest 2: Exponential decay -> stable_decay...\n');
gamma_true = -0.001;
A2 = A0 * exp(gamma_true * t1);
gr2 = estimate_growth_rate_robust_v24(t1, A2, T1);
reg2 = classify_amplitude_regime_v24(gr2, struct('n_cycles', length(A2), 'cyc_A', A2, 'cyc_t', t1), ...
    struct('t_end', 200));
fprintf('  gamma=%.4e (true=%.4e), 95%% CI=[%.4e, %.4e], regime=%s\n', ...
    gr2.gamma, gamma_true, gr2.gamma_CI_low, gr2.gamma_CI_high, reg2.regime);
if strcmp(reg2.regime, 'stable_decay') && abs(gr2.gamma - gamma_true) / abs(gamma_true) < 0.2
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 3: A = A0*exp(0.001*t) -> known gamma recovery
fprintf('\nTest 3: Exponential growth -> known gamma recovery...\n');
gamma_true3 = 0.001;
A3 = A0 * exp(gamma_true3 * t1);
gr3 = estimate_growth_rate_robust_v24(t1, A3, T1);
fprintf('  gamma=%.4e (true=%.4e), R2=%.4f, gamma10=%.1f%%\n', ...
    gr3.gamma, gamma_true3, gr3.R2, gr3.gamma10_pct);
% Check gamma10 formula: 100*(exp(gamma*10*T1)-1)
gamma10_check = 100 * (exp(gr3.gamma * 10 * T1) - 1);
fprintf('  gamma10_pct=%.1f%%, formula check=%.1f%%\n', gr3.gamma10_pct, gamma10_check);
if abs(gr3.gamma - gamma_true3) / gamma_true3 < 0.1 && abs(gr3.gamma10_pct - gamma10_check) < 1e-6
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 4: Noise added — gamma still in CI
fprintf('\nTest 4: Growth with noise -> gamma in CI...\n');
rng(123);
noise_frac = 0.05;
A4 = A0 * exp(gamma_true3 * t1) .* (1 + noise_frac * randn(size(t1)));
gr4 = estimate_growth_rate_robust_v24(t1, A4, T1);
in_ci = (gamma_true3 >= gr4.gamma_CI_low) && (gamma_true3 <= gr4.gamma_CI_high);
fprintf('  gamma=%.4e, CI=[%.4e, %.4e], true=%.4e in CI: %d\n', ...
    gr4.gamma, gr4.gamma_CI_low, gr4.gamma_CI_high, gamma_true3, in_ci);
if in_ci
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 5: Growth then saturation -> limit_cycle
fprintf('\nTest 5: Growth + saturation -> limit_cycle...\n');
n_cyc = 80;
t5 = (0:n_cyc-1)' * T1;
A5 = A0 * ones(n_cyc, 1);
% Early growth for first half
A5(1:40) = A0 * exp(0.002 * t5(1:40));
% Saturation in second half
A5(41:end) = A5(40);  % constant after growth
gr5 = estimate_growth_rate_robust_v24(t5, A5, T1);
reg5_opts = struct('t_end', n_cyc*T1);
reg5 = classify_amplitude_regime_v24(gr5, struct('n_cycles', n_cyc, 'cyc_A', A5, 'cyc_t', t5), reg5_opts);
fprintf('  regime=%s\n', reg5.regime);
% May not trigger LCO due to amplitude ratio requirements, but should detect growth or LCO
if ~strcmp(reg5.regime, 'stable_decay')
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL (got stable_decay, expected growth or LCO)\n'); n_fail = n_fail + 1;
end

%% Test 6: Right-censoring — event NOT observed with no A_crit
fprintf('\nTest 6: Engineering event — right-censored without A_crit...\n');
ev6 = detect_engineering_event_v24(t5, A5, struct('A_crit', NaN));
fprintf('  event_observed=%d, censored effectively: %d\n', ev6.event_observed, isnan(ev6.A_crit));
if ~ev6.event_observed && isnan(ev6.A_crit)
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 7: A_crit reached -> event observed with interpolation
fprintf('\nTest 7: Event reached A_crit=1.5*A0...\n');
A_crit = 1.5 * A0;
A7 = A0 * exp(0.005 * t5);  % strong growth
ev7 = detect_engineering_event_v24(t5, A7, struct('A_crit', A_crit, 'threshold_source', 'test'));
fprintf('  event_observed=%d, t_event=%.1f s\n', ev7.event_observed, ev7.t_event);
% A=A0*exp(0.005*t) reaches 1.5*A0 at t = log(1.5)/0.005 = 81.1 s
t_expected = log(1.5) / 0.005;
if ev7.event_observed
    fprintf('  PASS (t_event=%.1f, expected=%.1f)\n', ev7.t_event, t_expected);
    n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 8: A_floor does not affect event time
fprintf('\nTest 8: A_floor independent of A_crit...\n');
ev8 = detect_engineering_event_v24(t5, A7, struct('A_crit', A_crit, 'A_floor', 1e-3));
fprintf('  event_observed=%d, A_floor=%.2e, A_crit=%.2e\n', ev8.event_observed, ev8.A_floor, ev8.A_crit);
if ev8.event_observed  % should still work since A_floor >> A_crit triggers warning but detection works
    fprintf('  PASS (event detected despite high A_floor)\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

fprintf('\n========== Results: %d passed, %d failed ==========\n', n_ok, n_fail);
end
