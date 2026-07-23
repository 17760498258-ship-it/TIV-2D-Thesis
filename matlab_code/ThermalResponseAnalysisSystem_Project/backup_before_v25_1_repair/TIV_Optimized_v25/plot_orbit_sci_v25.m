function files=plot_orbit_sci_v25(r,out_dir)
%PLOT_ORBIT_SCI_V25 Export orbit time-scale screening with source classes.
if nargin<2||isempty(out_dir),out_dir=fullfile(pwd,'results_v25','orbit');end
if ~exist(out_dir,'dir'),mkdir(out_dir);end
fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 18 13]);
t=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');

ax=nexttile(t,1);hold(ax,'on');
semilogx(ax,r.tau_r_dense,r.B_eff_dense,'-','LineWidth',1.5,'DisplayName','B_{RSS} screening');
yline(ax,r.B_classical,'--',sprintf('B_{classical}=%.2f',r.B_classical),'HandleVisibility','off');
yline(ax,1,':','B=1','HandleVisibility','off');yline(ax,10,'-.','B=10','HandleVisibility','off');
for i=1:numel(r.orbits.names)
    lit=contains(r.orbits.data_status{i},'LITERATURE');mk='s';if lit,mk='o';end
    semilogx(ax,r.orbits.pen_s(i),r.orbits.B_RSS(i),mk,'MarkerSize',7,'LineWidth',1.2,'DisplayName',r.orbits.names{i});
end
set(ax,'YScale','log');xlabel(ax,'Single penumbra transition, \tau_r (s)');ylabel(ax,'B_{RSS}');title(ax,'(a) Boley time-scale screening');
legend(ax,'Location','best','Box','off','FontSize',7);grid(ax,'on');style_sci_axes_v25(ax);

ax=nexttile(t,2);hold(ax,'on');
semilogx(ax,r.tau_r_dense,r.DAF_eff_dense,'-','LineWidth',1.5,'DisplayName','DAF_{RSS} screening');
yline(ax,1,':','DAF=1','HandleVisibility','off');
for i=1:numel(r.orbits.names)
    lit=contains(r.orbits.data_status{i},'LITERATURE');mk='s';if lit,mk='o';end
    semilogx(ax,r.orbits.pen_s(i),r.orbits.DAF_RSS(i),mk,'MarkerSize',7,'LineWidth',1.2,'DisplayName',r.orbits.names{i});
end
xlabel(ax,'Single penumbra transition, \tau_r (s)');ylabel(ax,'DAF_{RSS}');title(ax,'(b) Dynamic-amplification screening');grid(ax,'on');style_sci_axes_v25(ax);

ax=nexttile(t,3,[1 2]);hold(ax,'on');x=1:numel(r.orbits.names);
semilogy(ax,x,r.orbits.period_s,'o-','LineWidth',1.3,'DisplayName','Orbital period');
semilogy(ax,x,r.orbits.umbra_s,'s-','LineWidth',1.3,'DisplayName','Full umbra');
semilogy(ax,x,r.orbits.pen_s,'^-','LineWidth',1.3,'DisplayName','Single penumbra transition');
set(ax,'XTick',x,'XTickLabel',r.orbits.names);ylabel(ax,'Time scale (s)');xlabel(ax,'Orbit case');
title(ax,'(c) Orbital and eclipse time scales');legend(ax,'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);
text(ax,0.01,0.03,'Circles in (a,b): literature replay; squares: representative geometry. Screening only.', ...
    'Units','normalized','FontName','Times New Roman','FontSize',7,'VerticalAlignment','bottom');

sgtitle(t,'Orbit comparison: geometry, Boley number, and DAF','FontName','Times New Roman','FontSize',11,'FontWeight','bold');
base=fullfile(out_dir,'orbit_time_scale_screening_v25');files=export_sci_figure_v25(fig,base);
cols={'Orbit','Alt_km','Period_s','Period_min','Umbra_s','Umbra_min','Penumbra_s','B_classical','B_RSS','DAF_RSS','DAF_FEM','Region','DataStatus','Status','Reference','Warning'};
files.csv=write_result_table_v25(r.table,[base '.csv'],cols);close(fig);
end
