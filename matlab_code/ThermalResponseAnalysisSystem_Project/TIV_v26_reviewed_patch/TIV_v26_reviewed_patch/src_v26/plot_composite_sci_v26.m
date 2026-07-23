function files=plot_composite_sci_v26(r,outDir)
fig=figure('Color','w','Units','centimeters','Position',[2 2 18 12]);tl=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');x=1:numel(r.L_names);
ax=nexttile;local_plot_or_missing(ax,x,[r.Ex(:),r.Ey(:),r.Gxy(:)],{'E_x','E_y','G_{xy}'},'Modulus (GPa)','(a) Effective in-plane constants',r);set(ax,'XTick',x,'XTickLabel',r.L_names);xtickangle(ax,30);tiv_apply_sci_style_v26(ax);
ax=nexttile;local_plot_or_missing(ax,x,[r.ax(:),r.ay(:),r.axy(:)],{'\alpha_x','\alpha_y','\alpha_{xy}'},'Free thermal strain coefficient (10^{-6} K^{-1})','(b) Effective thermal expansion',r);yline(ax,0,'-');set(ax,'XTick',x,'XTickLabel',r.L_names);xtickangle(ax,30);tiv_apply_sci_style_v26(ax);
ax=nexttile;Y=[r.chi_A(:),r.chi_B(:),r.chi_D(:)];if any(isfinite(Y(:))),hold(ax,'on');mk={'o','s','d'};for j=1:3,semilogy(ax,x,Y(:,j),mk{j},'LineStyle','none','MarkerFaceColor','w');end;legend(ax,{'\chi_A','\chi_B','\chi_D'},'Box','off');else,local_missing(ax,r);end;set(ax,'XTick',x,'XTickLabel',r.L_names);xtickangle(ax,30);ylabel(ax,'Dimensionless coupling index');title(ax,'(c) A/B/D coupling indices');tiv_apply_sci_style_v26(ax);
ax=nexttile;local_plot_or_missing(ax,x,[r.kappa_x(:),r.kappa_y(:),r.kappa_xy(:)],{'\kappa_x','\kappa_y','\kappa_{xy}'},'Free thermal curvature (m^{-1} K^{-1})','(d) Thermal curvature from full ABD',r);yline(ax,0,'-');set(ax,'XTick',x,'XTickLabel',r.L_names);xtickangle(ax,30);tiv_apply_sci_style_v26(ax);
files=tiv_export_figure_v26(fig,outDir,'Composite_CLT_v26',r.table);close(fig);
end
function local_plot_or_missing(ax,x,Y,labels,ylab,ttl,r)
if any(isfinite(Y(:))),hold(ax,'on');mk={'o','s','d'};for j=1:size(Y,2),plot(ax,x,Y(:,j),mk{j},'LineStyle','none','MarkerFaceColor','w');end;legend(ax,labels,'Box','off');else,local_missing(ax,r);end;ylabel(ax,ylab);title(ax,ttl);
end
function local_missing(ax,r)
axis(ax,'on');text(ax,.5,.5,strrep(r.analysis_level,'_','\_'),'Units','normalized','HorizontalAlignment','center','VerticalAlignment','middle','FontName','Times New Roman');
end
