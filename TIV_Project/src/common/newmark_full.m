%% newmark_full.m — 完整时间历程 Newmark-β 积分
%  从 newmark_solver.m 拆分 (M0 清理)

function [U, V, A] = newmark_full(K, K_eff, M, C, P, dt, nSteps, U0)
nDOF = size(K, 1);
U = zeros(nDOF, nSteps);
V = zeros(nDOF, nSteps);
A = zeros(nDOF, nSteps);

if nargin >= 8 && ~isempty(U0)
    U(:,1) = U0;
end

A(:,1) = stable_linear_solve(M, P(:,1) - C*V(:,1) - K_eff*U(:,1));

for i = 1:nSteps-1
    [U(:,i+1), V(:,i+1), A(:,i+1)] = ...
        newmark_step(K_eff, M, C, P(:,i+1), dt, U(:,i), V(:,i), A(:,i));
end
end
