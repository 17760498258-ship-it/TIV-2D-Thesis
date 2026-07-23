%% assemble_thermal_2d.m — 二维热传导系统组装 (待实现)
%  TODO: 组装全局热传导矩阵 K_T, C_T 和热流向量 F_T
%        当前温度场求解内嵌在 solve_transient_heat_2d.m 中

function [K_T, C_T, F_T] = assemble_thermal_2d(mesh, k, rho_c, q_surface, epsilon, T_space)
% assemble_thermal_2d — 二维热传导 FEM 组装 (STUB)
error('assemble_thermal_2d: 尚未实现。当前温度求解为节点独立的集中热容模型。');
end
