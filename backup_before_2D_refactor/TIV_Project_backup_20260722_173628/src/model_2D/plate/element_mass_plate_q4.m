%% element_mass_plate_q4.m — 板单元质量矩阵 (待实现)
%  TODO: 独立的一致性/集中质量矩阵模块
%        当前质量矩阵内嵌在 assemble_plate_system.m 中

function Me = element_mass_plate_q4(xy, h, rho, mass_type)
% element_mass_plate_q4 — 板单元质量矩阵 (STUB)
%  mass_type — 'consistent' (默认) | 'lumped'
error('element_mass_plate_q4: 独立质量矩阵模块尚未实现。' + newline + ...
    '请直接使用 assemble_plate_system.m (包含完整 K+M 组装)。');
end
