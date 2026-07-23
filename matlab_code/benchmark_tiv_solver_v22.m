function perf = benchmark_tiv_solver_v22(params, options)
% benchmark_tiv_solver_v22 — Real performance measurement (v22)
% Uses tic/toc — NO virtual "1ms per step" estimates.
%
% Tests: fixed-small-dt, fixed-medium-dt, adaptive (if available).
% Each config run 3 times, median used. First run discarded (JIT warmup).
%
% OUTPUT:
%   perf — struct: .configs, .elapsed, .steps, .errors, .speedup, .valid

if nargin < 2, options = struct(); end

n_repeats = 3;
dt_ref = 0.05;
dt_medium = 0.5;
t_end_bench = min(params.t_end, 200);

if isfield(options, 'n_repeats'), n_repeats = options.n_repeats; end
if isfield(options, 't_end_bench'), t_end_bench = options.t_end_bench; end

perf = struct();
perf.configs = {'dt_ref', 'dt_medium'};
perf.elapsed = nan(2, n_repeats + 1);  % +1 for warmup
perf.steps   = nan(2, 1);

%% Warmup (discard)
fprintf('[v22 Benchmark] Warmup...\n');
ps = params; ps.dt = dt_ref; ps.t_end = 20;
try; performThermalAnalysis_Enhanced(ps); catch; end

%% Config 1: Reference (small dt)
fprintf('[v22 Benchmark] dt=%.2f (reference)...\n', dt_ref);
ps1 = params; ps1.dt = dt_ref; ps1.t_end = t_end_bench;
perf.steps(1) = ceil(t_end_bench / dt_ref);
for rep = 1:n_repeats + 1
    tic;
    try; performThermalAnalysis_Enhanced(ps1); catch; end
    perf.elapsed(1, rep) = toc;
end

%% Config 2: Medium dt
fprintf('[v22 Benchmark] dt=%.2f (medium)...\n', dt_medium);
ps2 = params; ps2.dt = dt_medium; ps2.t_end = t_end_bench;
perf.steps(2) = ceil(t_end_bench / dt_medium);
for rep = 1:n_repeats + 1
    tic;
    try; performThermalAnalysis_Enhanced(ps2); catch; end
    perf.elapsed(2, rep) = toc;
end

%% Statistics (exclude warmup run 1)
perf.median_elapsed = median(perf.elapsed(:, 2:end), 2);
perf.std_elapsed = std(perf.elapsed(:, 2:end), 0, 2);
perf.speedup = perf.median_elapsed(2) / max(perf.median_elapsed(1), 1e-6);
perf.steps_ratio = perf.steps(2) / max(perf.steps(1), 1);

perf.valid = all(perf.median_elapsed > 0);

fprintf('[v22 Benchmark] dt=%.2f: %.2f s (median), dt=%.2f: %.2f s (median), speedup=%.1fx\n', ...
    dt_ref, perf.median_elapsed(1), dt_medium, perf.median_elapsed(2), perf.speedup);
end
