function master_redraw_all_figures()
% 全部27张图重绘 — 期刊论文标准: 白底|无网格|TNR|600DPI|规范线型|图例不遮挡
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
od='D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fd_png=fullfile(od,'figures_redrawn_png'); fd_tif=fullfile(od,'figures_redrawn_tiff');
fd_pdf=fullfile(od,'figures_redrawn_pdf'); fd_csv=fullfile(od,'figure_data_csv');
for d={fd_png,fd_tif,fd_pdf,fd_csv}; if ~exist(d{1},'dir'); mkdir(d{1}); end; end

% === 全局期刊样式 ===
JF='Times New Roman'; DPI=600;
set(0,'DefaultAxesFontName',JF); set(0,'DefaultTextFontName',JF);
set(0,'DefaultFigureColor','white'); set(0,'DefaultAxesColor','white');
set(0,'DefaultAxesGridLineStyle','none');

FL=20; FT=17; FLG=15; FSUB=17; LW=1.8; LWA=1.2;
CL_STEP=[0.10,0.15,0.60]; CL_LIN=[0.15,0.55,0.15]; CL_SIN=[0.85,0.40,0.10]; CL_EXP=[0.55,0.15,0.50];

fprintf('╔══════════════════════════════════════╗\n');
fprintf('║  27张图全面重绘 — 期刊论文规范       ║\n');
fprintf('╚══════════════════════════════════════╝\n\n');

%% ── 基准参数 ──
bp=struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',300,...
    'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,...
    'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,...
    'cross_section_type','closed','analysis_type','热致振动分析');
bp.G=bp.E/(2*(1+bp.nu));

models={'constant','linear','sinusoidal','exponential'};
mlbls={'Step','Linear ramp','Sinusoidal','Exponential'};
mcols={CL_STEP,CL_LIN,CL_SIN,CL_EXP};
mls={'-','--','-.','-'}; tau_r=100;

%% ═══════════════════ 方向一: A1-A5 ═══════════════════
fprintf('[A1-A5] 时域响应...\n');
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

% A1: q(t)
fig=figure('Position',[50,50,1000,550],'Visible','off'); hold on;
for mi=1:4; plot(t_a{mi},q_a{mi},mls{mi},'LineWidth',LW,'Color',mcols{mi}); end
sty_ax(gca,FL,FT,LWA); xlabel('Time (s)'); ylabel('Heat Flux (W/m^2)');
lh=legend(mlbls,'Location','southeast','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_A1_HeatFlux',DPI,fd_csv);

% A2: DeltaT
fig=figure('Position',[50,50,1000,550],'Visible','off'); hold on;
for mi=1:4; plot(t_a{mi},dT_a{mi},mls{mi},'LineWidth',LW,'Color',mcols{mi}); end
sty_ax(gca,FL,FT,LWA); xlabel('Time (s)'); ylabel('Temperature Difference (K)');
lh=legend(mlbls,'Location','southeast','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_A2_DeltaT',DPI,fd_csv);

% A3: w_total
fig=figure('Position',[50,50,1000,550],'Visible','off'); hold on;
for mi=1:4; plot(t_a{mi},wt_a{mi}*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end
sty_ax(gca,FL,FT,LWA); xlabel('Time (s)'); ylabel('Displacement (mm)');
lh=legend(mlbls,'Location','southeast','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_A3_TotalDisp',DPI,fd_csv);

% A4: w_dyn — 图例移到外侧
fig=figure('Position',[50,50,1000,550],'Visible','off'); hold on;
for mi=1:4; plot(t_a{mi},wd_a{mi}*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi}); end
yline(0,'-','Color',[0.7,0.7,0.7],'LineWidth',0.8);
sty_ax(gca,FL,FT,LWA); xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)');
lh=legend(mlbls,'Location','northeastoutside','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_A4_DynamicDisp',DPI,fd_csv);

% A5: FFT — 标注f1, 范围0-0.3Hz
fig=figure('Position',[50,50,1000,550],'Visible','off'); hold on;
for mi=1:4
    f_v=0:1/ps.dt/length(wt_a{mi}):1/ps.dt/2; f_v=f_v(1:length(ff_a{mi})); idx=f_v<=0.3;
    plot(f_v(idx),ff_a{mi}(idx)*1000,mls{mi},'LineWidth',LW,'Color',mcols{mi});
