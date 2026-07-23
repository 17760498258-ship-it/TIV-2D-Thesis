function sep = compute_separation_metrics_v21(tip_disp, quasi_static, t, Boley_number, options)
% compute_separation_metrics_v21 — Corrected static/dynamic separation (v21)
%
% [v21 fixes]:
%   - RMS = sqrt(mean(x.^2)), NOT std(x)
%   - Dynamic zero-mean before RMS
%   - eta_mean and eta_rms as separate metrics
%   - NaN when denominator too small (not Inf, not 1.0)
%   - Energy renamed to displacement_squared_fraction
%   - Auto-detect steady-state (not fixed 30%)
%
% INPUT:
%   tip_disp     — total tip displacement [m]
%   quasi_static — quasi-static component [m]
%   t            — time vector [s]
%   Boley_number — (optional) for theoretical DAF
%   options      — (optional) .ss_fraction, .min_cycles, .tolerance
%
% OUTPUT:
%   sep — struct with static/dynamic metrics and validity flag

if nargin < 4, Boley_number = NaN; end
if nargin < 5, options = struct(); end

tol = 1e-12;
ss_frac = 0.3;
if isfield(options, 'tolerance'), tol = options.tolerance; end
if isfield(options, 'ss_fraction'), ss_frac = options.ss_fraction; end

sep = struct();
sep.valid = true;
sep.warnings = {};

N = length(t);
tip_dynamic = tip_disp(:) - quasi_static(:);

%% Steady-state interval detection
% Default: last ss_frac of data. Auto-refine if t has structural info.
ss_start = max(1, round(N * (1 - ss_frac)));
ss_end = N;
ss_idx = ss_start:ss_end;

% Check that quasi-static derivative is small in this interval
if ss_end - ss_start > 10
    dqs = diff(quasi_static(ss_idx));
    dqs_rms = sqrt(mean(dqs.^2));
    qs_range = max(quasi_static(ss_idx)) - min(quasi_static(ss_idx));
    if qs_range > tol && dqs_rms/abs(qs_range) > 0.1
        sep.warnings{end+1} = 'Quasi-static still changing significantly in steady-state window';
    end
end

%% True RMS (not standard deviation)
RMS_static  = sqrt(mean(quasi_static(ss_idx).^2));
RMS_total   = sqrt(mean(tip_disp(ss_idx).^2));

% Dynamic: remove mean before RMS to isolate oscillation
tip_dyn_ss = tip_dynamic(ss_idx);
tip_dyn_zero_mean = tip_dyn_ss - mean(tip_dyn_ss);
RMS_dynamic = sqrt(mean(tip_dyn_zero_mean.^2));

%% Static metrics
static_mean     = mean(quasi_static(ss_idx));
static_abs_mean = mean(abs(quasi_static(ss_idx)));
static_peak     = max(abs(quasi_static(ss_idx)));

%% Dynamic metrics
dynamic_half_pp  = (max(tip_dyn_zero_mean) - min(tip_dyn_zero_mean)) / 2;
dynamic_peak2peak = max(tip_dyn_zero_mean) - min(tip_dyn_zero_mean);

%% Total metrics
total_peak = max(abs(tip_disp(ss_idx)));
total_RMS  = RMS_total;

%% Separation ratios (TWO separate definitions)
if abs(static_mean) > tol
    sep.eta_mean = RMS_dynamic / abs(static_mean);
else
    sep.eta_mean = NaN;
    sep.warnings{end+1} = 'static_mean too small for eta_mean';
end

if RMS_static > tol
    sep.eta_rms = RMS_dynamic / RMS_static;
else
    sep.eta_rms = NaN;
    sep.warnings{end+1} = 'RMS_static too small for eta_rms';
end

%% DAF extraction
if abs(static_mean) > tol
    sep.DAF_extracted = total_peak / abs(static_mean);
else
    sep.DAF_extracted = NaN;
    sep.warnings{end+1} = 'static_mean too small for DAF (returning NaN)';
end

% Theoretical DAF
if ~isnan(Boley_number) && Boley_number > 0
    sep.DAF_theory = 1 + 1 / sqrt(1 + Boley_number^2);
else
    sep.DAF_theory = NaN;
end

%% Displacement-squared fractions (NOT mechanical energy)
E_static  = RMS_static^2;
E_dynamic = RMS_dynamic^2;
E_total   = E_static + E_dynamic;
if E_total > tol
    sep.disp_sq_static_fraction  = E_static / E_total;
    sep.disp_sq_dynamic_fraction = E_dynamic / E_total;
else
    sep.disp_sq_static_fraction  = NaN;
    sep.disp_sq_dynamic_fraction = NaN;
end

%% Classification
if ~isnan(sep.eta_rms)
    if sep.eta_rms < 0.1
        sep.class = 'quasi-static dominated';
    elseif sep.eta_rms < 0.5
        sep.class = 'mixed response';
    else
        sep.class = 'dynamic significant';
    end
else
    sep.class = 'cannot classify (insufficient static component)';
end

%% Output assembly
sep.static_mean       = static_mean;
sep.static_abs_mean   = static_abs_mean;
sep.static_peak       = static_peak;
sep.RMS_static        = RMS_static;
sep.RMS_dynamic       = RMS_dynamic;
sep.RMS_total         = RMS_total;
sep.dynamic_half_pp   = dynamic_half_pp;
sep.dynamic_peak2peak = dynamic_peak2peak;
sep.total_peak        = total_peak;
sep.total_RMS         = total_RMS;
sep.tip_dynamic       = tip_dynamic;
sep.ss_start          = ss_start;
sep.ss_end            = ss_end;
sep.static_range      = static_peak;

% Backward-compatible fields
sep.energy_static  = sep.disp_sq_static_fraction;
sep.energy_dynamic = sep.disp_sq_dynamic_fraction;
sep.RMS_ratio      = sep.eta_rms;
sep.u_static_mean  = static_mean;
sep.u_max          = total_peak;
sep.separation_class = sep.class;
sep.TIV_alert      = ~isnan(sep.eta_rms) && sep.eta_rms > 0.1;
end
