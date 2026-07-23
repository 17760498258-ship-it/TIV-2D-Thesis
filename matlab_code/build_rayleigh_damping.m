function damp = build_rayleigh_damping(modal, params, options)
% build_rayleigh_damping — Rayleigh damping matrix builder (v21)
%
% Computes Rayleigh damping: C = aM*M + aK*K
% where aM and aK are determined from two target modal damping ratios.
%
% INPUT:
%   modal   — from solve_structural_modes()
%   params  — standard parameter struct (params.mu = target damping ratio)
%   options — (optional) struct:
%     .damping_type — 'modal' (default) | 'rayleigh' | 'physical'
%     .zeta_target  — [zeta1, zeta2] target damping ratios (default: [mu, mu])
%     .modes_target — which modes to target (default: [1, 2])
%
% OUTPUT:
%   damp — struct:
%     .type        — 'rayleigh-mass-stiffness-proportional'
%     .aM          — mass-proportional coefficient [1/s]
%     .aK          — stiffness-proportional coefficient [s]
%     .C           — damping matrix (n_dof × n_dof), or [] if too large
%     .zeta1       — actual first mode damping ratio
%     .zeta2       — actual second mode damping ratio
%     .C_diag      — diagonal approximation (for efficiency)
%
% NOTE:
%   The GUI parameter 'μ' (params.mu) is interpreted as the MODAL
%   DAMPING RATIO ζ for the first mode. It is NOT a physical viscous
%   damping coefficient and should NOT be divided by rho*A.
%
%   For Rayleigh damping: given ζ_target for modes i,j, solve:
%     [1/ω_i,  ω_i] [aM]   [ζ_i]
%     [1/ω_j,  ω_j] [aK] = [ζ_j]
%   Then: C = aM*M + aK*K

if nargin < 3, options = struct(); end

zeta_default = 0.02;
if isfield(params, 'mu') && ~isempty(params.mu)
    zeta_default = params.mu;
end

if ~isfield(options, 'damping_type') || isempty(options.damping_type)
    options.damping_type = 'modal';  % default: just use modal zeta
end
if ~isfield(options, 'zeta_target')
    options.zeta_target = [zeta_default, zeta_default];
end
if ~isfield(options, 'modes_target')
    options.modes_target = [1, 2];
end

omega = modal.omega;
M = modal.M;
K = modal.K;
n_dof = modal.n_dof;

%% ── Rayleigh coefficients ───────────────────────────────────────────
i1 = min(options.modes_target(1), length(omega));
i2 = min(options.modes_target(2), length(omega));

if i1 == i2
    % Same mode — use stiffness-proportional only
    aK = 2 * options.zeta_target(1) / omega(i1);
    aM = 0;
else
    % Solve 2×2 system for aM, aK
    A_ray = [1/omega(i1), omega(i1);
             1/omega(i2), omega(i2)];
    b_ray = [2 * options.zeta_target(1);
             2 * options.zeta_target(2)];

    if abs(det(A_ray)) < 1e-15
        warning('build_rayleigh_damping: near-singular system, using stiffness-proportional');
        aK = 2 * options.zeta_target(1) / omega(i1);
        aM = 0;
    else
        x = A_ray \ b_ray;
        aM = x(1);
        aK = x(2);
    end
end

% Ensure non-negative
aM = max(aM, 0);
aK = max(aK, 0);

%% ── Actual damping ratios at each mode ───────────────────────────────
n_check = min(length(omega), 5);
zeta_actual = zeros(n_check, 1);
for im = 1:n_check
    zeta_actual(im) = 0.5 * (aM/omega(im) + aK*omega(im));
end

%% ── Build damping matrix (optional, can be large) ────────────────────
if n_dof <= 500
    C = aM * M + aK * K;
else
    C = [];  % too large, use modal damping directly
end

%% ── Diagonal approximation for efficiency ────────────────────────────
% C_diag ≈ 2*ζ*ω for each mode (modal damping approximation)
C_diag = 2 * zeta_actual .* omega(1:n_check);

%% ── Output ────────────────────────────────────────────────────────────
damp.type          = 'rayleigh-mass-stiffness-proportional';
damp.aM            = aM;
damp.aK            = aK;
damp.C             = C;
damp.zeta_target   = options.zeta_target;
damp.zeta_actual   = zeta_actual;
damp.zeta1         = zeta_actual(1);
damp.zeta2         = zeta_actual(min(2, n_check));
damp.omega         = omega(1:n_check);
damp.C_diag        = C_diag;
damp.damping_ratio = zeta_default;  % primary damping ratio
damp.modal_damping = true;  % flag for solver

fprintf('[v21 Damping] type=%s, aM=%.4e, aK=%.4e, zeta1=%.4f%%, zeta2=%.4f%%\n', ...
    damp.type, aM, aK, zeta_actual(1)*100, zeta_actual(min(2,n_check))*100);
end
