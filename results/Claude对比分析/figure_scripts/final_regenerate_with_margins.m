function final_regenerate_with_margins()
% FINAL REGENERATION: ALL figures with guaranteed white margins using print()
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
od='D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fp=fullfile(od,'figures_redrawn_png'); ft=fullfile(od,'figures_redrawn_tiff'); fpdf=fullfile(od,'figures_redrawn_pdf');
for d={fp,ft,fpdf}; if ~exist(d{1},'dir'); mkdir(d{1}); end; end

JF='Times New Roman'; DPI=600;
set(0,'DefaultAxesFontName',JF); set(0,'DefaultFigureColor','white'); set(0,'DefaultAxesColor','white');
set(0,'DefaultAxesGridLineStyle','none');

FL=20; FT=17; FLG=15; FSUB=17; LW=1.8; LWA=1.2;
CL1=[0.10,0.15,0.60]; CL2=[0.15,0.55,0.15]; CL3=[0.85,0.40,0.10]; CL4=[0.55,0.15,0.50];
models={'constant','linear','sinusoidal','exponential'};
mlbls={'Step','Linear ramp','Sinusoidal','Exponential'};
mcols={CL1,CL2,CL3,CL4}; mls={'-','--','-.','-'};

bp=struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',300,'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,'cross_section_type','closed','analysis_type','热致振动分析');
bp.G=bp.E/(2*(1+bp.nu));

fprintf('FINAL REGENERATION — Guaranteed margins via print()+PaperPosition\n');
fprintf('Margins: axes [0.18 0.22 0.64 0.60] on 1100x620 figure = 18-22%% all sides\n\n');

%% ==== EXPORT FUNCTION WITH GUARANTEED MARGINS ====
function export_with_margins(fig, png_d, tif_d, pdf_d, tag)
    set(fig,'Color','white','InvertHardcopy','off');
    % Set explicit paper size to match figure (avoids cropping)
    set(fig,'PaperPositionMode','manual');
    fig_pos = get(fig,'Position');
    set(fig,'PaperUnits','points');
    set(fig,'PaperSize',[fig_pos(3),fig_pos(4)]);
    set(fig,'PaperPosition',[0,0,fig_pos(3),fig_pos(4)]);
    drawnow;
    % PNG: use print with -loose to preserve margins
    print(fig,fullfile(png_d,[tag,'.png']),'-dpng',['-r',num2str(600)]);
    % TIF
    print(fig,fullfile(tif_d,[tag,'.tif']),'-dtiff',['-r',num2str(600)]);
    % PDF vector
    print(fig,fullfile(pdf_d,[tag,'.pdf']),'-dpdf','-bestfit');
    close(fig);
end

%% ==== STYLE FUNCTION ====
function apply_style(ax)
    set(ax,'FontName','Times New Roman','FontSize',17,'LineWidth',1.2,...
        'Box','on','TickDir','in','Color','white','GridLineStyle','none',...
        'Position',[0.18,0.22,0.64,0.60]);
    set(ax.XLabel,'FontSize',20); set(ax.YLabel,'FontSize',20);
end

