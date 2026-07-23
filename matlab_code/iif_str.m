function s = iif_str(cond, t, f)
% iif_str — string version of inline-if
% Returns string t if cond is true, otherwise string f.
%
% Example:
%   status = iif_str(passed, 'PASS', 'FAIL');

if cond
    s = t;
else
    s = f;
end
end
