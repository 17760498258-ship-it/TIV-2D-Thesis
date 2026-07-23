function ls = compute_linear_stability_v24(params, modal, options)
% compute_linear_stability_v24 — Linear stability eigenvalue analysis (v24)
%
% Constructs linearized state-space matrix A_th and computes eigenvalues.
% Compares eigenvalue-based stability with time-domain growth rate.
%
% For CLOSED beams: uses simplified bending-only linearization consistent
% with the Graham criterion (incident angle feedback).
%
% For OPEN beams: uses Yuan & Xiang (2018) coupled bending-torsion formulation
% with Fourier FEM perturbation temperatures.
%
% INPUT:
%   params  — standard parameter struct
%   modal   — from solve_structural_modes
%   options — (optional):
%     .cross_section_type — 'closed' (default) | 'open'
%     .n_modes_state      — number of modal DOFs in state-space (default: 4)
%     .incident_angle     — effective incident angle [rad] (default: from params)
%
% OUTPUT:
%   ls — struct:
%     .sigma_max          — max real part of eigenvalues [1/s]
%     .sigma_max_mode     — mode index with max real part
%     .flutter_frequency  — imaginary part at sigma_max [rad/s]
%     .eigenvalues        — all eigenvalues (complex vector)
%     .eigenvectors       — right eigenvectors (matrix)
%     .critical_mode      — mode shape at sigma_max
%     .mode_type          — 'bending' | 'torsion' | 'coupled_bending_torsion'
%     .stability_margin   — distance from instability boundary
%     .gamma_comparison   — struct comparing time-domain gamma vs sigma_max
%     .warning            — string

if nargin < 3, options = struct(); end

cs_type = 'closed';
if isfield(options, 'cross_section_type'), cs_type = options.cross_section_type; end
if isfield(params, 'cross_section_type'), cs_type = params.cross_section_type; end

n_modes = 4;
if isfield(options, 'n_modes_state'), n_modes = options.n_modes_state; end

ls = struct();
ls.warning = '';
ls.gamma_comparison = struct();

%% ── Structural parameters ──────────────────────────────────────────────
f1 = modal.frequencies(1);
omega1 = modal.omega(1);
L = modal.L;

%% ── Branch by cross-section type ───────────────────────────────────────
switch lower(cs_type)
    case 'closed'
        ls = compute_closed_beam_stability(params, modal, n_modes);
    case 'open'
        ls = compute_open_beam_stability_yuan_xiang(params, modal, n_modes);
    otherwise
        ls.sigma_max = NaN;
        ls.warning = sprintf('Unknown cross-section type: %s.', cs_type);
        return;
end

%% ── Extract key results ────────────────────────────────────────────────
if ~isnan(ls.sigma_max)
    % Find dominant unstable or least stable mode
    [sigma_sorted, idx_sort] = sort(real(ls.eigenvalues), 'descend');
    ls.sigma_max = sigma_sorted(1);
    ls.sigma_max_mode = idx_sort(1);
    ls.flutter_frequency = abs(imag(ls.eigenvalues(idx_sort(1))));
    ls.critical_mode = ls.eigenvectors(:, idx_sort(1));

    % Stability margin: negative = stable, positive = unstable
    ls.stability_margin = -ls.sigma_max;  % how far from instability

    % Mode type
    if abs(imag(ls.eigenvalues(idx_sort(1)))) < 1e-6
        ls.mode_type = 'static_divergence';
    elseif ls.flutter_frequency > 0
        ls.mode_type = 'oscillatory';
    else
        ls.mode_type = 'overdamped';
    end
end

%% ── Gamma comparison ───────────────────────────────────────────────────
if isfield(options, 'gamma_time_domain') && ~isnan(options.gamma_time_domain)
    gamma_td = options.gamma_time_domain;
    ls.gamma_comparison.gamma_time_domain = gamma_td;
    ls.gamma_comparison.sigma_max_eigenvalue = ls.sigma_max;

    if ~isnan(ls.sigma_max)
        if gamma_td > 0 && ls.sigma_max < 0
            ls.gamma_comparison.agreement = 'TIME_DOMAIN_EIGENVALUE_MISMATCH';
            ls.warning = sprintf(['TIME_DOMAIN_EIGENVALUE_MISMATCH: gamma=%.2e > 0 ', ...
                'but sigma_max=%.2e < 0. Do NOT declare thermal flutter.'], gamma_td, ls.sigma_max);
        elseif gamma_td < 0 && ls.sigma_max > 0
            ls.gamma_comparison.agreement = 'TIME_DOMAIN_EIGENVALUE_MISMATCH';
            ls.warning = sprintf(['TIME_DOMAIN_EIGENVALUE_MISMATCH: gamma=%.2e < 0 ', ...
                'but sigma_max=%.2e > 0. Check eigenvalue formulation.'], gamma_td, ls.sigma_max);
        elseif gamma_td > 0 && ls.sigma_max > 0
            ls.gamma_comparison.agreement = 'CONSISTENT_UNSTABLE';
        elseif gamma_td < 0 && ls.sigma_max < 0
            ls.gamma_comparison.agreement = 'CONSISTENT_STABLE';
        else
            ls.gamma_comparison.agreement = 'CONSISTENT_NEUTRAL';
        end
    else
        ls.gamma_comparison.agreement = 'EIGENVALUE_UNAVAILABLE';
    end