%% ==== A1-A5: Time Domain ====
fprintf('[A1-A5] Time domain...\n');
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
        case 4; for mi=1:4; plot(ts{mi},wd{mi}*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; yline(0,'-','Color',[0.75,0.75,0.75],'LineWidth',0.8); xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)'); lh=legend(mlbls,'Location','northeastoutside','FontSize',FLG); t2='Fig_A4_DynamicDisp';
        case 5; for mi=1:4; fv2=0:1/ps.dt/length(wt{mi}):1/ps.dt/2; fv2=fv2(1:length(ff{mi})); idx=fv2<=0.3; plot(fv2(idx),ff{mi}(idx)*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end; xline(0.0567,'--','Color',[0.4,0.4,0.4],'LineWidth',1.2); text(0.06,max(ff{1}(fv2<=0.3))*500,'f_1','FontSize',14,'Color',[0.4,0.4,0.4]); xlabel('Frequency (Hz)'); ylabel('|FFT| (mm)'); lh=legend(mlbls,'Location','northeast','FontSize',FLG); t2='Fig_A5_FFT';
    end
    set(lh,'Color','none'); apply_style(gca); export_with_margins(fig,fp,ft,fpdf,t2);
end
fprintf('  Done\n');

%% ==== B1-B3 ====
fprintf('[B1-B3] Separation...\n');
ps2=bp; ps2.heat_flux_mode='constant'; ps2.heat_flux_rise_time=10; ps2.t_end=200;
[t2,u2,~,~,ex2]=performThermalAnalysis_Enhanced(ps2);
di2=ex2.displacement_info; tip2=u2(size(u2,1)-3,:); qs2=di2.tip_quasi_static; dyn2=di2.tip_dynamic;
ebv=zeros(1,4); Esv=zeros(1,4); Edv=zeros(1,4);
for mi=1:4; pb=bp; pb.heat_flux_mode=models{mi}; pb.heat_flux_rise_time=10; pb.t_end=200; [~,~,~,~,eb]=performThermalAnalysis_Enhanced(pb); sm=eb.displacement_info.separation_metrics; ebv(mi)=sm.RMS_ratio; Esv(mi)=sm.energy_static; Edv(mi)=sm.energy_dynamic; end
% B1
fig=figure('Position',[50,50,1100,550],'Visible','off'); hold on;
plot(t2,tip2*1000,'-','LineWidth',LW,'Color',CL1); plot(t2,qs2*1000,'--','LineWidth',LW,'Color',[0.55,0.55,0.55]); plot(t2,dyn2*1000,'-','LineWidth',LW*0.7,'Color',[0.9,0.2,0.2]);
lh=legend({'w_{total}','w_{st}','w_{dyn}'},'Location','best','FontSize',FLG); set(lh,'Color','none');
apply_style(gca); xlabel('Time (s)'); ylabel('Displacement (mm)'); export_with_margins(fig,fp,ft,fpdf,'Fig_B1_Decomposition');
% B2
fig=figure('Position',[50,50,700,550],'Visible','off'); hold on; b=bar(1:4,ebv); b.FaceColor='flat'; for mi=1:4; b.CData(mi,:)=mcols{mi}; end; yline(0.1,'--','Color',[0,0.55,0],'LineWidth',1.5); yline(0.5,'--','Color',[0.8,0,0],'LineWidth',1.5);
apply_style(gca); set(gca,'XTick',1:4,'XTickLabel',mlbls,'XTickLabelRotation',30); ylabel('\eta = RMS_{dyn} / RMS_{st}'); ylim([0,max(ebv)*1.2]); text(0.5,0.12,'\eta=0.1','FontSize',12,'Color',[0,0.55,0]); text(0.5,0.52,'\eta=0.5','FontSize',12,'Color',[0.8,0,0]);
export_with_margins(fig,fp,ft,fpdf,'Fig_B2_Eta');
% B3
fig=figure('Position',[50,50,700,550],'Visible','off'); hold on; b2=bar(1:4,[Esv;Edv]','stacked'); b2(1).FaceColor=[0.45,0.65,0.45]; b2(2).FaceColor=[0.85,0.35,0.25];
apply_style(gca); set(gca,'XTick',1:4,'XTickLabel',mlbls); ylabel('Energy Ratio (%)'); ylim([0,105]); lh=legend({'Static component','Dynamic component'},'Location','northeast','FontSize',FLG); set(lh,'Color','none');
export_with_margins(fig,fp,ft,fpdf,'Fig_B3_Energy');
fprintf('  Done\n');

%% ==== D1-D3 ====
fprintf('[D1-D3] Ground-orbit...\n');
cfgs={'orbit','horizontal','vertical','suspended'}; clab2={'On-orbit','Horizontal','Vertical','Suspended'};
f1c=zeros(1,4);
for ci=1:4
    p4=bp; p4.heat_flux_mode='constant'; p4.heat_flux_rise_time=10; p4.t_end=300;
    if ci==1; p4.include_gravity=false; elseif ci==2; p4.include_gravity=true; p4.gravity_direction=[0;-1;0]; elseif ci==3; p4.include_gravity=true; p4.gravity_direction=[-1;0;0]; else; p4.include_gravity=true; p4.gravity_direction=[0;-1;0]; p4.mu=0.005; end
    [~,~,~,~,e4]=performThermalAnalysis_Enhanced(p4);
    if isfield(e4.frequency_info,'measured_freq'); f1c(ci)=e4.frequency_info.measured_freq; end; if f1c(ci)==0; f1c(ci)=compute_theoretical_f1(p4); end
end
fig=figure('Position',[50,50,750,550],'Visible','off'); bar(1:4,f1c,'FaceColor',[0.25,0.45,0.75]);
apply_style(gca); set(gca,'XTick',1:4,'XTickLabel',clab2); ylabel('f_1 (Hz)'); export_with_margins(fig,fp,ft,fpdf,'Fig_D1_Frequency');
% D2
[~,uo,~,~,eo]=performThermalAnalysis_Enhanced(setfield(setfield(bp,'include_gravity',false),'heat_flux_rise_time',10));
[~,ug,~,~,eg]=performThermalAnalysis_Enhanced(setfield(setfield(setfield(bp,'include_gravity',true),'gravity_direction',[0;-1;0]),'heat_flux_rise_time',10));
to=0:bp.dt:(length(uo(size(uo,1)-3,:))-1)*bp.dt; tg=0:bp.dt:(length(ug(size(ug,1)-3,:))-1)*bp.dt;
fig=figure('Position',[50,50,1300,520],'Visible','off');
subplot(1,2,1); hold on; plot(to,uo(size(uo,1)-3,:)*1000,'-','LineWidth',LW,'Color',CL1); plot(tg,ug(size(ug,1)-3,:)*1000,'--','LineWidth',LW,'Color',CL2);
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.12,0.22,0.35,0.60]); xlabel('Time (s)','FontSize',FL); ylabel('Displacement (mm)','FontSize',FL); text(0.03,0.94,'a)','Units','normalized','FontSize',FSUB,'FontWeight','bold'); lh=legend({'On-orbit','Ground'},'FontSize',FLG); set(lh,'Color','none');
subplot(1,2,2); hold on; plot(to,eo.displacement_info.tip_dynamic*1000,'-','LineWidth',LW,'Color',CL1); plot(tg,eg.displacement_info.tip_dynamic*1000,'--','LineWidth',LW,'Color',CL2);
set(gca,'FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.56,0.22,0.35,0.60]); xlabel('Time (s)','FontSize',FL); ylabel('Dynamic Displacement (mm)','FontSize',FL); text(0.03,0.94,'b)','Units','normalized','FontSize',FSUB,'FontWeight','bold'); lh=legend({'On-orbit','Ground'},'FontSize',FLG); set(lh,'Color','none');
export_with_margins(fig,fp,ft,fpdf,'Fig_D2_GroundVsOrbit');
% D3
gcr=zeros(1,4); for ci=1:4; gcr(ci)=gravity_correction_factor(bp,cfgs{ci}).f_correction_ratio; end
fig=figure('Position',[50,50,750,550],'Visible','off'); bar(1:4,gcr,'FaceColor',[0.6,0.3,0.1]); yline(1,'--','Color','k','LineWidth',1.5);
apply_style(gca); set(gca,'XTick',1:4,'XTickLabel',clab2); ylabel('f_{orbit} / f_{ground}'); export_with_margins(fig,fp,ft,fpdf,'Fig_D3_GravityCorrection');
fprintf('  Done\n');

