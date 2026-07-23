function result = compute_growth_event_analysis_v25(params, modal, options)
% compute_growth_event_analysis_v25 — Amplitude Growth & Threshold-Event Analysis (v25)
%
% Replaces compute_escape_analysis_v23. Correctly separates:
%   - Cycle amplitude extraction (zero-crossing + Hilbert cross-check)
%   - Robust growth rate estimation (robustfit, 95% CI, R², DW)
%   - Change-point detection (BIC-based segmented regression)
%   - Engineering event detection (user-defined A_crit only)
%   - Linear stability eigenvalue analysis
%   - Regime classification (multi-criteria, no single hardcoded threshold)
%
% DOES NOT automatically label any response as "escape."
% "Nonlinear Escape Time" is reserved for models satisfying ALL conditions:
%   1. Nonlinear thermal-structural model
%   2. Significant change-point detected
%   3. Dormant + growth segments present
%   4. Segmented growth rates significantly different
%   5. Time-step and mesh convergence verified
%   6. Non-numerical energy drift
%   7. Literature case reproduced
%
% INPUT:
%   params  — standard parameter struct
%   modal   — (optional) from solve_structural_modes
%   options — (optional) struct:
%     .A_crit           — engineering amplitude limit [m]
%     .threshold_source — source of A_crit
%     .t_end_override   — override observation time [s]
%     .cross_section_type — 'closed' | 'open'
%     .run_sweeps       — run flux/damping sweeps (default: false)
%     .run_stability    — run linear stability (default: true)
%     .run_numerics     — run convergence checks (default: false)
%
% OUTPUT:
%   result — struct with fields:
%     .model_type, .f1, .T1, .t_vec, .u_dyn, ...
%     .cyc (cycle amplitude struct), .gr (growth rate struct), ...
%     .cp (change-point struct), .ev (engineering event struct), ...
%     .ls (linear stability struct), .nv (numerics validation struct), ...
%     .regime, .event_status, .gamma, .gamma_CI_low, .gamma_CI_high, ...
%     .gamma10_pct, .R2, .t_event, .censored, .censor_type, ...
%     .table (MATLAB table), .summary (cell array of strings)

if nargin < 2, modal = []; end
if nargin < 3, options = struct(); end

%% ── Resolve modal ──────────────────────────────────────────────────────
if isempty(modal)
    modal = solve_structural_modes_v25(params);
end
f1 = modal.frequencies(1);
T1 = 1 / f1;
L = modal.L;

%% ── Options ────────────────────────────────────────────────────────────
run_sweeps = false;
if isfield(options, 'run_sweeps'), run_sweeps = options.run_sweeps; end
run_stability = true;
if isfield(options, 'run_stability'), run_stability = options.run_stability; end
run_numerics = false;
if isfield(options, 'run_numerics'), run_numerics = options.run_numerics; end
cs_type = 'closed';
if isfield(options, 'cross_section_type'), cs_type = options.cross_section_type; end
if isfield(params, 'cross_section_type'), cs_type = params.cross_section_type; end
t_end_override = NaN;
if isfield(options, 't_end_override'), t_end_override = options.t_end_override; end
A_crit = NaN;
if isfield(options, 'A_crit'), A_crit = options.A_crit; end
threshold_source = 'undefined';
if isfield(options, 'threshold_source'), threshold_source = options.threshold_source; end

%% ── Model characterization ─────────────────────────────────────────────
result = struct();
result.model_type = sprintf('%s_Euler_Bernoulli_beam', cs_type);
result.structure_type = '1D_Euler_Bernoulli';
result.f1 = f1;
result.T1 = T1;
result.L = L;

% The beam model does NOT support the ANCF plate escape phenomenon
result.model_supports_nonlinear_escape = false;
result.model_supports_escape = false;
result.analysis_name = 'Growth rate and user-defined threshold-event time';
result.escape_note = ['The current linear Euler-Bernoulli model has no nonlinear attraction basin or escape boundary. ', ...
    'Only fitted amplitude growth/decay rate and a user-defined engineering threshold-crossing time are reported.'];

%% ── Run FEM simulation ─────────────────────────────────────────────────
ps = params;
if ~isnan(t_end_override)
    ps.t_end = t_end_override;
else
    ps.t_end = max(params.t_end, 1000);
end

