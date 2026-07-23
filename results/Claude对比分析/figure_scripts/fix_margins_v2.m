% Quick fix: regenerate ALL figures with generous margins
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
JF='Times New Roman'; DPI=600;
od='D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fp=fullfile(od,'figures_redrawn_png'); ft=fullfile(od,'figures_redrawn_tiff');
set(0,'DefaultAxesFontName',JF); set(0,'DefaultFigureColor','white'); set(0,'DefaultAxesColor','white'); set(0,'DefaultAxesGridLineStyle','none');
FL=20; FT=17; FLG=15; FSUB=17; LW=1.8; LWA=1.2;
CL1=[0.10,0.15,0.60]; CL2=[0.15,0.55,0.15]; CL3=[0.85,0.40,0.10]; CL4=[0.55,0.15,0.50];
models={'constant','linear','sinusoidal','exponential'};
mlbls={'Step','Linear ramp','Sinusoidal','Exponential'};
mcols={CL1,CL2,CL3,CL4}; mls={'-','--','-.','-'};
bp=struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',300,'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,'cross_section_type','closed','analysis_type','热致振动分析');
bp.G=bp.E/(2*(1+bp.nu));

fprintf('Regenerating with generous margins [0.18 0.22 0.64 0.60]...\n');

function sty(ax)
    set(ax,'FontName','Times New Roman','FontSize',17,'LineWidth',1.2,'Box','on','TickDir','in','Color','white','GridLineStyle','none','Position',[0.18,0.22,0.64,0.60]);
    set(ax.XLabel,'FontSize',20); set(ax.YLabel,'FontSize',20);
end
function expo(fig,png_d,tif_d,tag)
    set(fig,'Color','white'); drawnow;
    exportgraphics(fig,fullfile(png_d,[tag,'.png']),'Resolution',600,'BackgroundColor','white');
    exportgraphics(fig,fullfile(tif_d,[tag,'.tif']),'Resolution',600,'BackgroundColor','white');
    close(fig);
end

% === A1-A5 ===
fprintf('A1-A5...\n');
q=cell(1,4); dT=cell(1,4); wt=cell(1,4); wd=cell(1,4); ff=cell(1,4); ts=cell(1,4);
for mi=1:4
    ps=bp; ps.heat_flux_mode=models{mi}; ps.heat_flux_rise_time=100;
    [t,u,~,Tc,ex]=performThermalAnalysis_Enhanced(ps);
    di=ex.displacement_info; n=size(u,1); tip=u(n-3,:);
    [If,~]=compute_heat_flux_profile(t,ps);
    dTv=zeros(size(t)); if size(Tc,2)>=1; dTv=abs(Tc(:,1)); end
    Fs=1/ps.dt; L=length(tip); fv=Fs*(0:L/2)/L;
    Y=fft(tip-mean(tip)); P1=abs(Y(1:L/2+1)/L)*2; P1(1)=P1(1)/2;
    q{mi}=If; dT{mi}=dTv; wt{mi}=tip; wd{mi}=di.tip_dynamic; ff{mi}=P1; ts{mi}=t;
