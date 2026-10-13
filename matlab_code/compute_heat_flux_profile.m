function [q, info] = compute_heat_flux_profile(t, params)
%COMPUTE_HEAT_FLUX_PROFILE Validation-aware heat-flux entry point.
%
% This wrapper adds a documented 'measured' mode while delegating legacy
% model generation to compute_heat_flux_profile_v25 when available.
%
% Required fields for measured mode:
%   params.measured_heat_flux_time
%   params.measured_heat_flux_value
%
% The returned info contract is normalized across modes to avoid GUI field
% mismatches such as a missing max_value field.

if nargin < 2 || ~isstruct(params)
    error('TIV:HeatFlux:InvalidInput', 'params must be a structure.');
end

tOriginal = t;
t = double(t(:));
if numel(t) < 2 || any(~isfinite(t)) || any(diff(t) <= 0)
    error('TIV:HeatFlux:InvalidTime', ...
        'Time vector must contain at least two strictly increasing finite points.');
end

mode = local_field(params, 'heat_flux_mode', 'constant');
if strcmpi(mode, 'measured') || strcmpi(mode, 'experimental')
    [q, info] = local_measured_profile(t, params);
else
    if exist('compute_heat_flux_profile_v25', 'file') == 2
        [q, info] = compute_heat_flux_profile_v25(tOriginal, params);
        q = double(q(:));
    else
        error('TIV:HeatFlux:MissingImplementation', ...
            ['compute_heat_flux_profile_v25.m is required for analytic ', ...
             'heat-flux modes.']);
    end
end

q = reshape(double(q), size(tOriginal));
info = local_normalize_info(info, tOriginal, q, mode, params);
end

function [q, info] = local_measured_profile(t, params)
required = {'measured_heat_flux_time','measured_heat_flux_value'};
for i = 1:numel(required)
    if ~isfield(params, required{i}) || isempty(params.(required{i}))
        error('TIV:HeatFlux:MissingMeasuredData', ...
            'Measured mode requires params.%s.', required{i});
    end
end
traw = double(params.measured_heat_flux_time(:));
qraw = double(params.measured_heat_flux_value(:));
if numel(traw) ~= numel(qraw) || numel(traw) < 2
    error('TIV:HeatFlux:MeasuredSizeMismatch', ...
        'Measured heat-flux time and value arrays must have equal length >= 2.');
end
valid = isfinite(traw) & isfinite(qraw);
traw = traw(valid); qraw = qraw(valid);
[traw, order] = sort(traw); qraw = qraw(order);
[traw, uniq] = unique(traw, 'stable'); qraw = qraw(uniq);
if any(diff(traw) <= 0)
    error('TIV:HeatFlux:MeasuredTimeNotIncreasing', ...
        'Measured heat-flux time samples must be strictly increasing.');
end
method = local_field(params, 'measured_heat_flux_interpolation', 'pchip');
q = interp1(traw, qraw, t, method, 'extrap');
q(t < traw(1)) = qraw(1);
q(t > traw(end)) = qraw(end);
q = max(q, 0);
info = struct();
info.mode = 'measured';
info.source_type = 'published_or_user_supplied_measurement';
info.data_source = local_field(params, 'measured_heat_flux_source', 'unspecified');
info.interpolation_method = method;
info.raw_time = traw;
info.raw_history = qraw;
end

function info = local_normalize_info(info, t, q, mode, params)
if ~isstruct(info), info = struct(); end
tv = double(t(:)); qv = double(q(:));
if numel(tv) ~= numel(qv)
    error('TIV:HeatFlux:OutputSizeMismatch', ...
        'Generated heat flux does not match solver time vector.');
end
rate = gradient(qv, tv);
modeKey = lower(char(string(mode)));
qmaxRequested = double(local_field(params,'heat_flux_max',0));
transitionDuration = max(0, double(local_field(params,'heat_flux_rise_time',0)));
if any(strcmp(modeKey, {'constant','step'}))
    transitionDuration = 0;
end
info.schema_version = 'TIV-HF-1.0';
if ~isfield(info,'mode') || isempty(info.mode), info.mode = mode; end
if ~isfield(info,'source_type'), info.source_type = 'analytic_or_legacy'; end
if ~isfield(info,'data_source'), info.data_source = ''; end
if ~isfield(info,'source') || isempty(info.source)
    if ~isempty(info.data_source)
        info.source = info.data_source;
    else
        info.source = info.source_type;
    end
end
info.type = modeKey;
info.units = 'W/m^2';
info.rise_time = transitionDuration;
info.transition_duration_s = transitionDuration;
info.q_initial = qv(1);
info.q_final = qv(end);
info.qmax_requested_W_m2 = qmaxRequested;
info.profile_definition = local_profile_definition(modeKey);
info.implementation = 'compute_heat_flux_profile';
if any(strcmp(modeKey, {'measured','experimental'}))
    info.generator_implementation = 'local_measured_profile';
else
    info.generator_implementation = 'compute_heat_flux_profile_v25';
end
if any(strcmp(modeKey, {'half_cosine','raised_cosine'}))
    info.intentional_alias_group = 'half_cosine/raised_cosine';
else
    info.intentional_alias_group = '';
end
info.time = reshape(tv, size(t));
info.history = reshape(qv, size(q));
info.max_value = max(qv);
info.max_actual = max(qv);
info.min_actual = min(qv);
info.mean_value = mean(qv);
info.total_energy = trapz(tv, qv);
info.rate_history = reshape(rate, size(q));
info.max_rate = max(abs(rate));
info.rise_time_10_90 = local_rise_time(tv,qv,0.1,0.9);
info.rise_time_5_95 = local_rise_time(tv,qv,0.05,0.95);
info.start_time = local_field(params,'heat_flux_start_time',0);
info.end_time = tv(end);
info.is_cyclic = logical(local_field(params,'heat_flux_cyclic',false));
if ~isfield(info,'warnings'), info.warnings = {}; end
end

function definition = local_profile_definition(mode)
switch mode
    case {'constant','step'}
        definition = 'step: q=qmax for t>=t0, otherwise 0';
    case {'linear','ramp'}
        definition = 'linear ramp from 0 to qmax over heat_flux_rise_time';
    case {'sinusoidal','quarter_sine'}
        definition = 'quarter-sine ramp from 0 to qmax';
    case {'half_cosine','raised_cosine','smooth_sine','smooth_trigonometric'}
        definition = 'half-cosine (raised-cosine) ramp from 0 to qmax';
    case 'exponential'
        definition = 'normalized exponential ramp reaching qmax at transition end';
    case 'exponential_continuous'
        definition = 'continuous asymptotic exponential with 10-90% rise-time parameter';
    case 'exponential_truncated_legacy'
        definition = 'legacy unnormalized exponential truncated to qmax at transition end';
    case {'measured','experimental'}
        definition = 'interpolated measured heat-flux history';
    otherwise
        definition = ['heat-flux profile: ', mode];
end
end

function tau = local_rise_time(t,q,lo,hi)
qmax = max(q);
if qmax <= 0, tau = NaN; return; end
ilo = find(q >= lo*qmax,1,'first');
ihi = find(q >= hi*qmax,1,'first');
if isempty(ilo) || isempty(ihi) || ihi <= ilo, tau = NaN; else, tau=t(ihi)-t(ilo); end
end

function v = local_field(s,name,default)
if isfield(s,name) && ~isempty(s.(name)), v=s.(name); else, v=default; end
end
