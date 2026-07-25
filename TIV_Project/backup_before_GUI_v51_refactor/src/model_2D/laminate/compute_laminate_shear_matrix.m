%% compute_laminate_shear_matrix.m — 层合板横向剪切刚度矩阵
%  一阶剪切变形理论 (FSDT/Mindlin) 的横向剪切刚度

function [H, k_shear] = compute_laminate_shear_matrix(layers, options)
% compute_laminate_shear_matrix — 计算层合板横向剪切刚度 H
%
% 输入:
%   layers — 铺层信息 (同 compute_laminate_abd)
%   options — 选项 (可选)
%     .shear_factor — 剪切修正系数 (默认 5/6)
%
% 输出:
%   H       — 剪切刚度矩阵 (2×2, N/m)
%              H = k_shear · Σ (G_k · t_k)
%   k_shear — 剪切修正系数
%
% 公式:
%   H_ij = k_shear · ∫ G_ij(z) dz  (i,j = 4,5 = yz,xz)

if nargin < 2, options = struct(); end
if ~isfield(options, 'shear_factor'), options.shear_factor = 5/6; end

k_shear = options.shear_factor;
n_layers = length(layers);

%% ── 确定各层厚度 ────────────────────────────────────────────────────
if iscell(layers)
    t_k = cellfun(@(l) l{7}, layers);
else
    t_k = [layers.t];
end

%% ── 逐层累加剪切刚度 ────────────────────────────────────────────────
H44 = 0;   % G_yz 贡献
H55 = 0;   % G_xz 贡献

for k = 1:n_layers
    if iscell(layers)
        l = layers{k};
        G12 = l{3};  % 面内剪切模量
        theta_k = l{8};
    else
        G12 = layers(k).G12;
        theta_k = layers(k).theta;
    end

    % 假设: G13 = G23 = G12 (横向各向同性近似)
    G13 = G12;
    G23 = G12;

    % 变换到层合板坐标系 (简化: 各向同性横向剪切)
    % H44 = ∫ G_yz dz, H55 = ∫ G_xz dz
    H44 = H44 + G23 * t_k(k);
    H55 = H55 + G13 * t_k(k);
end

H = k_shear * diag([H44, H55]);

fprintf('  [compute_laminate_shear_matrix] k=%.3f, H44=%.1f, H55=%.1f N/m\n', ...
    k_shear, H(1,1), H(2,2));
end
