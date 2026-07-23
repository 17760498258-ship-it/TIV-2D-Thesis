function v = parse_numeric_vector3_v25_1(value, paramName)
%PARSE_NUMERIC_VECTOR3_V25_1 Unified three-component numeric vector parser.
%
% Supports pure numeric formats only:
%   '[1, 0, 0]', '1 0 0', '1,0,0', '1;0;0', '(1,0,0)', '[1e-3, 0, -2.5]'
%
% Does NOT support: sqrt(3), pi/3, cosd(60), or any expression evaluation.
% Use pre-computed numeric values instead.
%
% Inputs:
%   value     - numeric array (3x1 or 1x3) or char/string representation
%   paramName - optional parameter name for error messages (default: 'vector')
%
% Output:
%   v         - normalized 3x1 column vector (unit length guaranteed)
%
% Errors with descriptive message if:
%   - Fewer/more than 3 components
%   - Any component is non-numeric
%   - Zero vector (norm <= eps)
%   - NaN or Inf components

if nargin < 2, paramName = 'vector'; end

% --- Case 1: Already numeric ---
if isnumeric(value)
    v = double(value(:));
    if numel(v) ~= 3
        error('TIV:Vector3:BadLength', ...
            '[%s] Numeric input must have exactly 3 elements, got %d.', ...
            paramName, numel(v));
    end
    if any(~isfinite(v))
        error('TIV:Vector3:NonFinite', ...
            '[%s] Vector components must be finite. Got: [%s].', ...
            paramName, num2str(v'));
    end
    if norm(v) <= eps
        error('TIV:Vector3:ZeroVector', ...
            '[%s] Vector norm is zero. A zero vector cannot be used as a direction.', ...
            paramName);
    end
    v = v / norm(v);
    return;
end

% --- Case 2: Char or string input ---
if ~(ischar(value) || (isstring(value) && isscalar(value)))
    error('TIV:Vector3:BadType', ...
        '[%s] Input must be numeric, char, or scalar string. Got class: %s.', ...
        paramName, class(value));
end

txt = char(string(value));
original = txt;  % preserve for error messages

% Remove brackets and parentheses
txt = regexprep(txt, '[\[\]\(\)]', ' ');

% Split by commas, semicolons, or whitespace
parts = regexp(strtrim(txt), '[,;\s]+', 'split');
parts = parts(~cellfun('isempty', parts));

if numel(parts) ~= 3
    error('TIV:Vector3:BadComponentCount', ...
        ['[%s] Must contain exactly three numeric components. Got %d components.\n', ...
         'Original input: ''%s''\n', ...
         'Parsed tokens: %s\n', ...
         'Valid examples: ''[1, 0, 0]'', ''0.5 0 0.8660254'', ''1;0;0'''], ...
        paramName, numel(parts), original, strjoin(parts, ', '));
end

v = nan(3,1);
for ii = 1:3
    token = strtrim(parts{ii});
    % Strict numeric pattern: optional sign, then digits.digits with optional exponent
    if isempty(regexp(token, '^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?$', 'once'))
        error('TIV:Vector3:NonNumericToken', ...
            ['[%s] Component %d is not a valid number: ''%s''.\n', ...
             'Only pure numeric values are supported (e.g., 1, 0.5, -2.5, 1e-3).\n', ...
             'Expressions like sqrt(3), pi/3, or cosd(60) are not accepted.\n', ...
             'Use pre-computed numeric values instead.\n', ...
             'Original input: ''%s'''], ...
            paramName, ii, token, original);
    end
    v(ii) = str2double(token);
end

% Final validation
if any(~isfinite(v))
    error('TIV:Vector3:NonFiniteResult', ...
        '[%s] Parsed to non-finite values: [%.6g, %.6g, %.6g]. Original: ''%s''.', ...
        paramName, v(1), v(2), v(3), original);
end
if norm(v) <= eps
    error('TIV:Vector3:ZeroResult', ...
        '[%s] Parsed vector has zero norm: [%.6g, %.6g, %.6g]. Original: ''%s''.', ...
        paramName, v(1), v(2), v(3), original);
end

% Normalize to unit vector
v = v / norm(v);
end
