function result = compute_boley_analysis_v22(params, modal, thermal, dynamic, options)
% compute_boley_analysis_v22 — Unified Boley analysis with 3 definitions (v22)
%
% DEFINITIONS:
%   Classical:  B_cla = omega1 * tau_th
%   RSS:        tau_RSS = sqrt(tau_th^2 + tau_r^2), B_RSS = omega1 * tau_RSS
%   FEM:        63.2% rise time from cross-section temperature difference
%               (exponential fit if non-monotonic), B_FEM = omega1 * tau_FEM
%
% DAF:
%   Classical:  DAF = 1 + 1/sqrt(1 + B^2)
%   FEM:        DAF_FEM = max(|u_total(event_window)|) / max(|u_qs(event_window)|)
%
% REFERENCE:
%   Boley (1956,1972) — B = omega1*tau, DAF formula
%   Wang et al. (2022) — effective Boley from FEM temperature difference data
%   Bicer et al. (2022) — multi-flux-form TIV theory extension
%
% OUTPUT: result struct with .classical, .rss, .fem, .error, .summary, .figure_data

if nargin < 5, options = struct(); end

%% Extract core parameters
f1 = modal.frequencies(1);
omega1 = modal.omega(1);
tau_r = params.heat_flux_rise_time;
% Only reset to zero for ACTUAL step/constant heating, not for tau_r scans
if (strcmp(params.heat_flux_mode, 'step') || strcmp(params.heat_flux_mode, 'constant')) ...
        && tau_r <= 0.01
    tau_r = 1e-6;  % effectively instantaneous
end

%% --- Classical Boley ---
b_cla = evaluate_boley(params, modal);
tau_th = b_cla.tau_th_classical;
B_cla = b_cla.B_classical;
DAF_cla = 1 + 1 / sqrt(1 + B_cla^2);

%% --- RSS Engineering Estimate ---
tau_RSS = sqrt(tau_th^2 + tau_r^2);
B_RSS = omega1 * tau_RSS;
DAF_RSS = 1 + 1 / sqrt(1 + B_RSS^2);

%% --- FEM Effective (from temperature field) ---
tau_FEM = NaN;
B_FEM = NaN;
DAF_FEM = NaN;
fem_valid = false;
fem_method = 'none';

if nargin >= 3 && ~isempty(thermal) && isfield(thermal, 'T') && ~isempty(thermal.T)
    tmap = get_temperature_dof_map_v22(thermal, modal, params);

    if tmap.has_harmonics
        TD_tip = tmap.delta_T_cs_tip;  % cross-section TD at tip
        t_vec = thermal.t(:);
        t0 = params.heat_flux_start_time;

        % Check monotonicity
        dTD = diff(TD_tip);
        is_monotonic = all(dTD(round(length(dTD)*0.1):end) >= -1e-12);

        if is_monotonic
            % 63.2% method
            TD_ss = TD_tip(end);
            if TD_ss > 1e-6
                target = 0.632 * TD_ss;
                idx63 = find(TD_tip >= target, 1, 'first');
                if ~isempty(idx63) && idx63 > 1
                    tau_FEM = t_vec(idx63) - t0;
                    fem_method = '63.2%-rise';
                    fem_valid = true;
                end
            end
        end

        if ~fem_valid && length(TD_tip) > 20
            % Exponential fit: TD(t) = TD_ss * (1 - exp(-(t-t0)/tau))
            t_rel = t_vec(t_vec >= t0) - t0;
            TD_rel = TD_tip(t_vec >= t0);
            if length(t_rel) > 10 && max(TD_rel) > 1e-6
                TD_norm = TD_rel / max(TD_rel);
                % Fit: log(1 - TD_norm) = -(t-t0)/tau for rising portion
                rising_idx = TD_norm < 0.95 & TD_norm > 0.05 & t_rel > 0;
                if sum(rising_idx) > 5
                    y = log(max(1 - TD_norm(rising_idx), 1e-10));
                    X = [t_rel(rising_idx), ones(sum(rising_idx),1)];
                    coef = X \ y;
                    tau_fit = -1 / coef(1);
                    if tau_fit > 0 && tau_fit < t_rel(end) * 10
                        tau_FEM = tau_fit;
                        fem_method = 'exponential-fit';
                        fem_valid = true;
                    end
                end
            end
        end
    else
        % No harmonics: use mean temperature difference (axial)
        TD_axial = abs(tmap.T_tip - tmap.T_root);
        if max(TD_axial) > 1e-3
            is_mono = all(diff(TD_axial(round(length(TD_axial)*0.1):end)) >= -1e-12);
            if is_mono
                target = 0.632 * max(TD_axial);
                idx63 = find(TD_axial >= target, 1, 'first');
                if ~isempty(idx63) && idx63 > 1
                    tau_FEM = thermal.t(idx63) - params.heat_flux_start_time;
                    fem_method = '63.2%-axial-TD';
                    fem_valid = true;
                end
            end
        end
    end

    if fem_valid && tau_FEM > 1e-6
        B_FEM = omega1 * tau_FEM;
        DAF_FEM_theory = 1 + 1 / sqrt(1 + B_FEM^2);
    end
