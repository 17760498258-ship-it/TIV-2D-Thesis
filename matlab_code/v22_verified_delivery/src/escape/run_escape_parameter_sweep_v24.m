function sweep = run_escape_parameter_sweep_v24(params, modal, options)
% run_escape_parameter_sweep_v24 — Parameter sweep for heat flux & damping (v24)
%
% Runs compute_escape_analysis_v24 for each parameter value.
% Properly handles right-censored observations.
% Supports binary search for critical values.
%
% INPUT:
%   params  — base parameter struct
%   modal   — from solve_structural_modes
%   options — struct:
%     .flux_values     — heat flux list [W/m²] (default: user-specified or adaptive)
%     .damping_values  — damping ratio list (default: user-specified or adaptive)
%     .flux_range      — [q_min, q_max] for adaptive search
%     .damping_range   — [zeta_min, zeta_max] for adaptive search
%     .find_critical   — enable binary search for γ=0 (default: true)
%     .t_end_sweep     — observation time [s] (default: 500)
%     .A_crit          — engineering threshold [m]
%
% OUTPUT:
%   sweep — struct:
%     .flux_sweep     — struct array (one per flux value)
%     .damping_sweep  — struct array (one per damping value)
%     .critical_flux  — estimated q where γ≈0
%     .critical_damping — estimated ζ where γ≈0
%     .n_censored_flux — number of right-censored flux cases
%     .n_censored_damp — number of right-censored damping cases

if nargin < 3, options = struct(); end

sweep = struct();

%% ── Options ────────────────────────────────────────────────────────────
t_end_sweep = 500;
if isfield(options, 't_end_sweep'), t_end_sweep = options.t_end_sweep; end
find_crit = true;
if isfield(options, 'find_critical'), find_crit = options.find_critical; end
A_crit_val = NaN;
if isfield(options, 'A_crit'), A_crit_val = options.A_crit; end

%% ── Flux sweep ────────────────────────────────────────────────────────
if isfield(options, 'flux_values')
    flux_values = options.flux_values;
elseif isfield(options, 'flux_range')
    % Linear spacing with refinement near critical (adaptive)
    q_range = options.flux_range;
    flux_values = linspace(q_range(1), q_range(2), 8);
else
    % Default: solar-constant-based sweep + high-flux stress test
    flux_values = [500, 1000, 1372, 1700, 2000, 2500, 3000];
end

% Mark 3000 as stress test
stress_test_threshold = 2500;  % W/m² — above this is stress testing
nF = length(flux_values);
sweep.flux_sweep = struct();

fprintf('[run_escape_parameter_sweep_v24] Flux sweep: %d values...\n', nF);
for i = 1:nF
    qi = flux_values(i);
    p_test = params;
    p_test.heat_flux_max = qi;
    p_test.t_end = t_end_sweep;

    res_i = compute_escape_analysis_v24(p_test, modal);
    fs = struct();
    fs.flux = qi;
    fs.unit = 'W/m2';
    fs.gamma = res_i.gamma;
    fs.gamma_CI_low = res_i.gamma_CI_low;
    fs.gamma_CI_high = res_i.gamma_CI_high;
    fs.gamma10_pct = res_i.gamma10_pct;
    fs.event_observed = res_i.event_observed;
    fs.t_event = res_i.t_event;
    fs.t_end = t_end_sweep;
    fs.censored = res_i.censored;
    fs.regime = res_i.regime;
    fs.is_stress_test = (qi >= stress_test_threshold);
    if fs.is_stress_test
        fs.warning = sprintf('HIGH-FLUX STRESS TEST: q=%.0f W/m² (%.1f× solar constant). NOT a typical orbital heat flux.', ...
            qi, qi/1372);
    else
        fs.warning = '';
    end
    sweep.flux_sweep(i) = fs;
end

sweep.n_censored_flux = sum([sweep.flux_sweep.censored]);

%% ── Damping sweep ─────────────────────────────────────────────────────
if isfield(options, 'damping_values')
    damping_values = options.damping_values;
elseif isfield(options, 'damping_range')
    zeta_range = options.damping_range;
    damping_values = logspace(log10(zeta_range(1)), log10(zeta_range(2)), 8);
else
    damping_values = [0.001, 0.005, 0.01, 0.02, 0.05, 0.10];
end

