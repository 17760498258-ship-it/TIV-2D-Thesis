function files=plot_separation_sci_v25(r,out_dir)
%PLOT_SEPARATION_SCI_V25 Export strict quasi-static/dynamic separation.
if nargin<2||isempty(out_dir),out_dir=fullfile(pwd,'results_v25','separation');end
if ~exist(out_dir,'dir'),mkdir(out_dir);end
n=numel(r.cases);x=1:n;etaP=nan(1,n);etaL=nan(1,n);rms=nan(1,n);Cq=nan(1,n);Cd=nan(1,n);Cc=nan(1,n);
for i=1:n,c=r.cases{i};if c.valid,etaP(i)=c.post.eta;etaL(i)=c.late.eta;rms(i)=1000*c.post.RMS_dyn;Cq(i)=100*c.post.C_qs;Cd(i)=100*c.post.C_dyn;Cc(i)=100*c.post.C_cross;end,end
fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 18 13]);t=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
ax=nexttile(t,1);hold(ax,'on');plot(ax,x,etaP,'o-','LineWidth',1.3,'DisplayName','Post-transition');plot(ax,x,etaL,'s--','LineWidth',1.3,'DisplayName','Late window');yline(ax,0.1,'k:','\eta=0.1','HandleVisibility','off');yline(ax,0.5,'k-.','\eta=0.5','HandleVisibility','off');set(ax,'YScale','log','XTick',x,'XTickLabel',r.labels);ylabel(ax,'\eta=RMS_{dyn}/RMS_{qs}');title(ax,'(a) Separation ratio');legend(ax,'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,2);plot(ax,x,rms,'o-','LineWidth',1.3);set(ax,'YScale','log','XTick',x,'XTickLabel',r.labels);ylabel(ax,'Dynamic RMS (mm)');title(ax,'(b) Absolute dynamic response');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,3,[1 2]);hold(ax,'on');yyaxis(ax,'left');plot(ax,x,Cq,'ko-','LineWidth',1.3,'MarkerFaceColor','w');ylabel(ax,'C_{qs} (%)');yyaxis(ax,'right');bar(ax,x,[Cd(:),Cc(:)],'grouped');ylabel(ax,'C_{dyn}, C_{cross} (%)');yline(ax,0,'k:','HandleVisibility','off');set(ax,'XTick',x,'XTickLabel',r.labels);title(ax,'(c) Strict displacement mean-square decomposition');legend(ax,{'C_{qs}','C_{dyn}','C_{cross}'},'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);
text(ax,0.01,0.03,'These terms are displacement mean-square contributions, not kinetic/strain energy.', 'Units','normalized','FontName','Times New Roman','FontSize',7);
sgtitle(t,'Quasi-static and dynamic displacement separation','FontName','Times New Roman','FontSize',11,'FontWeight','bold');
base=fullfile(out_dir,'separation_metrics_v25');files=export_sci_figure_v25(fig,base);cols={'Model','RiseDefinition','RMS_qs_mm','RMS_dyn_mm','Eta_post','Class','DAF_Boley','DAF_extracted','P_dyn_pct','C_dyn_pct','Valid','ReconstructionError'};files.csv=write_result_table_v25(r.table,[base '.csv'],cols);close(fig);
end
