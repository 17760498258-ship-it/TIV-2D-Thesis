%% newmark_step.m — Newmark-β 单步时间积分
%  β=0.25, γ=0.5, 梯形规则, 无条件稳定, 二阶精度
%  从 newmark_solver.m 拆分 (M0 清理)

function [u_new, v_new, a_new] = newmark_step(K_eff, M, C, P, dt, u, v, a)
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

u_new = stable_linear_solve(K_eff_nm, P_eff);
a_new = c0*(u_new - u) - c2*v - c3*a;
v_new = v + c6*a + c7*a_new;

if any(isnan(u_new)) || any(isinf(u_new))
    u_new = u; v_new = v; a_new = a;
end
end
