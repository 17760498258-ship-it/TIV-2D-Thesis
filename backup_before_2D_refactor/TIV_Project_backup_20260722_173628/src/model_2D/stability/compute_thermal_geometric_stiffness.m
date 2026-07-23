%% compute_thermal_geometric_stiffness.m — 热应力几何刚度矩阵 (待实现)
%  TODO: 计算由热应力引起的几何刚度矩阵 K_σ(T)
%        K_σ 用于热屈曲分析和预应力模态分析
%
%  公式: K_σ = ∫ (∂N/∂T · ΔT) · G^T · S · G dΩ
%        其中 G 为形函数梯度矩阵, S 为应力矩阵
%
%  参考: Przemieniecki (1968), "Theory of Matrix Structural Analysis"

function K_sigma = compute_thermal_geometric_stiffness(K, M, T_field, pp)
% compute_thermal_geometric_stiffness — 热应力几何刚度 (STUB)
%
% 输入:
%   K, M    — 全局刚度/质量矩阵
%   T_field — 温度场
%   pp      — plate_params 输出
%
% 输出:
%   K_sigma — 几何刚度矩阵 (nDOF × nDOF)

error('compute_thermal_geometric_stiffness: 热应力几何刚度尚未实现。' + newline + ...
    '当前热屈曲评估使用简化工程准则 (evaluateThermalBuckling2D → solve_thermal_buckling.m)。' + newline + ...
    '完全的热屈曲 FEM 分析需要: (1) 膜应力恢复, (2) G 矩阵构造, (3) K_sigma 组装。');
end
