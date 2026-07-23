function cp = detect_change_point_v24(cyc_t, cyc_A, T1, options)
% detect_change_point_v24 — Change-point detection in log-amplitude (v24)
%
% Fits segmented log-linear models and tests: single-segment vs two-segment.
% Uses BIC for model selection. Only accepts change-point if:
%   - Two-segment model significantly better (ΔBIC > threshold)
%   - Both segments have minimum cycles
%   - gamma_post significantly different from gamma_dormant
%   - Change-point not in loading transient zone
%
% INPUT:
%   cyc_t   — cycle times [s]
%   cyc_A   — cycle amplitudes [m]
%   T1      — structural period [s]
%   options — (optional):
%     .min_segment_cycles  — min cycles per segment (default: 10)
%     .delta_BIC_threshold — ΔBIC for significance (default: 6)
%     .gamma_diff_pval     — p-value threshold for gamma difference (default: 0.05)
%     .t_exclude_start     — exclude first N seconds (default: 0)
%     .A_floor             — amplitude floor [m] (default: 1e-12)
%     .n_bootstrap         — bootstrap iterations for t_c CI (default: 200)
%
% OUTPUT:
%   cp — struct:
%     .has_change_point  — logical
%     .t_change          — change-point time [s]
%     .t_change_CI       — [low, high] 95% bootstrap CI
%     .gamma_dormant     — growth rate before t_c [1/s]
%     .gamma_post        — growth rate after t_c [1/s]
%     .BIC_single        — BIC for single-segment model
%     .BIC_two           — BIC for two-segment model
%     .delta_BIC         — BIC_single - BIC_two
%     .significance      — 'significant' | 'marginal' | 'not_significant'
%     .warning           — string

if nargin < 4, options = struct(); end

min_seg = 10;
if isfield(options, 'min_segment_cycles'), min_seg = options.min_segment_cycles; end
dBIC_thresh = 6;
if isfield(options, 'delta_BIC_threshold'), dBIC_thresh = options.delta_BIC_threshold; end
gamma_pval = 0.05;
if isfield(options, 'gamma_diff_pval'), gamma_pval = options.gamma_diff_pval; end
t_exclude = 0;
if isfield(options, 't_exclude_start'), t_exclude = options.t_exclude_start; end
A_floor = 1e-12;
if isfield(options, 'A_floor'), A_floor = options.A_floor; end
n_boot = 200;
if isfield(options, 'n_bootstrap'), n_boot = options.n_bootstrap; end

cp = struct();
cp.has_change_point = false;
cp.t_change = NaN;
cp.t_change_CI = [NaN, NaN];
cp.gamma_dormant = NaN;
cp.gamma_post = NaN;
cp.warning = '';

%% ── Filter valid data ──────────────────────────────────────────────────
valid = cyc_A > A_floor & cyc_t > t_exclude;
t_v = cyc_t(valid);
A_v = cyc_A(valid);
n_total = length(t_v);

if n_total < 2 * min_seg
    cp.warning = sprintf('Insufficient data: %d cycles < 2×min_segment_cycles(%d).', n_total, min_seg);
    return;
end

log_A = log(A_v);

%% ── Single-segment model (null hypothesis) ─────────────────────────────
X1 = [ones(n_total, 1), t_v];
[b1, ~, ~, ~, stats1] = regress(log_A, X1);
RSS1 = sum((log_A - X1 * b1).^2);
n_params1 = 2;  % intercept + slope
BIC1 = n_total * log(RSS1 / n_total) + n_params1 * log(n_total);

%% ── Two-segment model: search over candidate change points ─────────────
% Candidate change points: exclude first and last min_seg cycles
candidate_idx = (min_seg + 1) : (n_total - min_seg);
n_candidates = length(candidate_idx);

if n_candidates < 1
    cp.warning = 'No valid candidate change points (segments too short).';
    cp.BIC_single = BIC1;
    return;
end

BIC2_candidates = inf(n_candidates, 1);
gamma_d_candidates = zeros(n_candidates, 1);
gamma_p_candidates = zeros(n_candidates, 1);
RSS2_candidates = zeros(n_candidates, 1);

for k = 1:n_candidates
    i_split = candidate_idx(k);

    % Segment 1
    t1 = t_v(1:i_split);
    X_d = [ones(i_split, 1), t1];
    b_d = X_d \ log_A(1:i_split);
    gamma_d_candidates(k) = b_d(2);

    % Segment 2
    t2 = t_v(i_split+1:end);
    n2 = n_total - i_split;
    X_p = [ones(n2, 1), t2];
    b_p = X_p \ log_A(i_split+1:end);
    gamma_p_candidates(k) = b_p(2);

    % Combined RSS
    RSS_d = sum((log_A(1:i_split) - X_d * b_d).^2);
    RSS_p = sum((log_A(i_split+1:end) - X_p * b_p).^2);
    RSS2_candidates(k) = RSS_d + RSS_p;

    % BIC
    n_params2 = 4;  % 2 intercepts + 2 slopes
    BIC2_candidates(k) = n_total * log((RSS_d + RSS_p) / n_total) + n_params2 * log(n_total);
