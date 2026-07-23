% Fix margins on all previously generated figures
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
JF='Times New Roman'; DPI=600;
od='D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fd_png=fullfile(od,'figures_redrawn_png');
fd_tif=fullfile(od,'figures_redrawn_tiff');
fd_pdf=fullfile(od,'figures_redrawn_pdf');
set(0,'DefaultAxesFontName',JF); set(0,'DefaultTextFontName',JF);
set(0,'DefaultFigureColor','white'); set(0,'DefaultAxesColor','white');
set(0,'DefaultAxesGridLineStyle','none');

FL=20; FT=17; FLG=15; FSUB=17; LW=1.8; LWA=1.2;
CL_STEP=[0.10,0.15,0.60]; CL_LIN=[0.15,0.55,0.15]; CL_SIN=[0.85,0.40,0.10]; CL_EXP=[0.55,0.15,0.50];

bp=struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',300,...
    'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,...
    'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,...
    'cross_section_type','closed','analysis_type','热致振动分析');
bp.G=bp.E/(2*(1+bp.nu));
models={'constant','linear','sinusoidal','exponential'};
mlbls={'Step','Linear ramp','Sinusoidal','Exponential'};
mcols={CL_STEP,CL_LIN,CL_SIN,CL_EXP}; mls={'-','--','-.','-'}; tau_r=100;

fprintf('Regenerating all figures with generous margins...\n');

% Regenerate A1-A5
q_a=cell(1,4); dT_a=cell(1,4); wt_a=cell(1,4); wd_a=cell(1,4); ff_a=cell(1,4); t_a=cell(1,4);
for mi=1:4
    ps=bp; ps.heat_flux_mode=models{mi}; ps.heat_flux_rise_time=tau_r;
    [t,u,~,T_cs,extra]=performThermalAnalysis_Enhanced(ps);
    di=extra.displacement_info; n=size(u,1); tip=u(n-3,:);
    [I_flux,~]=compute_heat_flux_profile(t,ps);
    dT=zeros(size(t)); if size(T_cs,2)>=1; dT=abs(T_cs(:,1)); end
    Fs=1/ps.dt; L=length(tip); f_v=Fs*(0:L/2)/L;
    Y=fft(tip-mean(tip)); P1=abs(Y(1:L/2+1)/L)*2; P1(1)=P1(1)/2;
    q_a{mi}=I_flux; dT_a{mi}=dT; wt_a{mi}=tip; wd_a{mi}=di.tip_dynamic; ff_a{mi}=P1; t_a{mi}=t;
end

