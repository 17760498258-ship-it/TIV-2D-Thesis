function files=plot_material_sci_v26(r,outDir)
fig=figure('Color','w','Units','centimeters','Position',[2 2 18 7]);tl=tiledlayout(fig,1,3,'TileSpacing','compact','Padding','compact');
labels=local_labels(r);n=numel(labels);x=1:n;
ax=nexttile;semilogy(ax,x,r.a_ref,'o','LineStyle','none','MarkerFaceColor','w');set(ax,'XTick',x,'XTickLabel',labels);xtickangle(ax,25);ylabel(ax,'Thermal diffusivity (m^2 s^{-1})');title(ax,'(a) Thermal diffusivity');tiv_apply_sci_style_v26(ax);
ax=nexttile;plot(ax,x,r.alpha_ref*1e6,'s','LineStyle','none','MarkerFaceColor','w');yline(ax,0,'-');set(ax,'XTick',x,'XTickLabel',labels);xtickangle(ax,25);ylabel(ax,'CTE (10^{-6} K^{-1})');title(ax,'(b) Thermal expansion');tiv_apply_sci_style_v26(ax);
ax=nexttile;plot(ax,x,r.sm_ref/1e6,'d','LineStyle','none','MarkerFaceColor','w');set(ax,'XTick',x,'XTickLabel',labels);xtickangle(ax,25);ylabel(ax,'Specific modulus (10^6 m^2 s^{-2})');title(ax,'(c) Specific modulus');tiv_apply_sci_style_v26(ax);
T=[];if isfield(r,'table')&&istable(r.table),T=r.table;end;files=tiv_export_figure_v26(fig,outDir,'Material_property_audit_v26',T);close(fig);
end
function l=local_labels(r)
if isfield(r,'mat_defs'),l=r.mat_defs(:,2);elseif isfield(r,'labels'),l=r.labels;else,l=arrayfun(@(i)sprintf('M%d',i),1:numel(r.rho),'UniformOutput',false);end
end
