function files=plot_growth_event_sci_v25(r,out_dir)
%PLOT_GROWTH_EVENT_SCI_V25 Export growth-rate and threshold-event diagnostics.
if nargin<2||isempty(out_dir),out_dir=fullfile(pwd,'results_v25','growth_event');end
if ~exist(out_dir,'dir'),mkdir(out_dir);end
fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 18 14]);t=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
ax=nexttile(t,1);plot(ax,r.t_vec,1000*r.u_dyn,'-','LineWidth',0.9);xlabel(ax,'Time (s)');ylabel(ax,'Dynamic tip displacement (mm)');title(ax,'(a) Solver-separated dynamic response');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,2);hold(ax,'on');plot(ax,r.cyc.cyc_t,1000*r.cyc.cyc_A,'o','MarkerSize',4,'DisplayName','Cycle amplitude');
if isfield(r,'gr')&&isfield(r.gr,'gamma')&&isfinite(r.gr.gamma)
    id=isfinite(r.cyc.cyc_A)&r.cyc.cyc_A>0; if any(id),A0=median(r.cyc.cyc_A(id).*exp(-r.gr.gamma*r.cyc.cyc_t(id)));plot(ax,r.cyc.cyc_t(id),1000*A0*exp(r.gr.gamma*r.cyc.cyc_t(id)),'-','LineWidth',1.3,'DisplayName','Exponential trend');end
end
if isfinite(r.A_crit),yline(ax,1000*r.A_crit,'k--','A_{crit}','HandleVisibility','off');end
xlabel(ax,'Time (s)');ylabel(ax,'Cycle amplitude (mm)');title(ax,sprintf('(b) Growth fit: \gamma=%.3e s^{-1}',r.gamma));legend(ax,'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,3);hold(ax,'on');
if isfield(r,'sweep')&&isfield(r.sweep,'flux_sweep')&&~isempty(r.sweep.flux_sweep)
    s=r.sweep.flux_sweep;q=[s.flux];g=[s.gamma];lo=[s.gamma_CI_low];hi=[s.gamma_CI_high];errorbar(ax,q,g,g-lo,hi-g,'o-','LineWidth',1.1);yline(ax,0,'k:','HandleVisibility','off');xlabel(ax,'Heat flux (W m^{-2})');ylabel(ax,'Growth rate, \gamma (s^{-1})');
else,text(ax,0.5,0.5,'Flux sweep not requested','Units','normalized','HorizontalAlignment','center');end
title(ax,'(c) Heat-flux growth-rate sweep');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,4);hold(ax,'on');
if isfield(r,'sweep')&&isfield(r.sweep,'damping_sweep')&&~isempty(r.sweep.damping_sweep)
    s=r.sweep.damping_sweep;z=[s.zeta];g=[s.gamma];lo=[s.gamma_CI_low];hi=[s.gamma_CI_high];errorbar(ax,z,g,g-lo,hi-g,'s-','LineWidth',1.1);yline(ax,0,'k:','HandleVisibility','off');xlabel(ax,'Modal damping ratio, \zeta');ylabel(ax,'Growth rate, \gamma (s^{-1})');
else,text(ax,0.5,0.5,'Damping sweep not requested','Units','normalized','HorizontalAlignment','center');end
title(ax,'(d) Damping growth-rate sweep');grid(ax,'on');style_sci_axes_v25(ax);
sgtitle(t,sprintf('Growth-rate and threshold-event analysis: %s',strrep(r.regime,'_','\_')),'FontName','Times New Roman','FontSize',10.5,'FontWeight','bold');
base=fullfile(out_dir,'growth_event_analysis_v25');files=export_sci_figure_v25(fig,base);
T=table(r.cyc.cyc_t(:),r.cyc.cyc_A(:),'VariableNames',{'CycleTime_s','CycleAmplitude_m'});files.csv=[base '_cycles.csv'];writetable(T,files.csv);close(fig);
end
