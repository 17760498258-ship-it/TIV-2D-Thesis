function orb = orbit_presets(orbit_name)
% orbit_presets — Orbital environment presets (v21.1)
%
% [v21.1] Removed hardcoded risk conclusions (boley_note, tiv_severity).
% Risk must be computed dynamically from current structural parameters.
% Unknown orbit names now throw error instead of silently returning LEO.
%
% INPUT:  orbit_name — 'LEO','GEO','DRO','SSO','MEO'
% OUTPUT: orb — struct with incident fluxes (NOT absorbed).
%         Absorbed = alpha_xx * incident, computed in radiation module.
%
% FLUX NAMING:
%   .solar_incident   — incident solar flux [W/m²]
%   .earth_IR_incident — incident Earth IR [W/m²]
%   .albedo_incident  — incident Earth albedo [W/m²]
%   (absorbed values computed separately with alpha_s, alpha_e, alpha_a)
%
% REFERENCE:
%   LEO/GEO/DRO: Jiang et al. (2025) Aerospace Science and Technology
%   SSO: standard Sun-synchronous parameters (representative example)
%   MEO: GPS orbit parameters (representative example)

switch lower(orbit_name)
    case {'leo', 'low earth orbit'}
        orb.name             = 'LEO (Low Earth Orbit)';
        orb.altitude_km      = 508;
        orb.period_s         = 5687;
        orb.umbra_s          = 2146;
        orb.penumbra_s       = 9;
        orb.shadow_ratio     = 2146/5687;
        orb.solar_incident   = 964.4;     % Jiang 2025 (not standard 1367)
        orb.earth_IR_incident = 165.2;
        orb.albedo_incident  = 280.7;
        orb.tau_r_equiv      = 9;
        orb.data_source      = 'Jiang et al. (2025) AST, Table 1';
        orb.representative   = true;

    case {'geo', 'geostationary'}
        orb.name             = 'GEO (Geostationary)';
        orb.altitude_km      = 36000;
        orb.period_s         = 86400;
        orb.umbra_s          = 3860;
        orb.penumbra_s       = 150;
        orb.shadow_ratio     = 3860/86400;
        orb.solar_incident   = 964.4;
        orb.earth_IR_incident = 1.0;
        orb.albedo_incident  = 0.5;
        orb.tau_r_equiv      = 150;
        orb.data_source      = 'Jiang et al. (2025) AST, Table 1';
        orb.representative   = true;

    case {'dro', 'distant retrograde orbit'}
        orb.name             = 'DRO (Distant Retrograde Orbit)';
        orb.altitude_km      = 70000;
        orb.period_s         = 1209600;
        orb.umbra_s          = 17280;
        orb.penumbra_s       = 2196;
        orb.shadow_ratio     = 17280/1209600;
        orb.solar_incident   = 964.4;
        orb.earth_IR_incident = 0.01;
        orb.albedo_incident  = 0.01;
        orb.tau_r_equiv      = 2196;
        orb.data_source      = 'Jiang et al. (2025) AST, Table 1';
        orb.representative   = true;

    case {'sso', 'sun-synchronous'}
        orb.name             = 'SSO (Sun-Synchronous Orbit)';
        orb.altitude_km      = 600;
        orb.period_s         = 5800;
        orb.umbra_s          = 2100;
        orb.penumbra_s       = 10;
        orb.shadow_ratio     = 2100/5800;
        orb.solar_incident   = 1367;       % standard solar constant
        orb.earth_IR_incident = 150;
        orb.albedo_incident  = 250;
        orb.tau_r_equiv      = 10;
        orb.data_source      = 'Representative SSO parameters (standard solar constant 1367 W/m²)';
        orb.representative   = true;

    case {'meo', 'medium earth orbit', 'gps'}
        orb.name             = 'MEO (Medium Earth Orbit / GPS)';
        orb.altitude_km      = 20200;
        orb.period_s         = 43200;
        orb.umbra_s          = 4500;
        orb.penumbra_s       = 45;
        orb.shadow_ratio     = 4500/43200;
        orb.solar_incident   = 1367;
        orb.earth_IR_incident = 10;
        orb.albedo_incident  = 5;
        orb.tau_r_equiv      = 45;
        orb.data_source      = 'Representative GPS orbit parameters (standard solar constant 1367 W/m²)';
        orb.representative   = true;

    otherwise
        error('orbit_presets:unknown_orbit', ...
            'Unknown orbit name "%s". Supported: LEO, GEO, DRO, SSO, MEO.', ...
            orbit_name);
end

% Backward-compatible field aliases
orb.solar_flux  = orb.solar_incident;
orb.earth_ir    = orb.earth_IR_incident;
orb.albedo_flux = orb.albedo_incident;
end
