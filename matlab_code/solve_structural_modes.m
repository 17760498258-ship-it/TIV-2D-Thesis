function modal = solve_structural_modes(params, options)
% solve_structural_modes — Unified structural modal analysis (v21)
%
% Single entry point for ALL frequency and modal computations in the
% ThermalResponseAnalysisSystem. Replaces the three previously
% inconsistent frequency computations.
%
% INPUT:
%   params  — standard parameter struct (from getAnalysisParameters)
%   options — (optional) struct with fields:
%     .ne          — number of elements (default: params.ne)
%     .n_modes     — number of modes to compute (default: 10)
%     .use_tip_mass — include tip mass/inertia (default: true)
%
% OUTPUT:
%   modal — struct with fields:
%     .frequencies      — [Hz] natural frequencies (n_modes x 1)
%     .omega            — [rad/s] angular frequencies
%     .modes            — mode shape matrix (n_dof x n_modes)
%     .K                — global stiffness matrix (constrained)
%     .M                — global mass matrix (constrained)
%     .K_full           — unconstrained stiffness
%     .M_full           — unconstrained mass
%     .model_type       — 'Euler-Bernoulli beam FEM'
%     .n_dof            — number of active DOFs
%     .ne               — number of elements used
%     .A                — cross-sectional area [m²] (exact annular)
%     .Iy               — second moment of area [m⁴] (exact annular)
%     .J                — torsional constant [m⁴] (exact annular)
%     .tip_mass         — applied tip mass [kg]
%     .tip_inertia      — applied tip rotational inertia [kg·m²]
%     .beam_mass        — total beam mass [kg]
%     .residuals        — residual norms per mode |Kφ - ω²Mφ|
%
% REFERENCE:
%   Euler-Bernoulli beam element with consistent mass matrix.
%   Standard FEM: Kφ = ω²Mφ (generalized eigenvalue problem).
%
% CROSS-SECTION (exact annular ring, [v21]):
%   Di = D - 2*t
%   A  = π/4*(D² - Di²)
%   Iy = π/64*(D⁴ - Di⁴)
%   J  = π/32*(D⁴ - Di⁴)

if nargin < 2, options = struct(); end

%% ── Extract parameters ──────────────────────────────────────────────
L   = params.l;
D   = params.d;
t   = params.thick;
ne  = params.ne;
E   = params.E;
rho = params.rho;
nu  = params.nu;

if isfield(options, 'ne') && ~isempty(options.ne)
    ne = options.ne;
end
if ~isfield(options, 'n_modes') || isempty(options.n_modes)
    options.n_modes = min(10, ne*2);
end
if ~isfield(options, 'use_tip_mass')
    options.use_tip_mass = true;
end

%% ── Exact annular cross-section [v21] ────────────────────────────────
Di = D - 2*t;
if Di <= 0
    error('solve_structural_modes:invalid_geometry', ...
        'Wall thickness (%.6f m) >= radius (%.6f m). Di=%.6f m <= 0.', ...
        t, D/2, Di);
end
A  = pi/4 * (D^2 - Di^2);
Iy = pi/64 * (D^4 - Di^4);
J  = pi/32 * (D^4 - Di^4);

%% ── Element matrices (Euler-Bernoulli, planar bending) ───────────────
Le = L / ne;

% Element stiffness (4x4 for w,θ per node)
Ke = (E * Iy / Le^3) * [ ...
    12,      6*Le,   -12,      6*Le;
    6*Le,    4*Le^2, -6*Le,    2*Le^2;
   -12,     -6*Le,    12,     -6*Le;
    6*Le,    2*Le^2, -6*Le,    4*Le^2];

% Consistent mass matrix
m_e = rho * A * Le;
Me = (m_e / 420) * [ ...
    156,      22*Le,   54,     -13*Le;
    22*Le,     4*Le^2, 13*Le,  -3*Le^2;
     54,      13*Le,  156,    -22*Le;
   -13*Le,    -3*Le^2,-22*Le,   4*Le^2];

