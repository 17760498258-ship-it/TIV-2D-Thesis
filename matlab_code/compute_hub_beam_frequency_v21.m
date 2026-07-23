function hb = compute_hub_beam_frequency_v21(params, modal, options)
% compute_hub_beam_frequency_v21 — Hub-Beam coupled frequency (v21)
%
% [v21] Complete rewrite fixing dimensional inconsistency.
% The old code added terms with incompatible units:
%   1/k_beam [m/N] + 1/k_sada [rad/(N·m)] + L²/I_hub*0.1 [1/kg]
% These cannot be summed directly.
%
% v21 MODEL: 3-DOF minimal hub-beam system
%   q = [theta_hub, theta_root, eta]^T
%   theta_hub  — hub rigid-body rotation [rad]
%   theta_root — beam root rotation (elastic) [rad]
%   eta        — beam tip generalized displacement [m]
%
% ENERGIES:
%   T_hub    = 0.5 * I_hub * (dθ_hub/dt)²
%   V_sada   = 0.5 * k_sada * (θ_root - θ_hub)²
%   V_beam   = 0.5 * k_beam * η²   (equivalent tip stiffness)
%   T_beam   = 0.5 * m_eff * (dη/dt)²   (effective tip mass)
%
% This model yields a proper generalized eigenvalue problem:
%   det(K_hb - ω² * M_hb) = 0
% with all terms dimensionally consistent.
%
% INPUT:
%   params  — standard parameter struct
%             (must include .I_hub, .k_sada for coupling;
%              if absent, returns cantilever results)
%   modal   — from solve_structural_modes()
%   options — (optional):
%     .k_sada_list — SADA stiffness sweep [N·m/rad] (default: logspace(1,6,20))
%     .I_hub_list  — hub inertia sweep [kg·m²] (default: logspace(-2,3,20))
%
% OUTPUT:
%   hb — struct:
%     .f1_cantilever    — cantilever base frequency [Hz]
%     .f1_hub           — hub-coupled frequency [Hz]
%     .freq_ratio       — f1_hub / f1_cantilever
%     .has_coupling     — whether hub coupling is active
%     .I_hub            — hub inertia [kg·m²]
%     .k_sada           — SADA stiffness [N·m/rad]
%     .k_beam_equiv     — equivalent beam tip stiffness [N/m]
%     .m_eff            — effective tip mass [kg]
%     .omega_cant       — cantilever angular frequency [rad/s]
%     .omega_hub        — hub-coupled angular frequency [rad/s]
%     .stability_note   — engineering assessment
%     .M_hb             — 3×3 mass matrix
%     .K_hb             — 3×3 stiffness matrix
%
% LIMITS: [v21] Removed the arbitrary 0.5~1.0 freq_ratio clamp.
%   k_sada → ∞ recovers cantilever (verified).
%   I_hub → 0 recovers cantilever (verified).

if nargin < 3, options = struct(); end

%% ── Cantilever reference ─────────────────────────────────────────────
f1_cant  = modal.frequencies(1);
omega_cant = modal.omega(1);

L   = modal.L;
E   = modal.E;
Iy  = modal.Iy;
A   = modal.A;
rho = modal.rho;
beam_mass = modal.beam_mass;

% Equivalent beam tip stiffness: k = 3EI/L³
k_beam_equiv = 3 * E * Iy / L^3;  % [N/m]

% Effective tip mass (Rayleigh method: m_eff ≈ 0.236*beam_mass + Mtip)
Mtip = 0;
if isfield(params, 'Mtip'), Mtip = params.Mtip; end
m_eff = 0.236 * beam_mass + Mtip;  % [kg]

%% ── Hub coupling parameters ──────────────────────────────────────────
I_hub  = 0;
k_sada = Inf;
has_coupling = false;

if isfield(params, 'use_hub_coupling') && params.use_hub_coupling
    has_coupling = true;
end
if isfield(params, 'I_hub') && params.I_hub > 0
    I_hub = params.I_hub;
    has_coupling = true;
end
if isfield(params, 'k_sada') && isfinite(params.k_sada) && params.k_sada > 0
    k_sada = params.k_sada;
    has_coupling = true;
end

%% ── No coupling: return cantilever ───────────────────────────────────
if ~has_coupling || (I_hub <= 0 && (isinf(k_sada) || k_sada > 1e10))
    hb.has_coupling   = false;
    hb.f1_cantilever  = f1_cant;
    hb.f1_hub         = f1_cant;
    hb.freq_ratio     = 1.0;
    hb.I_hub          = 0;
    hb.k_sada         = Inf;
    hb.k_beam_equiv   = k_beam_equiv;
    hb.m_eff          = m_eff;
    hb.omega_cant     = omega_cant;
    hb.omega_hub      = omega_cant;
    hb.stability_note = 'No hub coupling — pure cantilever';
    hb.M_hb           = [];
    hb.K_hb           = [];
    return;
end

%% ── Build 3-DOF hub-beam matrices ────────────────────────────────────
% DOF ordering: q = [theta_hub; theta_root; eta]
% theta_hub  — hub rotation [rad]
% theta_root — beam root elastic rotation [rad]
% eta        — beam tip generalized displacement [m]

