function v = parse_numeric_vector3(text)
%PARSE_NUMERIC_VECTOR3 Parse a three-component numeric vector without EVAL.
% Supports finite real numbers, scientific notation, + - * /, parentheses,
% and sqrt(...). Examples: '[-1;0;sqrt(3)]', '[1, 0, -1/2]'.

v = [NaN; NaN; NaN];
if ~(ischar(text) || (isstring(text) && isscalar(text)))
    return;
end
s = strtrim(char(text));
if startsWith(s,'[') && endsWith(s,']')
    s = strtrim(s(2:end-1));
end
parts = regexp(s, '\s*[;,]\s*', 'split');
if numel(parts) == 1
    parts = regexp(strtrim(s), '\s+', 'split');
end
parts = parts(~cellfun(@isempty, parts));
if numel(parts) ~= 3
    return;
end
for i = 1:3
    [value, ok] = localParseExpression(strtrim(parts{i}));
    if ~ok || ~isfinite(value) || ~isreal(value)
        v(:) = NaN;
        return;
    end
    v(i) = value;
end
end

function [value, ok] = localParseExpression(s)
pos = 1;
[value, pos, ok] = parseExpr(s, pos);
pos = skipSpace(s, pos);
ok = ok && pos > length(s);
end

function [value, pos, ok] = parseExpr(s, pos)
[value, pos, ok] = parseTerm(s, pos);
while ok
    pos = skipSpace(s, pos);
    if pos > length(s) || ~(s(pos)=='+' || s(pos)=='-'), break; end
    op = s(pos); pos = pos + 1;
    [rhs, pos, ok2] = parseTerm(s, pos);
    ok = ok && ok2;
    if ~ok, return; end
    if op=='+', value=value+rhs; else, value=value-rhs; end
end
end

function [value, pos, ok] = parseTerm(s, pos)
[value, pos, ok] = parseFactor(s, pos);
while ok
    pos = skipSpace(s, pos);
    if pos > length(s) || ~(s(pos)=='*' || s(pos)=='/'), break; end
    op = s(pos); pos = pos + 1;
    [rhs, pos, ok2] = parseFactor(s, pos);
    ok = ok && ok2;
    if ~ok, return; end
    if op=='*'
        value=value*rhs;
    else
        if rhs==0, ok=false; value=NaN; return; end
        value=value/rhs;
    end
end
end

function [value, pos, ok] = parseFactor(s, pos)
pos = skipSpace(s, pos);
signValue = 1;
while pos <= length(s) && (s(pos)=='+' || s(pos)=='-')
    if s(pos)=='-', signValue=-signValue; end
    pos=pos+1; pos=skipSpace(s,pos);
end
[value, pos, ok] = parsePrimary(s, pos);
value = signValue * value;
end

function [value, pos, ok] = parsePrimary(s, pos)
pos = skipSpace(s, pos); value=NaN; ok=false;
if pos > length(s), return; end
if s(pos)=='('
    [value, pos, ok] = parseExpr(s, pos+1);
    pos=skipSpace(s,pos);
    if ~ok || pos>length(s) || s(pos)~=')', ok=false; return; end
    pos=pos+1; return;
end
if length(s)-pos+1 >= 4 && strcmpi(s(pos:pos+3),'sqrt')
    pos=skipSpace(s,pos+4);
    if pos>length(s) || s(pos)~='(', return; end
    [arg,pos,ok] = parseExpr(s,pos+1);
    pos=skipSpace(s,pos);
    if ~ok || pos>length(s) || s(pos)~=')' || arg<0, ok=false; return; end
    value=sqrt(arg); pos=pos+1; ok=true; return;
end
% Number including scientific notation.
tok = regexp(s(pos:end), '^(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+\-]?\d+)?', 'match', 'once');
if isempty(tok), return; end
value=str2double(tok); pos=pos+length(tok); ok=isfinite(value);
end

function pos = skipSpace(s,pos)
while pos<=length(s) && isspace(s(pos)), pos=pos+1; end
end
