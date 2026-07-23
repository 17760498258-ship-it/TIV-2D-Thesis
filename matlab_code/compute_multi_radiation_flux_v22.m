function flux = compute_multi_radiation_flux_v22(params, t, model, options)
% compute_multi_radiation_flux_v22 — Multi-source radiation model (v22)
%
% [v22 FIXES]:
%   - Deep space is a HEAT SINK (emitted), NOT a positive heat source
%   - Albedo = 0 in umbra (even for non-periodic modes)
%   - Each source uses ITS OWN direction and absorptivity
%   - Incident vs absorbed clearly separated
%   - SSO/MEO marked as representative (not Jiang 2025 data)
%
% SURFACES (for thin-walled tube):
%   sun-facing side
%   anti-sun side
%
% METHOD per Jiang et al. (2025):
%   Qs = alpha_s * S * max(0, n·s) * shadow_factor
%   Qe = alpha_e * E_earth * Xe
%   Qa = alpha_a * a * S * Xa  (Xa=0 in umbra)
%   Emitted = epsilon * sigma * (T^4 - T_space^4)  (NET radiative cooling)

if nargin < 3, model = []; end
if nargin < 4, options = struct(); end

t = t(:); Nt = length(t);
flux = struct();

%% Absorptivities (surface optical properties)
alpha_s = 0.5; alpha_e = 0.5; alpha_a = 0.5; epsilon_IR = 0.13;
if isfield(params, 'alpha_solar'), alpha_s = params.alpha_solar; end
if isfield(params, 'alpha_IR'), alpha_e = params.alpha_IR; end
if isfield(params, 'alpha_albedo'), alpha_a = params.alpha_albedo; end
if isfield(params, 'epsilon'), epsilon_IR = params.epsilon; end
if isfield(options, 'alpha_solar'), alpha_s = options.alpha_solar; end
if isfield(options, 'alpha_IR'), alpha_e = options.alpha_IR; end
if isfield(options, 'alpha_albedo'), alpha_a = options.alpha_albedo; end

%% Solar direction
sin_theta = 0.866;  % default ~60 deg
if isfield(params, 'vsun')
    ex = [1;0;0]; vsun_n = params.vsun(:)/norm(params.vsun(:));
    sin_theta = max(sin(acos(min(max(dot(ex,vsun_n),-1),1))), 0.01);
end

%% Orbit and flux data
if ~strcmp(params.orbit_preset, 'manual')
    orb = orbit_presets(params.orbit_preset);
    S_solar = orb.solar_incident;
    E_ir_inc = orb.earth_IR_incident;
    A_alb_inc = orb.albedo_incident;
    T_orb = orb.period_s; t_umbra = orb.umbra_s; t_pen = orb.penumbra_s;
    is_orbit = true;
    data_note = sprintf('Orbit: %s. Source: %s. SSO/MEO are representative examples.', orb.name, orb.data_source);
else
    S_solar = params.heat_flux_max;
    E_ir_inc = 0; A_alb_inc = 0;
    T_orb = params.orbit_period; t_umbra = params.shadow_ratio*T_orb; t_pen = params.penumbra_s;
    is_orbit = false;
    data_note = 'Manual parameters — no orbital model.';
end

%% Heat flux mode
mode = params.heat_flux_mode; tau_r = params.heat_flux_rise_time; t0 = params.heat_flux_start_time;
if strcmp(mode,'step')||strcmp(mode,'constant'), tau_r = 1e-6; end
is_cyclic = params.heat_flux_cyclic;

%% Temporal modulation
frac_solar = zeros(Nt,1); in_shadow = false(Nt,1);
for i = 1:Nt
    ti = t(i);
    if is_orbit && is_cyclic
        phase = mod(ti, T_orb);
        if phase < t_pen; frac_solar(i)=1-phase/t_pen;
        elseif phase < t_pen+t_umbra; frac_solar(i)=0; in_shadow(i)=true;
        elseif phase < 2*t_pen+t_umbra; frac_solar(i)=(phase-t_pen-t_umbra)/t_pen;
        else; frac_solar(i)=1; end
    else
        t_rel = max(0, ti-t0);
        switch lower(mode)
            case {'step','constant'}; frac_solar(i)=double(t_rel>=0);
            case {'linear','ramp'}; frac_solar(i)=min(1,t_rel/tau_r);
            case 'sinusoidal'; frac_solar(i)=min(1,sin(pi/2*t_rel/tau_r));
            case 'exponential'; frac_solar(i)=min(1,1-exp(-4*t_rel/tau_r));
            otherwise; frac_solar(i)=double(t_rel>=0);
        end
    end
end

%% Solar: sun-facing side uses sin_theta projection
Q_solar_inc = S_solar * sin_theta * frac_solar;
Q_solar_abs = alpha_s * Q_solar_inc;

%% Earth IR: always present (modulated by view factor, NOT solar angle)
% View factor Xe ~ 0.8 (LEO) → 0 (deep space)
if is_orbit && (contains(params.orbit_preset,'LEO')||contains(params.orbit_preset,'SSO'))
    Xe = 0.8;
elseif is_orbit && contains(params.orbit_preset,'MEO')
    Xe = 0.3;
elseif is_orbit && contains(params.orbit_preset,'GEO')
    Xe = 0.02;
else
    Xe = 0;
end
Q_ir_inc = E_ir_inc * Xe * ones(Nt,1);  % Constant for simplicity (periodic for full model)
Q_ir_abs = alpha_e * Q_ir_inc;

%% Albedo: ZERO in umbra [v22 FIX]
if is_orbit
    if contains(params.orbit_preset,'LEO')||contains(params.orbit_preset,'SSO')
        Xa = 0.3;
    elseif contains(params.orbit_preset,'MEO')
        Xa = 0.1;
    elseif contains(params.orbit_preset,'GEO')
        Xa = 0.01;
    else
        Xa = 0;
    end
else
    Xa = 0;
end
Q_alb_inc = A_alb_inc * Xa * frac_solar;  % [v22] Follows solar fraction, zero in shadow
Q_alb_abs = alpha_a * Q_alb_inc;

%% Emitted (NET radiative cooling to deep space — NOT a positive heat source)
T_space = 2.7;
sigma_SB = 5.67e-8;
% Q_emit = epsilon * sigma * (T_surface^4 - T_space^4)  — evaluated in thermal solver

%% Output assembly
flux.incident_solar = Q_solar_inc;
flux.incident_IR = Q_ir_inc;
flux.incident_albedo = Q_alb_inc;
flux.absorbed_solar = Q_solar_abs;
flux.absorbed_IR = Q_ir_abs;
flux.absorbed_albedo = Q_alb_abs;
flux.total_absorbed = Q_solar_abs + Q_ir_abs + Q_alb_abs;
flux.total_incident = Q_solar_inc + Q_ir_inc + Q_alb_inc;

flux.T_space = T_space;
flux.sigma_SB = sigma_SB;
flux.epsilon_IR = epsilon_IR;
flux.alpha_solar = alpha_s;
flux.alpha_IR = alpha_e;
flux.alpha_albedo = alpha_a;
flux.sin_theta = sin_theta;
flux.in_shadow = in_shadow;
flux.Xe = Xe; flux.Xa = Xa;

flux.data_note = data_note;
flux.note = sprintf(['[v22] Solar/IR/Albedo use SEPARATE absorptivities (a_s=%s, a_e=%s, a_a=%s). ' ...
    'Albedo=0 in umbra. Deep space (%.1f K) is a heat SINK, not a source.'], ...
    mat2str(alpha_s), mat2str(alpha_e), mat2str(alpha_a), T_space);
end