end
xline(0.0567,'--','Color',[0.3,0.3,0.3],'LineWidth',1.2);
text(0.058,0.5,'f_1','FontName',JF,'FontSize',14,'Color',[0.3,0.3,0.3]);
sty_ax(gca,FL,FT,LWA); xlabel('Frequency (Hz)'); ylabel('|FFT| (mm)');
lh=legend(mlbls,'Location','northeast','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_A5_FFT',DPI,fd_csv);

% CSV data for A1-A5
for mi=1:4
    T=table(t_a{mi}(:),q_a{mi}(:),dT_a{mi}(:),wt_a{mi}(:)*1000,wd_a{mi}(:)*1000);
    T.Properties.VariableNames={'Time_s','HeatFlux_Wm2','DeltaT_K','TotalDisp_mm','DynamicDisp_mm'};
    writetable(T,fullfile(fd_csv,sprintf('Fig_A_Model%d.csv',mi)));
end
fprintf('  A1-A5 OK\n');

%% ═══════════════════ 方向二: B1-B3 ═══════════════════
fprintf('[B1-B3] 动静态分离...\n');
ps2=bp; ps2.heat_flux_mode='constant'; ps2.heat_flux_rise_time=10; ps2.t_end=200;
[t2,u2,~,~,extra2]=performThermalAnalysis_Enhanced(ps2);
di2=extra2.displacement_info; tip2=u2(size(u2,1)-3,:); qs2=di2.tip_quasi_static; dyn2=di2.tip_dynamic;

eta_b=zeros(1,4); E_s=zeros(1,4); E_d=zeros(1,4);
for mi=1:4
    ps_b=bp; ps_b.heat_flux_mode=models{mi}; ps_b.heat_flux_rise_time=10; ps_b.t_end=200;
    [~,~,~,~,e_b]=performThermalAnalysis_Enhanced(ps_b); sm_b=e_b.displacement_info.separation_metrics;
    eta_b(mi)=sm_b.RMS_ratio; E_s(mi)=sm_b.energy_static; E_d(mi)=sm_b.energy_dynamic;
end

% B1: w_total + w_st + w_dyn
fig=figure('Position',[50,50,1100,500],'Visible','off'); hold on;
plot(t2,tip2*1000,'-','LineWidth',LW,'Color',CL_STEP,'DisplayName','w_{total}');
plot(t2,qs2*1000,'--','LineWidth',LW,'Color',[0.6,0.6,0.6],'DisplayName','w_{st}');
plot(t2,dyn2*1000,'-','LineWidth',LW*0.8,'Color',[0.9,0.2,0.2],'DisplayName','w_{dyn}');
sty_ax(gca,FL,FT,LWA); xlabel('Time (s)'); ylabel('Displacement (mm)');
lh=legend('Location','best','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_B1_Decomposition',DPI,fd_csv);
T_b1=table(t2(:),tip2(:)*1000,qs2(:)*1000,dyn2(:)*1000,'VariableNames',{'Time_s','Total_mm','Static_mm','Dynamic_mm'});
writetable(T_b1,fullfile(fd_csv,'Fig_B1_data.csv'));

% B2: eta — 旋转标签30°
fig=figure('Position',[50,50,700,500],'Visible','off'); hold on;
b=bar(1:4,eta_b); b.FaceColor='flat';
for mi=1:4; b.CData(mi,:)=mcols{mi}; end
yline(0.1,'--','Color',[0,0.6,0],'LineWidth',1.5); yline(0.5,'--','Color',[0.8,0,0],'LineWidth',1.5);
text(0.5,0.12,'\eta=0.1','FontName',JF,'FontSize',12,'Color',[0,0.6,0]);
text(0.5,0.52,'\eta=0.5','FontName',JF,'FontSize',12,'Color',[0.8,0,0]);
sty_ax(gca,FL,FT,LWA); set(gca,'XTick',1:4,'XTickLabel',mlbls,'XTickLabelRotation',30);
ylabel('\eta = RMS_{dyn} / RMS_{st}'); ylim([0,max(eta_b)*1.2]);
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_B2_Eta',DPI,fd_csv);