try
    [~, u_fem, ~, ~, extra] = performThermalAnalysis_Enhanced_v25(ps);
    nd = size(u_fem, 1);
    Nt = size(u_fem, 2);
    t_vec = (0:ps.dt:(Nt-1)*ps.dt)';
    tip_tot = u_fem(nd-3, :)';

    % Quasi-static separation
    if isfield(extra, 'displacement_info') && ...
            isfield(extra.displacement_info, 'tip_quasi_static')
        tip_qs = extra.displacement_info.tip_quasi_static(:);
    else
        error('TIV:Growth:MissingQuasiStatic', ...
            ['Solver-provided quasi-static history is required. Moving-average ', ...
             'substitution is disabled because it changes the fitted growth rate.']);
    end

    % Baseline removal
    t0 = ps.heat_flux_start_time;
    if t0 > 3*T1 && sum(t_vec < t0) > 20
        u0_tot = median(tip_tot(t_vec < t0));
        u0_qs = median(tip_qs(t_vec < t0));
    else
        u0_tot = tip_tot(1);
        u0_qs = tip_qs(1);
    end
    u_dyn = (tip_tot - u0_tot) - (tip_qs - u0_qs);

    result.t_vec = t_vec;
    result.u_dyn = u_dyn;
    result.t_end = t_vec(end);

    % Thermal state data
    result.has_thermal_data = false;
    result.t_flux_stable = NaN;
    result.t_DeltaT_stable = NaN;
    result.t_thermal_moment_stable = NaN;
    result.thermal_stable = false;

    if isfield(extra, 'flutter_info') && isfield(extra.flutter_info, 'thermal_moment')
        M_T = extra.flutter_info.thermal_moment(:);
        result.has_thermal_moment = true;
        % Check thermal moment stability
        if length(M_T) > round(5*T1/ps.dt)
            M_T_recent = M_T(end-round(5*T1/ps.dt):end);
            dM_T = gradient(M_T_recent, ps.dt);
            rel_change = abs(mean(dM_T)) / max(abs(mean(M_T_recent)), 1e-15);
            if rel_change < 0.01  % 1% per sample
                result.thermal_stable = true;
                result.t_thermal_moment_stable = t_vec(end - round(5*T1/ps.dt));
            end
        end
    end

    %% ── 1. Cycle amplitude extraction ──────────────────────────────────
    cyc_opts = struct('method', 'both', 'envelope_tol', 5);
    result.cyc = extract_cycle_amplitude_v24(t_vec, u_dyn, T1, cyc_opts);

    %% ── 2. Amplitude floor (numerical only) ────────────────────────────
    A_floor = max(1e-7 * L, ps.dt * 1e-6);

    %% ── 3. Noise estimation (pre-load, if available) ───────────────────
    A_noise = NaN;
    if t0 > 3*T1 && sum(result.cyc.cyc_t < t0) > 3
        A_pre = result.cyc.cyc_A(result.cyc.cyc_t < t0);
        if ~isempty(A_pre)
            A_noise = median(A_pre);
        end
    end

    %% ── 4. Growth rate estimation ──────────────────────────────────────
    t_fit_start = t0 + ps.heat_flux_rise_time + 3*T1;
    if result.thermal_stable && ~isnan(result.t_thermal_moment_stable)
        t_fit_start = max(t_fit_start, result.t_thermal_moment_stable);
    end

    gr_opts = struct(...
        'fit_start', t_fit_start, ...
        'A_floor', A_floor, ...
        'window_stability_test', true);
    result.gr = estimate_growth_rate_robust_v24(...
        result.cyc.cyc_t, result.cyc.cyc_A, T1, gr_opts);

    %% ── 5. Change-point detection ──────────────────────────────────────
    cp_opts = struct(...
        'min_segment_cycles', 10, ...
        'delta_BIC_threshold', 6, ...
        'A_floor', A_floor, ...
        't_exclude_start', t0);
    result.cp = detect_change_point_v24(...
        result.cyc.cyc_t, result.cyc.cyc_A, T1, cp_opts);

    %% ── 6. Engineering event detection ─────────────────────────────────
    ev_opts = struct(...
        'A_crit', A_crit, ...
        'threshold_source', threshold_source, ...
        'A_noise', A_noise, ...
        'A_floor', A_floor, ...
        't_exclude_start', t0);
    if ~isnan(result.gr.gamma) && result.gr.gamma > 0
        ev_opts.gamma = result.gr.gamma;
    end
    result.ev = detect_engineering_event_v24(...
        result.cyc.cyc_t, result.cyc.cyc_A, ev_opts);

    %% ── 7. Linear stability (if requested) ─────────────────────────────
    if run_stability
        ls_opts = struct('cross_section_type', cs_type);
        if ~isnan(result.gr.gamma)
            ls_opts.gamma_time_domain = result.gr.gamma;
        end
        result.ls = compute_linear_stability_v25(params, modal, ls_opts);
    else
        result.ls = struct('sigma_max', NaN, 'warning', 'Linear stability not run.');
    end

    %% ── 8. Regime classification ───────────────────────────────────────
    class_opts = struct(...
        't_end', result.t_end, ...
        'change_point_result', result.cp, ...
        'event_result', result.ev, ...
        'linear_stability', result.ls, ...
        'thermal_stable', result.thermal_stable);
    result.regime_info = classify_amplitude_regime_v24(...
        result.gr, result.cyc, class_opts);

    %% ── Flatten key fields for easy access ─────────────────────────────
    result.gamma = result.gr.gamma;
    result.gamma_CI_low = result.gr.gamma_CI_low;
    result.gamma_CI_high = result.gr.gamma_CI_high;
    result.gamma_SE = result.gr.gamma_SE;
    result.R2 = result.gr.R2;
    result.fit_start = result.gr.fit_start;
    result.fit_end = result.gr.fit_end;
    result.gamma10_pct = result.gr.gamma10_pct;
    result.e_folding_time = result.gr.e_folding_time;
    result.doubling_time = result.gr.doubling_time;
    result.half_life = result.gr.half_life;
    result.fit_valid = result.gr.fit_valid;
    if result.fit_valid && isfinite(result.gamma_CI_low) && isfinite(result.gamma_CI_high)
        if result.gamma_CI_low > 0
            result.regime = 'unstable_growth';
        elseif result.gamma_CI_high < 0
            result.regime = 'stable_decay';
        else
            result.regime = 'marginal_or_limit_cycle_candidate';
        end
    else
        result.regime = 'indeterminate';
    end

    result.t_event = result.ev.t_event;
    result.event_observed = result.ev.event_observed;
    result.censored = ~result.ev.event_observed;
    result.censor_type = result.ev.censor_type;
    result.A_crit = result.ev.A_crit;
    result.A_noise = result.ev.A_noise;
    result.A_floor = A_floor;
    result.threshold_source = result.ev.threshold_source;

    result.event_status = result.regime_info.event_status;
    result.regime_classifier_aux = result.regime_info.regime;
    result.evidence_level = 'preliminary';

    result.warning = [result.gr.warning, result.regime_info.regime_detail];
    if ~isempty(result.cyc.envelope_warning)
        result.warning{end+1} = result.cyc.envelope_warning;
    end
    if ~isempty(result.ls.warning)
        result.warning{end+1} = result.ls.warning;
    end

    result.valid = true;

