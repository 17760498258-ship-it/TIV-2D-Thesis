%% apply_plate_bc.m — 板边界条件应用模块
%  提取自: plate_params.m BC 处理部分
%  对全局刚度/质量矩阵施加约束

function [K_bc, M_bc, F_bc] = apply_plate_bc(K, M, F, fixedDOF, freeDOF)
% apply_plate_bc — 对 FEM 矩阵施加 Dirichlet 边界条件
%
% 输入:
%   K, M, F  — 全局刚度矩阵 (nDOF×nDOF)、质量矩阵、力向量 (nDOF×1)
%   fixedDOF  — 固定 DOF 编号列表
%   freeDOF   — 自由 DOF 编号列表
%
% 输出:
%   K_bc — 缩减后的刚度矩阵 (nFree×nFree)
%   M_bc — 缩减后的质量矩阵 (nFree×nFree)
%   F_bc — 缩减后的力向量 (nFree×1)
%
% 方法: 直接划行划列 (精确消去法)

if nargin < 5, freeDOF = setdiff(1:size(K,1), fixedDOF); end

K_bc = K(freeDOF, freeDOF);
M_bc = M(freeDOF, freeDOF);

if nargin >= 4 && ~isempty(F)
    F_bc = F(freeDOF);
else
    F_bc = zeros(length(freeDOF), 1);
end

nTotal = size(K, 1);
fprintf('  [apply_plate_bc] %d DOF → %d free (%d fixed)\n', nTotal, length(freeDOF), length(fixedDOF));
end

%% ── 辅助函数: 从 BC 结构体获取 DOF ──────────────────────────────────

function [freeDOF, fixedDOF] = get_bc_dofs(bc)
% get_bc_dofs — 提取 BC 结构体中的 DOF 信息
freeDOF  = bc.freeDOF;
fixedDOF = bc.fixedDOF;
end