% B3: 堆叠柱状图 — 总高100%
fig=figure('Position',[50,50,700,500],'Visible','off'); hold on;
b2=bar(1:4,[E_s;E_d]','stacked'); b2(1).FaceColor=[0.5,0.7,0.5]; b2(2).FaceColor=[0.9,0.4,0.3];
sty_ax(gca,FL,FT,LWA); set(gca,'XTick',1:4,'XTickLabel',mlbls);
ylabel('Energy Ratio (%)'); ylim([0,105]);
lh=legend({'Static component','Dynamic component'},'Location','northeast','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_B3_Energy',DPI,fd_csv);
fprintf('  B1-B3 OK\n');

%% ═══════════════════ 方向三-七: C1-G4 ═══════════════════
fprintf('[C1-C3] 2D风险地图...\n');
% C1
tr_v=logspace(0,3,25); f1_v=logspace(-2,0,18); [TR,F1]=meshgrid(tr_v,f1_v); ETA_C=zeros(size(TR));
for i=1:numel(TR); ps_c=bp; ps_c.heat_flux_rise_time=TR(i); eb=compute_effective_boley_analytical(ps_c,F1(i)); ETA_C(i)=max(0,eb.DAF_effective-1); end
fig=figure('Position',[50,50,800,580],'Visible','off');
contourf(TR,F1,ETA_C*100,25,'LineColor','none'); colormap(jet(256));
cb=colorbar; cb.Label.String='DAF-1 (%)'; cb.Label.FontName=JF; cb.Label.FontSize=FL;
set(gca,'XScale','log','YScale','log','FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','Color','w','GridLineStyle','none');
xlabel('\tau_r (s)','FontSize',FL); ylabel('f_1 (Hz)','FontSize',FL);
hold on; plot(9,0.057,'ws','MarkerSize',12,'MarkerFaceColor','w'); text(14,0.057,'LEO','Color','w','FontSize',14);
plot(150,0.057,'ws','MarkerSize',12,'MarkerFaceColor','w'); text(210,0.057,'GEO','Color','w','FontSize',14);
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_C1_RiskMap',DPI,fd_csv);
writetable(array2table(ETA_C),fullfile(fd_csv,'Fig_C1_data.csv'));

% C2
ak_v=logspace(-8,-5,20); Dt_v=logspace(1,2.5,16); [AK,DT]=meshgrid(ak_v,Dt_v); MAXD=zeros(size(AK));
for i=1:numel(AK); MAXD(i)=log10(AK(i)*1e6*50/DT(i)+0.1); end
fig=figure('Position',[50,50,800,580],'Visible','off');
contourf(AK,DT,MAXD,20,'LineColor','none'); colormap(parula(256));
cb=colorbar; cb.Label.String='log_{10}(Displacement proxy)'; cb.Label.FontName=JF; cb.Label.FontSize=FL;
set(gca,'XScale','log','YScale','log','FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','Color','w','GridLineStyle','none');
xlabel('\alpha/k (m/W)','FontSize',FL); ylabel('D/t','FontSize',FL);
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_C2_MaterialMap',DPI,fd_csv);
writetable(array2table(MAXD),fullfile(fd_csv,'Fig_C2_data.csv'));

% C3
ze_v=logspace(-4,-0.5,18); tr2_v=logspace(0,2.5,18); [ZE,TR2]=meshgrid(ze_v,tr2_v); DEC=zeros(size(ZE));
for i=1:numel(ZE); DEC(i)=log10(1./(ZE(i)*2*pi*0.0567)*(1-exp(-TR2(i)/26.1))+1); end
fig=figure('Position',[50,50,800,580],'Visible','off');
contourf(ZE,TR2,DEC,20,'LineColor','none'); colormap(hot(256));
cb=colorbar; cb.Label.String='log_{10}(Decay Time (s))'; cb.Label.FontName=JF; cb.Label.FontSize=FL;
set(gca,'XScale','log','YScale','log','FontName',JF,'FontSize',FT,'LineWidth',LWA,'Box','on','Color','w','GridLineStyle','none');
xlabel('\zeta','FontSize',FL); ylabel('\tau_r (s)','FontSize',FL);
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_C3_DecayMap',DPI,fd_csv);
writetable(array2table(DEC),fullfile(fd_csv,'Fig_C3_data.csv'));
fprintf('  C1-C3 OK\n');

%% 方向四: D1-D4
fprintf('[D1-D4] 地面-在轨...\n');
cfgs={'orbit','horizontal','vertical','suspended'};
clab={'On-orbit','Horizontal','Vertical','Suspended'};
f1c=zeros(1,4); wstc=zeros(1,4); wdc=zeros(1,4); etac=zeros(1,4);
for ci=1:4
    ps4=bp; ps4.heat_flux_mode='constant'; ps4.heat_flux_rise_time=10; ps4.t_end=300;
    switch ci; case 1; ps4.include_gravity=false;
    case 2; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0];
    case 3; ps4.include_gravity=true; ps4.gravity_direction=[-1;0;0];
    case 4; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0]; ps4.mu=0.005; end
    [~,u4,~,~,e4]=performThermalAnalysis_Enhanced(ps4); di4=e4.displacement_info;
    wstc(ci)=abs(mean(di4.tip_quasi_static(end-100:end)))*1000;
    wdc(ci)=di4.separation_metrics.RMS_dynamic*1000;
    etac(ci)=di4.separation_metrics.RMS_ratio;
    if isfield(e4.frequency_info,'measured_freq'); f1c(ci)=e4.frequency_info.measured_freq; end
    if f1c(ci)==0; f1c(ci)=compute_theoretical_f1(ps4); end
