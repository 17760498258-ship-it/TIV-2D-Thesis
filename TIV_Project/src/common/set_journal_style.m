%% set_journal_style.m — 期刊级绘图格式
%  Times New Roman, Box on, grid off, consistent tick styling
function set_journal_style(ax, fontSize)
if nargin < 2, fontSize = 13; end
set(ax, 'Box', 'on', 'LineWidth', 1.0, ...
    'FontName', 'Times New Roman', 'FontSize', fontSize, ...
    'TickDir', 'in', 'TickLength', [0.01 0.01], ...
    'Color', 'white', 'XColor', [0 0 0], 'YColor', [0 0 0]);
grid(ax, 'off');
end
