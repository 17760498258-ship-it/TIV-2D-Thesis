function files=plot_gravity_sci_v25(r,out_dir)
%PLOT_GRAVITY_SCI_V25 Export prestressed modal screening figures.
if nargin<2||isempty(out_dir),out_dir=fullfile(pwd,'results_v25','gravity');end
if ~exist(out_dir,'dir'),mkdir(out_dir);end
fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 18 13]);
t=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');x=1:numel(r.configs);

ax=nexttile(t,1);hold(ax,'on');
plot(ax,x,r.f_ground,'o-','LineWidth',1.3,'DisplayName','Ground/configuration');
plot(ax,x,r.f_orbit,'s--','LineWidth',1.3,'DisplayName','Orbit reference');
set(ax,'XTick',x,'XTickLabel',r.configs);xtickangle(ax,25);ylabel(ax,'Natural frequency (Hz)');
title(ax,'(a) Prestressed frequency comparison');legend(ax,'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);

ax=nexttile(t,2);hold(ax,'on');
plot(ax,x,r.Cf_go,'o-','LineWidth',1.3);yline(ax,1,'k:','C_f=1','HandleVisibility','off');
set(ax,'XTick',x,'XTickLabel',r.configs);xtickangle(ax,25);ylabel(ax,'C_{f,go}=f_{orbit}/f_{ground}');
title(ax,'(b) Frequency correction ratio');grid(ax,'on');style_sci_axes_v25(ax);

ax=nexttile(t,3);hold(ax,'on');
plot(ax,x,r.B_ground,'o-','LineWidth',1.3,'DisplayName','B_{ground}');
plot(ax,x,r.B_orbit,'s--','LineWidth',1.3,'DisplayName','B_{orbit}');
yline(ax,1,'k:','B=1','HandleVisibility','off');yline(ax,10,'k-.','B=10','HandleVisibility','off');
set(ax,'XTick',x,'XTickLabel',r.configs,'YScale','log');xtickangle(ax,25);ylabel(ax,'Boley number');
title(ax,'(c) Boley screening after frequency change');legend(ax,'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);

ax=nexttile(t,4);hold(ax,'on');
pr=r.P_ratio;plot(ax,x,pr,'d-','LineWidth',1.3);yline(ax,1,'k--','P/P_{cr}=1','HandleVisibility','off');
set(ax,'XTick',x,'XTickLabel',r.configs);xtickangle(ax,25);ylabel(ax,'Root axial load / P_{cr}');
title(ax,'(d) Buckling screening');grid(ax,'on');style_sci_axes_v25(ax);
text(ax,0.02,0.05,'C_f is a frequency ratio only; it is not an amplitude correction.', ...
    'Units','normalized','FontName','Times New Roman','FontSize',7);

sgtitle(t,'Gravity and prestress modal screening','FontName','Times New Roman','FontSize',11,'FontWeight','bold');
base=fullfile(out_dir,'gravity_prestress_screening_v25');files=export_sci_figure_v25(fig,base);
cols={'CaseType','Config','Model','Valid','Stability','g_over_g0','LoadDirection','P_tip_N','P_self_N','P_root_over_Pcr','f_ground_Hz','f_orbit_Hz','Cf_go','Cf_og','B_ground','B_orbit','DAF_ground','DAF_orbit','Amp_ground','Amp_orbit','Amp_ratio','Source','ValidationStatus'};
files.csv=write_result_table_v25(r.table,[base '.csv'],cols);close(fig);
end
