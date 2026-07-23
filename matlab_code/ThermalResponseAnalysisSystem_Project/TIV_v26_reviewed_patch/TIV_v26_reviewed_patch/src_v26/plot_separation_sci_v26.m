function files=plot_separation_sci_v26(r,outDir)
fig=figure('Color','w','Units','centimeters','Position',[2 2 18 12]);tl=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');x=1:numel(r.cases);
ax=nexttile;semilogy(ax,x,r.eta_post,'o','LineStyle','none','MarkerFaceColor','w');yline(ax,.1,':');yline(ax,.5,':');set(ax,'XTick',x,'XTickLabel',r.cases);ylabel(ax,'RMS_{dyn}/RMS_{qs}');title(ax,'(a) Dynamic separation ratio');tiv_apply_sci_style_v26(ax);
ax=nexttile;semilogy(ax,x,r.RMS_dyn,'s','LineStyle','none','MarkerFaceColor','w');set(ax,'XTick',x,'XTickLabel',r.cases);ylabel(ax,'Dynamic RMS (mm)');title(ax,'(b) Absolute dynamic response');tiv_apply_sci_style_v26(ax);
ax=nexttile;hold(ax,'on');plot(ax,x,r.C_qs,'o-');plot(ax,x,r.C_dyn,'s-');plot(ax,x,r.C_cross,'d-');yline(ax,0,'-');set(ax,'XTick',x,'XTickLabel',r.cases);ylabel(ax,'Mean-square contribution (%)');title(ax,'(c) Signed mean-square decomposition');legend(ax,{'Quasi-static','Dynamic','Cross'},'Box','off');tiv_apply_sci_style_v26(ax);
ax=nexttile;hold(ax,'on');plot(ax,x,r.DAF_theory,'o','LineStyle','none');plot(ax,x,r.DAF_extracted,'s','LineStyle','none');set(ax,'XTick',x,'XTickLabel',r.cases);ylabel(ax,'Amplification ratio');title(ax,'(d) Theory and extracted response');legend(ax,{'Screening theory','Transient extraction'},'Box','off');tiv_apply_sci_style_v26(ax);
files=tiv_export_figure_v26(fig,outDir,'Separation_metrics_v26',r.table);close(fig);
end
