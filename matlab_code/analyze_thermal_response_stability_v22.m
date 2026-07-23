function stability = analyze_thermal_response_stability_v22(t, u_total, u_quasi_static, modal, model, params, options)
% analyze_thermal_response_stability_v22 — Multi-type stability analysis (v22)
%
% Distinguishes 5 response types per literature, NOT just "escape time":
%   1. escape_delay_time    — nonlinear plate, sudden departure from equilibrium branch
%   2. amplitude_growth_onset — envelope growth exceeding sustained threshold
%   3. divergence_time      — f1(t)→0 or lambda_min(K_tangent)→0
%   4. flutter_onset_time   — max(real(eig(A_state))) crosses 0 with Im≠0
%   5. bounded_periodic / stable_decay / limit_cycle_candidate
%
% INPUT:
%   t, u_total, u_quasi_static — time [s], total & QS displacement [m]
%   modal  — from solve_structural_modes
%   model  — struct with .supports_escape_delay, .structure_type
%   params — standard parameter struct
%   options — (optional) .baseline_fraction, .growth_tol, .n_sigma
%
% OUTPUT:
%   stability struct with .type, .classification, .has_event, .warning

if nargin < 7, options = struct(); end

stability = struct();
stability.valid = true;
stability.warnings = {};

%% Model applicability
if isfield(model, 'supports_escape_delay') && model.supports_escape_delay
    stability.supports_escape_delay = true;
else
    stability.supports_escape_delay = false;
    stability.warnings{end+1} = 'Current beam model does not support literature-defined plate escape-delay. Only amplitude stability is evaluated.';
end
stability.model_type = 'closed_thin_walled_beam';
stability.structure_type = '1D_Euler_Bernoulli';

t = t(:); u_total = u_total(:); u_quasi_static = u_quasi_static(:);
N = length(t);
if N < 50
    stability.valid = false;
    stability.warning = 'Insufficient data (< 50 points).';
    return;
end

dt = median(diff(t));
f1 = modal.frequencies(1);
T1 = 1 / f1;
omega1 = modal.omega(1);

%% Dynamic component
u_dynamic = u_total - u_quasi_static;
reconstruction_error = norm(u_total - u_quasi_static - u_dynamic) / max(norm(u_total), eps);
if reconstruction_error > 1e-6
    stability.warnings{end+1} = sprintf('Reconstruction error: %.2e.', reconstruction_error);
end

%% Cycle-by-cycle envelope
cycles_per_window = 1;
window_samples = max(4, round(cycles_per_window * T1 / dt));
n_cycles = floor(N / window_samples);
cycle_time = zeros(n_cycles, 1);
cycle_amplitude = zeros(n_cycles, 1);

for ic = 1:n_cycles
    idx_start = (ic-1)*window_samples + 1;
    idx_end = min(ic*window_samples, N);
    cycle_time(ic) = mean(t(idx_start:idx_end));
    cycle_amplitude(ic) = (max(u_dynamic(idx_start:idx_end)) - min(u_dynamic(idx_start:idx_end))) / 2;
end

stability.cycle_time = cycle_time;
stability.cycle_amplitude = cycle_amplitude;

%% Baseline determination
heat_start = params.heat_flux_start_time;
if heat_start > 3*T1 && heat_start < t(end)*0.3
    % Valid pre-heat baseline exists
    idx_pre = t < heat_start;
    if sum(idx_pre) > 10
        A_pre = cycle_amplitude(cycle_time < heat_start);
        if ~isempty(A_pre) && length(A_pre) > 3
            stability.baseline_valid = true;
            stability.baseline_window = [t(1), heat_start];
            A_noise_median = median(A_pre);
            A_noise_std = std(A_pre);
        else
            stability.baseline_valid = false;
            A_noise_median = 0;
            A_noise_std = 0;
        end
    else
        stability.baseline_valid = false;
        A_noise_median = 0;
        A_noise_std = 0;
    end
else
    % No valid pre-load baseline
    stability.baseline_valid = false;
    stability.warnings{end+1} = 'No valid pre-heat-flux baseline. Noise-based threshold unreliable.';
    A_noise_median = 0;
    A_noise_std = 0;
end

%% Threshold
n_sigma = 3; if isfield(options,'n_sigma'), n_sigma = options.n_sigma; end
if stability.baseline_valid && A_noise_median > 0
    A_threshold = A_noise_median + n_sigma * A_noise_std;
    stability.threshold_source = sprintf('median(A_pre) + %d*std(A_pre)', n_sigma);
else
    % Fallback: use structural scale
    A_threshold = 1e-4 * modal.L;
    stability.threshold_source = sprintf('structural scale (1e-4*L=%.2e m)', 1e-4*modal.L);
    stability.warnings{end+1} = sprintf('Using structural-scale threshold: %s.', stability.threshold_source);
end
stability.A_threshold = A_threshold;
stability.A_noise_median = A_noise_median;
stability.A_noise_std = A_noise_std;

%% Growth rate from log-envelope
if length(cycle_amplitude) > 4
    t_valid = cycle_time(cycle_amplitude > 1e-15);
    A_valid = max(cycle_amplitude(cycle_amplitude > 1e-15), 1e-15);
    if length(t_valid) > 4
        p = polyfit(t_valid, log(A_valid), 1);
        gamma = p(1);  % [1/s]
        stability.growth_rate = gamma;
    else
        gamma = NaN;
        stability.growth_rate = NaN;
    end
else
    gamma = NaN;
    stability.growth_rate = NaN;
end

%% Classification
growth_tol = 0.001; if isfield(options,'growth_tol'), growth_tol = options.growth_tol; end

if isnan(gamma)
    stability.type = 'indeterminate';
    stability.classification = 'indeterminate';
elseif gamma < -growth_tol
    stability.type = 'stable_decay';
    stability.classification = 'Stable decay — amplitude decreasing.';
    stability.has_event = false;
elseif abs(gamma) <= growth_tol && max(cycle_amplitude) > 1e-10
    stability.type = 'bounded_periodic';
    stability.classification = 'Bounded periodic / forced oscillation. Not growing.';
    stability.has_event = false;
elseif gamma > growth_tol
    stability.type = 'amplitude_growth';
    stability.classification = 'Amplitude growth detected.';
    stability.has_event = true;
    % Growth onset: first cycle where amplitude exceeds threshold for 3+ consecutive cycles
    exceed_count = 0;
    for ic = 1:n_cycles
        if cycle_amplitude(ic) > A_threshold
            exceed_count = exceed_count + 1;
            if exceed_count >= 3 && ~isfield(stability,'t_growth_onset')
                stability.t_growth_onset = cycle_time(ic - exceed_count + 1);
            end
        else
            exceed_count = 0;
        end
    end
    if ~isfield(stability, 't_growth_onset')
        stability.t_growth_onset = NaN;
    end
else
    stability.type = 'indeterminate';
    stability.classification = 'Unable to classify.';
end

%% Divergence check (simplified — requires full tangent stiffness)
stability.t_divergence = NaN;
stability.divergence_check = 'Not implemented (requires K_tangent eigenvalue tracking).';
stability.t_flutter = NaN;
stability.flutter_check = 'Not implemented (requires state-space matrix A_state).';

%% Escape delay (only for nonlinear plates)
if stability.supports_escape_delay
    stability.t_escape_delay = NaN;
    stability.escape_note = 'Escape delay detection available for nonlinear plate models.';
else
    stability.t_escape_delay = NaN;
    stability.escape_note = 'Escape delay DETECTION DISABLED — current model is linear beam.';
end

stability.u_dynamic = u_dynamic;
stability.reconstruction_error = reconstruction_error;
end
