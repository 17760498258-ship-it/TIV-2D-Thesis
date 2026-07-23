function ev = detect_engineering_event_v24(cyc_t, cyc_A, options)
% detect_engineering_event_v24 — Engineering threshold event detection (v24)
%
% Detects when cycle amplitude exceeds user-defined engineering threshold.
% Separates A_floor (numerical), A_noise (pre-load noise), and A_crit (engineering limit).
%
% INPUT:
%   cyc_t   — cycle times [s]
%   cyc_A   — cycle amplitudes [m]
%   options — struct:
%     .A_crit          — engineering amplitude limit [m] (REQUIRED for detection)
%     .threshold_source — 'user_defined'|'clearance_based'|'pointing_based'|...
%                         'stress_based'|'literature_replay'|'unverified'
%     .A_noise         — estimated noise amplitude [m] (from pre-load baseline)
%     .A_floor         — numerical floor [m] (for log stability, NOT threshold)
%     .sustain_cycles   — consecutive cycles above threshold (default: 5)
%     .t_exclude_start  — exclude data before this time
%
% OUTPUT:
%   ev — struct:
%     .event_observed    — logical
%     .t_event           — interpolated event time [s] (NaN if not observed)
%     .event_cycle_idx   — cycle index where event first detected
%     .A_crit            — threshold used [m]
%     .threshold_source  — documented source
%     .A_noise           — noise estimate [m] (NaN if unavailable)
%     .A_floor           — numerical floor [m]
%     .exceedance_ratio  — max(A)/A_crit at end of observation
%     .predicted_t_event — log(A_crit/A0)/gamma (if gamma>0)
%     .censor_type       — 'right' | 'none' | 'interval'
%     .warning           — string

if nargin < 3, options = struct(); end

ev = struct();
ev.event_observed = false;
ev.t_event = NaN;
ev.warning = '';

%% ── Extract parameters ─────────────────────────────────────────────────
sustain = 5;
if isfield(options, 'sustain_cycles'), sustain = options.sustain_cycles; end
t_exclude = 0;
if isfield(options, 't_exclude_start'), t_exclude = options.t_exclude_start; end

%% ── A_crit — the only valid event threshold ────────────────────────────
if ~isfield(options, 'A_crit') || isempty(options.A_crit) || isnan(options.A_crit)
    ev.A_crit = NaN;
    ev.threshold_source = 'undefined';
    ev.warning = 'No A_crit defined. Event detection DISABLED. Only growth rate and predicted doubling time available.';
    ev.censor_type = 'right';
    ev.event_observed = false;
    ev.A_noise = NaN;
    ev.A_floor = NaN;
    if isfield(options, 'A_noise'), ev.A_noise = options.A_noise; end
    if isfield(options, 'A_floor'), ev.A_floor = options.A_floor; end
    ev.exceedance_ratio = max(cyc_A) / NaN;
    ev.predicted_t_event = NaN;
    return;
end

A_crit = options.A_crit;
ev.A_crit = A_crit;

% Threshold source
if isfield(options, 'threshold_source')
    ev.threshold_source = options.threshold_source;
else
    ev.threshold_source = 'unverified';
    ev.warning = 'Threshold source not documented. Marked as unverified.';
end

%% ── A_noise — from pre-load baseline (informational only) ──────────────
if isfield(options, 'A_noise') && ~isempty(options.A_noise)
    ev.A_noise = options.A_noise;
else
    ev.A_noise = NaN;
    % Do NOT fabricate — this is informational only
end

%% ── A_floor — numerical floor (NOT used for event detection) ───────────
if isfield(options, 'A_floor')
    ev.A_floor = options.A_floor;
else
    ev.A_floor = 1e-12;
end

%% ── Event detection ────────────────────────────────────────────────────
% Filter to valid data
valid = cyc_t > t_exclude;
t_v = cyc_t(valid);
A_v = cyc_A(valid);

if length(A_v) < sustain
    ev.event_observed = false;
    ev.warning = sprintf('Insufficient data: %d cycles < sustain_cycles(%d).', length(A_v), sustain);
    ev.censor_type = 'right';
    ev.exceedance_ratio = max(A_v) / A_crit;
    ev.predicted_t_event = NaN;
    return;
end

% Maximum exceedance
ev.exceedance_ratio = max(A_v) / A_crit;

% Search for sustained exceedance
exceed_count = 0;
event_detected = false;
event_idx = NaN;
for ic = 1:length(A_v)
    if A_v(ic) > A_crit
        exceed_count = exceed_count + 1;
        if exceed_count >= sustain && ~event_detected
            event_idx = ic - exceed_count + 1;
            event_detected = true;
        end
    else
        exceed_count = 0;
    end
end

if event_detected
    ev.event_observed = true;
    ev.event_cycle_idx = event_idx;
    ev.censor_type = 'none';

    % Interpolate event time
    if event_idx > 1
        % Linear interpolation between the cycle before and at exceedance
        A_before = A_v(event_idx - 1);
        A_at = A_v(event_idx);
        t_before = t_v(event_idx - 1);
        t_at = t_v(event_idx);
        if A_at > A_before
            ev.t_event = t_before + (A_crit - A_before) / (A_at - A_before) * (t_at - t_before);
        else
            ev.t_event = t_at;
        end
    else
        ev.t_event = t_v(event_idx);
    end
else
    ev.event_observed = false;
    ev.censor_type = 'right';
    ev.t_event = NaN;

    % Predict event time if gamma > 0 is available
    if isfield(options, 'gamma') && options.gamma > 0 && A_v(1) > 0
        A0 = A_v(1);
        ev.predicted_t_event = t_v(end) + log(A_crit / A0) / options.gamma;
    else
        ev.predicted_t_event = NaN;
    end
end

%% ── Validation: A_floor must be much smaller than A_crit ───────────────
if ev.A_floor > A_crit * 0.01
    ev.warning = sprintf(['A_floor (%.2e m) > 1%% of A_crit (%.2e m). ', ...
        'Numerical floor may affect event detection.'], ev.A_floor, A_crit);
end

%% ── Validation: A_crit must be well above noise ────────────────────────
if ~isnan(ev.A_noise) && A_crit < 3 * ev.A_noise
    ev.warning = sprintf('A_crit (%.2e m) < 3×A_noise (%.2e m). Event detection may be noise-dominated.', A_crit, 3*ev.A_noise);
end
end
