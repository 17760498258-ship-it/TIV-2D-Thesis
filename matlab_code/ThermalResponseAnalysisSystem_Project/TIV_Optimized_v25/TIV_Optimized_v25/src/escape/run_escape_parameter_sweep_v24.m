function sweep = run_escape_parameter_sweep_v24(params, modal, options)
% run_escape_parameter_sweep_v24 — Parameter sweep for heat flux & damping (v24.1)
% [v24.1] Fixed: template pre-allocation prevents struct field mismatch.
% Normalize function ensures all records share the same field set.

if nargin < 3, options = struct(); end

%% ── Options ────────────────────────────────────────────────────────────
t_end_sweep = 500;
if isfield(options, 't_end_sweep'), t_end_sweep = options.t_end_sweep; end
find_crit = true;
if isfield(options, 'find_critical'), find_crit = options.find_critical; end

%% ── Templates ──────────────────────────────────────────────────────────
flux_template = struct(...
    'flux',            NaN, ...   % [W/m²]
    'unit',            'W/m2', ...% string
    'gamma',           NaN, ...   % [s⁻¹]
    'gamma_CI_low',    NaN, ...
    'gamma_CI_high',   NaN, ...
    'gamma10_pct',     NaN, ...   % [%]
    'event_observed',  false, ...
    't_event',         NaN, ...   % [s]
    't_end',           NaN, ...   % [s]
    'censored',        true, ...
    'regime',          '', ...
    'is_stress_test',  false, ...
    'warning',         '', ...
    'status',          '');       % 'success' | 'failed'

damping_template = struct(...
    'zeta',            NaN, ...   % dimensionless
    'unit',            'modal_damping_ratio', ...
    'gamma',           NaN, ...
    'gamma_CI_low',    NaN, ...
    'gamma_CI_high',   NaN, ...
    'gamma10_pct',     NaN, ...
    'event_observed',  false, ...
    't_event',         NaN, ...
    't_end',           NaN, ...
    'censored',        true, ...
    'regime',          '', ...
    'status',          '');

%% ── Flux sweep ────────────────────────────────────────────────────────
if isfield(options, 'flux_values')
    flux_values = options.flux_values;
else
    flux_values = [500, 1000, 1372, 1700, 2000, 2500, 3000];
end
stress_test_threshold = 2500;
nF = length(flux_values);
sweep.flux_sweep = repmat(flux_template, nF, 1);

fprintf('[run_escape_parameter_sweep_v24] Flux sweep: %d values...\n', nF);
for i = 1:nF
    qi = flux_values(i);
    fs = flux_template;  % start from template
    fs.flux = qi;
    fs.t_end = t_end_sweep;
    fs.is_stress_test = (qi >= stress_test_threshold);
    if fs.is_stress_test
        fs.warning = sprintf('HIGH-FLUX STRESS TEST: q=%.0f (%.1fx solar const)', qi, qi/1372);
    end

    % [v24.1] Set run_sweeps=false to prevent recursive sweep calls
    case_opts = struct('run_sweeps', false, 'run_stability', false, 't_end_override', t_end_sweep);
    p_test = params;
    p_test.heat_flux_max = qi;
    p_test.t_end = t_end_sweep;

    try
        res_i = compute_escape_analysis_v24(p_test, modal, case_opts);
        fs.gamma = res_i.gamma;
        fs.gamma_CI_low = res_i.gamma_CI_low;
        fs.gamma_CI_high = res_i.gamma_CI_high;
        fs.gamma10_pct = res_i.gamma10_pct;
        fs.event_observed = res_i.event_observed;
        fs.t_event = res_i.t_event;
        fs.censored = res_i.censored;
        fs.regime = res_i.regime;
        fs.status = 'success';
    catch ME
        fs.status = 'failed';
        fs.warning = ME.message;
        fprintf('[run_escape_parameter_sweep_v24] Flux %d (%.0f W/m2) FAILED: %s\n', i, qi, ME.message);
    end

    sweep.flux_sweep(i) = orderfields(fs, flux_template);
end
sweep.n_censored_flux = sum([sweep.flux_sweep.censored]);

%% ── Damping sweep ─────────────────────────────────────────────────────
if isfield(options, 'damping_values')
    damping_values = options.damping_values;
