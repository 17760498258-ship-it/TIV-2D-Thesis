function [params, report] = validate_and_complete_params_v21(params)
% validate_and_complete_params_v21 — Unified parameter validation (v21)
% Ensures all required fields exist with correct SI units.
% Computes derived geometric properties using exact annular cross-section.

report = struct();
report.valid = true;
report.warnings = {};
report.errors = {};
report.missing_fields = {};
report.unit_notes = {};

%% Required fields with SI units
required = {
    % Geometry [m, m, m, -, kg, kg·m²]
    'l',    5.91,       'm',        'Beam length';
    'd',    0.02184,    'm',        'Outer diameter';
    'thick',0.000235,   'm',        'Wall thickness';
    'ne',   10,         '-',        'Number of elements';
    'Mtip', 5,          'kg',       'Tip mass';
    'Jtip', 200,        'kg·m²',    'Tip rotational inertia (bending axis)';
    % Mechanics [Pa, kg/m³, -, -]
    'E',    193e9,      'Pa',       'Young modulus';
    'rho',  7010,       'kg/m³',    'Density';
    'nu',   0.3,        '-',        'Poisson ratio';
    'mu',   0.02,       '-',        'Modal damping ratio (zeta)';
    % Thermal [J/(kg·K), W/(m·K), /K, -, K]
    'c',    502,        'J/(kg·K)', 'Specific heat';
    'k',    16.61,      'W/(m·K)',  'Thermal conductivity';
    'alpha',1.613e-5,   '/K',       'CTE';
    'epsilon',0.13,     '-',        'Emissivity';
    'T0',   173,        'K',        'Initial temperature';
    % Heat flux [W/m², char, s, s, logical, s, -]
    'heat_flux_max',      1372,   'W/m²',     'Max heat flux';
    'heat_flux_mode',     'constant','-',     'constant|linear|sinusoidal|exponential';
    'heat_flux_rise_time',100,    's',        'Rise time';
    'heat_flux_start_time',0,     's',        'Start time';
    'heat_flux_cyclic',   false,  '-',        'Cyclic flag';
    'orbit_period',       5400,   's',        'Orbit period';
    'shadow_ratio',       0.35,   '-',        'Shadow fraction';
    % Orbit
    'orbit_preset',       'manual','-',       'LEO|GEO|DRO|SSO|MEO|manual';
    'vsun',               [-1;0;sqrt(3)], '-','Sun direction vector';
    % Gravity
    'include_gravity',    false,  '-',        'Gravity flag';
    'g',                  9.81,   'm/s²',     'Gravitational acceleration';
    'gravity_direction',  [0;-1;0],'-',       'Gravity direction';
    'gravity_mode',       'orbit','-',        'orbit|horizontal|vertical|suspended';
    % Coupling
    'is_coupled',         true,   '-',        'Thermal-structural coupling flag';
    % Time
    'dt',                 0.1,    's',        'Time step';
    't_end',              1000,   's',        'Simulation end time';
    'use_adaptive_dt',    false,  '-',        'Adaptive dt flag';
    % Material
    'material_name',      'User', '-',        'Material identifier';
    'use_temp_dependent', false,  '-',        'Temperature-dependent props';
    % Hub-Beam
    'use_hub_coupling',   false,  '-',        'Hub coupling flag';
    'I_hub',              0,      'kg·m²',   'Hub inertia';
    'k_sada',             Inf,    'N·m/rad', 'SADA stiffness';
    };

%% Validate and complete
for i = 1:size(required,1)
    fld = required{i,1};
    defVal = required{i,2};

    if ~isfield(params, fld) || isempty(params.(fld))
        params.(fld) = defVal;
        report.missing_fields{end+1} = sprintf('%s (set to default: %s)', fld, mat2str(defVal));
        report.warnings{end+1} = sprintf('Missing field "%s" set to default %s %s', ...
            fld, mat2str(defVal), required{i,3});
    end
end

%% Compute derived geometric properties (exact annular ring)
Di = params.d - 2*params.thick;
if Di <= 0
    report.valid = false;
    report.errors{end+1} = sprintf('Invalid geometry: thickness (%.6f m) >= radius (%.6f m)', ...
        params.thick, params.d/2);
    params.A  = NaN;
    params.Iy = NaN;
    params.J  = NaN;
else
    params.Di = Di;
    params.A  = pi/4 * (params.d^2 - Di^2);      % [m²] exact annular area
    params.Iy = pi/64 * (params.d^4 - Di^4);      % [m⁴] second moment of area
    params.J  = pi/32 * (params.d^4 - Di^4);      % [m⁴] torsional constant
end
params.perimeter = pi * params.d;                  % [m]

%% Unit consistency checks
% Emissivity range
if params.epsilon < 0 || params.epsilon > 1
    report.warnings{end+1} = sprintf('Emissivity %.2f outside [0,1]', params.epsilon);
end
% Poisson ratio
if params.nu < 0 || params.nu >= 0.5
    report.warnings{end+1} = sprintf('Poisson ratio %.2f outside [0,0.5)', params.nu);
end
% Temperature
if params.T0 < 2.7
    report.warnings{end+1} = sprintf('T0=%.1f K below CMB (2.7 K), clamped to 2.7', params.T0);
    params.T0 = 2.7;
end

%% Report
if ~isempty(report.missing_fields)
    fprintf('[v21 params] %d missing fields completed with defaults.\n', ...
        length(report.missing_fields));
end
if ~isempty(report.warnings)
    fprintf('[v21 params] %d warnings (see report.warnings).\n', length(report.warnings));
end
if ~report.valid
    error('validate_and_complete_params_v21: invalid parameters. See report.errors.');
end
end
