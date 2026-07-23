function v = parse_numeric_vector3_v26(value)
%PARSE_NUMERIC_VECTOR3_V26 Strictly parse a three-component numeric vector.
% Supports decimal/scientific numbers, pi, sqrt(number), + - * / and
% parentheses. It never calls eval/str2num.

if isnumeric(value)
    v = double(value(:));
else
    if isstring(value), value = char(value); end
    if ~ischar(value)
        error('TIV:Vector3Type','Vector input must be numeric, string, or char.');
    end
    s = strtrim(value);
    if isempty(s)
        error('TIV:Vector3Empty','Vector input is empty.');
    end
    if s(1)=='[' && s(end)==']', s = s(2:end-1); end
    s = strrep(s,';',',');
    parts = regexp(s,'\s*,\s*|\s+','split');
    parts = parts(~cellfun('isempty',parts));
    if numel(parts) ~= 3
        error('TIV:Vector3Length', ...
            'Vector input must contain exactly three components; got %d.',numel(parts));
    end
    v = zeros(3,1);
    for k = 1:3
        v(k) = local_safe_scalar(parts{k});
    end
end

if numel(v) ~= 3 || any(~isfinite(v)) || ~isreal(v)
    error('TIV:Vector3Invalid', ...
        'Vector input must contain exactly three finite real components.');
end
v = reshape(v,3,1);
end

function x = local_safe_scalar(token)
token = strtrim(lower(token));
if isempty(token)
    error('TIV:Vector3Token','Empty vector component.');
end
% Whitelist characters/identifiers before parsing.
if isempty(regexp(token,'^[0-9e\.\+\-\*/\(\)pisqrt]+$','once'))
    error('TIV:Vector3Token','Unsupported vector component: %s',token);
end
% Replace constants/functions with numeric parenthesized values. Repeatedly
% evaluate innermost sqrt(number) without general code execution.
token = regexprep(token,'\bpi\b',sprintf('(%.17g)',pi));
while contains(token,'sqrt')
    [st,en,tok] = regexp(token,'sqrt\(\s*([+\-]?(?:\d+(?:\.\d*)?|\.\d+)(?:e[+\-]?\d+)?)\s*\)', ...
        'start','end','tokens','once');
    if isempty(st)
        error('TIV:Vector3Sqrt','Only sqrt(numeric-literal) is supported.');
    end
    val = str2double(tok{1});
    if ~(isfinite(val) && val >= 0)
        error('TIV:Vector3Sqrt','sqrt argument must be finite and nonnegative.');
    end
    token = [token(1:st-1), sprintf('(%.17g)',sqrt(val)), token(en+1:end)]; %#ok<AGROW>
end
x = local_arithmetic(token);
end

function x = local_arithmetic(expr)
% Recursive-descent parser for +,-,*,/, parentheses.
pos = 1;
[x,pos] = parse_sum(expr,pos);
pos = skip_ws(expr,pos);
if pos <= numel(expr)
    error('TIV:Vector3Expression','Unexpected token in component: %s',expr(pos:end));
end
end

function [x,pos] = parse_sum(s,pos)
[x,pos] = parse_product(s,pos);
while true
    pos = skip_ws(s,pos);
    if pos>numel(s) || (s(pos)~='+' && s(pos)~='-'), return; end
    op=s(pos); [y,pos]=parse_product(s,pos+1);
    if op=='+', x=x+y; else, x=x-y; end
end
end

function [x,pos] = parse_product(s,pos)
[x,pos] = parse_unary(s,pos);
while true
    pos = skip_ws(s,pos);
    if pos>numel(s) || (s(pos)~='*' && s(pos)~='/'), return; end
    op=s(pos); [y,pos]=parse_unary(s,pos+1);
    if op=='*'
        x=x*y;
    else
        if y==0, error('TIV:Vector3DivideByZero','Division by zero.'); end
        x=x/y;
    end
end
end

function [x,pos] = parse_unary(s,pos)
pos=skip_ws(s,pos);
sgn=1;
while pos<=numel(s) && (s(pos)=='+' || s(pos)=='-')
    if s(pos)=='-', sgn=-sgn; end
    pos=skip_ws(s,pos+1);
end
[x,pos]=parse_primary(s,pos); x=sgn*x;
end

function [x,pos] = parse_primary(s,pos)
pos=skip_ws(s,pos);
if pos>numel(s), error('TIV:Vector3Expression','Incomplete expression.'); end
if s(pos)=='('
    [x,pos]=parse_sum(s,pos+1); pos=skip_ws(s,pos);
    if pos>numel(s) || s(pos)~=')'
        error('TIV:Vector3Expression','Unmatched parenthesis.');
    end
    pos=pos+1; return;
end
m=regexp(s(pos:end),'^(?:\d+(?:\.\d*)?|\.\d+)(?:e[+\-]?\d+)?','match','once');
if isempty(m), error('TIV:Vector3Expression','Expected a numeric literal.'); end
x=str2double(m); pos=pos+numel(m);
end

function pos=skip_ws(s,pos)
while pos<=numel(s) && isspace(s(pos)), pos=pos+1; end
end