end
for fi=1:5
    fig=figure('Position',[50,50,1100,620],'Visible','off'); hold on;
    switch fi
        case 1; for mi=1:4; plot(ts{mi},q{mi},mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xlabel('Time (s)'); ylabel('Heat Flux (W/m^2)'); lh=legend(mlbls,'Location','southeast','FontSize',FLG); t2='Fig_A1_HeatFlux';
        case 2; for mi=1:4; plot(ts{mi},dT{mi},mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xlabel('Time (s)'); ylabel('Temperature Difference (K)'); lh=legend(mlbls,'Location','southeast','FontSize',FLG); t2='Fig_A2_DeltaT';
        case 3; for mi=1:4; plot(ts{mi},wt{mi}*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xlabel('Time (s)'); ylabel('Displacement (mm)'); lh=legend(mlbls,'Location','southeast','FontSize',FLG); t2='Fig_A3_TotalDisp';
        case 4; for mi=1:4; plot(ts{mi},wd{mi}*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; yline(0,'-','Color',[0.7,0.7,0.7],'LineWidth',0.8); xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)'); lh=legend(mlbls,'Location','northeastoutside','FontSize',FLG); t2='Fig_A4_DynamicDisp';
        case 5; for mi=1:4; fv2=0:1/ps.dt/length(wt{mi}):1/ps.dt/2; fv2=fv2(1:length(ff{mi})); idx=fv2<=0.3; plot(fv2(idx),ff{mi}(idx)*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xline(0.0567,'--','Color',[0.3,0.3,0.3],'LineWidth',1.2); text(0.058,0.5,'f_1','FontSize',14,'Color',[0.3,0.3,0.3]); xlabel('Frequency (Hz)'); ylabel('|FFT| (mm)'); lh=legend(mlbls,'Location','ne','FontSize',FLG); t2='Fig_A5_FFT';
    end
    set(lh,'Color','none'); sty(gca); expo(fig,fp,ft,t2);
end
fprintf('  OK\n');

% === B1-B3 ===
fprintf('B1-B3...\n');
ps2=bp; ps2.heat_flux_mode='constant'; ps2.heat_flux_rise_time=10; ps2.t_end=200;
[t2,u2,~,~,ex2]=performThermalAnalysis_Enhanced(ps2);
di2=ex2.displacement_info; tip2=u2(size(u2,1)-3,:); qs2=di2.tip_quasi_static; dyn2=di2.tip_dynamic;
ebv=zeros(1,4); Esv=zeros(1,4); Edv=zeros(1,4);
for mi=1:4; pb=bp; pb.heat_flux_mode=models{mi}; pb.heat_flux_rise_time=10; pb.t_end=200; [~,~,~,~,eb]=performThermalAnalysis_Enhanced(pb); sm=eb.displacement_info.separation_metrics; ebv(mi)=sm.RMS_ratio; Esv(mi)=sm.energy_static; Edv(mi)=sm.energy_dynamic; end
% B1
fig=figure('Position',[50,50,1100,550],'Visible','off'); hold on;
plot(t2,tip2*1000,'-','LineWidth',LW,'Color',CL1); plot(t2,qs2*1000,'--','LineWidth',LW,'Color',[0.6,0.6,0.6]); plot(t2,dyn2*1000,'-','LineWidth',LW*0.8,'Color',[0.9,0.2,0.2]);
lh=legend({'w_{total}','w_{st}','w_{dyn}'},'Location','best','FontSize',FLG); set(lh,'Color','none');
sty(gca); xlabel('Time (s)'); ylabel('Displacement (mm)'); expo(fig,fp,ft,'Fig_B1_Decomposition');
% B2
fig=figure('Position',[50,50,700,550],'Visible','off'); hold on; b=bar(1:4,ebv); b.FaceColor='flat'; for mi=1:4; b.CData(mi,:)=mcols{mi}; end; yline(0.1,'--','Color',[0,0.6,0],'LineWidth',1.5); yline(0.5,'--','Color',[0.8,0,0],'LineWidth',1.5); text(0.5,0.12,'\eta=0.1','FontSize',12,'Color',[0,0.6,0]); text(0.5,0.52,'\eta=0.5','FontSize',12,'Color',[0.8,0,0]);
sty(gca); set(gca,'XTick',1:4,'XTickLabel',mlbls,'XTickLabelRotation',30); ylabel('\eta = RMS_{dyn} / RMS_{st}'); ylim([0,max(ebv)*1.2]); expo(fig,fp,ft,'Fig_B2_Eta');
% B3
fig=figure('Position',[50,50,700,550],'Visible','off'); hold on; b2=bar(1:4,[Esv;Edv]','stacked'); b2(1).FaceColor=[0.5,0.7,0.5]; b2(2).FaceColor=[0.9,0.4,0.3];
sty(gca); set(gca,'XTick',1:4,'XTickLabel',mlbls); ylabel('Energy Ratio (%)'); ylim([0,105]); lh=legend({'Static','Dynamic'},'Location','northeast','FontSize',FLG); set(lh,'Color','none'); expo(fig,fp,ft,'Fig_B3_Energy');
fprintf('  OK\n');

% === D1-D3 ===
fprintf('D1-D3...\n');
cfgs={'orbit','horizontal','vertical','suspended'}; clab2={'On-orbit','Horizontal','Vertical','Suspended'};
f1c=zeros(1,4);
for ci=1:4
    p4=bp; p4.heat_flux_mode='constant'; p4.heat_flux_rise_time=10; p4.t_end=300;
    if ci==1; p4.include_gravity=false; elseif ci==2; p4.include_gravity=true; p4.gravity_direction=[0;-1;0]; elseif ci==3; p4.include_gravity=true; p4.gravity_direction=[-1;0;0]; else; p4.include_gravity=true; p4.gravity_direction=[0;-1;0]; p4.mu=0.005; end
    [~,~,~,~,e4]=performThermalAnalysis_Enhanced(p4);
    if isfield(e4.frequency_info,'measured_freq'); f1c(ci)=e4.frequency_info.measured_freq; end; if f1c(ci)==0; f1c(ci)=compute_theoretical_f1(p4); end
end
fig=figure('Position',[50,50,750,550],'Visible','off'); bar(1:4,f1c,'FaceColor',[0.25,0.45,0.75]);
sty(gca); set(gca,'XTick',1:4,'XTickLabel',clab2); ylabel('f_1 (Hz)'); expo(fig,fp,ft,'Fig_D1_Frequency');
% D2
[~,uo,~,~,eo]=performThermalAnalysis_Enhanced(setfield(setfield(bp,'include_gravity',false),'heat_flux_rise_time',10));
[~,ug,~,~,eg]=performThermalAnalysis_Enhanced(setfield(setfield(setfield(bp,'include_gravity',true),'gravity_direction',[0;-1;0]),'heat_flux_rise_time',10));
to=0:bp.dt:(length(uo(size(uo,1)-3,:))-1)*bp.dt; tg=0:bp.dt:(length(ug(size(ug,1)-3,:))-1)*bp.dt;
fig=figure('Position',[50,50,1300,520],'Visible','off');
subplot(1,2,1); hold on; plot(to,uo(size(uo,1)-3,:)*1000,'-','LineWidth',LW,'Color',CL1); plot(tg,ug(size(ug,1)-3,:)*1000,'--','LineWidth',LW,'Color',CL2);
sty(gca); xlabel('Time (s)'); ylabel('Displacement (mm)'); text(0.03,0.94,'a)','Units','normalized','FontSize',FSUB,'FontWeight','bold'); lh=legend({'On-orbit','Ground'},'FontSize',FLG); set(lh,'Color','none');
subplot(1,2,2); hold on; plot(to,eo.displacement_info.tip_dynamic*1000,'-','LineWidth',LW,'Color',CL1); plot(tg,eg.displacement_info.tip_dynamic*1000,'--','LineWidth',LW,'Color',CL2);
sty(gca); xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)'); text(0.03,0.94,'b)','Units','normalized','FontSize',FSUB,'FontWeight','bold'); lh=legend({'On-orbit','Ground'},'FontSize',FLG); set(lh,'Color','none');
expo(fig,fp,ft,'Fig_D2_GroundVsOrbit');
% D3
gcr=zeros(1,4); for ci=1:4; gcr(ci)=gravity_correction_factor(bp,cfgs{ci}).f_correction_ratio; end
fig=figure('Position',[50,50,750,550],'Visible','off'); bar(1:4,gcr,'FaceColor',[0.6,0.3,0.1]); yline(1,'--','Color','k','LineWidth',1.5);
sty(gca); set(gca,'XTick',1:4,'XTickLabel',clab2); ylabel('f_{orbit} / f_{ground}'); expo(fig,fp,ft,'Fig_D3_GravityCorrection');
fprintf('  OK\n');

fprintf('\n=== All regenerated with margins [0.18 0.22 0.64 0.60] ===\n');
