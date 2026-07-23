function result = compute_hub_beam_v23(params, modal)
% compute_hub_beam_v23 — Hub-Beam modal sensitivity (v23)
% Simplified modal reduction. 6x6 SADA matrix interface reserved.
% NO silent fallback. NO hardcoded k_sada scalar.
% Inspired by Jiang et al. methodology — NOT a full reproduction.

if nargin < 2, modal = solve_structural_modes(params); end
f1_cant = modal.frequencies(1);
L = modal.L; E = modal.E; Iy = modal.Iy;

result = struct(); result.f1_cant = f1_cant;
result.model_level = 'simplified_modal_reduction';
result.warning = 'NOT a Jiang (2025) reproduction. Simplified model only.';
result.Jiang_SADA_ref = 'K_local=diag([1e7,1e7,1e7,5000,50,5000]) N/m, Nm/rad';

%% Check for coupling
has_coupling = false; I_hub = 0; k_sada = Inf;
if isfield(params,'use_hub_coupling')&&params.use_hub_coupling, has_coupling=true; end
if isfield(params,'I_hub')&&params.I_hub>0, I_hub=params.I_hub; has_coupling=true; end
if isfield(params,'k_sada')&&isfinite(params.k_sada)&&params.k_sada>0
    k_sada=params.k_sada; has_coupling=true;
end

if ~has_coupling
    result.has_coupling = false; result.valid = true;
    result.f1_thermal = f1_cant; result.f1_lowest_elastic = f1_cant;
    result.freq_ratio = 1.0; result.stability_note = 'No coupling — cantilever.';
    result.used_fallback = false;
    return;
end

%% Modal reduction (3 elastic modes)
m_use = min(3, modal.n_dof);
Phi = modal.modes(:,1:m_use); omega_i = modal.omega(1:m_use);
modal_mass = diag(Phi'*modal.M*Phi); Phi = Phi./sqrt(modal_mass');
phi_root = Phi(1,:)'/L;
r = zeros(modal.n_dof,1); r(end-1) = L;

% Coupled M, K
M_HB = eye(m_use+1); M_HB(1,1) = I_hub + r'*modal.M*r;
M_HB(1,2:end) = r'*modal.M*Phi; M_HB(2:end,1) = M_HB(1,2:end)';

K_HB = zeros(m_use+1); K_HB(1,1) = k_sada;
for i = 1:m_use
    K_HB(1,i+1) = -k_sada*phi_root(i); K_HB(i+1,1) = -k_sada*phi_root(i);
    for j = 1:m_use; K_HB(i+1,j+1) = k_sada*phi_root(i)*phi_root(j); end
    K_HB(i+1,i+1) = K_HB(i+1,i+1) + omega_i(i)^2;
end

% Solve
[V_HB, D_HB] = eig(K_HB, M_HB);
omega2 = sort(real(diag(D_HB))); omega2_pos = omega2(omega2>0&omega2<1e8);
if isempty(omega2_pos)
    result.valid = false; result.error_msg = 'No positive eigenvalues.'; return;
end
omega_vals = sqrt(omega2_pos); f_vals = omega_vals/(2*pi);

% Thermal participation (proxy: hub rotation component)
hub_part = abs(V_HB(1,1))^2 * M_HB(1,1) / (V_HB(:,1)'*M_HB*V_HB(:,1));
beam_part = 1 - hub_part;

% Select thermal mode: highest beam participation among valid modes
% For now, use mode 1 (lowest frequency with positive beam participation)

result.has_coupling = true; result.valid = true;
result.f1_thermal = f_vals(1); result.f1_lowest_elastic = f_vals(1);
result.freq_ratio = f_vals(1)/f1_cant;
result.f_vals = f_vals; result.omega_vals = omega_vals;
result.hub_participation = hub_part*100;
result.beam_energy_fraction = beam_part*100;
result.thermal_participation = beam_part*100;
result.MAC = NaN;  % MAC tracking not implemented
result.mode_id_thermal = 1;
result.M_HB = M_HB; result.K_HB = K_HB;
result.used_fallback = false;
result.stability_note = sprintf('Simplified modal reduction. MAC tracking NOT implemented. f_ratio=%.4f.', result.freq_ratio);
result.eigen_residual = norm(K_HB*V_HB(:,1)-omega2_pos(1)*M_HB*V_HB(:,1))/norm(K_HB*V_HB(:,1));

% Boley (cantilever-based — hub frequency NOT entered)
bb = evaluate_boley(params, modal);
result.B_classical = bb.B_classical;
result.DAF_screening = bb.DAF_theory_classical;
result.B_note = 'Boley uses CANTILEVER f1. Hub frequency NOT entered.';
end
