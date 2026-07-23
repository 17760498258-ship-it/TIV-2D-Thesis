function esc = detect_escape_time_v21(t, tip_disp_dynamic, modal, options)
% detect_escape_time_v21 — Escape time detection (v21)
%
% [v21] Key fixes:
%   1. t must be the real time vector (not amp_envelope)
%   2. Subtract quasi-static displacement before analysis
%   3. Window size based on structural period (not data fraction)
%   4. Multiple threshold criteria
%   5. "Not escaped" = NaN, never 0
%
% INPUT:
%   t                — REAL time vector [s] (Nt × 1)
%   tip_disp_dynamic — DYNAMIC component of tip displacement [m] (after
%                      subtracting quasi-static; if total is passed, DC
%                      will be removed internally)
%   modal            — from solve_structural_modes()
%   options          — (optional):
%     .n_periods_window — envelope window in structural periods (default: 3)
%     .noise_multiplier — threshold = mean_noise + n*std_noise (default: 3)
%     .min_abs_amp      — minimum absolute amplitude threshold [m] (default: 1e-6)
%     .sustain_periods  — required sustain in structural periods (default: 5)
%
% OUTPUT:
%   esc — struct:
%     .has_escape  — logical
%     .t_esc       — escape time [s] (NaN if none)
%     .severity    — descriptive string

if nargin < 4, options = struct(); end

T_struct = 1 / modal.frequencies(1);  % structural period [s]

n_periods_window = 3;
noise_mult = 3;
min_abs_amp = 1e-6;
sustain_periods = 5;

if isfield(options, 'n_periods_window'), n_periods_window = options.n_periods_window; end
if isfield(options, 'noise_multiplier'), noise_mult = options.noise_multiplier; end
if isfield(options, 'min_abs_amp'),      min_abs_amp = options.min_abs_amp; end
if isfield(options, 'sustain_periods'),  sustain_periods = options.sustain_periods; end

esc = struct();
esc.has_escape = false;
esc.t_esc = NaN;

t = t(:)';
tip_disp_dynamic = tip_disp_dynamic(:)';
Nt = length(t);
dt = t(2) - t(1);
if Nt < 10
    esc.severity = 'Insufficient data (<10 points)';
    esc.warning = '无法检测逃逸时间：数据点不足。';
    return;
end

% ── Remove DC (ensure dynamic component) ──────────────────────────────
tip_dyn = tip_disp_dynamic - mean(tip_disp_dynamic);

% ── Envelope: sliding RMS with window based on structural period ──────
ws_samples = max(3, round(n_periods_window * T_struct / dt));
ws_samples = min(ws_samples, round(Nt/5));  % cap at 20% of data
amp_env = zeros(1, Nt);
for i = 1:Nt
    s_idx = max(1, i - ws_samples);
    e_idx = min(Nt, i + ws_samples);
    amp_env(i) = std(tip_dyn(s_idx:e_idx));
end

% ── Initial noise level (first 20% of data) ───────────────────────────
n_init = max(1, round(Nt * 0.2));
A_noise_base = mean(amp_env(1:n_init));
A_noise_std  = std(amp_env(1:n_init));
A_threshold = max(A_noise_base + noise_mult * A_noise_std, min_abs_amp);

esc.A_noise = A_noise_base;
esc.A_threshold = A_threshold;
esc.amp_envelope = amp_env;

% ── Detection with sustained exceedance ───────────────────────────────
sustain_samples = round(sustain_periods * T_struct / dt);
sustain_count = 0;
for i = n_init:Nt
    if amp_env(i) > A_threshold
        sustain_count = sustain_count + 1;
        if sustain_count >= sustain_samples && ~esc.has_escape
            esc.has_escape = true;
            esc.t_esc_idx = i - sustain_count + 1;
            esc.t_esc = t(esc.t_esc_idx);
            esc.A_escape = amp_env(esc.t_esc_idx);
        end
    else
        sustain_count = max(0, sustain_count - 1);  % gradual decay
    end
end

% ── Growth rate analysis ──────────────────────────────────────────────
if esc.has_escape
    idx_d = 1:esc.t_esc_idx;
    idx_p = esc.t_esc_idx:Nt;
    if length(idx_d) > 5
        p_d = polyfit(t(idx_d), log(max(amp_env(idx_d), 1e-20)), 1);
        esc.growth_dormant = p_d(1);
    else
        esc.growth_dormant = 0;
    end
    if length(idx_p) > 5
        p_p = polyfit(t(idx_p), log(max(amp_env(idx_p), 1e-20)), 1);
        esc.growth_post = p_p(1);
    else
        esc.growth_post = 0;
    end
    esc.dormant_ratio = esc.t_esc / t(end);
else
    esc.growth_dormant = 0;
    esc.growth_post = 0;
    esc.dormant_ratio = 1.0;
end

% ── Severity ──────────────────────────────────────────────────────────
if ~esc.has_escape
    esc.severity = 'No escape detected';
    esc.warning = sprintf('在当前仿真时间 %.0f s 内未检测到逃逸。(注意：这不等于"结构安全")', t(end));
elseif esc.dormant_ratio < 0.3
    esc.severity = 'Early escape (dormant < 30%%)';
elseif esc.dormant_ratio < 0.7
    esc.severity = 'Mid escape (30-70%%)';
else
    esc.severity = 'Late escape (>70%%)';
end
esc.dt = dt;
esc.T_struct = T_struct;
esc.ws_samples = ws_samples;
esc.sustain_samples = sustain_samples;
end
