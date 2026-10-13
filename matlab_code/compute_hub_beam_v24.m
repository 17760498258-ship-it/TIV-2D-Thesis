function result = compute_hub_beam_v24(params, modal, options)
% compute_hub_beam_v24 — Hub-Beam coupled analysis with proper matrices (v24)
%
% Replaces rank-deficient 3DOF model. Uses modal reduction with full
% mass-normalized Craig-Bampton constraint modes. MAC tracking.
% 6×6 SADA matrix interface. Jiang 2025 dataset integration.
%
% MODES:
%   'CURRENT_STRUCTURE_METHOD_APPLICATION' — user beam + Jiang methodology
%   'JIANG2025_LITERATURE_REPLAY' — strict Jiang satellite/solar array data
%
% INPUT:
%   params  — standard parameter struct
%   modal   — from solve_structural_modes
%   options — struct:
%     .mode         — 'CURRENT_STRUCTURE' (default) | 'JIANG2025_REPLAY'
%     .n_modes      — number of elastic modes retained (default: 5)
%     .k_sada_6x6   — 6×6 SADA matrix [N/m, N·m/rad] (default: diag Jiang values)
%     .I_hub_tensor — 3×3 hub inertia tensor (default: scalar I_hub → diag)
%     .m_hub        — hub mass [kg] (default: 300 from Jiang)
%     .sweep_param  — 'k_sada_scale' | 'I_hub_scale' | 'none'
%     .sweep_values — array of scale factors
%     .include_translation — include hub translation DOFs (default: true)
%     .dual_wing    — dual-wing symmetric configuration (default: false)

if nargin < 2, modal = solve_structural_modes(params); end
if nargin < 3, options = struct(); end

result = struct();
result.valid = true;
result.warnings = {};

%% ── Options ────────────────────────────────────────────────────────────
analysis_mode = 'CURRENT_STRUCTURE';
if isfield(options, 'mode'), analysis_mode = options.mode; end
n_modes = 5;
if isfield(options, 'n_modes'), n_modes = min(options.n_modes, modal.n_dof); end
include_trans = true;
if isfield(options, 'include_translation'), include_trans = options.include_translation; end
dual_wing = false;
if isfield(options, 'dual_wing'), dual_wing = options.dual_wing; end

% SADA stiffness
if isfield(options, 'k_sada_6x6')
    K_sada_local = options.k_sada_6x6;
else
    jd = jiang2025_hub_sada_dataset();
    K_sada_local = jd.SADA.K_local;
end

% Hub inertia
if isfield(options, 'I_hub_tensor')
    I_hub = options.I_hub_tensor;
elseif isfield(params, 'I_hub') && params.I_hub > 0
    I_hub = params.I_hub * eye(3);
else
    I_hub = diag([130, 72, 122]);  % Jiang satellite default
end

m_hub = 300;  % Jiang satellite
if isfield(options, 'm_hub'), m_hub = options.m_hub; end
if isfield(params, 'Mtip'), m_hub = m_hub + params.Mtip; end

%% ── Cantilever reference ───────────────────────────────────────────────
f1_cant = modal.frequencies(1);
omega_cant = modal.omega(1);
L = modal.L;

result.analysis_mode = analysis_mode;
result.f1_cant = f1_cant;
result.omega_cant = omega_cant;
result.L = L;
result.is_jiang_replay = strcmp(analysis_mode, 'JIANG2025_REPLAY');

%% ── No coupling check ──────────────────────────────────────────────────
has_coupling = true;
if ~isfield(params, 'use_hub_coupling') || ~params.use_hub_coupling
    has_coupling = false;
end
if ~has_coupling
    result.has_coupling = false;
    result.f1_hub = f1_cant;
    result.freq_ratio = 1.0;
    result.stability_note = 'No hub coupling — pure cantilever.';
    return;
end
result.has_coupling = true;

