%% element_mindlin_q4.m — Mindlin 板单元 (待实现)
%  TODO: 实现 4 节点 Mindlin-Reissner 一阶剪切变形板单元
%        当前使用梁网格法 (grillage) 近似板弯曲
%        参考: 现有 ACM 单元 (assemble_plate_system.m 中 Kirchhoff C1 单元)

function [Ke, Me] = element_mindlin_q4(xy, h, E, nu, rho, k_shear)
% element_mindlin_q4 — Mindlin 板单元 (STUB)
%  xy      — 4×2 节点坐标
%  h       — 板厚
%  E, nu   — 弹性模量/泊松比
%  rho     — 密度
%  k_shear — 剪切修正系数 (默认 5/6)
%
%  Mindlin 板: 每节点 3 DOF (w, θx, θy), 共 12 DOF
%  与 ACM (Kirchhoff C1) 的 12 DOF 不同: ACM 使用 ∂w/∂x, ∂w/∂y
%  而 Mindlin 使用 θx, θy (独立转动自由度)

error('element_mindlin_q4: Mindlin 板单元尚未实现。' + newline + ...
    '当前使用: (1) ACM 矩形板单元 (assemble_plate_system.m)' + newline + ...
    '         (2) 梁网格法 (plate_solver_2D_robust.m 中的 beam_elem)');
end
