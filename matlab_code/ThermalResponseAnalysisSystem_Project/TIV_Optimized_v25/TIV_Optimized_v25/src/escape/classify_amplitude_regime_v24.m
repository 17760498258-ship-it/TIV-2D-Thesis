function regime = classify_amplitude_regime_v24(gr, cyc, options)
% classify_amplitude_regime_v24 — Amplitude regime classification (v24)
%
% Classifies the response based on robust growth rate with confidence
% interval, change-point detection, and observation constraints.
% NO single hardcoded gamma threshold.
%
% INPUT:
%   gr      — from estimate_growth_rate_robust_v24
%   cyc     — from extract_cycle_amplitude_v24
%   options — (optional) struct:
%     .amplitude_change_tol  — tolerance for "neutral" [fraction] (default: 0.05)
%     .observation_ratio     — growth time scale / observation time (default: 3)
%     .change_point_result   — from detect_change_point_v24 (optional)
%     .t_end                 — observation end time [s]
%
% OUTPUT:
%   regime — struct:
%     .regime          — primary regime string
%     .event_status    — event status string
%     .is_stable       — logical
%     .regime_detail   — explanatory string
%     .regime_code     — short code for table

if nargin < 3, options = struct(); end

amp_tol = 0.05;
if isfield(options, 'amplitude_change_tol'), amp_tol = options.amplitude_change_tol; end
obs_ratio = 3;
if isfield(options, 'observation_ratio'), obs_ratio = options.observation_ratio; end

regime = struct();
gamma = gr.gamma;
CI_low = gr.gamma_CI_low;
CI_high = gr.gamma_CI_high;

% Total amplitude change over observation
if ~isnan(gamma) && isfield(options, 't_end')
    t_span = options.t_end - gr.fit_start;
    amp_change_total = exp(gamma * t_span) - 1;
else
    amp_change_total = NaN;
end

%% ── Primary classification ─────────────────────────────────────────────

if isnan(gamma)
    regime.regime = 'indeterminate';
    regime.is_stable = true;
    regime.regime_detail = 'Unable to compute growth rate (insufficient data or fit failure).';
    regime.regime_code = 'IND';

elseif CI_high < 0
    % Entire 95% CI below zero → confident decay
    regime.regime = 'stable_decay';
    regime.is_stable = true;
    regime.regime_detail = sprintf('Stable decay: gamma = %.2e [%.2e, %.2e] 1/s (95%% CI entirely negative).', ...
        gamma, CI_low, CI_high);
    regime.regime_code = 'DECAY';

elseif CI_low > 0
    % Entire 95% CI above zero → confident growth
    % Further sub-classification
    cp = [];
    if isfield(options, 'change_point_result')
        cp = options.change_point_result;
    end

    if ~isempty(cp) && isfield(cp, 'has_change_point') && cp.has_change_point
        % Change point detected → delayed escape
        regime.regime = 'delayed_escape';
        regime.is_stable = false;
        regime.regime_detail = sprintf(['Delayed escape: change-point at t=%.1f s. ', ...
            'gamma_dormant=%.2e, gamma_post=%.2e 1/s.'], ...
            cp.t_change, cp.gamma_dormant, cp.gamma_post);
        regime.regime_code = 'DELAYED_ESC';

    elseif gr.gamma10_pct > 20
        % Strong growth
        if isfield(options, 'linear_stability') && ~isempty(options.linear_stability)
            ls = options.linear_stability;
            if isfield(ls, 'sigma_max') && ls.sigma_max > 0
                regime.regime = 'exponential_instability';
                regime.is_stable = false;
                regime.regime_detail = sprintf(['Exponential instability: gamma=%.2e 1/s, ', ...
                    'sigma_max=%.2e 1/s. Eigenvalue and time-domain consistent.'], gamma, ls.sigma_max);
                regime.regime_code = 'EXP_INSTAB';
            else
                regime.regime = 'strong_growth';
                regime.is_stable = false;
                regime.regime_detail = sprintf('Strong growth: gamma10=%.1f%%. Eigenvalue analysis pending.', gr.gamma10_pct);
                regime.regime_code = 'STRONG_GROWTH';
            end
        else
            regime.regime = 'strong_growth';
            regime.is_stable = false;
            regime.regime_detail = sprintf('Strong growth: gamma10=%.1f%%.', gr.gamma10_pct);
            regime.regime_code = 'STRONG_GROWTH';
        end

    elseif abs(gr.gamma10_pct) <= 20
        regime.regime = 'weak_growth';
        regime.is_stable = false;
        regime.regime_detail = sprintf(['Weak growth: gamma=%.2e [%.2e, %.2e] 1/s, ', ...
            'gamma10=%.1f%%. Growth time scale (%0.f s) >> observation (%0.f s).'], ...
            gamma, CI_low, CI_high, gr.gamma10_pct, ...
            1/max(gamma, 1e-10), options.t_end);
        regime.regime_code = 'WEAK_GROWTH';
    end

    % Check for limit cycle: requires EVIDENCE of early GROWTH followed by saturation
    % NOT merely "constant amplitude with tiny positive gamma"
    if cyc.n_cycles > 10 && ~strcmp(regime.regime, 'delayed_escape')
        A_early = mean(cyc.cyc_A(1:min(5, cyc.n_cycles)));
        A_late = mean(cyc.cyc_A(max(1, cyc.n_cycles-4):cyc.n_cycles));
        A_mid = mean(cyc.cyc_A(round(cyc.n_cycles/3):round(2*cyc.n_cycles/3)));
        if A_early > 0 && A_late > 0
            growth_ratio = A_late / max(A_early, eps);
            late_to_mid_ratio = A_late / max(A_mid, eps);
            % [FIX] Require: (a) clear early growth (A_mid > 1.5*A_early),
            % (b) late saturation (late/mid < 1.05), and (c) gamma10 > 5%
            has_early_growth = (A_mid > 1.5 * A_early);
            has_late_saturation = (late_to_mid_ratio < 1.05);
            has_significant_gamma = (gr.gamma10_pct > 5.0);
            if has_early_growth && has_late_saturation && has_significant_gamma
                regime.regime = 'nonlinear_limit_cycle';
                regime.is_stable = true;
                regime.regime_detail = sprintf('Nonlinear LCO: early growth (gamma>0, A_mid/A_early=%.2f) then saturated (A_late/A_mid=%.2f).', ...
                    A_mid/max(A_early,eps), late_to_mid_ratio);
                regime.regime_code = 'LCO';
            end
        end
    end

