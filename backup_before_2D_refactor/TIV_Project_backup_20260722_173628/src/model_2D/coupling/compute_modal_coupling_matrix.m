%% compute_modal_coupling_matrix.m — 模态耦合矩阵 (待实现)
%  TODO: 计算热载荷在模态空间中的耦合矩阵
%        C_ij = φ_i^T · F_th(T) · φ_j
%
%  用于: 模态叠加法瞬态分析、MDOF 频域分析
%  当前 DAF 分析在物理坐标 (DOF) 下进行

function C_modal = compute_modal_coupling_matrix(modes, F_th_distribution)
% compute_modal_coupling_matrix — 模态耦合矩阵 (STUB)
error('compute_modal_coupling_matrix: 模态耦合矩阵尚未实现。' + newline + ...
    '当前频域分析 (computeFrequencyEnergy2D.m) 基于物理坐标的 FFT。');
end
