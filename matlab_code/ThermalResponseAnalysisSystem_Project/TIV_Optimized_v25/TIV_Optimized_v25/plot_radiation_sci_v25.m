function files=plot_radiation_sci_v25(r,out_dir)
%PLOT_RADIATION_SCI_V25 Export applied external boundary-flux results.
if nargin<2||isempty(out_dir),out_dir=fullfile(pwd,'results_v25','radiation');end
if ~exist(out_dir,'dir'),mkdir(out_dir);end
n=numel(r.orbits);x=1:n;
fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 18 13]);t=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
ax=nexttile(t,1);hold(ax,'on');plot(ax,x,r.sol_abs,'o-','LineWidth',1.3,'DisplayName','Solar');plot(ax,x,r.ir_abs,'s-','LineWidth',1.3,'DisplayName','Earth IR');plot(ax,x,r.alb_abs,'^-','LineWidth',1.3,'DisplayName','Albedo');set(ax,'XTick',x,'XTickLabel',r.orbits,'YScale','log');ylabel(ax,'Applied boundary heat flux (W m^{-2})');title(ax,'(a) Peak external heat-flux components');legend(ax,'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,2);hold(ax,'on');bar(ax,x,[r.sol_efrac(:),r.ir_efrac(:),r.alb_efrac(:)],'stacked');set(ax,'XTick',x,'XTickLabel',r.orbits);ylabel(ax,'Orbit-integrated energy fraction (%)');title(ax,'(b) Component energy fractions');legend(ax,{'Solar','Earth IR','Albedo'},'Location','best','Box','off');ylim(ax,[0 100]);grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,3,[1 2]);hold(ax,'on');plot(ax,r.t_leo,r.Qs_leo,'-','LineWidth',1.2,'DisplayName','Solar');plot(ax,r.t_leo,r.Qe_leo,'--','LineWidth',1.2,'DisplayName','Earth IR');plot(ax,r.t_leo,r.Qa_leo,':','LineWidth',1.4,'DisplayName','Albedo');xlabel(ax,'Time (s)');ylabel(ax,'Applied boundary heat flux (W m^{-2})');title(ax,'(c) LEO two-orbit replay');legend(ax,'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);text(ax,0.01,0.03,'External applied/absorbed input only; emitted radiation is handled in the thermal boundary operator.', 'Units','normalized','FontName','Times New Roman','FontSize',7);
sgtitle(t,'Multi-source orbital radiation boundary conditions','FontName','Times New Roman','FontSize',11,'FontWeight','bold');
base=fullfile(out_dir,'multi_radiation_v25');files=export_sci_figure_v25(fig,base);cols={'Orbit','Status','Solar_Wm2','EarthIR_Wm2','Albedo_Wm2','Total_Wm2','SolarPeakFraction','SolarEnergyFraction'};files.csv=write_result_table_v25(r.table,[base '.csv'],cols);close(fig);
end
