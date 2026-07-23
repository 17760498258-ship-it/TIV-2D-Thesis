function esc = detect_escape_time_v25_1(t, tip_disp_dynamic, modal, options)
%DETECT_ESCAPE_TIME_V25_1 Detect thermal-flutter escape event time from displacement.
%
% Migrated from legacy escape_before_fix_detect_escape_time_v21.m with:
%   - Added structured output (valid, status, reason fields)
%   - No silent catch blocks
%   - Explicit NOT_REACHED handling
%   - Clear documentation of method and assumptions
%
% Method:
%   Uses a moving-window envelope (std over 3 structural periods), noise floor
%   estimated from first 20% of signal, threshold = noise + 3*noise_std,
%   sustain counter requiring amplitude above threshold for 5 structural periods.
%
% Inputs:
%   t               - time vector (s)
%   tip_disp_dynamic - dynamic tip displacement (m)
%   modal           - structural modes struct from solve_structural_modes_v25
%   options         - optional struct with fields:
%       .n_periods_window  - window size in structural periods (default: 3)
%       .noise_multiplier  - threshold multiplier for noise std (default: 3)
%       .min_abs_amp       - minimum absolute amplitude threshold (default: 1e-6)
%       .sustain_periods   - periods to sustain above threshold (default: 5)
%
% Output:
%   esc - struct with fields:
%       .valid           - true if analysis completed
%       .status          - 'ESCAPE_DETECTED' | 'NOT_REACHED' | 'INSUFFICIENT_DATA'
%       .has_escape      - logical
%       .t_esc           - escape time (s), NaN if not reached
%       .t_esc_idx       - index of escape
%       .A_threshold     - amplitude threshold used
%       .A_noise         - estimated noise floor
%       .A_noise_std     - noise standard deviation
%       .A_escape        - amplitude at escape
%       .amp_envelope    - computed amplitude envelope
%       .growth_dormant  - growth rate before escape (1/s)
%       .growth_post     - growth rate after escape (1/s)
%       .dormant_ratio   - t_esc / t_end
%       .severity        - 'early escape' | 'mid escape' | 'late escape' | 'no escape'
%       .method          - description of method
%       .source          - 'v25.1 migrated from v21 legacy'
%       .reason          - explanation if status is NOT_REACHED or INSUFFICIENT_DATA
%       .assumptions     - key assumptions of the method

if nargin < 4, options = struct(); end

% Default options
n_pw = 3; nm = 3; maa = 1e-6; sp = 5;
if isfield(options, 'n_periods_window'), n_pw = options.n_periods_window; end
if isfield(options, 'noise_multiplier'), nm = options.noise_multiplier; end
if isfield(options, 'min_abs_amp'), maa = options.min_abs_amp; end
if isfield(options, 'sustain_periods'), sp = options.sustain_periods; end

% Initialize output
esc = struct();
esc.valid = true;
esc.status = 'NOT_REACHED';
esc.has_escape = false;
esc.t_esc = NaN;
esc.t_esc_idx = NaN;
esc.A_threshold = NaN;
esc.A_noise = NaN;
esc.A_noise_std = NaN;
esc.A_escape = NaN;
esc.amp_envelope = [];
esc.growth_dormant = 0;
esc.growth_post = 0;
esc.dormant_ratio = 1;
esc.severity = 'no escape detected in simulation';
esc.method = 'Moving-window std envelope, 3T window, 3-sigma threshold, 5T sustain';
esc.source = 'v25.1 migrated from detect_escape_time_v21 legacy';
esc.reason = '';
esc.assumptions = ['Escape defined as sustained amplitude > noise+3sigma for 5 structural periods. ', ...
    'Noise floor estimated from first 20% of signal. Does NOT mean structure is safe if no escape detected.'];

% Input validation
t = t(:)';
tip_disp_dynamic = tip_disp_dynamic(:)';
Nt = length(t);

if Nt < 10
    esc.valid = true;
    esc.status = 'INSUFFICIENT_DATA';
    esc.has_escape = false;
    esc.severity = 'insufficient data';
    esc.reason = sprintf('Only %d time points available (minimum 10 required).', Nt);
    return;
end

if ~isfield(modal, 'frequencies') || isempty(modal.frequencies)
    esc.valid = false;
    esc.status = 'INSUFFICIENT_DATA';
    esc.reason = 'Modal frequencies not available for structural period estimation.';
    return;
end

T_struct = 1 / modal.frequencies(1);
dt = t(2) - t(1);

% Remove mean (DC offset)
tip_dyn = tip_disp_dynamic - mean(tip_disp_dynamic);

% Compute moving-window std envelope
% Total window = n_pw * T_struct (half on each side)
half_ws = max(3, round(n_pw * T_struct / (2 * dt)));
half_ws = min(half_ws, round(Nt / 10));

amp_env = zeros(1, Nt);
for i = 1:Nt
    s_idx = max(1, i - half_ws);
    e_idx = min(Nt, i + half_ws);
    amp_env(i) = std(tip_dyn(s_idx:e_idx));
end

% Noise floor estimation: first 20% of signal
% Check for strong initial transient
ni = max(1, round(Nt * 0.2));
if ni > 50 && std(diff(amp_env(1:ni))) > 3 * std(amp_env(1:ni))
    % Strong transient in first 20% → use a narrower window
    ns = max(1, round(Nt * 0.15));
    ne2 = min(ns + round(Nt * 0.15), Nt);
    An = mean(amp_env(ns:ne2));
    As = std(amp_env(ns:ne2));
else
    An = mean(amp_env(1:ni));
    As = std(amp_env(1:ni));
end

At = max(An + nm * As, maa);
esc.A_noise = An;
esc.A_noise_std = As;
esc.A_threshold = At;
esc.amp_envelope = amp_env;

% Detection with strict reset: counter resets to 0 when below threshold
ss = round(sp * T_struct / dt);
sc = 0;
for i = ni:Nt
    if amp_env(i) > At
        sc = sc + 1;
        if sc >= ss && ~esc.has_escape
            esc.has_escape = true;
            esc.t_esc_idx = i - sc + 1;
            esc.t_esc = t(esc.t_esc_idx);
            esc.A_escape = amp_env(esc.t_esc_idx);
        end
    else
        sc = 0;
    end
end

% Growth rates
if esc.has_escape
    id = 1:esc.t_esc_idx;
    ip = esc.t_esc_idx:Nt;
    if length(id) > 5
        p = polyfit(t(id), log(max(amp_env(id), 1e-20)), 1);
        esc.growth_dormant = p(1);
    end
    if length(ip) > 5
        p = polyfit(t(ip), log(max(amp_env(ip), 1e-20)), 1);
        esc.growth_post = p(1);
    end
    esc.dormant_ratio = esc.t_esc / t(end);
    esc.status = 'ESCAPE_DETECTED';
else
    esc.growth_dormant = 0;
    esc.growth_post = 0;
    esc.dormant_ratio = 1;
    esc.status = 'NOT_REACHED';
    esc.reason = sprintf(['No escape detected within simulation time (%.1f s). ', ...
        'Threshold=%.3e, max envelope=%.3e. Does NOT guarantee structural safety.'], ...
        t(end), At, max(amp_env));
end

% Severity classification
if ~esc.has_escape
    esc.severity = 'no escape detected in simulation';
elseif esc.dormant_ratio < 0.3
    esc.severity = 'early escape';
elseif esc.dormant_ratio < 0.7
    esc.severity = 'mid escape';
else
    esc.severity = 'late escape';
end

esc.dt = dt;
esc.T_struct = T_struct;
esc.half_ws = half_ws;
esc.sustain_samples = ss;
end