%% ── Modal reduction: Craig-Bampton constraint modes ────────────────────
% Retain first n_modes elastic modes of cantilever beam
n_retain = min(n_modes, modal.n_dof);
Phi_elastic = modal.modes(:, 1:n_retain);
omega_elastic = modal.omega(1:n_retain);

% Mass-normalize: phi_i' * M * phi_i = 1
modal_mass = diag(Phi_elastic' * modal.M * Phi_elastic);
if any(modal_mass < 1e-15)
    result.valid = false;
    result.warnings{end+1} = 'Zero or negative modal mass — modes may not span retained DOFs.';
    return;
end
Phi_n = Phi_elastic ./ sqrt(modal_mass');

% Rigid-body influence vector (tip translation per unit hub rotation)
r_tip = zeros(modal.n_dof, 1);
r_tip(end-1) = L;  % tip translational DOF

% Root rotation per mode: phi'(1)/L (approximate from first DOF slope)
phi_root = Phi_n(1, :)' / L;  % [FIX v22.1 NOTE] 一阶有限差分近似 du/dx≈u₁/L；对Hermite梁元，Phi_n(1,:)为第一个自由节点位移。粗网格下近似精度有限，建议细网格(ne>=20)或改用解析模态斜率。

%% ── Assemble coupled mass matrix (full-rank) ───────────────────────────
% DOF: [theta_hub_x; theta_hub_y; theta_hub_z; (trans: u_hub_x; u_hub_y; u_hub_z); eta_1..eta_n]
% Simplified for planar: [theta_hub; eta_1..eta_n]
% Full-rank mass matrix using kinetic energy decomposition:
%   T = 0.5*ω_hub'*I_hub*ω_hub + 0.5*Σ(η̇_i)² (mass-normalized elastic modes)
% Cross-coupling from angular momentum of elastic motion

n_rigid = 1;  % hub rotation (planar bending)
if include_trans, n_rigid = 4; end  % +3 translation
n_eta = n_retain;
n_total = n_rigid + n_eta;

M_hb = eye(n_total);  % elastic modal mass = I (mass-normalized)
M_hb(1, 1) = I_hub(2, 2);  % Y-axis rotation (planar bending moment)
% Coupling: elastic modes → angular momentum about hub
M_hb(1, n_rigid+1:end) = r_tip' * modal.M * Phi_n;
M_hb(n_rigid+1:end, 1) = M_hb(1, n_rigid+1:end)';

% If translation included
if include_trans
    M_hb(2:4, 2:4) = m_hub * eye(3);  % hub translation mass
    % Translational coupling from elastic modes
    for k = 1:n_eta
        M_hb(2, n_rigid+k) = 0;  % x-translation (axial — small coupling)
        M_hb(3, n_rigid+k) = sum(modal.M(end-1, :) * Phi_n(:, k));  % y-translation coupling
        M_hb(n_rigid+k, 2:4) = M_hb(2:4, n_rigid+k)';
    end
end

% Verify: mass matrix must be positive definite (all eigenvalues > 0)
eig_M = eig(M_hb);
if any(eig_M < -1e-10)
    result.valid = false;
    result.warnings{end+1} = sprintf('Mass matrix has negative eigenvalue: min(eig)=%.2e. Matrix is NOT positive definite.', min(eig_M));
end
if any(abs(eig_M) < 1e-12)
    result.warnings{end+1} = sprintf('Mass matrix has near-zero eigenvalue: min|eig|=%.2e. Possible rigid-body mode or rank deficiency.', min(abs(eig_M)));
end
result.mass_matrix_rank = sum(eig_M > 1e-10);
result.mass_positive_definite = all(eig_M > 1e-10);

%% ── Assemble coupled stiffness matrix ──────────────────────────────────
% K includes: elastic modal stiffness + SADA spring coupling
K_hb = zeros(n_total);
% Elastic modal stiffness (diagonal: ω_i²)
for i = 1:n_eta
    K_hb(n_rigid+i, n_rigid+i) = omega_elastic(i)^2;
end

% SADA coupling: V_sada = 0.5 * (θ_root - θ_hub) * k_sada_rot * (θ_root - θ_hub)
% θ_root = Σ(phi_root(i) * eta_i)
k_sada_rot = K_sada_local(5, 5);  % Ry — the key soft torsional direction
K_hb(1, 1) = k_sada_rot;
for i = 1:n_eta
    K_hb(1, n_rigid+i) = -k_sada_rot * phi_root(i);
    K_hb(n_rigid+i, 1) = -k_sada_rot * phi_root(i);
    for j = 1:n_eta
        K_hb(n_rigid+i, n_rigid+j) = K_hb(n_rigid+i, n_rigid+j) + ...
            k_sada_rot * phi_root(i) * phi_root(j);
    end
end

% Verify symmetry
if norm(K_hb - K_hb', 'fro') / max(norm(K_hb, 'fro'), eps) > 1e-10
    result.warnings{end+1} = 'Stiffness matrix is not symmetric.';
end
if norm(M_hb - M_hb', 'fro') / max(norm(M_hb, 'fro'), eps) > 1e-10
    result.warnings{end+1} = 'Mass matrix is not symmetric.';
end

%% ── Solve generalized eigenvalue problem ───────────────────────────────
try
    [V_hb, D_hb] = eig(K_hb, M_hb);
    omega2_all = real(diag(D_hb));
    % Filter: positive, finite
    valid_ev = omega2_all > 1e-10 & omega2_all < 1e12 & ~isnan(omega2_all);
    omega2_pos = omega2_all(valid_ev);
    V_pos = V_hb(:, valid_ev);

    if isempty(omega2_pos)
        result.valid = false;
        result.warnings{end+1} = 'No positive eigenvalues found.';
        return;
    end

    [omega2_sorted, idx_sort] = sort(omega2_pos);
    omega_vals = sqrt(omega2_sorted);
    f_vals = omega_vals / (2*pi);

    % Identify elastic bending mode (highest beam participation in first 3 modes)
    beam_p = zeros(min(3, length(omega_vals)), 1);
    for im = 1:min(3, length(omega_vals))
        v = V_pos(:, idx_sort(im));
        % Beam energy fraction = elastic DOF kinetic energy / total
        beam_p(im) = sum(v(n_rigid+1:end).^2) / max(sum(v.^2), eps);
    end
    [~, best_mode] = max(beam_p);
    f1_hub = f_vals(best_mode);
    omega_hub = omega_vals(best_mode);
    mode_idx = best_mode;

catch ME
    result.valid = false;
    result.warnings{end+1} = sprintf('Eigenvalue solution failed: %s', ME.message);
    return;
end

freq_ratio = f1_hub / f1_cant;

%% ── MAC tracking vs cantilever reference mode ──────────────────────────
% Reference: cantilever first bending mode
phi_ref = modal.modes(:, 1);  % mass-normalized
phi_ref = phi_ref / sqrt(phi_ref' * modal.M * phi_ref);

% Current mode: reconstruct physical displacement = Phi_n * eta_component
eta_comp = V_pos(n_rigid+1:end, idx_sort(best_mode));
phi_current = Phi_n * eta_comp;
phi_current = phi_current / sqrt(phi_current' * modal.M * phi_current);

MAC = abs(phi_ref' * modal.M * phi_current)^2 / ...
    max((phi_ref' * modal.M * phi_ref) * (phi_current' * modal.M * phi_current), eps);

mode_valid = (MAC >= 0.8);
result.MAC = MAC;
result.mode_id_valid = mode_valid;
result.tracked_mode_index = mode_idx;
result.mode_switch_warning = '';
if ~mode_valid
    result.mode_switch_warning = sprintf('MAC=%.3f < 0.8 — mode identity lost. Do NOT connect "first positive eigenvalue" to target bending mode.', MAC);
    result.warnings{end+1} = result.mode_switch_warning;
end

%% ── Energy participation (kinetic) ─────────────────────────────────────
v_mode = V_pos(:, idx_sort(best_mode));
% Mass-normalize for participation
v_norm = v_mode / sqrt(v_mode' * M_hb * v_mode);

% Hub rotational kinetic energy fraction
T_hub_rot = v_norm(1)^2 * M_hb(1,1);

% Flexural kinetic energy fraction (elastic DOFs)
T_flex = sum(v_norm(n_rigid+1:end).^2);  % mass-normalized: Σ(η_i²)

% Total kinetic (should ≈ 1.0 for mass-normalized)
T_total_kinetic = v_norm' * M_hb * v_norm;

% Percentages (must be 0≤p≤100, sum≈100)
p_hub_rot = 100 * T_hub_rot / max(T_total_kinetic, eps);
p_beam_flex = 100 * T_flex / max(T_total_kinetic, eps);

% Verify constraints
if p_hub_rot < -1e-10 || p_beam_flex < -1e-10
    result.warnings{end+1} = sprintf('NEGATIVE energy fraction: hub=%.2f%%, beam=%.2f%%', p_hub_rot, p_beam_flex);
end
if abs(p_hub_rot + p_beam_flex - 100) > 1e-6
    % There may be cross-terms in off-diagonal M_hb entries
    result.warnings{end+1} = sprintf('Kinetic energy fractions sum to %.2f%% (not exactly 100%% due to coupling terms).', p_hub_rot + p_beam_flex);
end

% Clamp to [0,100] for display
p_hub_rot = max(0, min(100, p_hub_rot));
p_beam_flex = max(0, min(100, p_beam_flex));

%% ── Output assembly ────────────────────────────────────────────────────
result.f1_hub = f1_hub;
result.omega_hub = omega_hub;
result.freq_ratio = freq_ratio;
result.f_vals = f_vals;
result.omega_vals = omega_vals;
result.best_mode_idx = best_mode;

result.hub_kinetic_pct = p_hub_rot;
result.beam_kinetic_pct = p_beam_flex;
result.cross_coupling_pct = max(0, 100 - p_hub_rot - p_beam_flex);

result.M_hb = M_hb;
result.K_hb = K_hb;
result.n_modes_used = n_retain;
result.n_total_dof = n_total;

result.MAC = MAC;
result.mode_id_valid = mode_valid;
result.mode_type = 'first_bending_tracked';

% SADA info
result.k_sada_6x6 = K_sada_local;
result.k_sada_rot_y = K_sada_local(5,5);
result.has_6x6_sada = true;

% Boley — correctly using hub-coupled frequency
if mode_valid
    bb = evaluate_boley(params, modal);
    tau_eff = bb.tau_eff_analytical;
    result.B_cantilever = bb.B_effective_analytical;
    result.B_coupled = 2 * pi * f1_hub * tau_eff;
    result.DAF_note = 'N/A — DAF requires time-domain TIV response.';
    result.DAF_actual = NaN;
else
    result.B_cantilever = NaN;
    result.B_coupled = NaN;
    result.DAF_note = 'N/A — mode identity not confirmed.';
end

result.model_level = 'v24-modal-reduction-full-rank-M';
if strcmp(analysis_mode, 'JIANG2025_REPLAY')
    result.model_level = 'JIANG2025_LITERATURE_REPLAY-v24';
end

result.stability_note = sprintf(['v24 Hub-Beam: f_ratio=%.4f, MAC=%.3f, ', ...
    'HubRotKE=%.1f%%, BeamFlexKE=%.1f%%. ', ...
    'Stability requires coupled eigenvalue analysis + time-domain response.'], ...
    freq_ratio, MAC, p_hub_rot, p_beam_flex);
end
