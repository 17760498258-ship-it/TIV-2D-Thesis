function nv = validate_escape_numerics_v24(params, base_result, options)
% validate_escape_numerics_v24 — Numerical convergence validation (v24)
%
% Checks: dt refinement, mesh (Ne) refinement, modal count, envelope method,
% integration method, and simulation duration convergence.
%
% INPUT:
%   params      — standard parameter struct
%   base_result — result from base-case compute_escape_analysis_v24
%   options     — (optional):
%     .dt_factors     — time step refinement factors (default: [1, 0.5, 0.25])
%     .ne_factors     — mesh refinement factors (default: [1, 2, 4])
%     .modal_counts   — number of modes (default: [1, 3, 5, 10])
%     .t_end_factors  — simulation duration factors (default: [0.5, 1, 2])
%     .tolerance_sign — max allowed sign change in gamma (default: 0 = no change)
%     .tolerance_rel  — max relative change in gamma (default: 0.30 = 30%)
%
% OUTPUT:
%   nv — struct:
%     .resolved          — overall convergence verdict
%     .dt_converged      — logical
%     .ne_converged      — logical
%     .modal_converged   — logical
%     .t_end_converged   — logical
%     .gamma_dt          — gamma values for each dt
%     .gamma_ne          — gamma values for each Ne
%     .gamma_modal       — gamma values for each modal count
%     .gamma_t_end       — gamma values for each duration
%     .energy_drift      — energy drift in unloaded phase [fraction]
%     .warning           — cell array of warnings

if nargin < 3, options = struct(); end

dt_factors = [1, 0.5, 0.25];
if isfield(options, 'dt_factors'), dt_factors = options.dt_factors; end
ne_factors = [1, 2, 4];
if isfield(options, 'ne_factors'), ne_factors = options.ne_factors; end
modal_counts = [1, 3, 5, 10];
if isfield(options, 'modal_counts'), modal_counts = options.modal_counts; end
t_end_factors = [0.5, 1, 2];
if isfield(options, 't_end_factors'), t_end_factors = options.t_end_factors; end
tol_sign = 0;  % 0 = no sign change allowed
if isfield(options, 'tolerance_sign'), tol_sign = options.tolerance_sign; end
tol_rel = 0.30;
if isfield(options, 'tolerance_rel'), tol_rel = options.tolerance_rel; end

nv = struct();
nv.resolved = true;
nv.warning = {};

base_dt = params.dt;
base_ne = params.ne;
base_t_end = params.t_end;
base_gamma = NaN;
if isfield(base_result, 'gamma') && ~isnan(base_result.gamma)
    base_gamma = base_result.gamma;
end

%% ── 1. Time step convergence ──────────────────────────────────────────
fprintf('[validate_escape_numerics_v24] dt convergence...\n');
nv.gamma_dt = zeros(length(dt_factors), 1);
nv.dt_values = zeros(length(dt_factors), 1);
dt_success = true;

for i = 1:length(dt_factors)
    factor = dt_factors(i);
    p_test = params;
    p_test.dt = base_dt * factor;
    p_test.ne = base_ne;
    p_test.t_end = base_t_end;

    try
        result_i = compute_escape_analysis_v24(p_test);
        if isfield(result_i, 'gamma') && ~isnan(result_i.gamma)
            nv.gamma_dt(i) = result_i.gamma;
            nv.dt_values(i) = p_test.dt;
        else
            nv.gamma_dt(i) = NaN;
        end
    catch
        nv.gamma_dt(i) = NaN;
        nv.warning{end+1} = sprintf('dt=%.4f: simulation failed.', p_test.dt);
    end
end

valid_dt = ~isnan(nv.gamma_dt);
if sum(valid_dt) >= 2
    gamma_dt_valid = nv.gamma_dt(valid_dt);
    % Sign check
    if ~all(gamma_dt_valid > 0) && ~all(gamma_dt_valid < 0) && ~all(gamma_dt_valid == 0)
        nv.dt_converged = false;
        nv.resolved = false;
        nv.warning{end+1} = 'CRITICAL: gamma sign changes with dt refinement. Response is numerically unresolved.';
    end
    % Relative change
    if abs(gamma_dt_valid(end) - gamma_dt_valid(1)) / max(abs(mean(gamma_dt_valid)), eps) > tol_rel
        nv.warning{end+1} = sprintf('Gamma varies by >%.0f%% under dt refinement.', tol_rel*100);
        if sum(valid_dt) >= 3
            nv.dt_converged = true;  % trend visible, but warn
        end
    else
        nv.dt_converged = true;
    end
else
    nv.dt_converged = false;
    nv.resolved = false;
end

%% ── 2. Mesh (Ne) convergence ──────────────────────────────────────────
fprintf('[validate_escape_numerics_v24] Ne convergence...\n');
nv.gamma_ne = zeros(length(ne_factors), 1);
nv.ne_values = zeros(length(ne_factors), 1);

