function test_cycle_amplitude_v24()
% test_cycle_amplitude_v24 — Unit tests for extract_cycle_amplitude_v24
% Tests 1-4: correct extraction, zero-crossing alignment, Hilbert cross-check, noise robustness

fprintf('\n========== test_cycle_amplitude_v24 ==========\n');
addpath(genpath(fileparts(mfilename('fullpath'))));

dt = 0.05;  % 50 ms time step
T1 = 2.0;   % 2 s period
f1 = 1/T1;
t = (0:dt:100)';
n_ok = 0; n_fail = 0;

%% Test 1: Pure sine wave — exact amplitude recovery
fprintf('\nTest 1: Pure sine wave, A=1 mm...\n');
A_true = 0.001;  % 1 mm
u = A_true * sin(2*pi*f1*t);
cyc = extract_cycle_amplitude_v24(t, u, T1);
A_mean = mean(cyc.cyc_A);
err = abs(A_mean - A_true) / A_true;
fprintf('  cyc_A mean = %.4f mm, true = %.4f mm, err = %.2f%%\n', A_mean*1000, A_true*1000, err*100);
if err < 0.05
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 2: Zero-crossing alignment
fprintf('\nTest 2: Zero-crossing alignment...\n');
n_cycles = cyc.n_cycles;
expected_cycles = floor(100 / T1);
fprintf('  Extracted %d cycles, expected ~%d. Period mean = %.3f s (T1=%.3f)\n', ...
    n_cycles, expected_cycles, mean(cyc.cycle_period), T1);
if abs(mean(cyc.cycle_period) - T1) / T1 < 0.05
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

%% Test 3: Hilbert cross-check
fprintf('\nTest 3: Hilbert vs peak-valley agreement...\n');
if cyc.n_cycles > 5
    diff_max = max(abs(cyc.cyc_A_peak - cyc.cyc_A_hilbert)) / mean(cyc.cyc_A_peak);
    fprintf('  Max envelope diff = %.2f%%\n', diff_max*100);
    if diff_max < 0.10  % 10% tolerance for pure sine
        fprintf('  PASS\n'); n_ok = n_ok + 1;
    else
        fprintf('  FAIL\n'); n_fail = n_fail + 1;
    end
end

%% Test 4: Noise robustness
fprintf('\nTest 4: Signal with 10%% noise...\n');
rng(42);
u_noisy = A_true * sin(2*pi*f1*t) + 0.1*A_true*randn(size(t));
cyc_n = extract_cycle_amplitude_v24(t, u_noisy, T1);
A_mean_n = mean(cyc_n.cyc_A);
err_n = abs(A_mean_n - A_true) / A_true;
fprintf('  Noisy: cyc_A mean = %.4f mm, true = %.4f mm, err = %.2f%%\n', ...
    A_mean_n*1000, A_true*1000, err_n*100);
if err_n < 0.15  % 15% with noise
    fprintf('  PASS\n'); n_ok = n_ok + 1;
else
    fprintf('  FAIL\n'); n_fail = n_fail + 1;
end

fprintf('\n========== Results: %d passed, %d failed ==========\n', n_ok, n_fail);
end
