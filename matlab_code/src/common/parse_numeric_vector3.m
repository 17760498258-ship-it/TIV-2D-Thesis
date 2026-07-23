function v = parse_numeric_vector3(text)
% parse_numeric_vector3 — Safe parser for 3-element numeric vector (v24)
% Replaces insecure eval() used in getAnalysisParameters for sun vector & gravity direction.
%
% INPUT:  text — string like '[-1; 0; sqrt(3)]' or '[-1, 0, 1.732]'
% OUTPUT: v   — 3×1 double vector, or [NaN;NaN;NaN] on parse failure
%
% Only finite real numbers and basic arithmetic (+, -, *, /, sqrt) allowed.
% No function calls, no variable access, no scripts.

v = [NaN; NaN; NaN];

if ~ischar(text) && ~isstring(text)
    return;
end
text = char(text);

% Strip whitespace and brackets
text = strtrim(text);
text = strrep(text, '[', '');
text = strrep(text, ']', '');
text = strtrim(text);

% Split by semicolon, comma, or whitespace
parts = strsplit(text, {';', ',', ' '});
parts = parts(~cellfun(@isempty, strtrim(parts)));

if length(parts) ~= 3
    return;
end

% Evaluate each part safely: only allow digits, +, -, *, /, ., sqrt, whitespace
for i = 1:3
    part = strtrim(parts{i});
    % Validate: only allowed characters
    allowed = '0123456789.+-*/eE sqrt()';
    part_clean = regexprep(part, '[0-9\.\+\-\*\/eE\s\(\)sqrt]', '');
    if ~isempty(part_clean)
        return;  % contains disallowed characters
    end
    % Check for function calls beyond sqrt
    if ~isempty(regexp(part, '[a-df-zA-DF-Z]', 'once'))
        % Disallow any letter except 'e' (for scientific notation) and 'sqrt'
        part_no_e = regexprep(part, '[eE][+\-]?[0-9]+', '');
        part_no_sqrt = strrep(part_no_e, 'sqrt', '');
        if ~isempty(regexp(part_no_sqrt, '[a-df-zA-DF-Z]', 'once'))
            return;
        end
    end
    try
        val = eval(part);
        if ~isnumeric(val) || ~isscalar(val) || ~isfinite(val) || ~isreal(val)
            return;
        end
        v(i) = double(val);
    catch
        return;
    end
end
end