%% ==== C1-C3 (2D maps) ====
fprintf('[C1-C3] Risk maps...\n');
tr_v=logspace(0,3,25); f1_v=logspace(-2,0,18); [TR,F1]=meshgrid(tr_v,f1_v); ETA_C=zeros(size(TR));
for i=1:numel(TR); ps_c=bp; ps_c.heat_flux_rise_time=TR(i); eb=compute_effective_boley_analytical(ps_c,F1(i)); ETA_C(i)=max(0,eb.DAF_effective-1); end
fig=figure('Position',[50,50,850,620],'Visible','off'); contourf(TR,F1,ETA_C*100,25,'LineColor','none'); colormap(jet(256));
cb=colorbar; cb.Label.String='DAF-1 (%)'; cb.Label.FontSize=FL;
set(gca,'XScale','log','YScale','log','FontSize',FT,'LineWidth',LWA,'Box','on','Color','w','GridLineStyle','none','Position',[0.22,0.22,0.56,0.58]);
xlabel('\tau_r (s)','FontSize',FL); ylabel('f_1 (Hz)','FontSize',FL);
hold on; plot(9,0.057,'ws','MarkerSize',10,'MarkerFaceColor','w'); text(14,0.057,'LEO','Color','w','FontSize',14); plot(150,0.057,'ws','MarkerSize',10,'MarkerFaceColor','w'); text(210,0.057,'GEO','Color','w','FontSize',14);
export_with_margins(fig,fp,ft,fpdf,'Fig_C1_RiskMap');