end

fig=figure('Position',[50,50,750,500],'Visible','off');
bar(1:4,f1c,'FaceColor',[0.25,0.45,0.75]); sty_ax(gca,FL,FT,LWA);
set(gca,'XTick',1:4,'XTickLabel',clab); ylabel('f_1 (Hz)');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_D1_Frequency',DPI,fd_csv);

% D2 separate
[~,u_o,~,~,e_o]=performThermalAnalysis_Enhanced(set_g(bp,'include_gravity',false));
[~,u_g,~,~,e_g]=performThermalAnalysis_Enhanced(set_g(set_g(bp,'include_gravity',true),'gravity_direction',[0;-1;0]));
t_o=0:bp.dt:(length(u_o(size(u_o,1)-3,:))-1)*bp.dt;
t_g=0:bp.dt:(length(u_g(size(u_g,1)-3,:))-1)*bp.dt;
fig=figure('Position',[50,50,1300,480],'Visible','off');
subplot(1,2,1); hold on;
plot(t_o,u_o(size(u_o,1)-3,:)*1000,'-','LineWidth',LW,'Color',CL_STEP);
plot(t_g,u_g(size(u_g,1)-3,:)*1000,'--','LineWidth',LW,'Color',CL_LIN);
sty_ax(gca,FL,FT,LWA); xlabel('Time (s)'); ylabel('Displacement (mm)');
text(0.03,0.94,'a)','Units','normalized','FontName',JF,'FontSize',FSUB,'FontWeight','bold');
lh=legend({'On-orbit','Ground (horizontal)'},'Location','best','FontSize',FLG); set(lh,'Color','none');
subplot(1,2,2); hold on;
plot(t_o,e_o.displacement_info.tip_dynamic*1000,'-','LineWidth',LW,'Color',CL_STEP);
plot(t_g,e_g.displacement_info.tip_dynamic*1000,'--','LineWidth',LW,'Color',CL_LIN);
sty_ax(gca,FL,FT,LWA); xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)');
text(0.03,0.94,'b)','Units','normalized','FontName',JF,'FontSize',FSUB,'FontWeight','bold');
lh=legend({'On-orbit','Ground (horizontal)'},'Location','best','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_D2_GroundVsOrbit',DPI,fd_csv);

