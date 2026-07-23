function files=plot_sensitivity_sci_v25(r,out_dir)
%PLOT_SENSITIVITY_SCI_V25 Export local Boley screening sensitivity.
if nargin<2||isempty(out_dir),out_dir=fullfile(pwd,'results_v25','sensitivity');end
if ~exist(out_dir,'dir'),mkdir(out_dir);end
ord=r.ranking;n=numel(ord);y=1:n;
fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 18 15]);t=tiledlayout(fig,3,1,'TileSpacing','compact','Padding','compact');
ax=nexttile(t,1);hold(ax,'on');
for j=1:n,i=ord(j);if isfinite(r.B_low(i))&&isfinite(r.B_high(i)),plot(ax,[r.B_low(i) r.B_high(i)],[j j],'k-','LineWidth',2);plot(ax,r.B_low(i),j,'s','MarkerSize',5);plot(ax,r.B_high(i),j,'o','MarkerSize',5);end,end
xline(ax,r.B_base,'k--','B_0','HandleVisibility','off');set(ax,'YTick',y,'YTickLabel',r.pnames(ord),'YDir','reverse');xlabel(ax,'B_{RSS}');title(ax,'(a) OAT range around the baseline');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,2);barh(ax,y,r.S_central(ord));set(ax,'YTick',y,'YTickLabel',r.pnames(ord),'YDir','reverse');xline(ax,0,'k:','HandleVisibility','off');xlabel(ax,'Logarithmic central sensitivity, S_B');title(ax,'(b) Signed local sensitivity');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,3);barh(ax,y,[r.S_omega(ord(:)) r.S_tau(ord(:))],'stacked');set(ax,'YTick',y,'YTickLabel',r.pnames(ord),'YDir','reverse');xline(ax,0,'k:','HandleVisibility','off');xlabel(ax,'Contribution to S_B');title(ax,'(c) S_B \approx S_\omega + S_\tau');legend(ax,{'Frequency contribution','Thermal-time contribution'},'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);
sgtitle(t,'Local Boley time-scale sensitivity (screening only)','FontName','Times New Roman','FontSize',11,'FontWeight','bold');
base=fullfile(out_dir,'boley_sensitivity_v25');files=export_sci_figure_v25(fig,base);cols={'Rank','Parameter','Symbol','B_low','B_base','B_high','Span_pct','S_central','S_omega','S_tau','Nonlinearity','Assessment'};files.csv=write_result_table_v25(r.table,[base '.csv'],cols);close(fig);
end