catch ME
    result.valid = false;
    result.warning = {ME.message};
    result.gamma = NaN; result.gamma_CI_low = NaN; result.gamma_CI_high = NaN;
    result.gamma10_pct = NaN; result.R2 = NaN; result.e_folding_time = NaN;
    result.doubling_time = NaN; result.fit_valid = false;
    result.t_event = NaN; result.event_observed = false;
    result.censored = true; result.censor_type = 'right';
    result.regime = 'indeterminate'; result.event_status = 'right_censored';
    result.A_crit = NaN; result.A_noise = NaN; result.A_floor = NaN;
    result.t_end = NaN; result.evidence_level = 'INVALID';
    result.cyc = struct('n_cycles',0,'cyc_A',[],'cyc_t',[]);
    result.gr = struct('gamma',NaN,'gamma_CI_low',NaN,'gamma_CI_high',NaN,'R2',NaN,'fit_valid',false);
    result.cp = struct('has_change_point',false);
    result.ev = struct('event_observed',false,'A_crit',NaN);
    result.ls = struct('sigma_max',NaN,'warning','','gamma_comparison',struct('agreement','N/A'));
    result.table = table();
    result.diag = {'ERROR in compute_growth_event_analysis_v25'; ME.message};
    result.sweep = struct();
    return;
end

%% ── 9. Numerical convergence (if requested) ────────────────────────────
if run_numerics
    result.nv = validate_escape_numerics_v24(params, result);
else
    result.nv = struct('resolved', false, 'warning', 'Numerical convergence not checked.');
end

%% ── 10. Parameter sweeps (if requested) ────────────────────────────────
if run_sweeps
    sweep_opts = struct(...
        't_end_sweep', 500, ...
        'A_crit', A_crit, ...
        'find_critical', true);
    result.sweep = run_growth_parameter_sweep_v25(params, modal, sweep_opts);
else
    result.sweep = struct();
end

%% ── 11. Build standardized table ───────────────────────────────────────
result.table = build_escape_result_table_v24(result, result.sweep);

%% ── 12. Diagnostic summary ─────────────────────────────────────────────
try
    result.diag = build_diagnostic_summary(result, params, cs_type);
catch ME_diag
    result.diag = {'Diagnostic summary build failed'; ME_diag.message};
end
end

%% ══════════════════════════════════════════════════════════════════════════
function diag = build_diagnostic_summary(result, params, cs_type)
% Build diagnostic summary text
diag = {'Diagnostic summary placeholder'};  % default in case of error
lines = {};
lines{end+1} = '===== Amplitude Growth & Threshold-Event Analysis (v25) =====';
lines{end+1} = '';