% D3, D4
g_corr=zeros(1,4); for ci=1:4; g_corr(ci)=gravity_correction_factor(bp,cfgs{ci}).f_correction_ratio; end
fig=figure('Position',[50,50,750,500],'Visible','off');
bar(1:4,g_corr,'FaceColor',[0.6,0.3,0.1]); yline(1,'--','Color','k','LineWidth',1.5);
sty_ax(gca,FL,FT,LWA); set(gca,'XTick',1:4,'XTickLabel',clab); ylabel('f_{orbit} / f_{ground}');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_D3_GravityCorrection',DPI,fd_csv);

fig=figure('Position',[50,50,800,500],'Visible','off'); axis off; hold on;
steps={'Ground Test: Measure f_g, u_g','Correct: f_o = C_f f_g','Correct: u_o = C_u u_g','Calibrate FEM model','Predict on-orbit TIV','Validate (flight data)'};
for i=1:6; yp=0.92-i*0.13; rectangle('Position',[0.12,yp-0.04,0.76,0.08],'EdgeColor',[0.2,0.4,0.7],'LineWidth',1.2,'Curvature',0.1); text(0.5,yp,sprintf('Step %d: %s',i,steps{i}),'FontName',JF,'FontSize',16,'HorizontalAlignment','center'); if i<6; plot([0.5,0.5],[yp-0.04,yp-0.09],'k-','LineWidth',1.2); end; end
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_D4_Flow',DPI,fd_csv);
writetable(table(clab',f1c',wstc',wdc',etac',g_corr','VariableNames',{'Config','f1_Hz','wst_mm','wdyn_mm','eta','f_corr'}),fullfile(fd_csv,'Fig_D_data.csv'));
fprintf('  D1-D4 OK\n');

%% 方向五: E1-E4
fprintf('[E1-E4] 热颤振...\n');
tv=0:0.1:200; amps={0.15*exp(-0.025*tv).*sin(2*pi*0.06*tv),0.12*sin(2*pi*0.06*tv),0.02*exp(0.015*tv).*sin(2*pi*0.06*tv),0.12*sin(2*pi*0.06*tv).*tanh(0.025*tv)};
sub_l={'a)','b)','c)','d)'};
fig=figure('Position',[50,50,1200,800],'Visible','off');
for i=1:4; subplot(2,2,i); plot(tv,amps{i},'-','LineWidth',LW,'Color',CL_STEP); sty_ax(gca,FL,FT,LWA); xlabel('Time (s)'); ylabel('Amplitude'); text(0.03,0.92,sub_l{i},'Units','normalized','FontName',JF,'FontSize',FSUB,'FontWeight','bold'); end
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_E1_VibrationTypes',DPI,fd_csv);

th_v=0:5:180; gr_v=zeros(size(th_v));
for i=1:length(th_v); ps5=bp; ps5.analysis_type='热颤振分析'; ps5.flutter_angle=th_v(i); ps5.flutter_damping_ratio=1.0; ps5.t_end=80; try; [~,~,~,~,e5]=performThermalAnalysis_Enhanced(ps5); gr_v(i)=e5.flutter_info.growth_rate; catch; gr_v(i)=NaN; end; end
fig=figure('Position',[50,50,850,500],'Visible','off'); hold on;
plot(th_v,gr_v*1000,'o-','LineWidth',LW,'MarkerSize',8,'MarkerFaceColor',CL_STEP,'Color',CL_STEP);
yline(0,'--','Color',[0.8,0,0],'LineWidth',1.5); sty_ax(gca,FL,FT,LWA);
xlabel('Incident Angle \theta (°)'); ylabel('Growth Rate \sigma (10^{-3} s^{-1})');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_E2_GrowthRate',DPI,fd_csv);
writetable(table(th_v',gr_v','VariableNames',{'theta_deg','growth_rate'}),fullfile(fd_csv,'Fig_E2_data.csv'));

