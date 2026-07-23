function gr = estimate_growth_rate_robust_v24(cyc_t, cyc_A, T1, options)
% estimate_growth_rate_robust_v24 — Robust growth rate estimation (v24)
%
% Fits log A = b0 + gamma*t using robust regression.
% Computes 95% CI, R², Durbin-Watson statistic.
% Supports multiple fit windows and window-stability check.
%
% INPUT:
%   cyc_t   — cycle center times [s] (n_cycles×1)
%   cyc_A   — cycle amplitudes [m] (n_cycles×1)
%   T1      — structural period [s]
%   options — (optional) struct:
%     .fit_start         — explicit fit start time [s] (default: [] = auto)
%     .fit_end           — explicit fit end time [s] (default: [] = auto)
%     .t_flux_start      — heat flux start time [s] (default: 0)
%     .t_thermal_stable  — time when thermal state stabilizes [s] (default: NaN)
%     .exclude_transient_n_cycles — exclude first N cycles after t_thermal_stable (default: 3)
%     .A_floor           — amplitude floor for log [m] (default: 1e-12)
%     .window_stability_test — run stability over sliding windows (default: true)
%     .window_fraction   — fraction of data for sliding windows (default: 0.6)
%     .n_windows         — number of sliding windows (default: 5)
%
% OUTPUT:
%   gr — struct:
%     .gamma              — growth rate [1/s]
%     .gamma_CI_low       — 95% confidence lower bound [1/s]
%     .gamma_CI_high      — 95% confidence upper bound [1/s]
%     .gamma_SE           — standard error [1/s]
%     .R2                 — coefficient of determination
%     .R2_adj             — adjusted R²
%     .dw_stat            — Durbin-Watson statistic
%     .dw_pval            — approximate p-value for positive autocorrelation
%     .fit_start          — actual fit start time [s]
%     .fit_end            — actual fit end time [s]
%     .n_cycles_fit       — number of cycles in fit
%     .fit_valid          — whether fit is reliable
%     .residuals          — fit residuals log(A)
%     .gamma_window_stats — struct with window-stability results
%     .gamma10_pct        — 10-cycle percentage change [%]
%     .e_folding_time     — 1/gamma [s] (if gamma>0)
%     .doubling_time      — log(2)/gamma [s] (if gamma>0)
%     .half_life          — log(2)/|gamma| [s] (if gamma<0)
%     .warning            — cell array of warning strings

if nargin < 4, options = struct(); end

gr = struct();
gr.warning = {};

%% ── Options ────────────────────────────────────────────────────────────
A_floor = 1e-12;
if isfield(options, 'A_floor') && ~isempty(options.A_floor)
    A_floor = options.A_floor;
end
exclude_n = 3;
if isfield(options, 'exclude_transient_n_cycles')
    exclude_n = options.exclude_transient_n_cycles;
end
do_window_test = true;
if isfield(options, 'window_stability_test')
    do_window_test = options.window_stability_test;
end
win_frac = 0.6;
if isfield(options, 'window_fraction'), win_frac = options.window_fraction; end
n_windows = 5;
if isfield(options, 'n_windows'), n_windows = options.n_windows; end

%% ── Determine fit window ───────────────────────────────────────────────
t_min = cyc_t(1);
t_max = cyc_t(end);

% Fit start
if isfield(options, 'fit_start') && ~isempty(options.fit_start)
    t_fit_start = options.fit_start;
elseif isfield(options, 't_thermal_stable') && ~isnan(options.t_thermal_stable)
    t_fit_start = options.t_thermal_stable + exclude_n * T1;
elseif isfield(options, 't_flux_start')
    t_fit_start = options.t_flux_start + exclude_n * T1;
else
    t_fit_start = t_min;
end

% Fit end
if isfield(options, 'fit_end') && ~isempty(options.fit_end)
    t_fit_end = options.fit_end;
else
    t_fit_end = t_max;
end

