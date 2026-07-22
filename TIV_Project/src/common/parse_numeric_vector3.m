%% parse_numeric_vector3.m — 安全的三维向量输入解析
%  M0: 替换 eval() 用于太阳方向/重力方向输入
%  接受格式: [x,y,z], x y z, x,y,z
%  禁止执行任意 MATLAB 表达式

function v = parse_numeric_vector3(inputStr)
% parse_numeric_vector3 — 将字符串解析为 3×1 数值向量
%
% 输入:
%   inputStr — 字符串, 例: '[1,0,sqrt(3)]', '1,0,1.732', '1 0 1.732'
%
% 输出:
%   v — 3×1 double 向量
%
% 安全策略: 逐字符解析, 不使用 eval。支持 sqrt() 作为唯一的数学函数。

if ischar(inputStr) || isstring(inputStr)
    s = char(inputStr);
elseif isnumeric(inputStr) && numel(inputStr) == 3
    v = inputStr(:);
    return;
else
    error('parse_numeric_vector3:InvalidInput', ...
        'Input must be a string or a 3-element numeric vector.');
end

% 移除空格和括号
s = strrep(s, ' ', '');
s = strrep(s, '[', '');
s = strrep(s, ']', '');

% 分割
parts = strsplit(s, ',');
if length(parts) ~= 3
    % 尝试空格分隔
    parts = strsplit(strtrim(s));
    if length(parts) ~= 3
        error('parse_numeric_vector3:ParseError', ...
            'Cannot parse "%s" as a 3-element vector.', inputStr);
    end
end

% 安全求值每个分量 (仅支持 sqrt 函数)
v = zeros(3, 1);
for i = 1:3
    v(i) = evaluate_scalar_safe(strtrim(parts{i}));
end
end

%% ── 安全标量求值 ──────────────────────────────────────────────────
function val = evaluate_scalar_safe(token)
% 仅支持: 数字, 小数点, 负号, sqrt(...)
token = strtrim(token);

% 检查是否包含 sqrt
if startsWith(token, 'sqrt(') && endsWith(token, ')')
    inner = token(6:end-1);
    inner_val = evaluate_scalar_safe(inner);
    if inner_val < 0
        error('parse_numeric_vector3:NegativeSqrt', ...
            'sqrt of negative number: %s', token);
    end
    val = sqrt(inner_val);
    return;
end

% 检查是否包含非法字符
valid_chars = '0123456789.-+eE';
for k = 1:length(token)
    if ~contains(valid_chars, token(k))
        error('parse_numeric_vector3:InvalidCharacter', ...
            'Invalid character "%c" in "%s". Only digits, ., -, +, e, E, and sqrt() allowed.', ...
            token(k), token);
    end
end

% 尝试转为数值
val = str2double(token);
if isnan(val)
    error('parse_numeric_vector3:NotNumeric', ...
        'Cannot convert "%s" to a number.', token);
end
end