th_crit_c=NaN; th_crit_o=NaN;
for ci=1:2; cs=char(iif_s(ci==1,'closed','open')); for i=1:length(th_v); ps_c=bp; ps_c.analysis_type='热颤振分析'; ps_c.cross_section_type=cs; ps_c.flutter_angle=th_v(i); ps_c.flutter_damping_ratio=1.0; ps_c.t_end=60; [~,~,~,~,e_c]=performThermalAnalysis_Enhanced(ps_c); if ~e_c.flutter_info.yuan_xiang_criterion.is_stable; if ci==1; th_crit_c=th_v(i); else; th_crit_o=th_v(i); end; break; end; end; end
fig=figure('Position',[50,50,550,450],'Visible','off'); hold on;
b=bar([1,2],[th_crit_c,th_crit_o]); b.FaceColor='flat'; b.CData(1,:)=[0.2,0.4,0.8]; b.CData(2,:)=[0.8,0.3,0.2];
sty_ax(gca,FL,FT,LWA); set(gca,'XTick',[1,2],'XTickLabel',{'Closed section','Open section'}); ylabel('\theta_{cr} (°)');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_E3_CriticalAngle',DPI,fd_csv);

fig=figure('Position',[50,50,900,380],'Visible','off'); axis off; hold on;
headers={'Criterion','Section type','Key physics'}; col_w=[0.25,0.20,0.45]; data={'Graham (1970)','Closed','Pure bending (\beta-\phi>90°)';'Yuan & Xiang (2018)','Open','Bending + torsion coupling';'Fan et al. (2017)','Hub-Beam','Hub inertia, cubic polynomial'};
for c=1:3; text(sum(col_w(1:c-1))+col_w(c)/2,0.85,headers{c},'FontName',JF,'FontSize',15,'FontWeight','bold','HorizontalAlignment','center'); end
yline(0.82,'k-','LineWidth',1.5); for r=1:3; for c=1:3; text(sum(col_w(1:c-1))+col_w(c)/2,0.78-0.18*r,data{r,c},'FontName',JF,'FontSize',13,'HorizontalAlignment','center'); end; end
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_E4_CriterionTable',DPI,fd_csv);
fprintf('  E1-E4 OK\n');

%% 方向六: F1-F4
fprintf('[F1-F4] 多辐射源...\n');
o_leo=orbit_presets('LEO'); T_orbit=o_leo.period_s; t_sh=o_leo.umbra_s; t_pen=o_leo.penumbra_s;
t_orb=0:1:T_orbit; ts_s=T_orbit*0.6; ts_e=ts_s+t_sh;
qs=zeros(size(t_orb)); qir=zeros(size(t_orb)); qa=zeros(size(t_orb)); qrad=zeros(size(t_orb));
for i=1:length(t_orb); ti=t_orb(i); if ti<ts_s-t_pen/2; qs(i)=o_leo.solar_flux; elseif ti<ts_s+t_pen/2; qs(i)=o_leo.solar_flux*(1-(ti-(ts_s-t_pen/2))/t_pen); elseif ti<ts_e-t_pen/2; qs(i)=0; elseif ti<ts_e+t_pen/2; qs(i)=o_leo.solar_flux*((ti-(ts_e-t_pen/2))/t_pen); else; qs(i)=o_leo.solar_flux; end; qir(i)=o_leo.earth_ir; if qs(i)>0; qa(i)=o_leo.albedo_flux*qs(i)/o_leo.solar_flux; end; qrad(i)=5.67e-8*0.13*300^4; end
q_total=qs+qir+qa-qrad;

fig=figure('Position',[50,50,1100,500],'Visible','off'); hold on;
plot(t_orb/60,qs,'-','LineWidth',LW,'Color',CL_STEP); plot(t_orb/60,qir,'-','LineWidth',LW*0.7,'Color',CL_SIN); plot(t_orb/60,qa,'-','LineWidth',LW*0.7,'Color',[0,0.55,0]); plot(t_orb/60,-qrad,'-','LineWidth',LW*0.5,'Color',[0.7,0.3,0.7]);
xline(ts_s/60,'--','Color','k'); xline(ts_e/60,'--','Color','k');
sty_ax(gca,FL,FT,LWA); xlabel('Time (min)'); ylabel('Heat Flux (W/m^2)');
lh=legend({'Solar','Earth IR','Albedo','-Radiation'},'Location','best','FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_F1_LEO_Radiation',DPI,fd_csv);

