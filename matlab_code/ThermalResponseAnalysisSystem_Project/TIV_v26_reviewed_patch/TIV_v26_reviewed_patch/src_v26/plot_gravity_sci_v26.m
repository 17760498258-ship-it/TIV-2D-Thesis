function files=plot_gravity_sci_v26(r,outDir)
fig=figure('Color','w','Units','centimeters','Position',[2 2 18 7]);tl=tiledlayout(fig,1,3,'TileSpacing','compact','Padding','compact');x=1:numel(r.configs);
ax=nexttile;hold(ax,'on');plot(ax,x,r.f_ground,'o','LineStyle','none','DisplayName','Ground/screening');plot(ax,x,r.f_orbit,'s','LineStyle','none','DisplayName','Orbit/reference');set(ax,'XTick',x,'XTickLabel',r.configs);xtickangle(ax,25);ylabel(ax,'Frequency (Hz)');title(ax,'(a) Frequencies by configuration');legend(ax,'Box','off');tiv_apply_sci_style_v26(ax);
ax=nexttile;plot(ax,x,r.Cf_go,'o','LineStyle','none','MarkerFaceColor','w');yline(ax,1,'--');set(ax,'XTick',x,'XTickLabel',r.configs);xtickangle(ax,25);ylabel(ax,'f_{orbit}/f_{ground}');title(ax,'(b) Explicit correction ratio');tiv_apply_sci_style_v26(ax);
ax=nexttile;hold(ax,'on');plot(ax,x,r.B_ground,'o','LineStyle','none');plot(ax,x,r.B_orbit,'s','LineStyle','none');set(ax,'XTick',x,'XTickLabel',r.configs);xtickangle(ax,25);ylabel(ax,'Classical Boley number');title(ax,'(c) Frequency-induced B change');legend(ax,{'Ground/screening','Orbit/reference'},'Box','off');tiv_apply_sci_style_v26(ax);
files=tiv_export_figure_v26(fig,outDir,'Gravity_prestress_screening_v26',r.table);close(fig);
end
