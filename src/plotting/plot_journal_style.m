function styleAx(ax, fs)
% plot_journal_style — 期刊级绘图格式 (Times New Roman, grid off, Box on)
    if nargin<2, fs=13; end
    set(ax,'FontName','Times New Roman','FontSize',fs,'Box','on','LineWidth',1,...
        'TickDir','in','TickLength',[0.01 0.01],'Color','white',...
        'XColor',[0 0 0],'YColor',[0 0 0]);
    grid(ax,'off');
end

function saveFig(fig, name, outDir)
    exportgraphics(fig,fullfile(outDir,[name '.png']),'Resolution',300);
    exportgraphics(fig,fullfile(outDir,[name '.tif']),'Resolution',600);
    close(fig);
end

function c = modelColors()
    c = {[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
end

function l = modelLines()
    l = {'-','--','-.',':'};
end