end

% Best candidate
[~, best_k] = min(BIC2_candidates);
i_best = candidate_idx(best_k);
t_change = t_v(i_best);
BIC2_best = BIC2_candidates(best_k);
gamma_d_best = gamma_d_candidates(best_k);
gamma_p_best = gamma_p_candidates(best_k);

%% ── Model comparison ───────────────────────────────────────────────────
delta_BIC = BIC1 - BIC2_best;

if delta_BIC > dBIC_thresh
    significance = 'significant';
elseif delta_BIC > 2
    significance = 'marginal';
else
    significance = 'not_significant';
end

%% ── Gamma difference test ──────────────────────────────────────────────
% Approximate t-test for difference in slopes
% SE_diff ≈ sqrt(SE_d² + SE_p²)
% This is a simplified check

% Compute standard errors
t_d = t_v(1:i_best);
X_d_full = [ones(i_best, 1), t_d];
resid_d = log_A(1:i_best) - X_d_full * [X_d_full \ log_A(1:i_best)];
sigma2_d = sum(resid_d.^2) / max(i_best - 2, 1);
SE_d = sqrt(sigma2_d * inv(X_d_full' * X_d_full));
se_d = SE_d(2,2);  % SE of slope

t_p = t_v(i_best+1:end);
n_p = n_total - i_best;
X_p_full = [ones(n_p, 1), t_p];
resid_p = log_A(i_best+1:end) - X_p_full * [X_p_full \ log_A(i_best+1:end)];
sigma2_p = sum(resid_p.^2) / max(n_p - 2, 1);
SE_p = sqrt(sigma2_p * inv(X_p_full' * X_p_full));
se_p = SE_p(2,2);  % SE of slope

se_diff = sqrt(se_d + se_p);
t_stat = (gamma_p_best - gamma_d_best) / max(se_diff, eps);
df_approx = min(i_best - 2, n_p - 2);
p_val = 2 * tcdf(-abs(t_stat), max(df_approx, 3));

gamma_diff_significant = (p_val < gamma_pval);

%% ── Bootstrap CI for t_change ──────────────────────────────────────────
if strcmp(significance, 'significant') || strcmp(significance, 'marginal')
    t_change_boot = zeros(n_boot, 1);
    for ib = 1:n_boot
        % Resample residuals
        idx_boot = randi(n_total, n_total, 1);
        t_boot = t_v(idx_boot);
        logA_boot = log_A(idx_boot);

        % Re-search change point
        best_BIC = inf;
        best_t = NaN;
        for k = 1:n_candidates
            isp = candidate_idx(k);
            Xd = [ones(isp, 1), t_boot(1:isp)];
            Xp = [ones(n_total-isp, 1), t_boot(isp+1:end)];
            bd_b = Xd \ logA_boot(1:isp);
            bp_b = Xp \ logA_boot(isp+1:end);
            rss = sum((logA_boot(1:isp) - Xd*bd_b).^2) + ...
                  sum((logA_boot(isp+1:end) - Xp*bp_b).^2);
            bic_b = n_total * log(rss/n_total) + 4 * log(n_total);
            if bic_b < best_BIC
                best_BIC = bic_b;
                best_t = t_boot(isp);
            end
        end
        t_change_boot(ib) = best_t;
    end
    t_change_boot = sort(t_change_boot(~isnan(t_change_boot)));
    if length(t_change_boot) > 10
        cp.t_change_CI = [t_change_boot(max(1, round(0.025*length(t_change_boot)))), ...
                          t_change_boot(min(length(t_change_boot), round(0.975*length(t_change_boot))))];
    end
end

%% ── Decision ───────────────────────────────────────────────────────────
cp.has_change_point = (strcmp(significance, 'significant') && gamma_diff_significant && ...
    i_best >= min_seg && (n_total - i_best) >= min_seg);

cp.t_change = t_change;
cp.gamma_dormant = gamma_d_best;
cp.gamma_post = gamma_p_best;
cp.BIC_single = BIC1;
cp.BIC_two = BIC2_best;
cp.delta_BIC = delta_BIC;
cp.significance = significance;
cp.gamma_diff_pval = p_val;
cp.segment1_cycles = i_best;
cp.segment2_cycles = n_total - i_best;

if ~cp.has_change_point
    if ~strcmp(significance, 'significant')
        cp.warning = sprintf('ΔBIC=%.1f — two-segment model not significantly better (threshold=%.1f).', delta_BIC, dBIC_thresh);
    elseif ~gamma_diff_significant
        cp.warning = sprintf('gamma_post - gamma_dormant not significant (p=%.3f).', p_val);
    elseif i_best < min_seg
        cp.warning = sprintf('Segment 1 too short: %d < %d cycles.', i_best, min_seg);
    elseif (n_total - i_best) < min_seg
        cp.warning = sprintf('Segment 2 too short: %d < %d cycles.', n_total - i_best, min_seg);
    end
end
end
