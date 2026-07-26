function audit = validate_tiv_parameters(params)
%VALIDATE_TIV_PARAMETERS Validate units, ranges and internal consistency.
%
% Invalid inputs raise explicit errors; non-fatal consistency concerns are
% retained in audit.warnings for GUI and report display.

requiredPositive = {'l','d','thick','E','rho','c','k','A','dt','t_end','T0'};
for i = 1:numel(requiredPositive)
    name = requiredPositive{i};
    if ~isfield(params,name)
        error('TIV:Input:MissingField', 'Required parameter is missing: %s.', name);
    end
    value = params.(name);
    if ~isscalar(value) || ~isfinite(value) || value <= 0
        error('TIV:Input:NonPositive', '%s must be a finite positive scalar.', name);
    end
end
if ~isfield(params,'ne') || ~isscalar(params.ne) || ~isfinite(params.ne) || ...
        params.ne < 2 || params.ne ~= round(params.ne)
    error('TIV:Input:Mesh', 'ne must be an integer not smaller than 2.');
end
if params.thick >= params.d/2
    error('TIV:Input:Geometry', 'Wall thickness must be smaller than the outer radius.');
end
if ~isfield(params,'nu') || ~isscalar(params.nu) || ~isfinite(params.nu) || ...
        params.nu <= -1 || params.nu >= 0.5
    error('TIV:Input:Poisson', 'Isotropic Poisson ratio must satisfy -1 < nu < 0.5.');
end
if ~isfield(params,'alpha') || ~isscalar(params.alpha) || ~isfinite(params.alpha)
    error('TIV:Input:CTE', 'Thermal expansion coefficient alpha must be finite.');
end
if ~isfield(params,'mu') || ~isscalar(params.mu) || ~isfinite(params.mu) || ...
        params.mu < 0 || params.mu >= 1
    error('TIV:Input:DampingRatio', 'Damping ratio mu must satisfy 0 <= mu < 1.');
end
if any(~isfinite([params.Mtip,params.Jtip,params.g])) || ...
        any([params.Mtip,params.Jtip,params.g] < 0)
    error('TIV:Input:Nonnegative', 'Mtip, Jtip and g must be finite and nonnegative.');
end

unitFields = {'epsilon','solar_absorptivity','alpha_solar','alpha_albedo','epsilon_IR'};
for i = 1:numel(unitFields)
    name = unitFields{i};
    if isfield(params,name)
        value = params.(name);
        if ~isscalar(value) || ~isfinite(value) || value < 0 || value > 1
            error('TIV:Input:UnitInterval', '%s must lie in [0,1].', name);
        end
    end
end
if params.heat_flux_max < 0 || params.heat_flux_rise_time < 0 || ...
        params.heat_flux_start_time < 0
    error('TIV:Input:HeatFlux', 'Heat flux, rise time and start time must be nonnegative.');
end
if params.shadow_ratio < 0 || params.shadow_ratio > 1 || params.orbit_period <= 0
    error('TIV:Input:Orbit', 'shadow_ratio must be in [0,1] and orbit_period must be positive.');
end
if numel(params.vsun) ~= 3 || any(~isfinite(params.vsun)) || ...
        abs(norm(params.vsun)-1) > 1e-10
    error('TIV:Input:SunVector', 'vsun must be a finite unit 3-vector.');
end
if numel(params.gravity_direction) ~= 3 || ...
        any(~isfinite(params.gravity_direction)) || ...
        abs(norm(params.gravity_direction)-1) > 1e-10
    error('TIV:Input:GravityVector', 'gravity_direction must be a finite unit 3-vector.');
end

warnings = {};
areaExact = pi/4*(params.d^2-(params.d-2*params.thick)^2);
areaRelErr = abs(params.A-areaExact)/areaExact;
if areaRelErr > 0.01
    warnings{end+1,1} = sprintf( ...
        'Area differs from exact annulus by %.3f%%; supplied A was retained.',100*areaRelErr); %#ok<AGROW>
end
gIso = params.E/(2*(1+params.nu));
gRelErr = abs(params.G-gIso)/max(abs(gIso),realmin);
if gRelErr > 0.01
    warnings{end+1,1} = sprintf( ...
        'G differs from E/[2(1+nu)] by %.3f%% under the isotropic assumption.',100*gRelErr); %#ok<AGROW>
end
if params.T0 < 50
    warnings{end+1,1} = ...
        'T0 is below 50 K; temperature-dependent properties and radiation linearization require dedicated validation.'; %#ok<AGROW>
end

audit = struct();
audit.valid = true;
audit.warnings = warnings;
audit.area_exact_m2 = areaExact;
audit.area_relative_error = areaRelErr;
audit.G_isotropic_Pa = gIso;
audit.G_relative_error = gRelErr;
audit.units = tiv_units_schema();
audit.timestamp = char(datetime('now','Format','yyyy-MM-dd HH:mm:ss Z'));
end
