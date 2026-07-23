function T = build_escape_result_table_v24(base, sweep, options)
% build_escape_result_table_v24 — Build MATLAB table for GUI display (v24)
%
% Constructs a MATLAB table with columns exactly matching the GUI ColumnName.
% NO cell-array mismatch. All columns documented with units.
%
% INPUT:
%   base    — result struct from compute_escape_analysis_v24 (base case)
%   sweep   — from run_escape_parameter_sweep_v24 (or empty)
%   options — (optional): .output_type — 'summary' | 'full' (default: 'full')
%
% OUTPUT:
%   T — MATLAB table with standardized columns

if nargin < 3, options = struct(); end

output_type = 'full';
if isfield(options, 'output_type'), output_type = options.output_type; end

%% ── Column definitions (standardized) ──────────────────────────────────
% These are the authoritative column names — GUI ColumnName MUST match these.
all_columns = {
    'Case',              'string';   % Case label
    'SweepVariable',     'string';   % 'q', 'zeta', or 'N/A'
    'SweepValue',        'double';   % numeric value
    'Unit',              'string';   % 'W/m2', 'modal_damping_ratio', ''
    'ModelType',         'string';   % 'closed_Euler_Bernoulli_beam', etc.
    'f1_Hz',             'double';   % first natural frequency
    'Period_s',          'double';   % structural period
    'A0_mm',             'double';   % initial cycle amplitude
    'Aend_mm',           'double';   % final cycle amplitude
    'AmplitudeRatio',    'double';   % Aend/A0
    'Gamma_sInv',        'double';   % growth rate [1/s]
    'GammaCI_Low',       'double';   % 95% CI lower
    'GammaCI_High',      'double';   % 95% CI upper
    'Gamma10_pct',       'double';   % 10-cycle percentage change
    'R2',                'double';   % coefficient of determination
    'FitStart_s',        'double';   % fit start time
    'FitEnd_s',          'double';   % fit end time
    'EFolding_s',        'double';   % e-folding time
    'Doubling_s',        'double';   % doubling time
    'SigmaEigen_sInv',   'double';   % eigenvalue sigma_max
    'StabilityAgreement','string';   % eigenvalue vs time-domain agreement
    'ChangePointDetected','double';  % logical
    'ChangePoint_s',     'double';   % change-point time
    'GammaDormant_sInv', 'double';   % pre-change-point gamma
    'GammaPost_sInv',    'double';   % post-change-point gamma
    'Acrit_mm',          'double';   % engineering threshold
    'ThresholdSource',   'string';   % threshold origin
    'EventStatus',       'string';   % 'observed' | 'right_censored'
    'EventTime_s',       'double';   % event time or NaN
    'ObservationEnd_s',  'double';   % observation window end
    'CensorType',        'string';   % 'right' | 'none' | 'interval'
    'ResponseRegime',    'string';   % regime classification
    'EvidenceLevel',     'string';   % 'A' | 'B' | 'C' | 'preliminary'
    'Warning',           'string';   % warning message
};

col_names = all_columns(:,1)';
col_types = all_columns(:,2)';

%% ── Helper: build one row ──────────────────────────────────────────────
    function row = build_row(case_label, sweep_var, sweep_val, unit_str, ...
            model_type, f1, T1, A0, Aend, amp_ratio, ...
            gamma_val, ci_low, ci_high, gamma10, R2_val, ...
            fit_s, fit_e, efolding, doubling, ...
            sigma_eig, stab_agree, cp_detected, cp_s, ...
            gamma_d, gamma_p, Acrit, thresh_src, ...
            event_stat, event_t, obs_end, censor_t, ...
            regime, evidence, warn_str)

        row = {case_label, sweep_var, sweep_val, unit_str, ...
            model_type, f1, T1, A0, Aend, amp_ratio, ...
            gamma_val, ci_low, ci_high, gamma10, R2_val, ...
            fit_s, fit_e, efolding, doubling, ...
            sigma_eig, stab_agree, cp_detected, cp_s, ...
            gamma_d, gamma_p, Acrit, thresh_src, ...
            event_stat, event_t, obs_end, censor_t, ...
            regime, evidence, warn_str};
    end

%% ── Build rows ─────────────────────────────────────────────────────────
n_cols = length(col_names);
rows = cell(0, n_cols);  % 0×N_cell — grows by vertical concatenation

% Base row
cp_det = false; cp_s = NaN; gamma_d = NaN; gamma_p = NaN;
if isfield(base, 'change_point') && isfield(base.change_point, 'has_change_point')
    cp_det = base.change_point.has_change_point;
    if cp_det
        cp_s = base.change_point.t_change;
        gamma_d = base.change_point.gamma_dormant;
        gamma_p = base.change_point.gamma_post;
    end
