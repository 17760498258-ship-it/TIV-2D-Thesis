function files=plot_orbit_sci_v26(r,outDir)
fig=figure('Color','w','Units','centimeters','Position',[2 2 18 7]);tl=tiledlayout(fig,1,3,'TileSpacing','compact','Padding','compact');o=r.orbits;
ax=nexttile;hold(ax,'on');loglog(ax,r.tau_r_dense,r.B_RSS_dense,'-','LineWidth',1.5);plot(ax,o.pen_s,o.B_RSS,'o','MarkerFaceColor','w');yline(ax,1,':');yline(ax,10,':');xlabel(ax,'Penumbra time (s)');ylabel(ax,'B_{RSS}');title(ax,'(a) Orbit time-scale screening');tiv_apply_sci_style_v26(ax);
ax=nexttile;hold(ax,'on');semilogx(ax,r.tau_r_dense,r.DAF_RSS_dense,'-','LineWidth',1.5);plot(ax,o.pen_s,o.DAF_RSS,'s','MarkerFaceColor','w');xlabel(ax,'Penumbra time (s)');ylabel(ax,'DAF_{RSS}');title(ax,'(b) Amplification screening');tiv_apply_sci_style_v26(ax);
ax=nexttile;hold(ax,'on');x=1:numel(o.names);semilogy(ax,x,o.pen_s,'o','LineStyle','none','MarkerFaceColor','w');semilogy(ax,x,o.audit_pen_s,'s','LineStyle','none','MarkerFaceColor','w');set(ax,'XTick',x,'XTickLabel',o.names);ylabel(ax,'Single transition time (s)');title(ax,'(c) Source vs circular-geometry audit');legend(ax,{'Source case','Finite-Sun beta=0 audit'},'Box','off');tiv_apply_sci_style_v26(ax);
T=[];if isfield(r,'table')&&istable(r.table),T=r.table;end;files=tiv_export_figure_v26(fig,outDir,'Orbit_screening_v26',T);close(fig);
end
