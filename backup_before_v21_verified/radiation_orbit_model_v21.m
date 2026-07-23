function rad = radiation_orbit_model_v21(params, t, options)
% radiation_orbit_model_v21 — Multi-source radiation model (v21)
%
% [v21] Separates solar direct, Earth IR, and albedo radiation components.
% Supports orbital position-dependent view factors Xe, Xa.
%
% RADIATION SOURCES (Jiang et al. 2025):
%   Qs = α_s · S · cos(θ_s)     — absorbed solar direct
%   Qe = α_e · E_earth · Xe     — absorbed Earth infrared
%   Qa = α_a · a · S · Xa        — absorbed Earth albedo
%   Q_total = Qs + Qe + Qa       — total absorbed
%
%   ALBEDO = 0 inside Earth shadow (Xa = 0 in umbra).
%
% ORBITAL PARAMETERS (from orbit_presets via Jiang et al. 2025):
%   LEO: h=508km,  T=5687s,  umbra=2146s, penumbra=9s
%        S=964.4 W/m², E_earth=165.2, a·S=280.7
%   GEO: h=36000km, T=86400s, umbra=3860s, penumbra=150s
%        S=964.4, E_earth=1.0, a·S=0.5
%   DRO: h=70000km, T=1209600s, umbra=17280s, penumbra=2196s
%        S=964.4, E_earth=0.01, a·S=0.01
%
% NOTE: The values 165.2 and 280.7 W/m² are LEO-specific.
% They vary with altitude and orbital position. This function
% marks them as reference values for the specified orbit.
%
% INPUT:
%   params  — standard parameter struct (must have .orbit_preset)
%   t       — time vector [s] (Nt × 1 or 1 × Nt)
%   options — (optional):
%     .alpha_solar  — solar absorptivity (default: 0.5)
%     .alpha_IR     — Earth IR absorptivity (default: 0.5)
%     .alpha_albedo — albedo absorptivity (default: 0.5)
%     .sin_theta    — sin(solar incidence angle) (default: 0.866)
%
% OUTPUT:
%   rad — struct:
%     .Qs        — absorbed solar [W/m²] (Nt × 1)
%     .Qe        — absorbed Earth IR [W/m²] (Nt × 1)
%     .Qa        — absorbed albedo [W/m²] (Nt × 1)
%     .Q_total   — total absorbed [W/m²] (Nt × 1)
%     .Q_incident— total incident (before absorption) [W/m²] (Nt × 1)
%     .in_shadow — logical, true in umbra (Nt × 1)
%     .in_penumbra— logical, true in penumbra (Nt × 1)
%     .orbit_info — orbit parameters from orbit_presets
%     .solar_frac — fraction from solar (Nt × 1)
%     .source_labels — cell array of source names

if nargin < 3, options = struct(); end

%% ── Options ──────────────────────────────────────────────────────────
alpha_s  = 0.5;
alpha_e  = 0.5;
alpha_a  = 0.5;
sin_theta_val = 0.866;

if isfield(options, 'alpha_solar'),  alpha_s = options.alpha_solar; end
if isfield(options, 'alpha_IR'),     alpha_e = options.alpha_IR; end
if isfield(options, 'alpha_albedo'), alpha_a = options.alpha_albedo; end
if isfield(options, 'sin_theta'),    sin_theta_val = options.sin_theta; end

% Solar incidence angle from params
if isfield(params, 'vsun')
    ex = [1; 0; 0];
    vsun = params.vsun(:) / norm(params.vsun(:));
    sin_theta_val = max(sin(acos(min(max(dot(ex, vsun), -1), 1))), 0.01);
end

%% ── Orbit data ───────────────────────────────────────────────────────
orbit_name = 'manual';
if isfield(params, 'orbit_preset'), orbit_name = params.orbit_preset; end

if strcmpi(orbit_name, 'manual')
    % Use manual cyclic parameters
    T_orbit = params.orbit_period;
    t_umbra = params.shadow_ratio * T_orbit;
    t_pen   = params.penumbra_s;
    S_solar = params.heat_flux_max;
    E_ir    = 0;
    A_albedo = 0;
    orbit_source = 'manual parameters';
else
    orb = orbit_presets(orbit_name);
    T_orbit = orb.period_s;
    t_umbra = orb.umbra_s;
    t_pen   = orb.penumbra_s;
    S_solar = orb.solar_flux;
    if isfield(orb, 'earth_ir'), E_ir = orb.earth_ir; else, E_ir = 0; end
    if isfield(orb, 'albedo_flux'), A_albedo = orb.albedo_flux; else, A_albedo = 0; end
    orbit_source = sprintf('%s (Jiang et al. 2025)', orb.name);