end

%% --- FEM DAF (from displacement) ---
if nargin >= 4 && ~isempty(dynamic) && isfield(dynamic, 'tip_total') && isfield(dynamic, 'tip_quasi_static')
    % Use event window: from heat_flux_start to rise_end + 5*T1
    t0 = params.heat_flux_start_time;
    tr_end = t0 + max(tau_r, 1e-6);
    T1 = 1 / f1;
    ev_start = max(1, find(dynamic.t >= t0, 1, 'first'));
    ev_end = min(length(dynamic.t), find(dynamic.t <= tr_end + 5*T1, 1, 'last'));
    if ev_end > ev_start + 10
        u_tot_win = dynamic.tip_total(ev_start:ev_end);
        u_qs_win  = dynamic.tip_quasi_static(ev_start:ev_end);
        u_qs_peak = max(abs(u_qs_win));
        if u_qs_peak > 1e-12
            DAF_FEM = max(abs(u_tot_win)) / u_qs_peak;
        end
    end
end

%% --- Error analysis ---
if fem_valid && ~isnan(B_FEM) && B_FEM > 0
    err_B = abs(B_RSS - B_FEM) / B_FEM * 100;
    if ~isnan(DAF_FEM) && DAF_FEM > 0
        err_DAF = abs(DAF_RSS - DAF_FEM) / DAF_FEM * 100;
    else
        err_DAF = NaN;
        if ~isnan(DAF_FEM_theory)
            DAF_FEM = DAF_FEM_theory;
            err_DAF = abs(DAF_RSS - DAF_FEM) / DAF_FEM * 100;
        end
    end
else
    err_B = NaN;
    err_DAF = NaN;
end

%% --- Region classification ---
if B_RSS < 1
    region = 'Dynamic Region (B < 1)';
    rec_method = 'Full transient FEM required. Inertia effects dominate.';
    ampl_level = 'High — DAF > 1.7';
elseif B_RSS <= 10
    region = 'Transition Region (1 <= B <= 10)';
    rec_method = 'Coupled thermal-structural FEM recommended.';
    ampl_level = sprintf('Moderate — DAF = %.2f', DAF_RSS);
else
    region = 'Quasi-static Region (B > 10)';
    rec_method = 'Sequential (uncoupled) analysis sufficient.';
    ampl_level = sprintf('Low — DAF = %.3f (near 1.0)', DAF_RSS);
end

% RSS accuracy
if ~isnan(err_B)
    if err_B < 10
        rss_acc = sprintf('Good (error %.1f%%)', err_B);
    elseif err_B < 30
        rss_acc = sprintf('Moderate (error %.1f%%)', err_B);
    else
        rss_acc = sprintf('Poor (error %.1f%% — use FEM)', err_B);
    end
else
    rss_acc = 'Cannot assess (FEM data unavailable)';
end

% FEM verification
if fem_valid
    fem_status = sprintf('Verified (%s, tau_FEM=%.1f s)', fem_method, tau_FEM);
else
    fem_status = 'Not available — run full thermal simulation';
end

%% --- Output assembly ---
result = struct();

result.classical = struct('tau_th', tau_th, 'B', B_cla, 'DAF', DAF_cla);
result.rss = struct('tau_th', tau_th, 'tau_r', tau_r, 'tau_RSS', tau_RSS, 'B', B_RSS, 'DAF', DAF_RSS);
result.fem = struct('tau_FEM', tau_FEM, 'B', B_FEM, 'DAF', DAF_FEM, 'valid', fem_valid, 'method', fem_method);
result.error = struct('err_B_pct', err_B, 'err_DAF_pct', err_DAF);

result.summary = struct(...
    'region', region, ...
    'recommended_method', rec_method, ...
    'amplitude_level', ampl_level, ...
    'tau_r_influence', sprintf('tau_r=%.1f s -> tau_RSS=%.1f s (%.0f%% increase over classical)', tau_r, tau_RSS, (tau_RSS/tau_th-1)*100), ...
    'rss_accuracy', rss_acc, ...
    'fem_status', fem_status);

% Figure data for GUI
result.figure_data = struct();
result.figure_data.tau_r = tau_r;
result.figure_data.tau_th = tau_th;
result.figure_data.tau_RSS = tau_RSS;
result.figure_data.tau_FEM = tau_FEM;
result.figure_data.B_cla = B_cla;
result.figure_data.B_RSS = B_RSS;
result.figure_data.B_FEM = B_FEM;
result.figure_data.DAF_cla = DAF_cla;
result.figure_data.DAF_RSS = DAF_RSS;
result.figure_data.DAF_FEM = DAF_FEM;
result.figure_data.err_B = err_B;
result.figure_data.err_DAF = err_DAF;
result.figure_data.omega1 = omega1;
result.figure_data.f1 = f1;
result.timestamp = datestr(now);
end
