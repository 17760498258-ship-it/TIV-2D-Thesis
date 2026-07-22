%% plot_temperature_contour.m — 二维温度场等值线图
%  提取自: plot_2D_results.m

function plot_temperature_contour(result, outputDir)
% plot_temperature_contour — 绘制二维板温度场
%
% 输入:
%   result    — 求解结果 (含 T_field, T_top, T_bot, T_diff, X_mat, Y_mat, pp)
%   outputDir — 输出目录 (可选)
%
% 生成: 4 面板图 (顶面温度, 底面温度, 板厚温差, 平均温度)
%       保存为 PNG (300 DPI) + TIF (600 DPI)

if nargin < 2, outputDir = []; end

X = result.X_mat;
Y = result.Y_mat;
pp = result.pp;
t_idx_end = size(result.T_avg, 2);

%% ── 提取末端温度场 ──────────────────────────────────────────────────
nNodesX = pp.mesh.nNodesX;
nNodesY = pp.mesh.nNodesY;

T_top_end  = reshape(result.T_top(:, t_idx_end), nNodesX, nNodesY)';
T_bot_end  = reshape(result.T_bot(:, t_idx_end), nNodesX, nNodesY)';
T_avg_end  = reshape(result.T_avg(:, t_idx_end), nNodesX, nNodesY)';
T_diff_end = reshape(result.T_diff(:, t_idx_end), nNodesX, nNodesY)';

%% ── 绘图 ────────────────────────────────────────────────────────────
fig = figure('Position', [100 100 1200 900], 'Color', 'white');

% 顶面温度
subplot(2, 2, 1);
contourf(X, Y, T_top_end - 273.15, 20, 'LineStyle', 'none');
colorbar; colormap('hot');
xlabel('x (m)'); ylabel('y (m)');
title(sprintf('Top Surface Temperature (°C), max=%.1f', max(T_top_end(:)) - 273.15));
axis equal tight;

% 底面温度
subplot(2, 2, 2);
contourf(X, Y, T_bot_end - 273.15, 20, 'LineStyle', 'none');
colorbar; colormap('hot');
xlabel('x (m)'); ylabel('y (m)');
title(sprintf('Bottom Surface Temperature (°C), max=%.1f', max(T_bot_end(:)) - 273.15));
axis equal tight;

% 板厚温差
subplot(2, 2, 3);
contourf(X, Y, T_diff_end, 20, 'LineStyle', 'none');
colorbar;
xlabel('x (m)'); ylabel('y (m)');
title(sprintf('Through-Thickness ΔT (K), max=%.4f', max(T_diff_end(:))));
axis equal tight;

% 平均温度
subplot(2, 2, 4);
contourf(X, Y, T_avg_end - 273.15, 20, 'LineStyle', 'none');
colorbar; colormap('hot');
xlabel('x (m)'); ylabel('y (m)');
title(sprintf('Average Temperature (°C), max=%.1f', max(T_avg_end(:)) - 273.15));
axis equal tight;

set_journal_style(gca);

%% ── 保存 ────────────────────────────────────────────────────────────
if ~isempty(outputDir)
    if ~exist(outputDir, 'dir'), mkdir(outputDir); end
    save_figure(fig, fullfile(outputDir, 'temperature_contour'));
    fprintf('  [plot_temperature_contour] Saved to %s\n', outputDir);
end
end