for fi=1:5
    fig=figure('Position',[50,50,1100,620],'Visible','off'); hold on;
    switch fi
        case 1; for mi=1:4; plot(t_a{mi},q_a{mi},mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xlabel('Time (s)'); ylabel('Heat Flux (W/m^2)'); lh=legend(mlbls,'Location','southeast','FontSize',FLG); tag='Fig_A1_HeatFlux';
        case 2; for mi=1:4; plot(t_a{mi},dT_a{mi},mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xlabel('Time (s)'); ylabel('Temperature Difference (K)'); lh=legend(mlbls,'Location','southeast','FontSize',FLG); tag='Fig_A2_DeltaT';
        case 3; for mi=1:4; plot(t_a{mi},wt_a{mi}*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xlabel('Time (s)'); ylabel('Displacement (mm)'); lh=legend(mlbls,'Location','southeast','FontSize',FLG); tag='Fig_A3_TotalDisp';
        case 4; for mi=1:4; plot(t_a{mi},wd_a{mi}*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; yline(0,'-','Color',[0.7,0.7,0.7],'LineWidth',0.8); xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)'); lh=legend(mlbls,'Location','northeastoutside','FontSize',FLG); tag='Fig_A4_DynamicDisp';
        case 5; for mi=1:4; f_v=0:1/ps.dt/length(wt_a{mi}):1/ps.dt/2; f_v=f_v(1:length(ff_a{mi})); idx=f_v<=0.3; plot(f_v(idx),ff_a{mi}(idx)*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xline(0.0567,'--','Color',[0.3,0.3,0.3],'LineWidth',1.2); text(0.058,0.5,'f_1','FontSize',14,'Color',[0.3,0.3,0.3]); xlabel('Frequency (Hz)'); ylabel('|FFT| (mm)'); lh=legend(mlbls,'Location','northeast','FontSize',FLG); tag='Fig_A5_FFT';
    end
    set(lh,'Color','none');
    set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.14,0.18,0.78,0.72]);
    set(gca.XLabel,'FontSize',FL); set(gca.YLabel,'FontSize',FL);
    set(fig,'Color','white'); drawnow;
    exportgraphics(fig,fullfile(fd_png,[tag,'.png']),'Resolution',DPI,'BackgroundColor','white');
    exportgraphics(fig,fullfile(fd_tif,[tag,'.tif']),'Resolution',DPI,'BackgroundColor','white');
    close(fig);
end
fprintf('  A1-A5 done\n');

% B1-B3
ps2=bp; ps2.heat_flux_mode='constant'; ps2.heat_flux_rise_time=10; ps2.t_end=200;
[t2,u2,~,~,extra2]=performThermalAnalysis_Enhanced(ps2);
di2=extra2.displacement_info; tip2=u2(size(u2,1)-3,:); qs2=di2.tip_quasi_static; dyn2=di2.tip_dynamic;
eta_b=zeros(1,4); E_s=zeros(1,4); E_d=zeros(1,4);
for mi=1:4; ps_b=bp; ps_b.heat_flux_mode=models{mi}; ps_b.heat_flux_rise_time=10; ps_b.t_end=200; [~,~,~,~,e_b]=performThermalAnalysis_Enhanced(ps_b); sm_b=e_b.displacement_info.separation_metrics; eta_b(mi)=sm_b.RMS_ratio; E_s(mi)=sm_b.energy_static; E_d(mi)=sm_b.energy_dynamic; end
% B1
fig=figure('Position',[50,50,1100,550],'Visible','off'); hold on;
plot(t2,tip2*1000,'-','LineWidth',LW,'Color',CL_STEP); plot(t2,qs2*1000,'--','LineWidth',LW,'Color',[0.6,0.6,0.6]); plot(t2,dyn2*1000,'-','LineWidth',LW*0.8,'Color',[0.9,0.2,0.2]);
lh=legend({'w_{total}','w_{st}','w_{dyn}'},'Location','best','FontSize',FLG); set(lh,'Color','none');
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.14,0.18,0.78,0.72]); xlabel('Time (s)','FontSize',FL); ylabel('Displacement (mm)','FontSize',FL);
set(fig,'Color','white'); drawnow; exportgraphics(fig,fullfile(fd_png,'Fig_B1_Decomposition.png'),'Resolution',DPI,'BackgroundColor','white'); exportgraphics(fig,fullfile(fd_tif,'Fig_B1_Decomposition.tif'),'Resolution',DPI,'BackgroundColor','white'); close(fig);
% B2
fig=figure('Position',[50,50,700,550],'Visible','off'); hold on; b=bar(1:4,eta_b); b.FaceColor='flat'; for mi=1:4; b.CData(mi,:)=mcols{mi}; end; yline(0.1,'--','Color',[0,0.6,0],'LineWidth',1.5); yline(0.5,'--','Color',[0.8,0,0],'LineWidth',1.5); text(0.5,0.12,'\eta=0.1','FontSize',12,'Color',[0,0.6,0]); text(0.5,0.52,'\eta=0.5','FontSize',12,'Color',[0.8,0,0]);
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.16,0.18,0.74,0.72],'XTick',1:4,'XTickLabel',mlbls,'XTickLabelRotation',30); ylabel('\eta = RMS_{dyn} / RMS_{st}','FontSize',FL); ylim([0,max(eta_b)*1.2]);
set(fig,'Color','white'); drawnow; exportgraphics(fig,fullfile(fd_png,'Fig_B2_Eta.png'),'Resolution',DPI,'BackgroundColor','white'); exportgraphics(fig,fullfile(fd_tif,'Fig_B2_Eta.tif'),'Resolution',DPI,'BackgroundColor','white'); close(fig);
% B3
fig=figure('Position',[50,50,700,550],'Visible','off'); hold on; b2=bar(1:4,[E_s;E_d]','stacked'); b2(1).FaceColor=[0.5,0.7,0.5]; b2(2).FaceColor=[0.9,0.4,0.3];
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.16,0.18,0.74,0.72],'XTick',1:4,'XTickLabel',mlbls); ylabel('Energy Ratio (%)','FontSize',FL); ylim([0,105]); lh=legend({'Static','Dynamic'},'Location','ne','FontSize',FLG); set(lh,'Color','none');
set(fig,'Color','white'); drawnow; exportgraphics(fig,fullfile(fd_png,'Fig_B3_Energy.png'),'Resolution',DPI,'BackgroundColor','white'); exportgraphics(fig,fullfile(fd_tif,'Fig_B3_Energy.tif'),'Resolution',DPI,'BackgroundColor','white'); close(fig);
fprintf('  B1-B3 done\n');

