function [t,u,T0,Tcs,extra] = tiv_call_transient_v26(params)
%TIV_CALL_TRANSIENT_V26 Resolve the project transient thermo-structural solver.

if exist('performThermalAnalysis_Enhanced_v25','file') == 2
    [t,u,T0,Tcs,extra] = performThermalAnalysis_Enhanced_v25(params);
elseif exist('performThermalAnalysis_Enhanced','file') == 2
    [t,u,T0,Tcs,extra] = performThermalAnalysis_Enhanced(params);
else
    error('TIV:v26:MissingTransientSolver', ...
        ['Neither performThermalAnalysis_Enhanced_v25.m nor ', ...
         'performThermalAnalysis_Enhanced.m is available.']);
end

if ~isvector(t) || isempty(t) || any(~isfinite(t))
    error('TIV:v26:InvalidTimeVector','Transient solver returned invalid time data.');
end
t = t(:);
if numel(t) < 3 || any(diff(t) <= 0)
    error('TIV:v26:InvalidTimeVector','Transient time vector must be strictly increasing.');
end
if ~isnumeric(u) || isempty(u) || any(~isfinite(u(:)))
    error('TIV:v26:InvalidDisplacement','Transient solver returned invalid displacement data.');
end
if size(u,2) ~= numel(t) && size(u,1) == numel(t)
    u = u.';
end
if size(u,2) ~= numel(t)
    error('TIV:v26:DisplacementSizeMismatch', ...
        'Displacement history does not match the time vector.');
end
if ~isstruct(extra)
    extra = struct();
end
end
