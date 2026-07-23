function flux = build_radiation_history_v22(params, t, model, options)
% build_radiation_history_v22 — Multi-source radiation history (v22)
%
% Separates solar direct, Earth IR, and albedo as distinct absorbed fluxes.
% Implemented per Jiang et al. (2025) methodology with separate absorptivities.
%
% COMPONENTS (all W/m² absorbed):
%   Qs = alpha_solar * S * cos(theta_s) * f_shadow(t)
%   Qe = alpha_IR    * E_earth * Xe              (always present)
%   Qa = alpha_albedo* a * S * Xa * f_sunlit(t)   (zero in umbra)
%
%   Q_rad_out = epsilon * sigma * (T^4 - T_space^4)  (cooling to deep space)
%
% HEAT FLUX MODES per Bicer et al. (2022):
%   step        — instantaneous
%   linear      — ramp over tau_r
%   sinusoidal  — quarter-sine transition
%   exponential — 1-exp(-t/tauC)
%
% INPUT:
%   params  — standard parameter struct
%   t       — time vector [s] (Nt x 1)
%   model   — (optional) structural model for view factors
%   options — (optional) .alpha_solar, .alpha_IR, .alpha_albedo, .sin_theta
%
% OUTPUT:
%   flux — struct with incident and absorbed components per time step

if nargin < 3, model = []; end
if nargin < 4, options = struct(); end

t = t(:)'; Nt = length(t);
flux = struct();

%% Absorptivities
alpha_s = 0.5; alpha_e = 0.5; alpha_a = 0.5;
sin_theta_val = 0.866;
if isfield(options, 'alpha_solar'),  alpha_s = options.alpha_solar; end
if isfield(options, 'alpha_IR'),     alpha_e = options.alpha_IR; end
if isfield(options, 'alpha_albedo'), alpha_a = options.alpha_albedo; end
if isfield(options, 'sin_theta'),    sin_theta_val = options.sin_theta; end
if isfield(params, 'alpha_solar'),   alpha_s = params.alpha_solar; end
if isfield(params, 'alpha_IR'),      alpha_e = params.alpha_IR; end
if isfield(params, 'alpha_albedo'),  alpha_a = params.alpha_albedo; end
if isfield(params, 'vsun')
    ex = [1;0;0]; vsun = params.vsun(:)/norm(params.vsun(:));
    sin_theta_val = max(sin(acos(min(max(dot(ex,vsun),-1),1))), 0.01);
end

%% Orbital parameters
if ~strcmp(params.orbit_preset, 'manual')
    orb = orbit_presets(params.orbit_preset);
    S_solar = orb.solar_incident;
    E_ir    = orb.earth_IR_incident;
    A_alb   = orb.albedo_incident;
    T_orbit = orb.period_s;
    t_umbra = orb.umbra_s;
    t_pen   = orb.penumbra_s;
    % View factors (altitude-dependent, reference values per Jiang 2025)
    if contains(params.orbit_preset, 'LEO') || contains(params.orbit_preset, 'SSO')
        Xe = 0.8; Xa = 0.3;
    elseif contains(params.orbit_preset, 'MEO')
        Xe = 0.3; Xa = 0.1;
    elseif contains(params.orbit_preset, 'GEO')
        Xe = 0.02; Xa = 0.01;
    else
        Xe = 0.0; Xa = 0.0;
    end
    use_orbit = true;
else
    S_solar = params.heat_flux_max;
    E_ir = 0; A_alb = 0;
    T_orbit = params.orbit_period;
    t_umbra = params.shadow_ratio * T_orbit;
    t_pen   = params.penumbra_s;
    Xe = 0; Xa = 0;
    use_orbit = false;
end

%% Heat flux mode and rise time
mode = params.heat_flux_mode;
tau_r = max(params.heat_flux_rise_time, 1e-6);
t_start = params.heat_flux_start_time;
is_cyclic = params.heat_flux_cyclic;
if strcmp(mode, 'step') || strcmp(mode, 'constant')
    tau_r = 1e-6;  % effectively instantaneous
end

%% Compute temporal profile
frac = zeros(1, Nt);  % fraction of max solar flux [0, 1]
shadow_flag = false(1, Nt);
penumbra_flag = false(1, Nt);

for i = 1:Nt
    ti = t(i);

    if use_orbit && is_cyclic
        phase = mod(ti, T_orbit);
        if phase < t_pen
            frac(i) = 1.0 - phase/t_pen;
            penumbra_flag(i) = true;
        elseif phase < t_pen + t_umbra
            frac(i) = 0;
            shadow_flag(i) = true;
        elseif phase < 2*t_pen + t_umbra
            frac(i) = (phase - t_pen - t_umbra)/t_pen;
            penumbra_flag(i) = true;
        else
            frac(i) = 1.0;
        end
    else
        % Non-cyclic: single heat flux event
        t_rel = max(0, ti - t_start);
        switch lower(mode)
            case {'step', 'constant'}
                frac(i) = double(t_rel >= 0);
            case {'linear', 'ramp'}
                frac(i) = min(1.0, t_rel / tau_r);
            case 'sinusoidal'
                frac(i) = min(1.0, sin(pi/2 * t_rel / tau_r));
            case 'exponential'
                tauC = -tau_r / log(1 - 0.982);
                frac(i) = min(1.0, 1 - exp(-t_rel/tauC));
            otherwise
                frac(i) = double(t_rel >= 0);
        end
    end
end

%% Absorbed fluxes
flux.Qs = alpha_s * S_solar * sin_theta_val * frac(:);   % absorbed solar
flux.Qe = alpha_e * E_ir * Xe * ones(Nt,1);              % absorbed Earth IR
flux.Qa = alpha_a * A_alb * Xa * frac(:);                % absorbed albedo
flux.Qa(shadow_flag) = 0;                                 % zero in umbra

flux.Q_incident_solar  = S_solar * sin_theta_val * frac(:);
flux.Q_incident_IR     = E_ir * Xe * ones(Nt,1);
flux.Q_incident_albedo = A_alb * Xa * frac(:);
flux.Q_incident_albedo(shadow_flag) = 0;

flux.Q_total_absorbed  = flux.Qs + flux.Qe + flux.Qa;
flux.Q_total_incident  = flux.Q_incident_solar + flux.Q_incident_IR + flux.Q_incident_albedo;

flux.in_shadow    = shadow_flag(:);
flux.in_penumbra  = penumbra_flag(:);
flux.alpha_solar  = alpha_s;
flux.alpha_IR     = alpha_e;
flux.alpha_albedo = alpha_a;
flux.sin_theta    = sin_theta_val;

% Deep space cooling reference
flux.T_space = 2.7;
flux.sigma_SB = 5.67e-8;
flux.epsilon  = params.epsilon;

%% Statistics
flux.mean_solar = mean(flux.Qs);
flux.mean_IR    = mean(flux.Qe);
flux.mean_albedo = mean(flux.Qa);
flux.max_total  = max(flux.Q_total_absorbed);
flux.solar_fraction = mean(flux.Qs) / max(mean(flux.Q_total_absorbed), 1e-6);

flux.method = 'Jiang et al. (2025) three-source methodology with Bicer et al. (2022) temporal modes';
flux.note = sprintf(['Solar IR and albedo use SEPARATE absorptivities (alpha_s=%.2f, alpha_e=%.2f, alpha_a=%.2f). ' ...
    'Albedo=0 in umbra. View factors Xe=%.2f Xa=%.2f are reference values (vary with altitude/attitude).'], ...
    alpha_s, alpha_e, alpha_a, Xe, Xa);
end
