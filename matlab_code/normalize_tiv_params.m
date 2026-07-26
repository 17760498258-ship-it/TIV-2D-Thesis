function [params, metadata] = normalize_tiv_params(params)
%NORMALIZE_TIV_PARAMS Backward-compatible normalization of TIV parameters.
%
% This function only fills documented legacy defaults or derivable values.
% It does not replace user-supplied physical properties with invented data.
% All defaults and normalized vectors are recorded in METADATA.

if ~isstruct(params) || ~isscalar(params)
    error('TIV:Input:ParamsType', 'params must be a scalar struct.');
end

metadata = struct('aliases',{{}},'defaults',{{}},'normalized_vectors',{{}});
aliases = {
    'length','l';
    'diameter','d';
    'wall_thickness','thick';
    'n_elements','ne';
    'tip_mass','Mtip';
    'tip_inertia','Jtip';
    'youngs_modulus','E';
    'density','rho';
    'poisson_ratio','nu';
    'damping_ratio','mu';
    'specific_heat','c';
    'thermal_conductivity','k';
    'thermal_expansion','alpha';
    'emissivity','epsilon'};
for i = 1:size(aliases,1)
    oldName = aliases{i,1};
    newName = aliases{i,2};
    if ~isfield(params,newName) && isfield(params,oldName)
        params.(newName) = params.(oldName);
        metadata.aliases{end+1,1} = sprintf('%s -> %s',oldName,newName); %#ok<AGROW>
    end
end

defaults = {
    'Mtip',0;
    'Jtip',0;
    'mu',0.02;
    'is_coupled',true;
    'include_gravity',false;
    'g',9.80665;
    'gravity_direction',[0;-1;0];
    'analysis_type','热致振动分析';
    'heat_flux_mode','linear';
    'heat_flux_max',1372;
    'heat_flux_rise_time',100;
    'heat_flux_start_time',0;
    'heat_flux_cyclic',false;
    'orbit_period',5400;
    'shadow_ratio',0.35;
    'orbit_preset','manual';
    'flux_semantics','applied_boundary_flux';
    'solar_absorptivity',0.5;
    'material_name','User';
    'use_temp_dependent',false;
    'use_adaptive_dt',false;
    'cross_section_type','closed'};
for i = 1:size(defaults,1)
    name = defaults{i,1};
    if ~isfield(params,name) || isempty(params.(name))
        params.(name) = defaults{i,2};
        metadata.defaults{end+1,1} = name; %#ok<AGROW>
    end
end

if ~isfield(params,'A') && all(isfield(params,{'d','thick'}))
    params.A = pi/4*(params.d^2-(params.d-2*params.thick)^2);
    metadata.defaults{end+1,1} = 'A (derived exact annulus)'; %#ok<AGROW>
end
if ~isfield(params,'G') && all(isfield(params,{'E','nu'}))
    params.G = params.E/(2*(1+params.nu));
    metadata.defaults{end+1,1} = 'G (derived isotropic relation)'; %#ok<AGROW>
end
if ~isfield(params,'alpha_solar')
    params.alpha_solar = params.solar_absorptivity;
end
if ~isfield(params,'absorptivity')
    params.absorptivity = params.solar_absorptivity;
end
if ~isfield(params,'alpha_albedo')
    params.alpha_albedo = params.solar_absorptivity;
end
if ~isfield(params,'epsilon_IR')
    params.epsilon_IR = params.epsilon;
end

if isfield(params,'vsun')
    [params.vsun, changed] = localNormalizeVector(params.vsun, 'vsun');
    if changed
        metadata.normalized_vectors{end+1,1} = 'vsun'; %#ok<AGROW>
    end
end
if isfield(params,'gravity_direction')
    [params.gravity_direction, changed] = ...
        localNormalizeVector(params.gravity_direction, 'gravity_direction');
    if changed
        metadata.normalized_vectors{end+1,1} = 'gravity_direction'; %#ok<AGROW>
    end
end
end

function [v, changed] = localNormalizeVector(v, name)
v = double(v(:));
if numel(v) ~= 3 || any(~isfinite(v)) || ~isreal(v)
    error('TIV:Input:Vector3', '%s must contain exactly three finite real values.', name);
end
nrm = norm(v);
if nrm <= eps
    error('TIV:Input:ZeroVector', '%s cannot be a zero vector.', name);
end
changed = abs(nrm-1) > 1e-12;
v = v/nrm;
end