else
    % CI crosses zero → cannot reject gamma=0 at 95%
    if ~isnan(amp_change_total) && abs(amp_change_total) < amp_tol
        regime.regime = 'neutral';
        regime.is_stable = true;
    else
        regime.regime = 'neutral_wide_CI';
        regime.is_stable = true;
        regime.regime_detail = sprintf('Neutral (wide CI): gamma=%.2e [%.2e, %.2e] 1/s crosses zero.', ...
            gamma, CI_low, CI_high);
    end
    regime.regime_code = 'NEUTRAL';
    if isnan(amp_change_total)
        regime.regime_detail = sprintf('Neutral: gamma=%.2e 1/s, 95%% CI [%.2e, %.2e] crosses zero.', ...
            gamma, CI_low, CI_high);
    else
        regime.regime_detail = sprintf('Neutral: gamma=%.2e 1/s, 95%% CI crosses zero. Total amplitude change=%.1f%%.', ...
            gamma, abs(amp_change_total)*100);
    end
end

%% ── Event status (engineering event, separate from regime) ─────────────
if isfield(options, 'event_result') && ~isempty(options.event_result)
    ev = options.event_result;
    if ev.event_observed
        regime.event_status = 'observed';
    else
        regime.event_status = 'right_censored';
    end
else
    % Default: right-censored (no Acrit defined or not reached)
    regime.event_status = 'right_censored';
end

%% ── Numerically unresolved check ───────────────────────────────────────
if isfield(options, 'numerics') && isfield(options.numerics, 'resolved') ...
        && ~options.numerics.resolved
    regime.regime = 'numerically_unresolved';
    regime.is_stable = false;
    regime.regime_detail = 'Numerically unresolved: gamma sign changes with dt or Ne refinement.';
    regime.regime_code = 'NUM_UNRESOLVED';
end

%% ── Forced-transient check ─────────────────────────────────────────────
if isfield(options, 'thermal_stable') && ~options.thermal_stable
    if strcmp(regime.regime, 'weak_growth') || strcmp(regime.regime, 'strong_growth') ...
            || strcmp(regime.regime, 'exponential_instability')
        regime.regime = 'forced_transient_growth';
        regime.is_stable = false;
        regime.regime_detail = ['Forced-transient growth: thermal moment still increasing. ', ...
            'Cannot classify as flutter until thermal state stabilizes.'];
        regime.regime_code = 'FORCED_TRANS';
    end
end

%% ── Summary note ───────────────────────────────────────────────────────
regime.note_right_censored = strcmp(regime.event_status, 'right_censored');
regime.note_weak_growth_not_escape = strcmp(regime.regime, 'weak_growth');
end
