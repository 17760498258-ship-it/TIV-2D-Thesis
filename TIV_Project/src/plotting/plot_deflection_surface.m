%% plot_deflection_surface.m — 二维位移场三维曲面图
%  提取自: plot_2D_results.m

function plot_deflection_surface(result, outputDir)
% plot_deflection_surface — 绘制二维板挠度场
%
% 输入:
%   result    — 求解结果 (含 W_field, X_mat, Y_mat, pp, t)
%   outputDir — 输出目录 (可选)
%
% 生成: 位移三维曲面图 + 最大位移/稳态挠度/动态振幅标注

if nargin < 2, outputDir = []; end

X = result.X_mat;
Y = result.Y_mat;
pp = result.pp;

nNodesX = pp.mesh.nNodesX;
nNodesY = pp.mesh.nNodesY;
t_idx_end = size(result.W_field, 2);

%% ── 提取末端位移场 ──────────────────────────────────────────────────
W_end = reshape(result.W_field(:, t_idx_end) * 1000, nNodesX, nNodesY)';  % mm

%% ── 绘图 ────────────────────────────────────────────────────────────
fig = figure('Position', [100 100 1000 800], 'Color', 'white');

surf(X, Y, W_end, 'EdgeColor', 'none', 'FaceAlpha', 0.85);
colormap('jet');
colorbar;
xlabel('x (m)'); ylabel('y (m)'); zlabel('Deflection w (mm)');
title(sprintf(['Plate Deflection Field\n' ...
    'qs=%.4f mm | dyn=%.4f mm | max=%.4f mm | f_1=%.3f Hz'], ...
    result.qs_corner, result.dyn_amp, result.max_total, result.f1_FEM));
view(135, 30);
grid on;
light; lighting gouraud;
set_journal_style(gca);

%% ── 保存 ────────────────────────────────────────────────────────────
if ~isempty(outputDir)
    if ~exist(outputDir, 'dir'), mkdir(outputDir); end
    save_figure(fig, fullfile(outputDir, 'deflection_surface'));
end
end
