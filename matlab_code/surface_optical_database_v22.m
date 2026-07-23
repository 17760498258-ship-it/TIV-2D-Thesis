function surf = surface_optical_database_v22(surface_name)
% surface_optical_database_v22 — Surface optical properties (v22)
% Separated from bulk properties. Coatings dramatically change alpha/epsilon.
%
% REFERENCE:
%   Gilmore DG (2002). Spacecraft Thermal Control Handbook.
%   Fan et al. (2020) — 304SS bare tube, epsilon≈0.13
%   Jiang et al. (2025) — default alpha_s=0.5
%
% INPUT:  surface_name — 'bare_304SS','bare_BeCu','bare_Al','bare_CFRP',
%                        'white_paint','black_paint','kapton','OSR','custom'
% OUTPUT: surf struct: .alpha_solar, .alpha_IR, .alpha_albedo, .epsilon_IR,
%                       .coating_name, .valid_T_range, .source

switch lower(surface_name)
    case {'bare_304ss', 'bare stainless'}
        surf.alpha_solar  = 0.50;   % bare metal, typical
        surf.alpha_IR     = 0.50;
        surf.alpha_albedo = 0.50;
        surf.epsilon_IR   = 0.13;   % Fan et al. (2020)
        surf.coating_name = 'Bare 304SS';
        surf.valid_T_range = [100, 600];
        surf.source = 'Fan et al. (2020); Gilmore (2002)';

    case {'bare_becu', 'bare beryllium copper'}
        surf.alpha_solar  = 0.50;
        surf.alpha_IR     = 0.50;
        surf.alpha_albedo = 0.50;
        surf.epsilon_IR   = 0.13;
        surf.coating_name = 'Bare Be-Cu';
        surf.valid_T_range = [100, 500];
        surf.source = 'Estimated (similar to bare metals)';

    case {'bare_al', 'bare aluminum', 'bare al-6061'}
        surf.alpha_solar  = 0.40;
        surf.alpha_IR     = 0.40;
        surf.alpha_albedo = 0.40;
        surf.epsilon_IR   = 0.09;   % bare aluminum
        surf.coating_name = 'Bare Al-6061';
        surf.valid_T_range = [100, 500];
        surf.source = 'Gilmore (2002)';

    case {'bare_cfrp', 'bare carbon fiber'}
        surf.alpha_solar  = 0.85;   % dark surface
        surf.alpha_IR     = 0.85;
        surf.alpha_albedo = 0.85;
        surf.epsilon_IR   = 0.80;   % high emissivity
        surf.coating_name = 'Bare CFRP (dark)';
        surf.valid_T_range = [100, 450];
        surf.source = 'Estimated for carbon composite';

    case {'white_paint', 'white coating', 'z93'}
        surf.alpha_solar  = 0.17;   % low solar absorptivity
        surf.alpha_IR     = 0.17;
        surf.alpha_albedo = 0.17;
        surf.epsilon_IR   = 0.92;   % high IR emissivity
        surf.coating_name = 'White thermal paint (Z93-type)';
        surf.valid_T_range = [100, 500];
        surf.source = 'Gilmore (2002) — white thermal control coating';

    case {'black_paint', 'black coating'}
        surf.alpha_solar  = 0.95;
        surf.alpha_IR     = 0.95;
        surf.alpha_albedo = 0.95;
        surf.epsilon_IR   = 0.88;
        surf.coating_name = 'Black thermal paint';
        surf.valid_T_range = [100, 500];
        surf.source = 'Gilmore (2002)';

    case {'kapton', 'polyimide'}
        surf.alpha_solar  = 0.40;
        surf.alpha_IR     = 0.60;
        surf.alpha_albedo = 0.40;
        surf.epsilon_IR   = 0.75;
        surf.coating_name = 'Kapton (polyimide film)';
        surf.valid_T_range = [100, 500];
        surf.source = 'Gilmore (2002)';

    case {'osr', 'optical solar reflector'}
        surf.alpha_solar  = 0.07;   % very low
        surf.alpha_IR     = 0.07;
        surf.alpha_albedo = 0.07;
        surf.epsilon_IR   = 0.80;
        surf.coating_name = 'OSR (Optical Solar Reflector)';
        surf.valid_T_range = [100, 400];
        surf.source = 'Gilmore (2002)';

    case {'custom', 'user'}
        surf.alpha_solar  = 0.50;
        surf.alpha_IR     = 0.50;
        surf.alpha_albedo = 0.50;
        surf.epsilon_IR   = 0.13;
        surf.coating_name = 'Custom (user-defined)';
        surf.valid_T_range = [100, 600];
        surf.source = 'User-defined — not validated';

    otherwise
        warning('surface_optical_database_v22: unknown surface "%s". Using custom defaults.', surface_name);
        surf = surface_optical_database_v22('custom');
        return;
end

surf.name = surface_name;
surf.alpha_ratio = surf.alpha_solar / max(surf.epsilon_IR, 1e-6);
surf.note = sprintf(['alpha_s/epsilon = %.2f. %.1f < 1 = cool bias; > 1 = hot bias. ' ...
    'Absorptivities for solar/IR/albedo are SEPARATE parameters.'], surf.alpha_ratio);
end