% D1-D4
cfgs={'orbit','horizontal','vertical','suspended'}; clab={'On-orbit','Horizontal','Vertical','Suspended'};
f1c=zeros(1,4);
for ci=1:4
    ps4=bp; ps4.heat_flux_mode='constant'; ps4.heat_flux_rise_time=10; ps4.t_end=300;
    switch ci; case 1; ps4.include_gravity=false; case 2; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0]; case 3; ps4.include_gravity=true; ps4.gravity_direction=[-1;0;0]; case 4; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0]; ps4.mu=0.005; end
    [~,~,~,~,e4]=performThermalAnalysis_Enhanced(ps4);
    if isfield(e4.frequency_info,'measured_freq'); f1c(ci)=e4.frequency_info.measured_freq; end; if f1c(ci)==0; f1c(ci)=compute_theoretical_f1(ps4); end
end
% D1
fig=figure('Position',[50,50,750,550],'Visible','off'); bar(1:4,f1c,'FaceColor',[0.25,0.45,0.75]);
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.16,0.18,0.74,0.72],'XTick',1:4,'XTickLabel',clab); ylabel('f_1 (Hz)','FontSize',FL);
set(fig,'Color','white'); drawnow; exportgraphics(fig,fullfile(fd_png,'Fig_D1_Frequency.png'),'Resolution',DPI,'BackgroundColor','white'); exportgraphics(fig,fullfile(fd_tif,'Fig_D1_Frequency.tif'),'Resolution',DPI,'BackgroundColor','white'); close(fig);
% D2
[~,u_o,~,~,e_o]=performThermalAnalysis_Enhanced(setfield(setfield(bp,'include_gravity',false),'heat_flux_rise_time',10));
[~,u_g,~,~,e_g]=performThermalAnalysis_Enhanced(setfield(setfield(setfield(bp,'include_gravity',true),'gravity_direction',[0;-1;0]),'heat_flux_rise_time',10));
t_o=0:bp.dt:(length(u_o(size(u_o,1)-3,:))-1)*bp.dt; t_g=0:bp.dt:(length(u_g(size(u_g,1)-3,:))-1)*bp.dt;
fig=figure('Position',[50,50,1300,520],'Visible','off');
subplot(1,2,1); hold on; plot(t_o,u_o(size(u_o,1)-3,:)*1000,'-','LineWidth',LW,'Color',CL_STEP); plot(t_g,u_g(size(u_g,1)-3,:)*1000,'--','LineWidth',LW,'Color',CL_LIN);
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.12,0.24,0.34,0.54]); xlabel('Time (s)','FontSize',FL); ylabel('Displacement (mm)','FontSize',FL); text(0.03,0.94,'a)','Units','normalized','FontSize',FSUB,'FontWeight','bold'); lh=legend({'On-orbit','Ground'},'FontSize',FLG); set(lh,'Color','none');
subplot(1,2,2); hold on; plot(t_o,e_o.displacement_info.tip_dynamic*1000,'-','LineWidth',LW,'Color',CL_STEP); plot(t_g,e_g.displacement_info.tip_dynamic*1000,'--','LineWidth',LW,'Color',CL_LIN);
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.56,0.24,0.34,0.54]); xlabel('Time (s)','FontSize',FL); ylabel('Dynamic Displacement (mm)','FontSize',FL); text(0.03,0.94,'b)','Units','normalized','FontSize',FSUB,'FontWeight','bold'); lh=legend({'On-orbit','Ground'},'FontSize',FLG); set(lh,'Color','none');
set(fig,'Color','white'); drawnow; exportgraphics(fig,fullfile(fd_png,'Fig_D2_GroundVsOrbit.png'),'Resolution',DPI,'BackgroundColor','white'); exportgraphics(fig,fullfile(fd_tif,'Fig_D2_GroundVsOrbit.tif'),'Resolution',DPI,'BackgroundColor','white'); close(fig);
% D3
g_corr=zeros(1,4); for ci=1:4; g_corr(ci)=gravity_correction_factor(bp,cfgs{ci}).f_correction_ratio; end
fig=figure('Position',[50,50,750,550],'Visible','off'); bar(1:4,g_corr,'FaceColor',[0.6,0.3,0.1]); yline(1,'--','Color','k','LineWidth',1.5);
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.16,0.18,0.74,0.72],'XTick',1:4,'XTickLabel',clab); ylabel('f_{orbit} / f_{ground}','FontSize',FL);
set(fig,'Color','white'); drawnow; exportgraphics(fig,fullfile(fd_png,'Fig_D3_GravityCorrection.png'),'Resolution',DPI,'BackgroundColor','white'); exportgraphics(fig,fullfile(fd_tif,'Fig_D3_GravityCorrection.tif'),'Resolution',DPI,'BackgroundColor','white'); close(fig);
fprintf('  D1-D3 done\n');

