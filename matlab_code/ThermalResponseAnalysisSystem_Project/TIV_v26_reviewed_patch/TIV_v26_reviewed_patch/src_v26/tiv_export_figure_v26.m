function files = tiv_export_figure_v26(fig,outDir,baseName,dataTable)
%TIV_EXPORT_FIGURE_V26 Export vector PDF, 600-dpi TIFF/PNG, and optional CSV.
if nargin<4, dataTable=[]; end
if ~exist(outDir,'dir'), mkdir(outDir); end
files = struct();
files.pdf=fullfile(outDir,[baseName '.pdf']);
files.tif=fullfile(outDir,[baseName '.tif']);
files.png=fullfile(outDir,[baseName '.png']);
exportgraphics(fig,files.pdf,'ContentType','vector');
exportgraphics(fig,files.tif,'Resolution',600);
exportgraphics(fig,files.png,'Resolution',600);
if istable(dataTable)
    files.csv=fullfile(outDir,[baseName '_data.csv']);
    writetable(dataTable,files.csv);
end
end