else
    damping_values = [0.001, 0.005, 0.01, 0.02, 0.05, 0.10];
end
nD = length(damping_values);
sweep.damping_sweep = repmat(damping_template, nD, 1);

fprintf('[run_escape_parameter_sweep_v24] Damping sweep: %d values...\n', nD);
for i = 1:nD
    zi = damping_values(i);
    ds = damping_template;
    ds.zeta = zi;
    ds.t_end = t_end_sweep;

    case_opts = struct('run_sweeps', false, 'run_stability', false, 't_end_override', t_end_sweep);
    p_test = params;
    p_test.mu = zi;
    p_test.t_end = t_end_sweep;

    try
        res_i = compute_escape_analysis_v24(p_test, modal, case_opts);
        ds.gamma = res_i.gamma;
        ds.gamma_CI_low = res_i.gamma_CI_low;
        ds.gamma_CI_high = res_i.gamma_CI_high;
        ds.gamma10_pct = res_i.gamma10_pct;
        ds.event_observed = res_i.event_observed;
        ds.t_event = res_i.t_event;
        ds.censored = res_i.censored;
        ds.regime = res_i.regime;
        ds.status = 'success';
    catch ME
        ds.status = 'failed';
        fprintf('[run_escape_parameter_sweep_v24] Damping %d (zeta=%.4f) FAILED: %s\n', i, zi, ME.message);
    end

    sweep.damping_sweep(i) = orderfields(ds, damping_template);
end
sweep.n_censored_damp = sum([sweep.damping_sweep.censored]);

%% ── Zero-growth crossing estimates (NOT strict critical thresholds) ────
sweep.q_gamma0_interp = NaN;
sweep.q_gamma0_status = 'not_bracketed';
if find_crit
    gF = [sweep.flux_sweep.gamma]';
    valid_f = strcmp({sweep.flux_sweep.status}', 'success') & isfinite(gF);
    if sum(valid_f) >= 2
        gFv = gF(valid_f); qv = flux_values(valid_f);
        idx = find(gFv(1:end-1).*gFv(2:end) <= 0, 1, 'first');
        if ~isempty(idx)
            sweep.q_gamma0_interp = qv(idx) - gFv(idx)*(qv(idx+1)-qv(idx))/(gFv(idx+1)-gFv(idx));
            sweep.q_gamma0_status = 'interpolated_zero_crossing';
            fprintf('[run_escape_parameter_sweep_v24] Zero-growth flux q_gamma0 ≈ %.0f W/m2 (interpolated)\n', sweep.q_gamma0_interp);
        end
    end

    sweep.zeta_gamma0_interp = NaN;
    sweep.zeta_gamma0_status = 'not_bracketed';
    gD = [sweep.damping_sweep.gamma]';
    valid_d = strcmp({sweep.damping_sweep.status}', 'success') & isfinite(gD);
    if sum(valid_d) >= 2
        gDv = gD(valid_d); zv = damping_values(valid_d);
        idx = find(gDv(1:end-1).*gDv(2:end) <= 0, 1, 'first');
        if ~isempty(idx)
            sweep.zeta_gamma0_interp = zv(idx) - gDv(idx)*(zv(idx+1)-zv(idx))/(gDv(idx+1)-gDv(idx));
            sweep.zeta_gamma0_status = 'interpolated_zero_crossing';
            fprintf('[run_escape_parameter_sweep_v24] Zero-growth damping zeta_gamma0 ≈ %.4f (interpolated)\n', sweep.zeta_gamma0_interp);
        end
    end
end
% Backward-compatible aliases
sweep.critical_flux = sweep.q_gamma0_interp;
sweep.critical_damping = sweep.zeta_gamma0_interp;

%% ── Warnings ──────────────────────────────────────────────────────────
sweep.warnings = {};
if sweep.n_censored_damp == nD && nD > 0
    sweep.warnings{end+1} = sprintf('ALL %d damping cases right-censored at t=%d s.', nD, t_end_sweep);
end
if sweep.n_censored_flux == nF - 1 && nF > 1
    sweep.warnings{end+1} = sprintf('%d/%d flux cases right-censored.', sweep.n_censored_flux, nF);
end
end