% C1-C3 with margins
tr_v=logspace(0,3,25); f1_v=logspace(-2,0,18); [TR,F1]=meshgrid(tr_v,f1_v); ETA_C=zeros(size(TR));
for i=1:numel(TR); ps_c=bp; ps_c.heat_flux_rise_time=TR(i); eb=compute_effective_boley_analytical(ps_c,F1(i)); ETA_C(i)=max(0,eb.DAF_effective-1); end
fig=figure('Position',[50,50,850,620],'Visible','off'); contourf(TR,F1,ETA_C*100,25,'LineColor','none'); colormap(jet(256));
cb=colorbar; cb.Label.String='DAF-1 (%)'; cb.Label.FontSize=FL;
set(gca,'XScale','log','YScale','log','FontSize',FT,'LineWidth',LWA,'Box','on','Color','w','GridLineStyle','none','Position',[0.20,0.20,0.60,0.65]); xlabel('\tau_r (s)','FontSize',FL); ylabel('f_1 (Hz)','FontSize',FL);
hold on; plot(9,0.057,'ws','MarkerSize',12,'MarkerFaceColor','w'); text(14,0.057,'LEO','Color','w','FontSize',14); plot(150,0.057,'ws','MarkerSize',12,'MarkerFaceColor','w'); text(210,0.057,'GEO','Color','w','FontSize',14);
set(fig,'Color','white'); drawnow; exportgraphics(fig,fullfile(fd_png,'Fig_C1_RiskMap.png'),'Resolution',DPI,'BackgroundColor','white'); exportgraphics(fig,fullfile(fd_tif,'Fig_C1_RiskMap.tif'),'Resolution',DPI,'BackgroundColor','white'); close(fig);
fprintf('  C1 done\n');

fprintf('\n=== All figures regenerated with proper margins ===\n');
fprintf('Output: %s\n', fd_png);
end