% Filter
fit_idx = cyc_t >= t_fit_start & cyc_t <= t_fit_end;
n_fit = sum(fit_idx);

if n_fit < 5
    gr.gamma = NaN; gr.gamma_CI_low = NaN; gr.gamma_CI_high = NaN;
    gr.gamma_SE = NaN; gr.R2 = NaN; gr.R2_adj = NaN;
    gr.dw_stat = NaN; gr.dw_pval = NaN;
    gr.fit_start = t_fit_start; gr.fit_end = t_fit_end;
    gr.n_cycles_fit = n_fit; gr.fit_valid = false;
    gr.residuals = [];
    gr.gamma10_pct = NaN; gr.e_folding_time = NaN;
    gr.doubling_time = NaN; gr.half_life = NaN;
    gr.warning{end+1} = sprintf('Insufficient cycles in fit window: %d < 5.', n_fit);
    return;
end

t_fit = cyc_t(fit_idx);
A_fit = max(cyc_A(fit_idx), A_floor);

%% ── Robust regression on log amplitude ─────────────────────────────────
log_A = log(A_fit);

% Design matrix with intercept
X = [ones(n_fit, 1), t_fit];

% Use robustfit if available, otherwise fallback to regress with weights
try
    [b, stats] = robustfit(t_fit, log_A);
    gamma = b(2);
    intercept = b(1);
    % robustfit returns stats: ols_s, robust_s, etc.
    % For CI we use the OLS-based SE from stats
    if isstruct(stats)
        % Extract standard errors if available
        gamma_SE = stats.se(2);
    else
        % Fallback: compute SE from residuals manually
        residuals = log_A - (intercept + gamma * t_fit);
        sigma2 = sum(residuals.^2) / (n_fit - 2);
        XtX_inv = inv(X' * X);
        gamma_SE = sqrt(sigma2 * XtX_inv(2,2));
    end
catch
    % Fallback to ordinary regression
    [b, ~, ~, ~, stats_reg] = regress(log_A, X);
    gamma = b(2);
    intercept = b(1);
    gamma_SE = stats_reg(2);  % SE of coefficient
end

% 95% confidence interval
t_crit = tinv(0.975, n_fit - 2);  % two-sided 95%
gamma_CI_low = gamma - t_crit * gamma_SE;
gamma_CI_high = gamma + t_crit * gamma_SE;

%% ── Goodness of fit ────────────────────────────────────────────────────
residuals = log_A - (intercept + gamma * t_fit);
SS_res = sum(residuals.^2);
SS_tot = sum((log_A - mean(log_A)).^2);
R2 = 1 - SS_res / max(SS_tot, eps);
R2_adj = 1 - (1 - R2) * (n_fit - 1) / max(n_fit - 2, 1);

%% ── Durbin-Watson autocorrelation test ─────────────────────────────────
if n_fit > 3
    dw_num = sum(diff(residuals).^2);
    dw_den = sum(residuals.^2);
    dw_stat = dw_num / max(dw_den, eps);

    % Approximate p-value (one-sided, positive autocorrelation)
    % DW ≈ 2 means no autocorrelation; DW < 2 suggests positive autocorrelation
    % Use simplified approximation for small samples
    if dw_stat < 1.0
        gr.warning{end+1} = sprintf('Strong positive autocorrelation (DW=%.3f). Growth rate may be unreliable.', dw_stat);
        dw_pval = 0.01;  % significant
    elseif dw_stat < 1.5
        gr.warning{end+1} = sprintf('Moderate positive autocorrelation (DW=%.3f). Interpret with caution.', dw_stat);
        dw_pval = 0.05;
    elseif dw_stat > 2.5 && dw_stat < 3.0
        gr.warning{end+1} = sprintf('Moderate negative autocorrelation (DW=%.3f).', dw_stat);
        dw_pval = 0.05;
    elseif dw_stat >= 3.0
        gr.warning{end+1} = sprintf('Strong negative autocorrelation (DW=%.3f).', dw_stat);
        dw_pval = 0.01;
    else
        dw_pval = 0.5;  % not significant
    end
else
    dw_stat = NaN; dw_pval = NaN;
end

%% ── Window stability test ──────────────────────────────────────────────
if do_window_test && n_fit > 10
    win_len = max(5, round(n_fit * win_frac));
    if win_len < n_fit
        gamma_windows = zeros(n_windows, 1);
        for kw = 1:n_windows
            i_start = 1 + round((kw-1) * (n_fit - win_len) / max(n_windows-1, 1));
            i_end = min(i_start + win_len - 1, n_fit);
            idx_win = i_start:i_end;
            X_win = [ones(length(idx_win), 1), t_fit(idx_win)];
            try
                b_win = robustfit(t_fit(idx_win), log_A(idx_win));
                gamma_windows(kw) = b_win(2);
            catch
                gamma_windows(kw) = NaN;
            end
        end

        gamma_windows = gamma_windows(~isnan(gamma_windows));
        if length(gamma_windows) > 2
            gr.gamma_window_stats.mean = mean(gamma_windows);
            gr.gamma_window_stats.std = std(gamma_windows);
            gr.gamma_window_stats.min = min(gamma_windows);
            gr.gamma_window_stats.max = max(gamma_windows);
            gr.gamma_window_stats.rel_range = (max(gamma_windows) - min(gamma_windows)) / max(abs(mean(gamma_windows)), eps);
            gr.gamma_window_stats.gamma_values = gamma_windows;

            % Check sign consistency
            if ~all(gamma_windows > 0) && ~all(gamma_windows < 0)
                gr.warning{end+1} = 'Gamma sign not consistent across windows. Growth rate may not be stable.';
            end
            if gr.gamma_window_stats.rel_range > 1.0
                gr.warning{end+1} = sprintf('Gamma varies by %.0f%% across windows. Single-value estimate unreliable.', ...
                    gr.gamma_window_stats.rel_range * 100);
            end
        end
    end
else
    gr.gamma_window_stats = struct();
end

%% ── Derived quantities ─────────────────────────────────────────────────
% 10-cycle percentage amplitude change
gamma10_pct = 100 * (exp(gamma * 10 * T1) - 1);

% Characteristic times
if gamma > 0
    e_folding_time = 1 / gamma;
    doubling_time = log(2) / gamma;
    half_life = NaN;
elseif gamma < 0
    e_folding_time = NaN;
    doubling_time = NaN;
    half_life = log(2) / abs(gamma);
else
    e_folding_time = NaN;
    doubling_time = NaN;
    half_life = NaN;
end

%% ── Fit validity ───────────────────────────────────────────────────────
fit_valid = true;
if dw_stat < 1.0
    fit_valid = false;  % strong autocorrelation invalidates OLS assumptions
end
if n_fit < 10
    fit_valid = false;
    gr.warning{end+1} = 'Fewer than 10 cycles in fit window.';
end

%% ── Output assembly ────────────────────────────────────────────────────
gr.gamma = gamma;
gr.gamma_CI_low = gamma_CI_low;
gr.gamma_CI_high = gamma_CI_high;
gr.gamma_SE = gamma_SE;
gr.R2 = R2;
gr.R2_adj = R2_adj;
gr.dw_stat = dw_stat;
gr.dw_pval = dw_pval;
gr.fit_start = t_fit_start;
gr.fit_end = t_fit_end;
gr.n_cycles_fit = n_fit;
gr.fit_valid = fit_valid;
gr.residuals = residuals;
gr.gamma10_pct = gamma10_pct;
gr.e_folding_time = e_folding_time;
gr.doubling_time = doubling_time;
gr.half_life = half_life;
gr.intercept = intercept;

% Cleanup: if no warnings, set to empty cell
if isempty(gr.warning), gr.warning = {}; end
end