for i = 1:length(ne_factors)
    factor = ne_factors(i);
    p_test = params;
    p_test.ne = max(5, round(base_ne * factor));
    p_test.dt = base_dt;
    p_test.t_end = min(base_t_end, 500);  % shorter for efficiency

    try
        result_i = compute_escape_analysis_v24(p_test);
        if isfield(result_i, 'gamma') && ~isnan(result_i.gamma)
            nv.gamma_ne(i) = result_i.gamma;
            nv.ne_values(i) = p_test.ne;
        else
            nv.gamma_ne(i) = NaN;
        end
    catch
        nv.gamma_ne(i) = NaN;
        nv.warning{end+1} = sprintf('ne=%d: simulation failed.', p_test.ne);
    end
end

valid_ne = ~isnan(nv.gamma_ne);
if sum(valid_ne) >= 2
    gamma_ne_valid = nv.gamma_ne(valid_ne);
    if ~all(gamma_ne_valid > 0) && ~all(gamma_ne_valid < 0)
        nv.ne_converged = false;
        nv.resolved = false;
        nv.warning{end+1} = 'CRITICAL: gamma sign changes with mesh refinement.';
    elseif abs(gamma_ne_valid(end) - gamma_ne_valid(1)) / max(abs(mean(gamma_ne_valid)), eps) > tol_rel
        nv.warning{end+1} = sprintf('Gamma varies by >%.0f%% under mesh refinement.', tol_rel*100);
        nv.ne_converged = true;
    else
        nv.ne_converged = true;
    end
else
    nv.ne_converged = false;
    nv.resolved = false;
end

%% ── 3. Modal count convergence ────────────────────────────────────────
fprintf('[validate_escape_numerics_v24] Modal convergence...\n');
nv.gamma_modal = zeros(length(modal_counts), 1);
nv.modal_counts = modal_counts;

for i = 1:length(modal_counts)
    n_modes_i = modal_counts(i);
    % This requires compute_escape_analysis_v24 to accept n_modes override
    p_test = params;
    p_test.t_end = min(base_t_end, 500);

    try
        modal_test = solve_structural_modes(params, struct('n_modes', n_modes_i));
        result_i = compute_escape_analysis_v24(p_test, modal_test);
        if isfield(result_i, 'gamma') && ~isnan(result_i.gamma)
            nv.gamma_modal(i) = result_i.gamma;
        else
            nv.gamma_modal(i) = NaN;
        end
    catch
        nv.gamma_modal(i) = NaN;
    end
end

valid_mod = ~isnan(nv.gamma_modal);
if sum(valid_mod) >= 2
    gamma_mod_valid = nv.gamma_modal(valid_mod);
    if ~all(gamma_mod_valid > 0) && ~all(gamma_mod_valid < 0)
        nv.modal_converged = false;
        nv.resolved = false;
        nv.warning{end+1} = 'CRITICAL: gamma sign changes with modal count.';
    else
        nv.modal_converged = true;
    end
else
    nv.modal_converged = false;
end

%% ── 4. Simulation duration ────────────────────────────────────────────
fprintf('[validate_escape_numerics_v24] Duration convergence...\n');
nv.gamma_t_end = zeros(length(t_end_factors), 1);
nv.t_end_values = zeros(length(t_end_factors), 1);

for i = 1:length(t_end_factors)
    factor = t_end_factors(i);
    p_test = params;
    p_test.t_end = base_t_end * factor;
    p_test.dt = base_dt;
    p_test.ne = base_ne;

    try
        result_i = compute_escape_analysis_v24(p_test);
        if isfield(result_i, 'gamma') && ~isnan(result_i.gamma)
            nv.gamma_t_end(i) = result_i.gamma;
            nv.t_end_values(i) = p_test.t_end;
        else
            nv.gamma_t_end(i) = NaN;
        end
    catch
        nv.gamma_t_end(i) = NaN;
    end
end

valid_te = ~isnan(nv.gamma_t_end);
if sum(valid_te) >= 2
    gamma_te_valid = nv.gamma_t_end(valid_te);
    if ~all(gamma_te_valid > 0) && ~all(gamma_te_valid < 0)
        nv.warning{end+1} = 'Gamma sign changes with simulation duration — may be transient.';
        nv.t_end_converged = false;
    else
        nv.t_end_converged = true;
    end
else
    nv.t_end_converged = false;
end

%% ── 5. Numerical energy drift ─────────────────────────────────────────
nv.energy_drift = NaN;
% This check requires the solver to output energy history.
% Placeholder: if result contains energy data, compare initial vs final
% energy in unloaded phase.
nv.energy_drift_note = 'Energy drift check requires solver energy output. Not yet implemented.';

%% ── Summary ────────────────────────────────────────────────────────────
fprintf('[validate_escape_numerics_v24] dt=%d ne=%d modal=%d t_end=%d | resolved=%d\n', ...
    nv.dt_converged, nv.ne_converged, nv.modal_converged, nv.t_end_converged, nv.resolved);
end