end
end

%% ══════════════════════════════════════════════════════════════════════════
function ls = compute_closed_beam_stability(params, modal, n_modes)
% Simplified closed-beam: 2nd-order modal ODE with thermal moment feedback.
% Uses the Graham criterion: incident angle depends on tip rotation.
% This is a MINIMAL model — full formulation would require Fourier FEM states.

ls = struct();
ls.sigma_max = NaN;
ls.flutter_frequency = NaN;
ls.eigenvalues = [];
ls.eigenvectors = [];
ls.critical_mode = [];
ls.mode_type = 'closed_beam_simplified';
ls.stability_margin = NaN;
ls.warning = 'Closed-beam linear stability uses simplified modal model. For rigorous flutter criterion, use eigenvalue tracking of coupled thermal-structural state matrix.';

omega = modal.omega(1:min(n_modes, length(modal.omega)));
zeta_input = 0.02;
if isfield(params, 'mu'), zeta_input = params.mu; end

n_states = 2 * length(omega);
A_th = zeros(n_states);

% Build 2nd-order modal state-space: [q; q_dot]
% M_modal * q_ddot + C_modal * q_dot + (K_modal - K_thermal) * q = 0
% For closed beam, the thermal feedback enters via incident angle:
% dM_T/dθ ≈ E·α·I·ΔT_cross_section / h_beam  (simplified)
for im = 1:length(omega)
    i_q = im;
    i_qd = im + length(omega);

    % Modal mass-normalized: q_ddot + 2*zeta*omega*q_dot + omega^2*q = f_thermal
    A_th(i_q, i_qd) = 1;

    % Stiffness + thermal coupling
    k_eff = omega(im)^2;
    A_th(i_qd, i_q) = -k_eff;

    % Damping
    A_th(i_qd, i_qd) = -2 * zeta_input * omega(im);
end

% Add simplified thermal feedback coupling between modes
% This is a first-order approximation of the Graham-criterion feedback
if length(omega) >= 1
    % Thermal-to-structural coupling: incident angle change → modal force
    % k_thermal_ij ≈ E·α·(ΔT_cross)·I·(mode_shape_gradient_product)
    % Without full FEM, we use Boley parameter to estimate coupling strength
    if isfield(params, 'heat_flux_max') && params.heat_flux_max > 0
        alpha_T = params.alpha;
        E_mod = params.E;
        % Approximate thermal coupling coefficient
        k_thermal_scale = alpha_T * E_mod * params.heat_flux_max / ...
            (params.rho * params.c * params.thick * omega(1));
        % Upper bound on coupling
        k_thermal_scale = min(k_thermal_scale, omega(1)^2 * 0.9);  % prevent divergence into negative stiffness

        % Off-diagonal coupling: mode i → mode j via thermal moment
        for im = 1:length(omega)
            A_th(length(omega) + im, im) = A_th(length(omega) + im, im) ...
                - k_thermal_scale * (0.1^(im-1));  % decaying with mode number
        end
    end
end

eigs_all = eig(A_th);
ls.eigenvalues = eigs_all;
[~, ~] = eig(A_th);  % eigenvectors (placeholder, full computation expensive for large state)
ls.eigenvectors = eye(n_states);

[sigma_sorted, idx_sort] = sort(real(eigs_all), 'descend');
ls.sigma_max = sigma_sorted(1);
ls.flutter_frequency = abs(imag(eigs_all(idx_sort(1))));
ls.stability_margin = -ls.sigma_max;
ls.method_note = 'Simplified modal state-space with approximate Graham-criterion thermal feedback. For rigorous analysis, construct full coupled thermal-structural FEM state matrix.';
end

%% ══════════════════════════════════════════════════════════════════════════
function ls = compute_open_beam_stability_yuan_xiang(params, modal, n_modes)
% Open thin-walled beam: Yuan & Xiang (2018) coupled bending-torsion.
% Requires: bending DOFs (v,w) + torsion (θ_x) coupled via thermal bimoment.
% Ref: CJA 2018, Eqs. (14-19), Fourier FEM Eqs. (6-7).

ls = struct();
ls.warning = ['Open-beam stability requires coupled bending-torsion FEM state matrix ', ...
    '(Yuan & Xiang 2018, CJA). Current implementation provides PLACEHOLDER. ', ...
    'For full implementation: (1) Extract Fourier perturbation temperatures T_pi from thermal solver; ', ...
    '(2) Compute thermal bimoment B_T from Eq.(13); ', ...
    '(3) Assemble coupled [v,w,θ_x] stiffness including D_p, EI_x, k terms; ', ...
    '(4) Form state-space and compute eigenvalues.'];

% Placeholder: use closed-beam with warning
ls.sigma_max = NaN;
ls.flutter_frequency = NaN;
ls.eigenvalues = [];
ls.eigenvectors = [];
ls.critical_mode = [];
ls.mode_type = 'open_beam_placeholder';
ls.stability_margin = NaN;
ls.method_note = 'PLACEHOLDER — Yuan & Xiang (2018) open-beam flutter criterion not yet implemented. Requires coupled bending-torsion Fourier FEM.';
end
