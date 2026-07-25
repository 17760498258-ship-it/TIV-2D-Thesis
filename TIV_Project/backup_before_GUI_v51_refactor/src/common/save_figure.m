%% save_figure.m — 期刊级图像保存 (PNG 300 DPI + TIF 600 DPI)
function save_figure(fig, basePath, dpiList)
if nargin < 3, dpiList = [300 600]; end
exportgraphics(fig, [basePath '.png'], 'Resolution', dpiList(1), 'ContentType', 'image');
if length(dpiList) >= 2
    exportgraphics(fig, [basePath '.tif'], 'Resolution', dpiList(2), 'ContentType', 'image');
end
end