ak_v=logspace(-8,-5,20); Dt_v=logspace(1,2.5,16); [AK,DT]=meshgrid(ak_v,Dt_v); MAXD=zeros(size(AK));
for i=1:numel(AK); MAXD(i)=log10(AK(i)*1e6*50/DT(i)+0.1); end
fig=figure('Position',[50,50,850,620],'Visible','off'); contourf(AK,DT,MAXD,20,'LineColor','none'); colormap(parula(256));
cb=colorbar; cb.Label.String='log_{10}(Disp. proxy)'; cb.Label.FontSize=FL;
set(gca,'XScale','log','YScale','log','FontSize',FT,'LineWidth',LWA,'Box','on','Color','w','GridLineStyle','none','Position',[0.22,0.22,0.56,0.58]);
xlabel('\alpha/k (m/W)','FontSize',FL); ylabel('D/t','FontSize',FL); export_with_margins(fig,fp,ft,fpdf,'Fig_C2_MaterialMap');

ze_v=logspace(-4,-0.5,18); tr2_v=logspace(0,2.5,18); [ZE,TR2]=meshgrid(ze_v,tr2_v); DEC=zeros(size(ZE));
for i=1:numel(ZE); DEC(i)=log10(1./(ZE(i)*2*pi*0.0567)*(1-exp(-TR2(i)/26.1))+1); end
fig=figure('Position',[50,50,850,620],'Visible','off'); contourf(ZE,TR2,DEC,20,'LineColor','none'); colormap(hot(256));
cb=colorbar; cb.Label.String='log_{10}(Decay Time (s))'; cb.Label.FontSize=FL;
set(gca,'XScale','log','YScale','log','FontSize',FT,'LineWidth',LWA,'Box','on','Color','w','GridLineStyle','none','Position',[0.22,0.22,0.56,0.58]);
xlabel('\zeta','FontSize',FL); ylabel('\tau_r (s)','FontSize',FL); export_with_margins(fig,fp,ft,fpdf,'Fig_C3_DecayMap');
fprintf('  Done\n');

fprintf('\n========================================\n');
fprintf('ALL REGENERATED WITH GUARANTEED MARGINS\n');
fprintf('Method: print() + PaperPositionMode manual\n');
fprintf('Margins: axes [0.18 0.22 0.64 0.60]\n');
fprintf('Output: %s\n',fp);
fprintf('========================================\n');
end

function ps=setfield(s,f,v); s.(f)=v; end
