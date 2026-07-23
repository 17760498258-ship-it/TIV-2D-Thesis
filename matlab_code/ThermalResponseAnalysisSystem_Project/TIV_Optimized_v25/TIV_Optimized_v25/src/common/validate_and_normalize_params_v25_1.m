function [params, report] = validate_and_normalize_params_v25_1(params)
%VALIDATE_AND_NORMALIZE_PARAMS_V25_1 Unified parameter validation and normalization.
%
% Must be called by ALL GUI callbacks before any computation.
% Checks geometry, material, thermal, temporal, and vector parameters.
% Returns normalized params and a diagnostic report struct.
%
% Usage:
%   [params, report] = validate_and_normalize_params_v25_1(params);
%   if ~report.valid, error('TIV:Params:ValidationFailed', '%s', report.reason); end

report = struct();
report.valid = true;
report.warnings = {};
report.checks = struct();
report.timestamp = datestr(now, 'yyyy-mm-dd HH:MM:SS');
report.version = 'v25.1';

%% --- Geometry checks ---
c = struct();

% L
c.L = isfield(params, 'l') && isscalar(params.l) && isfinite(params.l) && params.l > 0;
if ~c.L
    report.valid = false;
    report.reason = sprintf('L (length) must be positive finite. Got: %s', ...
        localValStr(params, 'l'));
    return;
end

% D
c.D = isfield(params, 'd') && isscalar(params.d) && isfinite(params.d) && params.d > 0;
if ~c.D
    report.valid = false;
    report.reason = sprintf('D (diameter) must be positive finite. Got: %s', ...
        localValStr(params, 'd'));
    return;
end

% t
c.t = isfield(params, 'thick') && isscalar(params.thick) && isfinite(params.thick) && params.thick > 0;
if ~c.t
    report.valid = false;
    report.reason = sprintf('t (thickness) must be positive finite. Got: %s', ...
        localValStr(params, 'thick'));
    return;
end

% t < D/2
c.t_D = params.thick < params.d/2;
if ~c.t_D
    report.valid = false;
    report.reason = sprintf('Wall thickness (%.6g) must be less than D/2 (%.6g).', ...
        params.thick, params.d/2);
    return;
end

% Ne
c.Ne = isfield(params, 'ne') && isscalar(params.ne) && isfinite(params.ne) && params.ne >= 2;
if ~c.Ne
    report.valid = false;
    report.reason = sprintf('Ne (element count) must be integer >= 2. Got: %s', ...
        localValStr(params, 'ne'));
    return;
end
if abs(params.ne - round(params.ne)) > eps
    report.warnings{end+1} = sprintf('Ne=%.6g rounded to %d.', params.ne, round(params.ne));
    params.ne = round(params.ne);
end

report.checks.geometry = c;

%% --- Material checks ---
c2 = struct();

c2.E = isfield(params, 'E') && isscalar(params.E) && isfinite(params.E) && params.E > 0;
c2.rho = isfield(params, 'rho') && isscalar(params.rho) && isfinite(params.rho) && params.rho > 0;
c2.cp = isfield(params, 'c') && isscalar(params.c) && isfinite(params.c) && params.c > 0;
c2.k = isfield(params, 'k') && isscalar(params.k) && isfinite(params.k) && params.k > 0;
c2.emissivity = isfield(params, 'epsilon') && isscalar(params.epsilon) && ...
    isfinite(params.epsilon) && params.epsilon > 0 && params.epsilon <= 1;
c2.poisson = isfield(params, 'nu') && isscalar(params.nu) && ...
    isfinite(params.nu) && params.nu > -1 && params.nu < 0.5;
c2.alpha = isfield(params, 'alpha') && isscalar(params.alpha) && isfinite(params.alpha);

failing_material = {};
for fn = fieldnames(c2)'
    if ~c2.(fn{1})
        failing_material{end+1} = fn{1};
    end
end
if ~isempty(failing_material)
    report.valid = false;
    report.reason = sprintf('Material parameter(s) invalid: %s.', strjoin(failing_material, ', '));
    return;
