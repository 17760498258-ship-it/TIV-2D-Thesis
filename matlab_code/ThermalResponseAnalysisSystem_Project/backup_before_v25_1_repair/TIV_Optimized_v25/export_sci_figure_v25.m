function files=export_sci_figure_v25(fig,base)
%EXPORT_SCI_FIGURE_V25 Export vector PDF and 600-dpi TIFF/PNG.
[outdir,~,~]=fileparts(base); if ~isempty(outdir)&&~exist(outdir,'dir'),mkdir(outdir);end
set(fig,'Color','w','Renderer','painters');
files=struct('pdf',[base '.pdf'],'tiff',[base '.tif'],'png',[base '.png'],'fig',[base '.fig']);
try
    exportgraphics(fig,files.pdf,'ContentType','vector');
    exportgraphics(fig,files.tiff,'Resolution',600);
    exportgraphics(fig,files.png,'Resolution',600);
catch
    print(fig,files.pdf,'-dpdf','-painters');
    print(fig,files.tiff,'-dtiff','-r600');
    print(fig,files.png,'-dpng','-r600');
end
try, savefig(fig,files.fig); catch, files.fig=''; end
end