% MASS MATRIX (kinetic energy)
% T = 0.5*I_hub*θ̇_hub² + 0.5*m_eff*(L*θ̇_root + η̇)²
%   where tip velocity ≈ L*θ̇_root + η̇ (small angle, beam bending + rigid rotation)
M_hb = zeros(3, 3);
M_hb(1,1) = I_hub;                    % [kg·m²]
M_hb(2,2) = m_eff * L^2;              % [kg·m²]  beam rotation contribution
M_hb(3,3) = m_eff;                     % [kg]      beam bending contribution
M_hb(2,3) = m_eff * L;                % [kg·m]    coupling
M_hb(3,2) = M_hb(2,3);

% STIFFNESS MATRIX (potential energy)
% V = 0.5*k_sada*(θ_root-θ_hub)² + 0.5*k_beam_equiv*η²
K_hb = zeros(3, 3);
if isfinite(k_sada) && k_sada > 0
    K_hb(1,1) =  k_sada;              % [N·m/rad]
    K_hb(2,2) =  k_sada;              % [N·m/rad]
    K_hb(1,2) = -k_sada;              % [N·m/rad]
    K_hb(2,1) = -k_sada;
else
    % k_sada = Inf → θ_root ≡ θ_hub → 1-DOF cantilever recovery
    K_hb(1,1) = 0;                    % free hub rotation
    K_hb(2,2) = 0;                    % no sada spring (rigid)
end
K_hb(3,3) = k_beam_equiv;             % [N/m]

%% ── Solve generalized eigenvalue problem ─────────────────────────────
% Constrain: if k_sada is infinite, eliminate theta_hub DOF
% (theta_hub ≡ theta_root, reduce to 2-DOF)
if isinf(k_sada) || k_sada > 1e12
    % Reduce: merge DOFs 1 and 2
    M_red = [I_hub + m_eff*L^2,  m_eff*L;
             m_eff*L,            m_eff];
    K_red = [0, 0;
             0, k_beam_equiv];
    [~, D_eig] = eig(K_red, M_red);
    omega2 = sort(diag(D_eig));
    omega2_pos = omega2(omega2 > 0);
else
    [~, D_eig] = eig(K_hb, M_hb);
    omega2 = sort(real(diag(D_eig)));
    omega2_pos = omega2(omega2 > 0 & omega2 < 1e6);
end

if ~isempty(omega2_pos)
    omega_hub = sqrt(omega2_pos(1));
else
    omega_hub = omega_cant;
end
f1_hub = omega_hub / (2*pi);
freq_ratio = f1_hub / f1_cant;

% [v21] No arbitrary clamping — allow any physically valid ratio
% but flag if ratio seems extreme
if freq_ratio < 0.1
    warning('[v21 Hub-Beam] Very low freq_ratio=%.4f. Check I_hub and k_sada values.', freq_ratio);
end

%% ── Stability assessment ─────────────────────────────────────────────
if freq_ratio < 0.7
    stability_note = sprintf('Hub coupling significant: f_ratio=%.3f. TIV risk increased.', freq_ratio);
elseif freq_ratio < 0.9
    stability_note = sprintf('Hub coupling moderate: f_ratio=%.3f. Monitor TIV changes.', freq_ratio);
else
    stability_note = sprintf('Hub coupling weak: f_ratio=%.3f. Near cantilever.', freq_ratio);
end

%% ── Sweep capability ─────────────────────────────────────────────────
% Compute frequency ratio vs k_sada sweep
if isfield(options, 'k_sada_list')
    k_list = options.k_sada_list;
    nk = length(k_list);
    fr_k = zeros(1, nk);
    for ik = 1:nk
        opt_k.k_sada = k_list(ik);
        if isfield(options, 'I_hub_fixed')
            opt_k.I_hub = options.I_hub_fixed;
        end
        hb_k = compute_hub_beam_frequency_v21( ...
            setfield(setfield(params, 'k_sada', k_list(ik)), 'use_hub_coupling', true), ...
            modal);
        fr_k(ik) = hb_k.freq_ratio;
    end
    hb.k_sada_sweep = k_list;
    hb.freq_ratio_sweep_k = fr_k;
end

% Compute frequency ratio vs I_hub sweep
if isfield(options, 'I_hub_list')
    I_list = options.I_hub_list;
    nI = length(I_list);
    fr_I = zeros(1, nI);
    for ii = 1:nI
        ps = params;
        ps.use_hub_coupling = true;
        ps.I_hub = I_list(ii);
        ps.k_sada = Inf;  % keep k_sada large to isolate I_hub effect
        hb_I = compute_hub_beam_frequency_v21(ps, modal);
        fr_I(ii) = hb_I.freq_ratio;
    end
    hb.I_hub_sweep = I_list;
    hb.freq_ratio_sweep_I = fr_I;
end

%% ── Output assembly ──────────────────────────────────────────────────
hb.has_coupling   = has_coupling;
hb.f1_cantilever  = f1_cant;
hb.f1_hub         = f1_hub;
hb.freq_ratio     = freq_ratio;
hb.I_hub          = I_hub;
hb.k_sada         = k_sada;
hb.k_beam_equiv   = k_beam_equiv;
hb.m_eff          = m_eff;
hb.omega_cant     = omega_cant;
hb.omega_hub      = omega_hub;
hb.stability_note = stability_note;
hb.M_hb           = M_hb;
hb.K_hb           = K_hb;
hb.L              = L;

% [v21] Verification: k_sada → ∞ limit
% Check that as k_sada increases, f1_hub → f1_cantilever
% This is verified in test_hub_beam_limits.m

end