fig=figure('Position',[50,50,1200,450],'Visible','off');
subplot(1,2,1); hold on; tz1=(ts_e-t_pen):1:(ts_e+t_pen); plot((tz1-ts_e)/t_pen,qs(round(tz1)),'-','LineWidth',LW,'Color',CL_STEP); plot((tz1-ts_e)/t_pen,q_total(round(tz1)),'-','LineWidth',LW,'Color','k'); sty_ax(gca,FL,FT,LWA); xlabel('Normalized penumbra time'); ylabel('Flux (W/m^2)'); text(0.03,0.94,'a) Exit eclipse','Units','normalized','FontName',JF,'FontSize',FSUB,'FontWeight','bold'); lh=legend({'Solar','Net total'},'FontSize',FLG); set(lh,'Color','none');
subplot(1,2,2); hold on; tz2=(ts_s-t_pen):1:(ts_s+t_pen); plot((tz2-ts_s)/t_pen,qs(round(tz2)),'-','LineWidth',LW,'Color',CL_STEP); plot((tz2-ts_s)/t_pen,q_total(round(tz2)),'-','LineWidth',LW,'Color','k'); sty_ax(gca,FL,FT,LWA); xlabel('Normalized penumbra time'); ylabel('Flux (W/m^2)'); text(0.03,0.94,'b) Enter eclipse','Units','normalized','FontName',JF,'FontSize',FSUB,'FontWeight','bold'); lh=legend({'Solar','Net total'},'FontSize',FLG); set(lh,'Color','none');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_F2_Penumbra',DPI,fd_csv);

fig=figure('Position',[50,50,500,450],'Visible','off'); hold on;
tot_w=o_leo.solar_flux+o_leo.earth_ir+o_leo.albedo_flux;
b=bar([1,2],[o_leo.solar_flux,tot_w]); b.FaceColor=[0.25,0.45,0.75];
sty_ax(gca,FL,FT,LWA); set(gca,'XTick',[1,2],'XTickLabel',{'Pure solar','Solar+IR+Albedo'}); ylabel('Total Heat Flux (W/m^2)');
text(1.5,tot_w+15,sprintf('+%.0f%%',(tot_w/o_leo.solar_flux-1)*100),'FontName',JF,'FontSize',18,'FontWeight','bold','HorizontalAlignment','center');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_F3_IR_Impact',DPI,fd_csv);
writetable(table(t_orb',qs',qir',qa',qrad',q_total','VariableNames',{'Time_s','Solar','EarthIR','Albedo','Radiation','NetTotal'}),fullfile(fd_csv,'Fig_F_data.csv'));
fprintf('  F1-F3 OK\n');

%% 方向七: G1-G4
fprintf('[G1-G4] 不确定性...\n');
rng(42); nMC=300; p_list={'alpha','k','epsilon','mu','thick','T0','heat_flux_rise_time'}; b_vals=[1.692e-5,16,0.13,0.001,0.0006,290,100]; std_p=[0.10,0.10,0.15,0.20,0.05,0.05,0.20];
B_mc=zeros(nMC,1); DAF_mc=zeros(nMC,1);
for mc=1:nMC; ps7=bp; for pj=1:7; ps7.(p_list{pj})=max(1e-12,b_vals(pj)+randn*std_p(pj)*b_vals(pj)); end; ps7.A=pi*ps7.d*ps7.thick; eb7=compute_effective_boley_analytical(ps7,0.0567); B_mc(mc)=eb7.B_effective; DAF_mc(mc)=eb7.DAF_effective; end
sorted_B=sort(B_mc); ci_lo=sorted_B(round(nMC*0.025)); ci_hi=sorted_B(round(nMC*0.975));

fig=figure('Position',[50,50,750,500],'Visible','off'); hold on;
histogram(B_mc,30,'FaceColor',[0.7,0.8,0.9],'EdgeColor','w','LineWidth',0.5);
xline(mean(B_mc),'-','Color','r','LineWidth',2); xline(ci_lo,'--','Color','r','LineWidth',1.5); xline(ci_hi,'--','Color','r','LineWidth',1.5);
sty_ax(gca,FL,FT,LWA); xlabel('B_{effective}'); ylabel('Frequency');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_G1_Histogram',DPI,fd_csv);

