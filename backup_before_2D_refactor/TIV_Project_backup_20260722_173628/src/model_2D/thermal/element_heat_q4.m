%% element_heat_q4.m — Q4 四边形热传导单元 (待实现)
%  TODO: 实现 4 节点双线性热传导单元
%        当前温度求解内嵌在 solve_transient_heat_2d.m 中使用集中热容模型
%        此模块将提供一致热容矩阵的 FEM 组装

function [K_e, C_e, F_e] = element_heat_q4(xy, k, rho_c, q_src)
% element_heat_q4 — Q4 热传导单元 (STUB)
%  xy    — 4×2 节点坐标
%  k     — 导热系数 (W/m·K)
%  rho_c — 体积热容 ρ·c (J/m³·K)
%  q_src — 内热源 (W/m³)
error('element_heat_q4: Q4 热单元尚未实现。当前使用集中热容模型 (solve_transient_heat_2d.m)。');
end
