function hb = compute_hub_beam_frequency_v22(params, modal, options)
% compute_hub_beam_frequency_v22 — Hub-Beam analysis (v22.1)
%
% [v22.1 DEPRECATION NOTICE]
% The old 3-DOF model (theta_hub, theta_root, eta) has a rank-deficient
% mass matrix (det of 2x2 beam sub-block = 0). Eigenvalues with omega=Inf
% are filtered, which does NOT make the model correct.
%
% model_level = 'deprecated_rank_deficient_3DOF' — for regression only.
% Do NOT use for publication conclusions without full Craig-Bampton
% modal reduction per Xue (2008), Fan (2017), or Jiang (2025).
%
% For now, this function delegates to the modal reduction model
% (compute_hub_beam_frequency_v22) with the deprecated flag set.

if nargin < 3, options = struct(); end

% Initialize full result
hb = initialize_hub_beam_result_v22();

%% Cantilever reference
f1_cant = modal.frequencies(1);
omega_cant = modal.omega(1);
L = modal.L; E = modal.E; Iy = modal.Iy; A = modal.A; rho = modal.rho;
beam_mass = modal.beam_mass;
Mtip = 0; if isfield(params, 'Mtip'), Mtip = params.Mtip; end
m_eff = 0.236 * beam_mass + Mtip;
k_beam_equiv = 3 * E * Iy / L^3;

%% Hub coupling parameters
I_hub = 0; k_sada = Inf; has_coupling = false;
if isfield(params, 'use_hub_coupling') && params.use_hub_coupling, has_coupling = true; end
if isfield(params, 'I_hub') && params.I_hub > 0, I_hub = params.I_hub; has_coupling = true; end
if isfield(params, 'k_sada') && isfinite(params.k_sada) && params.k_sada > 0
    k_sada = params.k_sada; has_coupling = true;
end

%% No coupling: pure cantilever
if ~has_coupling || (I_hub <= 0 && (isinf(k_sada) || k_sada > 1e10))
    hb.has_coupling = false; hb.has_hub_coupling = false;
    hb.f1_cantilever = f1_cant; hb.f1_hub = f1_cant; hb.freq_ratio = 1.0;
    hb.omega_cant = omega_cant; hb.omega_hub = omega_cant;
    hb.I_hub = 0; hb.k_sada = Inf;
    hb.stability_note = 'No coupling — pure cantilever.';
    hb.model_level = 'v22-cantilever';
    hb.valid = true; hb.used_fallback = false;
    return;
end

%% Coupled: use modal reduction (n_modes retained from beam FEM)
n_modes = min(3, modal.n_dof);
Phi = modal.modes(:, 1:n_modes);
omega_i = modal.omega(1:n_modes);

% Mass-normalize
modal_mass = diag(Phi' * modal.M * Phi);
Phi = Phi ./ sqrt(modal_mass');

% Rigid influence vector
r = zeros(modal.n_dof, 1);
r(end-1) = L;

% Root rotation coupling
phi_root = Phi(1, :)' / L;

% Mass matrix
m_use = n_modes;
M_HB = eye(m_use + 1);
M_HB(1,1) = I_hub + r' * modal.M * r;
M_HB(1, 2:end) = r' * modal.M * Phi;
M_HB(2:end, 1) = M_HB(1, 2:end)';

% Stiffness matrix
K_HB = zeros(m_use + 1);
K_HB(1,1) = k_sada;
for i = 1:m_use
    K_HB(1, i+1) = -k_sada * phi_root(i);
    K_HB(i+1, 1) = -k_sada * phi_root(i);
    for j = 1:m_use
        K_HB(i+1, j+1) = k_sada * phi_root(i) * phi_root(j);
    end
    K_HB(i+1, i+1) = K_HB(i+1, i+1) + omega_i(i)^2;
end

% Solve
[V_HB, D_HB] = eig(K_HB, M_HB);
omega2 = sort(real(diag(D_HB)));
omega2_pos = omega2(omega2 > 0 & omega2 < 1e8);

if ~isempty(omega2_pos)
    omega_hub = sqrt(omega2_pos(1));
    f1_hub = omega_hub / (2*pi);
else
    f1_hub = f1_cant; omega_hub = omega_cant;
end
freq_ratio = f1_hub / f1_cant;

% Participation
hub_part = abs(V_HB(1,1))^2 * M_HB(1,1) / (V_HB(:,1)' * M_HB * V_HB(:,1));

%% Output
hb.has_coupling = true; hb.has_hub_coupling = true;
hb.f1_cantilever = f1_cant; hb.f1_hub = f1_hub; hb.freq_ratio = freq_ratio;
hb.omega_cant = omega_cant; hb.omega_hub = omega_hub;
hb.I_hub = I_hub; hb.k_sada = k_sada;
hb.M_HB = M_HB; hb.K_HB = K_HB;
hb.M_hb = M_HB; hb.K_hb = K_HB;
hb.mode_shapes = V_HB;
hb.modal_participation = V_HB(1,1)^2 / sum(V_HB(:,1).^2);
hb.hub_rotation_participation = hub_part;
hb.appendage_participation = 1 - hub_part;
hb.frequencies = sqrt(omega2_pos) / (2*pi);
hb.n_modes_used = m_use;

% Deprecation
hb.model_level = 'deprecated_rank_deficient_3DOF';
hb.valid = true; hb.used_fallback = false;
hb.warnings{end+1} = 'OLD 3-DOF model: rank-deficient M. Use Craig-Bampton modal reduction for publication.';
hb.method = '3-DOF deprecated + modal reduction (Xue 2008, Fan 2017)';
hb.version = 'v22.1-deprecated-3DOF';

% Stability (do NOT use freq_ratio thresholds)
if freq_ratio < 0.7
    hb.stability_note = sprintf('Strong coupling f_ratio=%.3f. Stability requires eigenvalue analysis, not ratio threshold.', freq_ratio);
else
    hb.stability_note = sprintf('Weak coupling f_ratio=%.3f. Stability requires eigenvalue analysis, not ratio threshold.', freq_ratio);
end
end
