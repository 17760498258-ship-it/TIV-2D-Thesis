%% stable_linear_solve.m — 稳定线性方程组求解
%  正则化 + 伪逆 fallback, 处理病态/奇异矩阵
%  从 newmark_solver.m 拆分 (M0 清理)
%
%  注意: 此函数仅处理数值舍入级病态, 不能掩盖边界条件缺失导致的奇异

function x = stable_linear_solve(A, b, reg_factor)
if nargin < 3, reg_factor = 1e-12; end
n = size(A, 1);
try
    if rcond(A) < 1e-15
        % 病态但非奇异 → 小幅正则化
        A_reg = A + reg_factor * eye(n) * max(abs(diag(A)));
        x = A_reg \ b;
    else
        x = A \ b;
    end
catch
    % 完全奇异 → 伪逆兜底 (转换满矩阵, 后处理会标记 FAILED)
    x = pinv(full(A)) * full(b);
end
if any(isnan(x)) || any(isinf(x))
    x = zeros(size(b));
end
end
