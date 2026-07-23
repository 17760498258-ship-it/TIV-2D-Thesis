function result = myIif(condition, true_value, false_value)
% myIif — inline-if helper for MATLAB
% Returns true_value if condition is true, otherwise false_value.
% This is the canonical helper used across ThermalResponseAnalysisSystem.
%
% Example:
%   s = myIif(x > 0, 'positive', 'non-positive');
%   n = myIif(isfield(s, 'a'), s.a, 0);

if condition
    result = true_value;
else
    result = false_value;
end
end
