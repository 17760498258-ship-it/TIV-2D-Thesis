function decomp = decompose_displacement_v25_1(t, u, thermal_state, options)
%DECOMPOSE_DISPLACEMENT_V25_1 Unified static/dynamic displacement decomposition.
%
% All modules (Boley, separation metrics, sensitivity, three-zone, four-model)
% MUST use this function to separate total displacement into quasi-static and
% dynamic components.
%
% Principle: total displacement = quasi-static component + dynamic component
%
% The quasi-static component is the displacement the structure would have if
% it responded infinitely slowly to the thermal load (inertia-free).
% The dynamic component is the oscillatory overshoot around the quasi-static path.
%
% Inputs:
%   t             - time vector (s)
%   u             - displacement matrix (n_dof × n_time)
%   thermal_state - struct with thermal solution (from performThermalAnalysis_Enhanced)
%   options       - optional struct:
%       .method           - 'thermal_tracking' (default) | 'lowpass' | 'window_average'
%       .tip_dof_index    - index of tip displacement DOF (default: end-3)
%       .separation_window - window for static final value (fraction, default 0.9-1.0)
%       .lowpass_cutoff   - cutoff frequency ratio for lowpass method (default 0.1)
%
% Output:
%   decomp - struct with fields:
%       .total            - total tip displacement history (m)
%       .quasi_static     - quasi-static component (m)
%       .dynamic          - dynamic component = total - quasi_static (m)
%       .dynamic_envelope - envelope of dynamic component (m)
%       .static_final     - final quasi-static value (m)
%       .dynamic_peak     - peak dynamic amplitude (m)
%       .daf              - DAF = max(|total|)/|static_final|
%       .method           - method used
%       .valid            - validity flag
%       .status           - 'VALID' | 'APPROXIMATE' | 'UNVERIFIED'
%       .reason           - explanation

if nargin < 4, options = struct(); end

decomp = struct();
decomp.total = [];
decomp.quasi_static = [];
decomp.dynamic = [];
decomp.dynamic_envelope = [];
decomp.static_final = NaN;
decomp.dynamic_peak = NaN;
decomp.daf = NaN;
decomp.method = 'thermal_tracking';
decomp.valid = true;
decomp.status = 'VALID';
decomp.reason = '';

% Validate inputs
if nargin < 3 || isempty(thermal_state)
    thermal_state = struct();
end

if isempty(t) || isempty(u)
    decomp.valid = false;
    decomp.status = 'INVALID';
    decomp.reason = 'Empty time or displacement input.';
    return;
end

t = t(:);
if size(u, 2) ~= length(t) && size(u, 1) == length(t)
    u = u.';
end
if size(u, 2) ~= length(t)
    decomp.valid = false;
    decomp.status = 'INVALID';
    decomp.reason = sprintf('Displacement time dimension mismatch: u(%dx%d) vs t(%dx1).', size(u, 1), size(u, 2), length(t));
    return;
end

% Extract tip displacement
tip_dof = size(u, 1) - 3;
if isfield(options, 'tip_dof_index')
    tip_dof = options.tip_dof_index;
end
if tip_dof < 1 || tip_dof > size(u, 1)
    tip_dof = size(u, 1);
end

decomp.total = u(tip_dof, :)';

% --- Method selection ---
method = 'thermal_tracking';
if isfield(options, 'method'), method = lower(options.method); end;
decomp.method = method;

switch method
    case 'thermal_tracking'
        % Track displacement that follows the thermal quasi-static solution.
        % The quasi-static displacement at each time step is the displacement
        % the structure would have if all inertia and damping were removed.
        if isfield(thermal_state, 'u_qs_tip') && ~isempty(thermal_state.u_qs_tip)
            uq = thermal_state.u_qs_tip(:);
            if length(uq) == length(t)
                decomp.quasi_static = uq;
                decomp.status = 'VALID';
                decomp.reason = 'Quasi-static component from thermal solver tracking.';
            else
                % Fallback: use lowpass filter
                decomp.method = 'lowpass_fallback';
                decomp = applyLowpassDecomp(decomp, t, options);
            end
        else
            % No quasi-static tracking available — use lowpass approximation
            decomp.method = 'lowpass_approximation';
            decomp.status = 'APPROXIMATE';
            decomp.reason = 'No quasi-static tracking in thermal state. Using lowpass filter approximation.';
            decomp = applyLowpassDecomp(decomp, t, options);
        end

    case 'lowpass'
        decomp = applyLowpassDecomp(decomp, t, options);

    case 'window_average'
        % Simple: quasi-static = moving average, dynamic = residual
        window_frac = 0.1;
        if isfield(options, 'separation_window'), window_frac = options.separation_window; end
        n_window = max(5, round(window_frac * length(t)));
        u_total = decomp.total;
        u_qs = movmean(u_total, n_window);
        decomp.quasi_static = u_qs;
        decomp.status = 'APPROXIMATE';
        decomp.reason = sprintf('Window-average separation (window=%.0f samples).', n_window);

    otherwise
        decomp.valid = false;
        decomp.status = 'UNKNOWN_METHOD';
        decomp.reason = sprintf('Unknown decomposition method: ''%s''.', method);
        return;
end

% Compute dynamic component
decomp.dynamic = decomp.total - decomp.quasi_static;

% Dynamic envelope (Hilbert)
if length(decomp.dynamic) > 10
    decomp.dynamic_envelope = abs(hilbert(decomp.dynamic - mean(decomp.dynamic)));
else
    decomp.dynamic_envelope = abs(decomp.dynamic);
end

% Static final value (last 10% average of quasi-static)
n_final = max(1, round(0.1 * length(t)));
decomp.static_final = mean(decomp.quasi_static(end - n_final + 1:end));

% Dynamic peak
decomp.dynamic_peak = max(abs(decomp.dynamic(end - n_final + 1:end)));

% DAF
if abs(decomp.static_final) > 1e-15
    decomp.daf = max(abs(decomp.total)) / abs(decomp.static_final);
else
    decomp.daf = NaN;
    decomp.reason = [decomp.reason, ' DAF undefined (zero static displacement).'];
end

% Validity checks
if any(~isfinite(decomp.total))
    decomp.valid = false;
    decomp.status = 'INVALID';
    decomp.reason = 'Non-finite values in displacement.';
end
if decomp.daf > 5
    decomp.status = 'SUSPICIOUS';
    decomp.reason = [decomp.reason, sprintf(' DAF=%.2f > 5 suggests non-physical or resonance condition.', decomp.daf)];
end
end

function decomp = applyLowpassDecomp(decomp, t, options)
% Apply lowpass filter to extract quasi-static component
u_total = decomp.total;
fs = 1 / (t(2) - t(1));  % Sampling frequency
f_cutoff_ratio = 0.1;
if isfield(options, 'lowpass_cutoff'), f_cutoff_ratio = options.lowpass_cutoff; end
f_cutoff = f_cutoff_ratio * fs;

if length(u_total) > 12
    try
        % 4th-order Butterworth lowpass
        [b, a] = butter(4, f_cutoff / (fs/2), 'low');
        decomp.quasi_static = filtfilt(b, a, u_total);
    catch
        % Fallback to moving average
        n_window = max(3, round(0.05 * length(u_total)));
        decomp.quasi_static = movmean(u_total, n_window);
    end
else
    decomp.quasi_static = movmean(u_total, max(3, round(length(u_total)/5)));
end
end
