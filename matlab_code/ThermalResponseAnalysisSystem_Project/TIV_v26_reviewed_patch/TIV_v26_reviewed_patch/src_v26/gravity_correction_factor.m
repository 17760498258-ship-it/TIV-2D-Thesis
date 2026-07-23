function gcf = gravity_correction_factor(params, modeName)
%GRAVITY_CORRECTION_FACTOR Compatibility interface for legacy GUI controls.
% This function does not invent support-condition multipliers. Only the
% current planar prestress screening modes are evaluated. Unsupported
% horizontal/suspension cases return NaN and an explicit status.
if nargin < 2 || isempty(modeName)
    modeName = 'orbit';
end
modal = tiv_call_modal_v26(params);
r = compute_gravity_correction_v26(params, modal);
key = lower(strtrim(char(modeName)));
switch key
    case {'orbit','microgravity','on-orbit'}
        idx = 1;
    case {'vertical','vertical_tension','hanging','tension'}
        idx = 2;
    case {'vertical_compression','compression'}
        idx = 3;
    case {'horizontal','horizontal_cantilever'}
        idx = 4;
    case {'suspended','suspension'}
        idx = 5;
    otherwise
        error('TIV:v26:GravityMode','Unknown gravity configuration: %s',modeName);
end
gcf = struct();
gcf.mode = key;
gcf.f_ground_est = r.f_ground(idx);
gcf.f_orbit_est = r.f_orbit(idx);
gcf.f_correction_ratio = r.Cf_go(idx);
gcf.f_ground_over_orbit = r.Cf_og(idx);
gcf.valid = r.valid(idx);
gcf.status = r.stability_status{idx};
gcf.analysis_level = r.analysis_level;
end