% Model
lines{end+1} = '【Model】';
lines{end+1} = sprintf('  Structure: 1D Euler-Bernoulli beam (%s section)', cs_type);
lines{end+1} = sprintf('  Nonlinear escape support: %s', iif(result.model_supports_nonlinear_escape, 'YES', 'NO (ANCF plate required)'));
lines{end+1} = sprintf('  Heat flux mode: %s, max=%.0f W/m²', params.heat_flux_mode, params.heat_flux_max);
lines{end+1} = sprintf('  Damping: zeta=%.4f (modal damping ratio via Rayleigh)', params.mu);
lines{end+1} = sprintf('  Observation: %.0f s', result.t_end);
lines{end+1} = '';

% Base response
lines{end+1} = '【Base Response】';
lines{end+1} = sprintf('  f1 = %.6f Hz, T1 = %.2f s', result.f1, result.T1);
if result.cyc.n_cycles > 0
    lines{end+1} = sprintf('  A0 = %.2f mm, Aend = %.2f mm', ...
        result.cyc.cyc_A(1)*1000, result.cyc.cyc_A(end)*1000);
    lines{end+1} = sprintf('  Amplitude ratio Aend/A0 = %.2f', ...
        result.cyc.cyc_A(end)/max(result.cyc.cyc_A(1), 1e-15));
end
if ~isnan(result.gamma)
    lines{end+1} = sprintf('  gamma = %.2e [%.2e, %.2e] 1/s (95%% CI)', ...
        result.gamma, result.gamma_CI_low, result.gamma_CI_high);
    lines{end+1} = sprintf('  R² = %.4f, DW = %.2f', result.R2, result.gr.dw_stat);
    lines{end+1} = sprintf('  10-cycle change = %.1f%%', result.gamma10_pct);
    if ~isnan(result.e_folding_time)
        lines{end+1} = sprintf('  e-folding time = %.0f s, doubling time = %.0f s', ...
            result.e_folding_time, result.doubling_time);
    end
    if ~isnan(result.half_life)
        lines{end+1} = sprintf('  half-life = %.0f s', result.half_life);
    end
end
lines{end+1} = '';

% Thermal state
lines{end+1} = '【Thermal State】';
if result.thermal_stable
    lines{end+1} = sprintf('  Thermal moment stable at t ≈ %.0f s', result.t_thermal_moment_stable);
    lines{end+1} = '  Fit window within thermally-stable region.';
else
    lines{end+1} = '  Thermal moment stability NOT confirmed.';
    lines{end+1} = '  Growth may include forced-transient component.';
end
lines{end+1} = '';

% Stability
lines{end+1} = '【Stability】';
if ~isnan(result.ls.sigma_max)
    lines{end+1} = sprintf('  sigma_max = %.2e 1/s (eigenvalue)', result.ls.sigma_max);
    lines{end+1} = sprintf('  Agreement: %s', result.ls.gamma_comparison.agreement);
else
    lines{end+1} = '  Eigenvalue analysis: not available';
end
lines{end+1} = '';

% Change point
lines{end+1} = '【Change Point】';
if result.cp.has_change_point
    lines{end+1} = sprintf('  DETECTED at t_c = %.1f s (ΔBIC = %.1f)', ...
        result.cp.t_change, result.cp.delta_BIC);
    lines{end+1} = sprintf('  gamma_dormant = %.2e, gamma_post = %.2e 1/s', ...
        result.cp.gamma_dormant, result.cp.gamma_post);
else
    lines{end+1} = sprintf('  No significant change-point detected (%s).', result.cp.significance);
end
lines{end+1} = '';

% Engineering event
lines{end+1} = '【Engineering Event】';
if ~isnan(result.A_crit)
    lines{end+1} = sprintf('  A_crit = %.2f mm (source: %s)', result.A_crit*1000, result.threshold_source);
    if result.event_observed
        lines{end+1} = sprintf('  Event OBSERVED at t = %.1f s', result.t_event);
    else
        lines{end+1} = sprintf('  Event NOT OBSERVED (right-censored at %.0f s)', result.t_end);
    end
else
    lines{end+1} = '  No A_crit defined. Only growth rate available.';
end
lines{end+1} = '';

% Classification
lines{end+1} = '【Classification】';
lines{end+1} = sprintf('  Regime: %s', result.regime);
lines{end+1} = sprintf('  Event status: %s', result.event_status);
lines{end+1} = '';

% Limitations
lines{end+1} = '【Limitations】';
lines{end+1} = '  - Weak positive growth ≠ escape';
lines{end+1} = '  - Right-censored ≠ stable';
lines{end+1} = '  - Boley number = TIV intensity indicator, NOT flutter threshold';
lines{end+1} = '  - ANCF thick plate escape trends NOT validated by current beam model';
if result.censored
    lines{end+1} = sprintf('  - Observation ended at %.0f s without reaching event', result.t_end);
end

diag = lines;
end

function s = iif(cond, t, f)
if cond, s = t; else, s = f; end
end
