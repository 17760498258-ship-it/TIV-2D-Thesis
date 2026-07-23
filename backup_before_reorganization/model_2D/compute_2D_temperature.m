%% compute_2D_temperature.m — @deprecated (已被 plate_solver_2D 内部瞬态模型替代)
%  旧模块使用稳态板厚温差公式 ΔT=q·t/k≈0.006K, 严重低估温差
%  新代码请直接调用 plate_solver_2D 或 solve_2D_TIV_response

function [T_field, T_diff] = compute_2D_temperature(pp, I_sun_t, t_vec)
    warning('DEPRECATED: compute_2D_temperature 已废弃。请使用 plate_solver_2D (瞬态板厚模型)。');
% 输入:
%   pp      — create_2D_plate_model 输出
%   I_sun_t — 有效热流时间历程 (1×nSteps, W/m²)
%   t_vec   — 时间向量 (s)
%
% 输出:
%   T_field — 节点平均温度 (nNodes × nSteps, K)
%   T_diff  — 顶-底面温差 (nNodes × nSteps, K)

g  = pp.geom;
m  = pp.matl;
th = pp.thermal;
s  = pp.solver;

dx = g.dx; dy = g.dy; t = g.h;
nNodes = g.nNodes;
nSteps = length(t_vec);

A_node = dx * dy;
V_node = A_node * t;
A_rad  = 2 * A_node;
C_th   = m.rho * m.c * V_node;

T_field = ones(nNodes, nSteps) * th.T0;
T_diff  = zeros(nNodes, nSteps);

fprintf('  [compute_2D_temperature] %d nodes, %d steps...\n', nNodes, nSteps);

for ti = 2:nSteps
    T_prev = T_field(:, ti-1);
    I_cur  = I_sun_t(ti);

    Q_absorbed = th.a_sr * I_cur * A_node;
    T_safe  = max(T_prev, 10);
    Q_rad   = m.epsilon * th.sigma_SB * A_rad .* (T_safe.^4 - th.T_space^4);
    dT      = (Q_absorbed - Q_rad) * s.dt / C_th;
    T_field(:, ti) = T_prev + dT;

    q_top = th.a_sr * I_cur;
    T_diff(:, ti) = q_top * t / m.k;
end

fprintf('    T_max=%.1f K, ΔT_max=%.4f K\n', max(T_field(:,end)), max(T_diff(:,end)));
end