nD = length(damping_values);
sweep.damping_sweep = struct();

fprintf('[run_escape_parameter_sweep_v24] Damping sweep: %d values...\n', nD);
for i = 1:nD
    zi = damping_values(i);
    p_test = params;
    p_test.mu = zi;
    p_test.t_end = t_end_sweep;

    res_i = compute_escape_analysis_v24(p_test, modal);
    ds = struct();
    ds.zeta = zi;
    ds.unit = 'modal_damping_ratio';
    ds.gamma = res_i.gamma;
    ds.gamma_CI_low = res_i.gamma_CI_low;
    ds.gamma_CI_high = res_i.gamma_CI_high;
    ds.gamma10_pct = res_i.gamma10_pct;
    ds.event_observed = res_i.event_observed;
    ds.t_event = res_i.t_event;
    ds.t_end = t_end_sweep;
    ds.censored = res_i.censored;
    ds.regime = res_i.regime;
    sweep.damping_sweep(i) = ds;
end

sweep.n_censored_damp = sum([sweep.damping_sweep.censored]);

%% ── Critical value search (binary search for γ=0) ──────────────────────
% Flux critical
sweep.critical_flux = NaN;
if find_crit
    gamma_flux = [sweep.flux_sweep.gamma];
    valid_f = ~isnan(gamma_flux);

    if sum(valid_f) >= 2
        % Check if γ crosses zero in the sweep
        sign_f = sign(gamma_flux(valid_f));
        if ~all(sign_f == sign_f(1))
            % Zero crossing found — refine with binary search
            idx_cross = find(diff(sign_f) ~= 0, 1, 'first');
            if ~isempty(idx_cross)
                q_lo = flux_values(idx_cross);
                q_hi = flux_values(idx_cross + 1);

                for iter = 1:8
                    q_mid = (q_lo + q_hi) / 2;
                    p_test = params;
                    p_test.heat_flux_max = q_mid;
                    p_test.t_end = t_end_sweep;
                    res_mid = compute_escape_analysis_v24(p_test, modal);
                    if ~isnan(res_mid.gamma)
                        if res_mid.gamma > 0
                            q_hi = q_mid;
                        else
                            q_lo = q_mid;
                        end
                    else
                        break;
                    end
                end
                sweep.critical_flux = (q_lo + q_hi) / 2;
                fprintf('[run_escape_parameter_sweep_v24] Critical flux q_cr ≈ %.0f W/m²\n', sweep.critical_flux);
            end
        end
    end

    % Damping critical
    sweep.critical_damping = NaN;
    gamma_damp = [sweep.damping_sweep.gamma];
    valid_d = ~isnan(gamma_damp);
    if sum(valid_d) >= 2
        sign_d = sign(gamma_damp(valid_d));
        if ~all(sign_d == sign_d(1))
            idx_cross = find(diff(sign_d) ~= 0, 1, 'first');
            if ~isempty(idx_cross)
                z_lo = damping_values(idx_cross);
                z_hi = damping_values(idx_cross + 1);
                for iter = 1:8
                    z_mid = (z_lo + z_hi) / 2;
                    p_test = params;
                    p_test.mu = z_mid;
                    p_test.t_end = t_end_sweep;
                    res_mid = compute_escape_analysis_v24(p_test, modal);
                    if ~isnan(res_mid.gamma)
                        if res_mid.gamma > 0  % growing → need more damping
                            z_lo = z_mid;
                        else
                            z_hi = z_mid;
                        end
                    else
                        break;
                    end
                end
                sweep.critical_damping = (z_lo + z_hi) / 2;
                fprintf('[run_escape_parameter_sweep_v24] Critical damping zeta_cr ≈ %.4f\n', sweep.critical_damping);
            end
        end
    end
end

%% ── Warnings ──────────────────────────────────────────────────────────
sweep.warnings = {};
if sweep.n_censored_damp == nD && nD > 0
    sweep.warnings{end+1} = sprintf(['ALL %d damping cases right-censored at t=%d s. ', ...
        'Current observation window is insufficient to resolve damping influence.'], nD, t_end_sweep);
end
if sweep.n_censored_flux == nF - 1 && nF > 1
    sweep.warnings{end+1} = sprintf('%d/%d flux cases right-censored. Only one event observed — insufficient for event-time regression.', ...
        sweep.n_censored_flux, nF);
end
end
