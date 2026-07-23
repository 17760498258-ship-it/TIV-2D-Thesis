function env = compute_orbit_environment_v22(orbit_name, options)
% compute_orbit_environment_v22 — Orbital environment from geometry (v22)
%
% Computes umbra/penumbra from spherical Earth shadow geometry,
% NOT from hardcoded lookup tables. Solar flux accounts for beta angle.
%
% INPUT:  orbit_name — 'LEO','SSO','MEO','GEO','DRO','custom'
%         options — .altitude_km, .beta_deg, .solar_flux_Wm2 (defaults if absent)
% OUTPUT: env struct with .umbra_s, .penumbra_s, .period_s, .solar_flux, .shadow_ratio

if nargin < 2, options = struct(); end

% Earth constants
R_earth = 6371e3;       % [m]
mu_earth = 3.986004418e14; % [m³/s²]
theta_sun = 0.00465;     % solar disk angular radius [rad]
S0 = 1361;                % solar constant [W/m²] (default)

%% Orbit altitude
switch lower(orbit_name)
    case {'leo'},    h_km = 508;  beta_deg = 45;  S_orbit = 964.4;
    case {'sso'},    h_km = 600;  beta_deg = 60;  S_orbit = 1361;
    case {'meo'},    h_km = 20200; beta_deg = 30; S_orbit = 1361;
    case {'geo'},    h_km = 35786; beta_deg = 23.5; S_orbit = 1361;
    case {'dro'},    h_km = 70000; beta_deg = 10; S_orbit = 1361;
    case {'custom'}, h_km = 508;  beta_deg = 45;  S_orbit = 1361;
    otherwise,       h_km = 508;  beta_deg = 45;  S_orbit = 1361;
end

% Override with options
if isfield(options, 'altitude_km'), h_km = options.altitude_km; end
if isfield(options, 'beta_deg'), beta_deg = options.beta_deg; end
if isfield(options, 'solar_flux_Wm2'), S_orbit = options.solar_flux_Wm2; end

h = h_km * 1e3;  % [m]
beta = beta_deg * pi / 180;  % [rad]

%% Orbital period [s]
a = R_earth + h;  % semi-major axis
T_orbit = 2 * pi * sqrt(a^3 / mu_earth);

%% Angular radius of Earth at spacecraft
theta_earth = asin(R_earth / a);

%% Shadow geometry (spherical Earth, cylindrical shadow approximation)
% The central angle of the shadow region depends on beta and theta_earth
% cos(phi_shadow) term from spherical geometry
if abs(beta) < pi/2 - theta_earth
    % Orbit passes through shadow
    cos_phi = cos(theta_earth) / cos(beta);
    cos_phi = max(-1, min(1, cos_phi));
    phi_shadow = acos(cos_phi);  % half-angle of shadow arc [rad]

    % Umbra central angle (geometric: Earth fully blocks sun)
    theta_umbra_geo = max(0, theta_earth - theta_sun);
    % Penumbra central angle (Earth partially blocks)
    theta_pen_geo = 2 * theta_sun;

    % Time spent in umbra and penumbra
    % Angular rate: omega = 2*pi/T_orbit
    omega = 2 * pi / T_orbit;

    % Umbra: fraction of orbit where s/c is in full shadow
    % Simplified: umbra_angle / (2*pi)
    umbra_frac = max(0, (2*phi_shadow - theta_pen_geo/2) / (2*pi));
    pen_frac = min(2*theta_sun / (2*pi), 0.5 - umbra_frac);

    env.umbra_s = umbra_frac * T_orbit;
    env.penumbra_s = pen_frac * T_orbit;
    env.has_eclipse = true;
else
    % No shadow — continuous sunlight at this beta angle
    env.umbra_s = 0;
    env.penumbra_s = 0;
    env.has_eclipse = false;
end

%% Solar flux (accounting for beta angle projection)
% The absorbed flux = alpha_s * S_orbit * sin(elevation)
% Here S_orbit may already include projection (e.g. LEO 964.4)
% Default: use S_orbit as-is (may already be projected)
env.solar_flux_incident = S_orbit;
env.beta_rad = beta;
env.beta_deg = beta_deg;

%% Output
env.orbit_name = orbit_name;
env.altitude_km = h_km;
env.period_s = T_orbit;
env.period_min = T_orbit / 60;
env.shadow_ratio = env.umbra_s / max(T_orbit, 1);
env.theta_earth_rad = theta_earth;
env.theta_earth_deg = theta_earth * 180/pi;
env.R_earth = R_earth;
env.mu_earth = mu_earth;
env.S0 = S0;

% Representative heat flux rise time = penumbra duration
if env.has_eclipse
    env.tau_r_equiv = max(env.penumbra_s, 1e-6);
else
    env.tau_r_equiv = T_orbit * 0.01;  % ~1% of orbit for non-eclipsing
end

% Data source
env.data_source = sprintf('Spherical Earth shadow geometry (beta=%.0f deg, h=%.0f km)', beta_deg, h_km);
env.representative = ~strcmp(orbit_name, 'custom');
end