%% ── Assembly ─────────────────────────────────────────────────────────
n_dof_free = (ne + 1) * 2;  % total DOFs before constraints
K_full = zeros(n_dof_free);
M_full = zeros(n_dof_free);

for i = 1:ne
    idx = (i-1)*2 + (1:4);
    K_full(idx, idx) = K_full(idx, idx) + Ke;
    M_full(idx, idx) = M_full(idx, idx) + Me;
end

%% ── Tip mass and inertia ─────────────────────────────────────────────
Mt = 0; Jt = 0;
if options.use_tip_mass
    if isfield(params, 'Mtip'), Mt = params.Mtip; end
    if isfield(params, 'Jtip'), Jt = params.Jtip; end
end
% Tip mass contributes to translational DOF at free end
M_full(end-1, end-1) = M_full(end-1, end-1) + Mt;
% Tip rotary inertia contributes to rotational DOF at free end
% [v21] Jtip is the rotational inertia about the bending axis (in-plane)
M_full(end, end) = M_full(end, end) + Jt;

%% ── Boundary conditions (cantilever: fix root w=0, θ=0) ──────────────
% Remove first 2 DOFs (root node)
K = K_full(3:end, 3:end);
M = M_full(3:end, 3:end);
n_dof = n_dof_free - 2;

%% ── Eigenvalue solution ──────────────────────────────────────────────
n_modes = min(options.n_modes, n_dof);

% Resolve the requested lowest modes directly.  The full QZ solve loses
% relative accuracy for the first eigenpair because this beam model spans
% several orders of magnitude in translational/rotational stiffness.  ARPACK
% shift-invert targets the low end of the spectrum without changing K or M.
if n_modes < n_dof
    eigs_options.tol = 1e-12;
    eigs_options.maxit = 5000;
    eigs_options.disp = 0;
    try
        [V, Lambda] = eigs(sparse(K), sparse(M), n_modes, ...
            'smallestabs', eigs_options);
        solve_method = 'eigs smallestabs (sparse generalized symmetric)';
    catch ME_eigs
        warning('TIV:StructuralModes:EigsFallback', ...
            'Low-mode eigs solve failed (%s); using full eig.', ME_eigs.identifier);
        [V, Lambda] = eig(K, M);
        solve_method = 'eig fallback (full generalized)';
    end
else
    [V, Lambda] = eig(K, M);
    solve_method = 'eig (full generalized)';
end

% Extract positive eigenvalues and sort.  Discard only numerical non-positive
% values; the constrained cantilever has no physical rigid-body modes.
lambda_raw = real(diag(Lambda));
[omega2_sorted, idx] = sort(lambda_raw);
positive = omega2_sorted > 0;
omega2_pos = omega2_sorted(positive);
idx_pos = idx(positive);

n_available = min(n_modes, length(omega2_pos));
omega = sqrt(omega2_pos(1:n_available));
frequencies = omega / (2*pi);
modes = V(:, idx_pos(1:n_available));

%% ── Residual check ───────────────────────────────────────────────────
residuals = zeros(n_available, 1);
for im = 1:n_available
    r = K * modes(:,im) - omega2_pos(im) * M * modes(:,im);
    residuals(im) = norm(r) / max(norm(K * modes(:,im)), 1e-15);
end

%% ── Output assembly ──────────────────────────────────────────────────
modal.frequencies = frequencies;
modal.omega = omega;
modal.modes = modes;
modal.K = K;
modal.M = M;
modal.K_full = K_full;
modal.M_full = M_full;
modal.model_type = 'Euler-Bernoulli beam FEM (planar bending)';
modal.n_dof = n_dof;
modal.ne = ne;
modal.A = A;
modal.Iy = Iy;
modal.J = J;
modal.tip_mass = Mt;
modal.tip_inertia = Jt;
modal.beam_mass = rho * A * L;
modal.total_mass = modal.beam_mass + Mt;
modal.residuals = residuals;
modal.eigensolver = solve_method;

% Derived geometric properties
modal.D = D;
modal.Di = Di;
modal.t = t;
modal.L = L;
modal.E = E;
modal.rho = rho;
modal.nu = nu;
end