end

report.checks.material = c2;

%% --- Temporal checks ---
c3 = struct();

c3.dt = isfield(params, 'dt') && isscalar(params.dt) && isfinite(params.dt) && params.dt > 0;
c3.t_end = isfield(params, 't_end') && isscalar(params.t_end) && isfinite(params.t_end) && ...
    params.t_end > params.dt;
c3.rise_time = ~isfield(params, 'heat_flux_rise_time') || ...
    (isscalar(params.heat_flux_rise_time) && isfinite(params.heat_flux_rise_time) && ...
     params.heat_flux_rise_time >= 0);

if ~c3.dt
    report.valid = false;
    report.reason = sprintf('dt must be positive. Got: %s', localValStr(params, 'dt'));
    return;
end
if ~c3.t_end
    report.valid = false;
    report.reason = sprintf('t_end (%.6g) must be > dt (%.6g).', ...
        localValNum(params, 't_end'), params.dt);
    return;
end
if ~c3.rise_time
    report.valid = false;
    report.reason = sprintf('heat_flux_rise_time must be >= 0. Got: %s', ...
        localValStr(params, 'heat_flux_rise_time'));
    return;
end

report.checks.temporal = c3;

%% --- Vector checks ---
c4 = struct();

c4.sun = isfield(params, 'vsun') && isnumeric(params.vsun) && numel(params.vsun) == 3 && ...
    all(isfinite(params.vsun(:))) && norm(params.vsun(:)) > eps;
c4.gravity = ~isfield(params, 'gravity_direction') || ...
    (isnumeric(params.gravity_direction) && numel(params.gravity_direction) == 3 && ...
     all(isfinite(params.gravity_direction(:))) && norm(params.gravity_direction(:)) > eps);

if ~c4.sun
    report.valid = false;
    report.reason = 'Sun direction vector must be a 3-element finite non-zero vector.';
    return;
end
if ~c4.gravity
    report.valid = false;
    report.reason = 'Gravity direction vector must be a 3-element finite non-zero vector.';
    return;
end

% Normalize vectors
params.vsun = params.vsun(:) / norm(params.vsun(:));
if isfield(params, 'gravity_direction')
    params.gravity_direction = params.gravity_direction(:) / norm(params.gravity_direction(:));
end

report.checks.vectors = c4;

%% --- NaN/Inf sweep ---
numeric_fields = {'l','d','thick','ne','E','rho','nu','c','k','alpha','epsilon',...
    'T0','dt','t_end','heat_flux_max'};
nan_fields = {};
for i = 1:numel(numeric_fields)
    fn = numeric_fields{i};
    if isfield(params, fn) && ~all(isfinite(double(params.(fn))))
        nan_fields{end+1} = fn;
    end
end
if ~isempty(nan_fields)
    report.valid = false;
    report.reason = sprintf('NaN/Inf detected in: %s.', strjoin(nan_fields, ', '));
    return;
end

%% --- Optional field defaults ---
if ~isfield(params, 'include_gravity'), params.include_gravity = false; end
if ~isfield(params, 'is_coupled'), params.is_coupled = true; end
if ~isfield(params, 'use_adaptive_dt'), params.use_adaptive_dt = false; end
if ~isfield(params, 'use_temp_dependent'), params.use_temp_dependent = false; end
if ~isfield(params, 'heat_flux_mode'), params.heat_flux_mode = 'constant'; end
if ~isfield(params, 'heat_flux_rise_time'), params.heat_flux_rise_time = 0; end
if ~isfield(params, 'alpha_solar'), params.alpha_solar = 0.5; end
if ~isfield(params, 'T_space'), params.T_space = 2.7; end

report.valid = true;
report.reason = 'All parameter checks passed.';
end

%% Local helpers
function s = localValStr(params, fieldname)
if isfield(params, fieldname)
    s = mat2str(params.(fieldname));
else
    s = '<missing>';
end
end

function x = localValNum(params, fieldname)
if isfield(params, fieldname)
    x = double(params.(fieldname));
else
    x = NaN;
end
end
