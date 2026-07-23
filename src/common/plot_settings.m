%% plot_settings.m — 期刊级绘图设置 (公共模块)

function set_journal_style(ax, fontSize)
% set_journal_style — 应用 Times New Roman + 期刊标准格式
if nargin < 2, fontSize = 13; end
set(ax, 'Box', 'on', 'LineWidth', 1.0, ...
    'FontName', 'Times New Roman', 'FontSize', fontSize, ...
    'TickDir', 'in', 'TickLength', [0.01 0.01], ...
    'Color', 'white', 'XColor', [0 0 0], 'YColor', [0 0 0]);
grid(ax, 'off');
end

function save_figure(fig, basePath, dpiList)
% save_figure — 保存图像为 PNG + TIF
%   save_figure(fig, 'results/myplot') → myplot.png (300 DPI) + myplot.tif (600 DPI)
if nargin < 3, dpiList = [300 600]; end
exportgraphics(fig, [basePath '.png'], 'Resolution', dpiList(1), 'ContentType', 'image');
if length(dpiList) >= 2
    exportgraphics(fig, [basePath '.tif'], 'Resolution', dpiList(2), 'ContentType', 'image');
end
end

function journal_colors = get_plot_colors()
% 返回色盲友好的期刊配色 (4 模型)
journal_colors = {
    [0.00 0.00 0.00],   % Black: Step
    [0.00 0.45 0.74],   % Blue: Linear
    [0.85 0.33 0.10],   % Red: Sinusoidal
    [0.00 0.62 0.45]    % Teal: Exponential
};
end
