%% element_mass_plate_q4.m — Mindlin 板单元质量矩阵 (独立模块)
%  委托到 element_mindlin_q4 (统一计算 K+M 以节省重复积分)
function [Me, audit] = element_mass_plate_q4(xy, h, rho)
    [~, Me, audit] = element_mindlin_q4(xy, h, 1, 0, rho);
    % 注: E=1, nu=0 用于占位, 质量矩阵不依赖 E,nu
end
