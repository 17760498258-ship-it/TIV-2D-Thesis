function files=plot_hub_beam_sci_v25(params,modal,out_dir)
%PLOT_HUB_BEAM_SCI_V25 Export planar hub-beam/SADA modal screening.
if nargin<2||isempty(modal),modal=solve_structural_modes_v25(params);end
if nargin<3||isempty(out_dir),out_dir=fullfile(pwd,'results_v25','hub_beam');end
if ~exist(out_dir,'dir'),mkdir(out_dir);end
if ~isfield(params,'I_hub')||~isfinite(params.I_hub)||params.I_hub<=0,error('TIV:HubPlot:MissingInertia','Positive I_hub required.');end
if ~isfield(params,'k_sada')||~isfinite(params.k_sada)||params.k_sada<=0,error('TIV:HubPlot:MissingStiffness','Positive k_sada required.');end
K=logspace(0,7,40);I=logspace(-1,3,40);frK=nan(size(K));macK=frK;hp=frK;bp=frK;BK=frK;DK=frK;
for j=1:numel(K),p=params;p.use_hub_coupling=true;p.k_sada=K(j);q=compute_hub_beam_v25(p,modal);if q.valid,frK(j)=q.freq_ratio;macK(j)=q.MAC;hp(j)=q.hub_kinetic_pct;bp(j)=q.beam_kinetic_pct;BK(j)=q.B_coupled;DK(j)=q.DAF_coupled;end,end
frI=nan(size(I));macI=frI;for j=1:numel(I),p=params;p.use_hub_coupling=true;p.I_hub=I(j);q=compute_hub_beam_v25(p,modal);if q.valid,frI(j)=q.freq_ratio;macI(j)=q.MAC;end,end
fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 18 14]);t=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
ax=nexttile(t,1);semilogx(ax,K,frK,'o-','LineWidth',1.2,'MarkerIndices',1:4:numel(K));yline(ax,1,'k:','HandleVisibility','off');xlabel(ax,'k_{SADA} (N m rad^{-1})');ylabel(ax,'f_{tracked}/f_{cantilever}');title(ax,sprintf('(a) Stiffness sweep at I_{hub}=%.3g kg m^2',params.I_hub));grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,2);hold(ax,'on');semilogx(ax,K,hp,'s-','LineWidth',1.2,'MarkerIndices',1:4:numel(K),'DisplayName','Hub kinetic share');semilogx(ax,K,bp,'^-','LineWidth',1.2,'MarkerIndices',1:4:numel(K),'DisplayName','Beam kinetic share');yline(ax,100,'k:','HandleVisibility','off');xlabel(ax,'k_{SADA} (N m rad^{-1})');ylabel(ax,'Mass-normalized kinetic participation (%)');title(ax,'(b) Tracked-mode participation');legend(ax,'Location','best','Box','off');grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,3);semilogx(ax,I,frI,'d-','LineWidth',1.2,'MarkerIndices',1:4:numel(I));yline(ax,1,'k:','HandleVisibility','off');xlabel(ax,'I_{hub} (kg m^2)');ylabel(ax,'f_{tracked}/f_{cantilever}');title(ax,sprintf('(c) Inertia sweep at k_{SADA}=%.3g N m/rad',params.k_sada));grid(ax,'on');style_sci_axes_v25(ax);
ax=nexttile(t,4);hold(ax,'on');yyaxis(ax,'left');semilogx(ax,K,BK,'o-','LineWidth',1.2,'DisplayName','B_{coupled}');ylabel(ax,'B_{coupled} (RSS screening)');yyaxis(ax,'right');semilogx(ax,K,DK,'s--','LineWidth',1.2,'DisplayName','DAF_{coupled}');ylabel(ax,'DAF_{coupled}');xlabel(ax,'k_{SADA} (N m rad^{-1})');title(ax,'(d) Consequence of tracked frequency');grid(ax,'on');style_sci_axes_v25(ax);
sgtitle(t,'Planar hub-beam/SADA modal screening — not a full rigid-flexible-thermal reproduction','FontName','Times New Roman','FontSize',10.5,'FontWeight','bold');
base=fullfile(out_dir,'hub_beam_modal_screening_v25');files=export_sci_figure_v25(fig,base);
T=table(K(:),frK(:),macK(:),hp(:),bp(:),BK(:),DK(:),'VariableNames',{'k_SADA_Nm_rad','FrequencyRatio','MAC','HubKineticPct','BeamKineticPct','B_coupled','DAF_coupled'});files.csv=[base '_stiffness.csv'];writetable(T,files.csv);T2=table(I(:),frI(:),macI(:),'VariableNames',{'I_hub_kgm2','FrequencyRatio','MAC'});files.csv_inertia=[base '_inertia.csv'];writetable(T2,files.csv_inertia);close(fig);
end