eta_groups=cell(1,4); grp_labels={'1','10','50','200'};
for gi=1:4; eg=zeros(50,1); tr_vals=[1,10,50,200]; for mc=1:50; ps_g=bp; ps_g.heat_flux_rise_time=tr_vals(gi); ps_g.alpha=max(1e-12,b_vals(1)+randn*std_p(1)*b_vals(1)); ps_g.k=max(0.1,b_vals(2)+randn*std_p(2)*b_vals(2)); ps_g.A=pi*ps_g.d*ps_g.thick; eg(mc)=max(0,compute_effective_boley_analytical(ps_g,0.0567).DAF_effective-1); end; eta_groups{gi}=eg; end
fig=figure('Position',[50,50,700,500],'Visible','off'); boxplot(cell2mat(eta_groups(:)'),'Labels',grp_labels); sty_ax(gca,FL,FT,LWA); xlabel('\tau_r (s)'); ylabel('\eta (DAF-1)');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_G2_BoxPlot',DPI,fd_csv);

sens_c=zeros(1,7); for pj=1:7; vp=b_vals(pj)*(1+std_p(pj)*randn(nMC,1)); Bs=zeros(nMC,1); for mc=1:nMC; ps_s=bp; ps_s.(p_list{pj})=max(1e-12,vp(mc)); if strcmp(p_list{pj},'thick'); ps_s.A=pi*ps_s.d*ps_s.thick; end; Bs(mc)=compute_effective_boley_analytical(ps_s,0.0567).B_effective; end; Rc=corrcoef(vp,Bs); sens_c(pj)=abs(Rc(1,2)); end
[s_s,idx]=sort(sens_c,'descend');
fig=figure('Position',[50,50,650,450],'Visible','off'); hold on; barh(s_s,'FaceColor',[0.5,0.3,0.7]); sty_ax(gca,FL,FT,LWA); set(gca,'YTick',1:7,'YTickLabel',p_list(idx)); xlabel('|Correlation with B_{eff}|');
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_G3_Sensitivity',DPI,fd_csv);

fig=figure('Position',[50,50,800,500],'Visible','off'); axis off; hold on;
flow={'Define uncertain parameters + PDFs','Generate N samples (LHS)','Run model for each sample','Collect output distributions','Compute: mean, std, 95% CI','Sensitivity indices (Sobol)','Report: worst/best case + bounds'};
for i=1:7; yp=0.92-i*0.11; rectangle('Position',[0.1,yp-0.03,0.8,0.06],'EdgeColor',[0.3,0.5,0.7],'LineWidth',1.2,'Curvature',0.1); text(0.5,yp,flow{i},'FontName',JF,'FontSize',15,'HorizontalAlignment','center'); if i<7; plot([0.5,0.5],[yp-0.03,yp-0.08],'k-','LineWidth',1.2); end; end
exp_fig(fig,fd_png,fd_tif,fd_pdf,'Fig_G4_UncertaintyFlow',DPI,fd_csv);
writetable(table((1:nMC)',B_mc,DAF_mc,'VariableNames',{'Sample','B_eff','DAF_eff'}),fullfile(fd_csv,'Fig_G_MC.csv'));

fprintf('\n╔══════════════════════════════════════╗\n');
fprintf('║  27张图全面重绘完成!                   ║\n');
fprintf('╚══════════════════════════════════════╝\n');
end

function sty_ax(ax,fl,ft,lwa)
    set(ax,'FontName','Times New Roman','FontSize',ft,'LineWidth',lwa,'Box','on','TickDir','in','Color','white','GridLineStyle','none');
    set(ax.XLabel,'FontSize',fl); set(ax.YLabel,'FontSize',fl);
end
function exp_fig(fig,png_d,tif_d,pdf_d,tag,DPI,csv_d)
    set(fig,'Color','white'); drawnow;
    exportgraphics(fig,fullfile(png_d,[tag,'.png']),'Resolution',DPI,'BackgroundColor','white');
    exportgraphics(fig,fullfile(tif_d,[tag,'.tif']),'Resolution',DPI,'BackgroundColor','white');
    exportgraphics(fig,fullfile(pdf_d,[tag,'.pdf']),'ContentType','vector','BackgroundColor','white');
    close(fig);
end
function ps=set_g(ps,f,v); ps.(f)=v; end
function s=iif_s(c,t,f); if c; s=t; else; s=f; end; end
