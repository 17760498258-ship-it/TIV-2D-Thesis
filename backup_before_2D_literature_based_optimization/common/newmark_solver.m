%% newmark_solver.m — Newmark-β 时间积分 + 稳定线性求解 (公共模块)
% 一维/二维/三维 均可直接调用
% 提取自 performThermalAnalysis_Enhanced.m

%% ========================================================================
function [u_new, v_new, a_new] = newmark_step(K_eff, M, C, P, dt, u, v, a)
% newmark_step — Newmark-β 单步积分 (β=0.25, γ=0.5, 梯形规则)
% 无条件稳定, 二阶精度
beta  = 0.25;
gamma = 0.5;

c0 = 1/(beta*dt^2);
c1 = gamma/(beta*dt);
c2 = 1/(beta*dt);
c3 = 1/(2*beta) - 1;
c4 = gamma/beta - 1;
c5 = dt*(gamma/(2*beta) - 1);
c6 = dt*(1-gamma);
c7 = gamma*dt;

K_eff_nm = K_eff + c0*M + c1*C;
P_eff = P + M*(c0*u + c2*v + c3*a) + C*(c1*u + c4*v + c5*a);

u_new = stable_solve(K_eff_nm, P_eff);
a_new = c0*(u_new - u) - c2*v - c3*a;
v_new = v + c6*a + c7*a_new;

if any(isnan(u_new)) || any(isinf(u_new))
    u_new = u; v_new = v; a_new = a;
end
end

%% ========================================================================
function [U, V, A] = newmark_full(K, K_eff, M, C, P, dt, nSteps, U0)
% newmark_full — 完整时间历程 Newmark 积分
% P: nDOF × nSteps 载荷矩阵
nDOF = size(K, 1);
U = zeros(nDOF, nSteps);
V = zeros(nDOF, nSteps);
A = zeros(nDOF, nSteps);

if nargin >= 8 && ~isempty(U0)
    U(:,1) = U0;
end

A(:,1) = stable_solve(M, P(:,1) - C*V(:,1) - K_eff*U(:,1));

for i = 1:nSteps-1
    [U(:,i+1), V(:,i+1), A(:,i+1)] = ...
        newmark_step(K_eff, M, C, P(:,i+1), dt, U(:,i), V(:,i), A(:,i));
end
end

%% ========================================================================
function x = stable_solve(A, b, reg_factor)
% stable_solve — 稳定线性方程组求解 (正则化 + 伪逆 fallback)
if nargin < 3, reg_factor = 1e-12; end
n = size(A, 1);
try
    if rcond(A) < 1e-15
        A_reg = A + reg_factor * eye(n) * max(abs(diag(A)));
        x = A_reg \ b;
    else
        x = A \ b;
    end
catch
    x = pinv(A) * b;
end
if any(isnan(x)) || any(isinf(x))
    x = zeros(size(b));
end
end