end
sigma_eig = NaN; stab_agree = 'N/A';
if isfield(base, 'linear_stability') && isfield(base.linear_stability, 'sigma_max')
    sigma_eig = base.linear_stability.sigma_max;
    stab_agree = base.linear_stability.gamma_comparison.agreement;
end
Acrit_mm = NaN; thresh_src = 'undefined';
if isfield(base, 'ev') && isfield(base.ev, 'A_crit') && ~isnan(base.ev.A_crit)
    Acrit_mm = base.ev.A_crit * 1000;
    thresh_src = base.ev.threshold_source;
end
A0_mm = NaN; Aend_mm = NaN; amp_ratio_val = NaN;
if isfield(base, 'cyc') && base.cyc.n_cycles > 0
    A0_mm = base.cyc.cyc_A(1) * 1000;
    Aend_mm = base.cyc.cyc_A(end) * 1000;
    if A0_mm > 0, amp_ratio_val = Aend_mm / A0_mm; end
end
warn_str = '';
if isfield(base, 'warning') && ~isempty(base.warning)
    if iscell(base.warning)
        warn_str = strjoin(base.warning, '; ');
    else
        warn_str = base.warning;
    end
end

rows(end+1, :) = build_row('Base', 'N/A', NaN, '', ...
    base.model_type, base.f1, base.T1, A0_mm, Aend_mm, amp_ratio_val, ...
    base.gamma, base.gamma_CI_low, base.gamma_CI_high, base.gamma10_pct, base.R2, ...
    base.fit_start, base.fit_end, base.e_folding_time, base.doubling_time, ...
    sigma_eig, stab_agree, cp_det, cp_s, ...
    gamma_d, gamma_p, Acrit_mm, thresh_src, ...
    base.event_status, base.t_event, base.t_end, base.censor_type, ...
    base.regime, base.evidence_level, warn_str);

% Flux sweep rows
if ~isempty(sweep) && isfield(sweep, 'flux_sweep')
    for i = 1:length(sweep.flux_sweep)
        fs = sweep.flux_sweep(i);
        event_stat = 'right_censored';
        if fs.event_observed, event_stat = 'observed'; end
        fs_warn = '';
        if isfield(fs, 'warning'), fs_warn = fs.warning; end
        rows(end+1, :) = build_row(...
            sprintf('Flux=%.0f', fs.flux), 'q', fs.flux, 'W/m2', ...
            base.model_type, base.f1, base.T1, NaN, NaN, NaN, ...
            fs.gamma, fs.gamma_CI_low, fs.gamma_CI_high, fs.gamma10_pct, NaN, ...
            NaN, NaN, NaN, NaN, ...
            NaN, 'N/A', false, NaN, NaN, NaN, ...
            NaN, 'undefined', event_stat, fs.t_event, fs.t_end, ...
            iif_str(fs.censored, 'right', 'none'), fs.regime, 'preliminary', fs_warn);
    end
end

% Damping sweep rows
if ~isempty(sweep) && isfield(sweep, 'damping_sweep')
    for i = 1:length(sweep.damping_sweep)
        ds = sweep.damping_sweep(i);
        event_stat = 'right_censored';
        if ds.event_observed, event_stat = 'observed'; end
        rows(end+1, :) = build_row(...
            sprintf('zeta=%.4f', ds.zeta), 'zeta', ds.zeta, 'modal_damping_ratio', ...
            base.model_type, base.f1, base.T1, NaN, NaN, NaN, ...
            ds.gamma, ds.gamma_CI_low, ds.gamma_CI_high, ds.gamma10_pct, NaN, ...
            NaN, NaN, NaN, NaN, ...
            NaN, 'N/A', false, NaN, NaN, NaN, ...
            NaN, 'undefined', event_stat, ds.t_event, ds.t_end, ...
            iif_str(ds.censored, 'right', 'none'), ds.regime, 'preliminary', '');
    end
end

%% ── Convert to MATLAB table ────────────────────────────────────────────
if isempty(rows)
    T = cell2table(cell(0, n_cols), 'VariableNames', col_names);
else
    assert(size(rows, 2) == n_cols, 'Row column count mismatch: %d vs %d names', size(rows,2), n_cols);
    T = cell2table(rows, 'VariableNames', col_names);
end

%% ── Summary table (subset of columns) ──────────────────────────────────
if strcmp(output_type, 'summary')
    summary_cols = {'Case', 'SweepVariable', 'SweepValue', 'Unit', ...
        'f1_Hz', 'Gamma_sInv', 'GammaCI_Low', 'GammaCI_High', ...
        'Gamma10_pct', 'R2', 'EventStatus', 'EventTime_s', ...
        'ObservationEnd_s', 'ResponseRegime', 'Warning'};
    T = T(:, intersect(summary_cols, T.Properties.VariableNames, 'stable'));
end
end

function s = iif_str(cond, t, f)
if cond, s = t; else, s = f; end
end
