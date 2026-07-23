function idx = compute_material_indices_v22(mat, params, modal)
% compute_material_indices_v22 — Derived TIV material indices (v22)
%
% Computes thermal-dynamic merit indices per material, NOT relying on
% the oversimplified alpha/k heuristic. Uses the full thermoelastic chain.
%
% INDICES:
%   thermal_diffusivity  a = k/(rho*Cp)                 [m²/s]
%   thermal_effusivity   e = sqrt(k*rho*Cp)              [J/(m²·K·s^0.5)]
%   char_time_conduction tau_cond = rho*Cp*R²/k           [s]
%   char_time_thermal    tau_th (conduction + radiation)  [s]
%   effective_Boley      B_eff = omega1 * tau_eff         [-]
%   thermoelastic_param  TEP = E*alpha/(rho*Cp)           [Pa·m³/(J·K)]
%   thermal_sensitivity  TSI = alpha * tau_th / (rho*Cp)  [m³·K/J]
%   specific_modulus     E/rho                             [Pa·m³/kg]
%
% REFERENCE:
%   Ashby MF (2011) Materials Selection in Mechanical Design
%   Wang et al. (2022) — Boley-driven TIV assessment
%   Fan et al. (2020) — experimental material comparison

if nargin < 3
    modal = [];
end

R = params.d / 2;
thick = params.thick;
sigma_SB = 5.67e-8;
T_amb = params.T0;
rho = mat.rho;
cp  = mat.c;
k_val = mat.k;
alpha_val = mat.alpha;
E_val = mat.E;
eps_val = 0.13;
if isfield(mat, 'epsilon_bulk'), eps_val = mat.epsilon_bulk; end

%% Thermal diffusivity [m²/s]
idx.a = k_val / (rho * cp);

%% Thermal effusivity [J/(m²·K·s^0.5)]
idx.e = sqrt(k_val * rho * cp);

%% Conduction characteristic time [s]
idx.tau_cond = rho * cp * R^2 / k_val;

%% Radiation-corrected characteristic time [s]
T_ss_est = (0.5 * params.heat_flux_max * 0.866 / (pi * eps_val * sigma_SB) + max(T_amb,2.7)^4)^0.25;
rad_coeff = 4 * sigma_SB * eps_val * T_ss_est^3 / (rho * cp * thick);
if rad_coeff < 1/idx.tau_cond * 0.1
    idx.tau_th = idx.tau_cond;
else
    idx.tau_th = 1 / (1/idx.tau_cond + rad_coeff);
end

%% Effective Boley (with RSS tau_eff)
idx.tau_r = params.heat_flux_rise_time;
if strcmp(params.heat_flux_mode, 'step') || strcmp(params.heat_flux_mode, 'constant')
    idx.tau_r = 1e-6;
end
idx.tau_RSS = sqrt(idx.tau_th^2 + idx.tau_r^2);

if ~isempty(modal)
    omega1 = modal.omega(1);
    idx.B_classical = omega1 * idx.tau_th;
    idx.B_RSS = omega1 * idx.tau_RSS;
    idx.DAF_classical = 1 + 1/sqrt(1+idx.B_classical^2);
    idx.DAF_RSS = 1 + 1/sqrt(1+idx.B_RSS^2);
else
    idx.B_classical = NaN;
    idx.B_RSS = NaN;
    idx.DAF_classical = NaN;
    idx.DAF_RSS = NaN;
end

%% Thermoelastic parameter [Pa·m³/(J·K)]
idx.TEP = E_val * alpha_val / (rho * cp);

%% Thermal sensitivity index [m³·K/J]
idx.TSI = alpha_val * idx.tau_th / (rho * cp);

%% Specific modulus [Pa·m³/kg]
idx.specific_modulus = E_val / rho;

%% alpha/k ratio (traditional heuristic — DEPRECATED for standalone use)
idx.alpha_over_k = alpha_val / max(k_val, 1e-6);

end
