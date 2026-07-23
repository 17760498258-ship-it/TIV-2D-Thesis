function [params, report] = validate_and_normalize_params_v22(params)
% validate_and_normalize_params_v22 — Complete parameter validation (v22)
% Ensures all fields exist with SI units. Computes section properties.
%
% Returns params with all missing fields set to defaults and report.warnings.

report = struct('valid', true, 'warnings', {{}}, 'errors', {{}}, ...
    'missing_fields', {{}}, 'unit_notes', {{}});

%% Required fields with SI units and defaults
required = {
    'l',    5.91,       'm',        'Beam length';
    'd',    0.02184,    'm',        'Outer diameter';
    'thick',0.000235,   'm',        'Wall thickness';
    'ne',   10,         '-',        'Number of elements';
    'Mtip', 5,          'kg',       'Tip mass';
    'Jtip', 200,        'kg.m2',    'Tip rotary inertia';
    'E',    193e9,      'Pa',       'Young modulus';
    'rho',  7010,       'kg/m3',    'Density';
    'nu',   0.3,        '-',        'Poisson ratio';
    'mu',   0.02,       '-',        'Modal damping ratio';
    'c',    502,        'J/(kg.K)', 'Specific heat';
    'k',    16.61,      'W/(m.K)',  'Thermal conductivity';
    'alpha',1.613e-5,   '/K',       'CTE';
    'epsilon',0.13,     '-',        'Emissivity';
    'T0',   173,        'K',        'Initial temperature';
    'heat_flux_max',      1372,   'W/m2',     'Max heat flux';
    'heat_flux_mode',     'constant','-',     'constant|linear|sinusoidal|exponential';
    'heat_flux_rise_time',100,    's',        'Rise time';
    'heat_flux_start_time',0,     's',        'Start time';
    'heat_flux_cyclic',   false,  '-',        'Cyclic';
    'orbit_period',       5400,   's',        'Orbit period';
    'shadow_ratio',       0.35,   '-',        'Shadow fraction';
    'orbit_preset',       'manual','-',       'LEO|GEO|DRO|SSO|MEO|manual';
    'vsun',               [-1;0;sqrt(3)],'-','Sun vector';
    'include_gravity',    false,  '-',        'Gravity flag';
    'g',                  9.81,   'm/s2',     'Gravity accel';
    'gravity_direction',  [0;-1;0],'-',       'Gravity dir';
    'gravity_mode',       'orbit','-',        'orbit|horizontal|vertical|suspended';
    'is_coupled',         true,   '-',        'Coupling flag';
    'dt',                 0.1,    's',        'Time step';
    't_end',              1000,   's',        'End time';
    'use_adaptive_dt',    false,  '-',        'Adaptive dt';
    'material_name',      'User', '-',        'Material id';
    'use_temp_dependent', false,  '-',        'Temp-dependent';
    'use_hub_coupling',   false,  '-',        'Hub coupling';
    'I_hub',              0,      'kg.m2',   'Hub inertia';
    'k_sada',             Inf,    'N.m/rad', 'SADA stiffness';
    'strict_validation',  false,  '-',        'Strict mode';
    'penumbra_s',         10,     's',        'Penumbra duration';
    'alpha_solar',        0.5,    '-',        'Solar absorptivity';
    'alpha_IR',           0.5,    '-',        'IR absorptivity';
    'alpha_albedo',       0.5,    '-',        'Albedo absorptivity';
    };

%% Fill missing fields
for i = 1:size(required, 1)
    fld = required{i,1};
    defVal = required{i,2};
    if ~isfield(params, fld) || isempty(params.(fld))
        params.(fld) = defVal;
        report.missing_fields{end+1} = sprintf('%s -> %s %s', fld, mat2str(defVal), required{i,3});
    end
end

%% Section properties (exact annular)
section = compute_annular_section_v22(params.d, params.thick);
params.A  = section.A;
params.Iy = section.Iy;
params.J  = section.J;
params.Di = section.Di;
params.perimeter = section.perimeter;

%% Unit checks
if params.epsilon < 0 || params.epsilon > 1
    report.warnings{end+1} = 'Emissivity outside [0,1]';
end
if params.nu < 0 || params.nu >= 0.5
    report.warnings{end+1} = 'Poisson ratio outside [0,0.5)';
end
if params.T0 < 2.7
    report.warnings{end+1} = 'T0 < CMB (2.7K), clamped';
    params.T0 = 2.7;
end
if params.alpha_solar < 0 || params.alpha_solar > 1
    report.warnings{end+1} = 'Solar absorptivity outside [0,1]';
end

if ~isempty(report.missing_fields)
    fprintf('[v22 params] %d fields set to defaults.\n', length(report.missing_fields));
end
end