end

% ── View factors [v21] — marked as REFERENCE VALUES ───────────────────
% Xe (Earth IR view factor) and Xa (albedo view factor) vary with
% altitude, attitude, and orbital position. The values below are
% reference estimates for circular orbits.
if contains(orbit_name, 'LEO') || strcmpi(orbit_name, 'SSO')
    Xe = 0.8;   % Earth occupies ~40% of sky at LEO
    Xa = 0.3;   % sunlit Earth fraction visible
elseif contains(orbit_name, 'MEO')
    Xe = 0.3;
    Xa = 0.1;
elseif contains(orbit_name, 'GEO')
    Xe = 0.02;
    Xa = 0.01;
else  % DRO, manual, etc.
    Xe = 0.0;
    Xa = 0.0;
end

t = t(:)';  % ensure row vector
Nt = length(t);

%% ── Compute shadow state at each time ─────────────────────────────────
% Phase in orbit: 0 = start of umbra
Qs   = zeros(1, Nt);
Qe   = zeros(1, Nt);
Qa   = zeros(1, Nt);
in_shadow    = false(1, Nt);
in_penumbra  = false(1, Nt);

for i = 1:Nt
    % Position in orbit cycle
    phase = mod(t(i), T_orbit);

    % Determine illumination state
    if phase < t_pen
        % Penumbra (entering shadow): solar flux ramps down linearly
        frac_solar = 1.0 - phase / t_pen;  % 1→0 over penumbra
        in_penumbra(i) = true;
    elseif phase < t_pen + t_umbra
        % Umbra: complete darkness
        frac_solar = 0.0;
        in_shadow(i) = true;
    elseif phase < 2*t_pen + t_umbra
        % Penumbra (exiting shadow): solar flux ramps up
        frac_solar = (phase - t_pen - t_umbra) / t_pen;  % 0→1
        in_penumbra(i) = true;
    else
        % Full sunlight
        frac_solar = 1.0;
    end

    % ── Absorbed fluxes ────────────────────────────────────────────────
    % Solar: zero in umbra, ramped in penumbra
    Qs(i) = alpha_s * S_solar * sin_theta_val * frac_solar;

    % Earth IR: always present (Earth always emits), modulated by view factor
    % [v21] Xe is altitude-dependent (reference value, see orbit_source)
    Qe(i) = alpha_e * E_ir * Xe;

    % Albedo: only when in sunlight AND Earth is sunlit-side
    % [v21] Xa=0 in umbra (no sunlight reaches Earth surface below spacecraft)
    if in_shadow(i)
        Qa(i) = 0;
    else
        Qa(i) = alpha_a * A_albedo * Xa * frac_solar;
    end
end

%% ── Derived quantities ────────────────────────────────────────────────
Q_total    = Qs + Qe + Qa;
Q_incident = Qs/alpha_s + Qe/alpha_e + Qa/alpha_a;  % before absorption
solar_frac = Qs ./ max(Q_total, 1e-6);

%% ── Output assembly ──────────────────────────────────────────────────
rad.Qs         = Qs(:);
rad.Qe         = Qe(:);
rad.Qa         = Qa(:);
rad.Q_total    = Q_total(:);
rad.Q_incident = Q_incident(:);
rad.in_shadow  = in_shadow(:);
rad.in_penumbra = in_penumbra(:);
rad.solar_frac = solar_frac(:);
rad.orbit_info = struct('name', orbit_name, 'T_orbit', T_orbit, ...
    't_umbra', t_umbra, 't_pen', t_pen, 'S_solar', S_solar, ...
    'E_ir', E_ir, 'A_albedo', A_albedo, 'Xe', Xe, 'Xa', Xa, ...
    'source', orbit_source);
rad.alpha_solar  = alpha_s;
rad.alpha_IR     = alpha_e;
rad.alpha_albedo = alpha_a;
rad.sin_theta    = sin_theta_val;
rad.source_labels = {'Solar direct (absorbed)', 'Earth IR (absorbed)', ...
    'Albedo (absorbed)', 'Total absorbed'};
rad.note = sprintf(['[v21] Earth IR (%.1f W/m²) and albedo (%.1f W/m²) are ', ...
    'REFERENCE VALUES for %s orbit. Xe=%.2f, Xa=%.2f. ', ...
    'These vary with altitude, attitude, and orbital position.'], ...
    E_ir, A_albedo, orbit_name, Xe, Xa);
end
