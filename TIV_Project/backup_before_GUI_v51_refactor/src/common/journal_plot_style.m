%% journal_plot_style.m — 期刊绘图格式 (兼容包装器, v2.0)
%  合并自: src/common/plot_settings.m + src/plotting/plot_journal_style.m
%  实际实现在 set_journal_style.m, save_figure.m, get_plot_colors.m
%
%  向后兼容别名: styleAx → set_journal_style, saveFig → save_figure,
%                 modelColors → get_plot_colors, modelLines → get_plot_linestyles

%% ── 主函数 (委托到独立文件) ────────────────────────────────────────
function varargout = journal_plot_style(varargin)
    error('journal_plot_style: 请使用独立函数: set_journal_style, save_figure, get_plot_colors, get_plot_linestyles');
end

%% ── 向后兼容别名 ──────────────────────────────────────────────────
function styleAx(ax, fs)
    if nargin < 2, fs = 13; end
    set_journal_style(ax, fs);
end

function saveFig(fig, name, outDir)
    save_figure(fig, fullfile(outDir, name));
end

function c = modelColors()
    c = get_plot_colors();
end

function l = modelLines()
    l = get_plot_linestyles();
end
