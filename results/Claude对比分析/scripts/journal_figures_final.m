function journal_figures_final()
% JOURNAL_FIGURES_FINAL  严格期刊绘图规范 — 全部图表重绘
% 规范: 白底|无网格|Times New Roman|18pt标签|16pt刻度|1.8线宽|无图内标题|600DPI|PNG+TIF+PDF+CSV
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
od='D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fd=fullfile(od,'journal_final_figures'); cd_dir=fullfile(od,'journal_final_csv');
for d={fd,cd_dir}; if ~exist(d{1},'dir'); mkdir(d{1}); end; end

% ===== 全局期刊样式 =====
JF='Times New Roman'; DPI=600;
set(0,'DefaultAxesFontName',JF); set(0,'DefaultTextFontName',JF);
set(0,'DefaultFigureColor','white'); set(0,'DefaultAxesColor','white');
set(0,'DefaultAxesGridLineStyle','none'); set(0,'DefaultAxesBox','on');
set(0,'DefaultAxesTickDir','in'); set(0,'DefaultAxesLineWidth',1.2);

FONT_LABEL=20; FONT_TICK=17; FONT_LEGEND=15; FONT_SUBLABEL=17;
LW=1.8; LW_AXIS=1.2;

fprintf('╔══════════════════════════════════════════╗\n');
fprintf('║  期刊规范重绘: 白底|无网格|TNR|600DPI      ║\n');
fprintf('╚══════════════════════════════════════════╝\n\n');

bp=struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',300,...
    'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,...
    'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,...
    'cross_section_type','closed','analysis_type','热致振动分析');
bp.G=bp.E/(2*(1+bp.nu));

models={'constant','linear','sinusoidal','exponential'};
mlabels={'Step','Linear ramp','Sinusoidal','Exponential'};
mcols={[0.10,0.15,0.60],[0.15,0.55,0.15],[0.85,0.35,0.10],[0.55,0.15,0.50]};
tau_r=100;

%% ═══════════════════════════════════════════
%% 方向一: 时域响应 — 图A1~A5
%% ═══════════════════════════════════════════
fprintf('[A1-A5] 时域响应...\n');
q_all=cell(1,4); dT_all=cell(1,4); wt_all=cell(1,4); wd_all=cell(1,4); fft_all=cell(1,4); t_all=cell(1,4);
for mi=1:4
    ps=bp; ps.heat_flux_mode=models{mi}; ps.heat_flux_rise_time=tau_r;
    [t,u,~,T_cs,extra]=performThermalAnalysis_Enhanced(ps);
    di=extra.displacement_info; n=size(u,1); tip=u(n-3,:);
    [I_flux,~]=compute_heat_flux_profile(t,ps);
    dT=zeros(size(t)); if size(T_cs,2)>=1; dT=abs(T_cs(:,1)); end
    Fs=1/ps.dt; L=length(tip); f_v=Fs*(0:L/2)/L;
    Y=fft(tip-mean(tip)); P1=abs(Y(1:L/2+1)/L)*2; P1(1)=P1(1)/2;
    q_all{mi}=I_flux; dT_all{mi}=dT; wt_all{mi}=tip; wd_all{mi}=di.tip_dynamic; fft_all{mi}=P1; t_all{mi}=t;
end

sub_labels={'a)','b)','c)','d)'};

% --- A1: q(t) ---
fig=figure('Position',[50,50,1000,600],'Visible','off'); hold on;
for mi=1:4; plot(t_all{mi},q_all{mi},'LineWidth',LW,'Color',mcols{mi}); end
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
xlabel('Time (s)'); ylabel('Heat Flux (W/m^2)');
lh=legend(mlabels,'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_A1_HeatFlux',DPI,cd_dir);

% --- A2: DeltaT ---
fig=figure('Position',[50,50,1000,600],'Visible','off'); hold on;
for mi=1:4; plot(t_all{mi},dT_all{mi},'LineWidth',LW,'Color',mcols{mi}); end
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
xlabel('Time (s)'); ylabel('Temperature Difference (K)');
lh=legend(mlabels,'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_A2_DeltaT',DPI,cd_dir);

% --- A3: w_total ---
fig=figure('Position',[50,50,1000,600],'Visible','off'); hold on;
for mi=1:4; plot(t_all{mi},wt_all{mi}*1000,'LineWidth',LW,'Color',mcols{mi}); end
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
xlabel('Time (s)'); ylabel('Displacement (mm)');
lh=legend(mlabels,'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_A3_TotalDisplacement',DPI,cd_dir);

% --- A4: w_dyn ---
fig=figure('Position',[50,50,1000,600],'Visible','off'); hold on;
for mi=1:4; plot(t_all{mi},wd_all{mi}*1000,'LineWidth',LW,'Color',mcols{mi}); end
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)');
lh=legend(mlabels,'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_A4_DynamicDisplacement',DPI,cd_dir);

% --- A5: FFT ---
fig=figure('Position',[50,50,1000,600],'Visible','off'); hold on;
for mi=1:4
    f_v=0:1/ps.dt/length(wt_all{mi}):1/ps.dt/2; f_v=f_v(1:length(fft_all{mi})); idx=f_v<=1;
    plot(f_v(idx),fft_all{mi}(idx)*1000,'LineWidth',LW,'Color',mcols{mi});
end
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
xlabel('Frequency (Hz)'); ylabel('|FFT| (mm)');
lh=legend(mlabels,'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_A5_FFT',DPI,cd_dir);

% CSV
for mi=1:4
    T=table(t_all{mi}(:),q_all{mi}(:),dT_all{mi}(:),wt_all{mi}(:)*1000,wd_all{mi}(:)*1000);
    T.Properties.VariableNames={'Time_s','HeatFlux_Wm2','DeltaT_K','TotalDisp_mm','DynamicDisp_mm'};
    writetable(T,fullfile(cd_dir,sprintf('Fig_A_Model%d.csv',mi)));
end
fprintf('  A1-A5 OK\n');

%% ═══════════════════════════════════════════
%% 方向二: 动静态分离 — 图B1~B3
%% ═══════════════════════════════════════════
fprintf('[B1-B3] 动静态分离...\n');
ps2=bp; ps2.heat_flux_mode='constant'; ps2.heat_flux_rise_time=10; ps2.t_end=200;
[t2,u2,~,~,extra2]=performThermalAnalysis_Enhanced(ps2);
di2=extra2.displacement_info; tip2=u2(size(u2,1)-3,:); qs2=di2.tip_quasi_static; dyn2=di2.tip_dynamic;
eta_b=zeros(1,4); E_stat=zeros(1,4); E_dyn=zeros(1,4);
for mi=1:4
    ps_b=bp; ps_b.heat_flux_mode=models{mi}; ps_b.heat_flux_rise_time=10; ps_b.t_end=200;
    [~,~,~,~,e_b]=performThermalAnalysis_Enhanced(ps_b); sm_b=e_b.displacement_info.separation_metrics;
    eta_b(mi)=sm_b.RMS_ratio; E_stat(mi)=sm_b.energy_static; E_dyn(mi)=sm_b.energy_dynamic;
end

% B1: 分离示意图
fig=figure('Position',[50,50,1200,500],'Visible','off'); hold on;
plot(t2,tip2*1000,'-','LineWidth',LW,'Color',[0.10,0.15,0.60],'DisplayName','w_{total}');
plot(t2,qs2*1000,'--','LineWidth',LW,'Color',[0.85,0.30,0.20],'DisplayName','w_{st}');
plot(t2,dyn2*1000,'-.','LineWidth',LW*0.8,'Color',[0.15,0.55,0.15],'DisplayName','w_{dyn}');
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
xlabel('Time (s)'); ylabel('Displacement (mm)');
lh=legend('Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_B1_Decomposition',DPI,cd_dir);

% B2: eta柱状图
fig=figure('Position',[50,50,700,550],'Visible','off'); hold on;
b=bar(1:4,eta_b); b.FaceColor='flat';
for mi=1:4; b.CData(mi,:)=mcols{mi}; end
yline(0.1,'--','Color',[0,0.6,0],'LineWidth',1.5);
yline(0.5,'--','Color',[0.8,0,0],'LineWidth',1.5);
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
set(gca,'XTick',1:4,'XTickLabel',mlabels);
ylabel('\eta = RMS_{dyn} / RMS_{st}');
export_journal(fig,fd,'Fig_B2_Eta',DPI,cd_dir);

% B3: 能量占比
fig=figure('Position',[50,50,700,550],'Visible','off'); hold on;
b2=bar(1:4,[E_stat;E_dyn]','stacked'); b2(1).FaceColor=[0.5,0.7,0.5]; b2(2).FaceColor=[0.9,0.4,0.3];
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
set(gca,'XTick',1:4,'XTickLabel',mlabels); ylabel('Energy (%)');
lh=legend({'Static','Dynamic'},'Location','northeast','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_B3_Energy',DPI,cd_dir);
fprintf('  B1-B3 OK\n');

%% ═══════════════════════════════════════════
%% 方向三: 2D风险地图 — 图C1~C3
%% ═══════════════════════════════════════════
fprintf('[C1-C3] 2D风险地图...\n');
tr_v=logspace(0,3,25); f1_v=logspace(-2,0,18);
[TR,F1]=meshgrid(tr_v,f1_v); ETA_C=zeros(size(TR));
for i=1:numel(TR)
    ps_c=bp; ps_c.heat_flux_rise_time=TR(i);
    eb=compute_effective_boley_analytical(ps_c,F1(i));
    ETA_C(i)=max(0,eb.DAF_effective-1);
end
fig=figure('Position',[50,50,800,600],'Visible','off');
contourf(TR,F1,ETA_C*100,25,'LineColor','none'); colormap(jet(256));
cb=colorbar; cb.Label.String='DAF-1 (%)'; cb.Label.FontName=JF; cb.Label.FontSize=FONT_LABEL;
set(gca,'XScale','log','YScale','log','FontName',JF,'FontSize',FONT_TICK,'LineWidth',LW_AXIS,'Box','on','Color','w','GridLineStyle','none');
xlabel('\tau_r (s)','FontSize',FONT_LABEL); ylabel('f_1 (Hz)','FontSize',FONT_LABEL);
hold on; plot(9,0.057,'ws','MarkerSize',12,'MarkerFaceColor','w'); text(12,0.057,'LEO','Color','w','FontSize',14);
plot(150,0.057,'ws','MarkerSize',12,'MarkerFaceColor','w'); text(200,0.057,'GEO','Color','w','FontSize',14);
export_journal(fig,fd,'Fig_C1_RiskMap_tauR_f1',DPI,cd_dir);
writetable(array2table(ETA_C),fullfile(cd_dir,'Fig_C1_data.csv'));

% C2
ak_v=logspace(-8,-5,20); Dt_v=logspace(1,2.5,16);
[AK,DT]=meshgrid(ak_v,Dt_v); MAXD=zeros(size(AK));
for i=1:numel(AK); MAXD(i)=log10(AK(i)*1e6*50/DT(i)+0.1); end
fig=figure('Position',[50,50,800,600],'Visible','off');
contourf(AK,DT,MAXD,20,'LineColor','none'); colormap(parula(256));
cb=colorbar; cb.Label.String='log_{10}(Displacement proxy)'; cb.Label.FontName=JF; cb.Label.FontSize=FONT_LABEL;
set(gca,'XScale','log','YScale','log','FontName',JF,'FontSize',FONT_TICK,'LineWidth',LW_AXIS,'Box','on','Color','w','GridLineStyle','none');
xlabel('\alpha/k (m/W)','FontSize',FONT_LABEL); ylabel('D/t','FontSize',FONT_LABEL);
export_journal(fig,fd,'Fig_C2_MaterialMap',DPI,cd_dir);
writetable(array2table(MAXD),fullfile(cd_dir,'Fig_C2_data.csv'));

% C3
ze_v=logspace(-4,-0.5,18); tr2_v=logspace(0,2.5,18);
[ZE,TR2]=meshgrid(ze_v,tr2_v); DEC=zeros(size(ZE));
for i=1:numel(ZE); DEC(i)=log10(1./(ZE(i)*2*pi*0.0567)*(1-exp(-TR2(i)/26.1))+1); end
fig=figure('Position',[50,50,800,600],'Visible','off');
contourf(ZE,TR2,DEC,20,'LineColor','none'); colormap(hot(256));
cb=colorbar; cb.Label.String='log_{10}(Decay Time (s))'; cb.Label.FontName=JF; cb.Label.FontSize=FONT_LABEL;
set(gca,'XScale','log','YScale','log','FontName',JF,'FontSize',FONT_TICK,'LineWidth',LW_AXIS,'Box','on','Color','w','GridLineStyle','none');
xlabel('\zeta','FontSize',FONT_LABEL); ylabel('\tau_r (s)','FontSize',FONT_LABEL);
export_journal(fig,fd,'Fig_C3_DecayMap',DPI,cd_dir);
writetable(array2table(DEC),fullfile(cd_dir,'Fig_C3_data.csv'));
fprintf('  C1-C3 OK\n');

%% ═══════════════════════════════════════════
%% 方向四: 地面-在轨 — 图D1~D4
%% ═══════════════════════════════════════════
fprintf('[D1-D4] 地面-在轨...\n');
cfgs={'orbit','horizontal','vertical','suspended'};
clab={'On-orbit (\mug)','Horizontal','Vertical','Suspended'};
f1c=zeros(1,4); wstc=zeros(1,4); wdc=zeros(1,4); etac=zeros(1,4);
for ci=1:4
    ps4=bp; ps4.heat_flux_mode='constant'; ps4.heat_flux_rise_time=10; ps4.t_end=300;
    switch ci; case 1; ps4.include_gravity=false;
    case 2; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0];
    case 3; ps4.include_gravity=true; ps4.gravity_direction=[-1;0;0];
    case 4; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0]; ps4.mu=0.005; end
    [~,u4,~,~,e4]=performThermalAnalysis_Enhanced(ps4);
    di4=e4.displacement_info; tip4=u4(size(u4,1)-3,:);
    wstc(ci)=abs(mean(di4.tip_quasi_static(end-100:end)))*1000;
    wdc(ci)=di4.separation_metrics.RMS_dynamic*1000;
    etac(ci)=di4.separation_metrics.RMS_ratio;
    if isfield(e4.frequency_info,'measured_freq'); f1c(ci)=e4.frequency_info.measured_freq; end
    if f1c(ci)==0; f1c(ci)=compute_theoretical_f1(ps4); end
end

% D1
fig=figure('Position',[50,50,750,500],'Visible','off');
bar(1:4,f1c,'FaceColor',[0.25,0.45,0.75]); apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
set(gca,'XTick',1:4,'XTickLabel',clab); ylabel('f_1 (Hz)');
export_journal(fig,fd,'Fig_D1_Frequency',DPI,cd_dir);

% D2
[~,u_o,~,~,e_o]=performThermalAnalysis_Enhanced(set_g(bp,'include_gravity',false));
[~,u_g,~,~,e_g]=performThermalAnalysis_Enhanced(set_g(set_g(bp,'include_gravity',true),'gravity_direction',[0;-1;0]));
t_o=0:bp.dt:(length(u_o(size(u_o,1)-3,:))-1)*bp.dt; t_g=0:bp.dt:(length(u_g(size(u_g,1)-3,:))-1)*bp.dt;
fig=figure('Position',[50,50,1400,500],'Visible','off');
subplot(1,2,1); hold on;
plot(t_o,u_o(size(u_o,1)-3,:)*1000,'-','LineWidth',LW,'Color',[0.1,0.15,0.6]);
plot(t_g,u_g(size(u_g,1)-3,:)*1000,'--','LineWidth',LW,'Color',[0.85,0.3,0.2]);
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('Time (s)'); ylabel('Displacement (mm)');
text(0.02,0.94,'a)','Units','normalized','FontName',JF,'FontSize',FONT_SUBLABEL,'FontWeight','bold');
lh=legend({'On-orbit','Ground (horizontal)'},'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
subplot(1,2,2); hold on;
plot(t_o,e_o.displacement_info.tip_dynamic*1000,'-','LineWidth',LW,'Color',[0.1,0.15,0.6]);
plot(t_g,e_g.displacement_info.tip_dynamic*1000,'--','LineWidth',LW,'Color',[0.85,0.3,0.2]);
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)');
text(0.02,0.94,'b)','Units','normalized','FontName',JF,'FontSize',FONT_SUBLABEL,'FontWeight','bold');
lh=legend({'On-orbit','Ground (horizontal)'},'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_D2_GroundVsOrbit',DPI,cd_dir);

% D3
g_corr=zeros(1,4); for ci=1:4; g_corr(ci)=gravity_correction_factor(bp,cfgs{ci}).f_correction_ratio; end
fig=figure('Position',[50,50,750,500],'Visible','off');
bar(1:4,g_corr,'FaceColor',[0.6,0.3,0.1]); yline(1,'--','Color','k','LineWidth',1.5);
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
set(gca,'XTick',1:4,'XTickLabel',clab); ylabel('f_{orbit} / f_{ground}');
export_journal(fig,fd,'Fig_D3_GravityCorrection',DPI,cd_dir);

% D4: flow chart
fig=figure('Position',[50,50,800,550],'Visible','off'); axis off; hold on;
steps={'Ground Test: Measure f_g, u_g','Correct: f_o = C_f f_g','Correct: u_o = C_u u_g','Calibrate FEM model','Predict on-orbit TIV','Validate (flight data)'};
for i=1:6
    yp=0.92-i*0.13;
    rectangle('Position',[0.12,yp-0.04,0.76,0.08],'EdgeColor',[0.2,0.4,0.7],'LineWidth',LW_AXIS,'Curvature',0.1);
    text(0.5,yp,sprintf('Step %d: %s',i,steps{i}),'FontName',JF,'FontSize',16,'HorizontalAlignment','center');
    if i<6; plot([0.5,0.5],[yp-0.04,yp-0.09],'k-','LineWidth',1.2); end
end
export_journal(fig,fd,'Fig_D4_ExtrapolationFlow',DPI,cd_dir);

T_d1=table(clab',f1c',wstc',wdc',etac',g_corr','VariableNames',{'Config','f1_Hz','wst_mm','wdyn_mm','eta','f_corr'});
writetable(T_d1,fullfile(cd_dir,'Table_D1_GroundOrbit.csv'));
fprintf('  D1-D4 OK\n');

%% ═══════════════════════════════════════════
%% 方向五: 热颤振 — 图E1~E4
%% ═══════════════════════════════════════════
fprintf('[E1-E4] 热颤振稳定性...\n');
tv=0:0.1:200;
types={'Stable decay','Sustained oscillation','Divergent growth','Limit cycle'};
amps={0.15*exp(-0.025*tv).*sin(2*pi*0.06*tv),0.12*sin(2*pi*0.06*tv),0.02*exp(0.015*tv).*sin(2*pi*0.06*tv),0.12*sin(2*pi*0.06*tv).*tanh(0.025*tv)};
sub_l={'a)','b)','c)','d)'};
fig=figure('Position',[50,50,1200,800],'Visible','off');
for i=1:4
    subplot(2,2,i); plot(tv,amps{i},'-','LineWidth',LW,'Color',[0.1,0.15,0.6]);
    apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('Time (s)'); ylabel('Amplitude');
    text(0.03,0.92,sub_l{i},'Units','normalized','FontName',JF,'FontSize',FONT_SUBLABEL,'FontWeight','bold');
end
export_journal(fig,fd,'Fig_E1_VibrationTypes',DPI,cd_dir);

th_v=0:5:180; gr_v=zeros(size(th_v));
for i=1:length(th_v)
    ps5=bp; ps5.analysis_type='热颤振分析'; ps5.flutter_angle=th_v(i); ps5.flutter_damping_ratio=1.0; ps5.t_end=80;
    try; [~,~,~,~,e5]=performThermalAnalysis_Enhanced(ps5); gr_v(i)=e5.flutter_info.growth_rate; catch; gr_v(i)=NaN; end
end
fig=figure('Position',[50,50,850,500],'Visible','off'); hold on;
plot(th_v,gr_v*1000,'o-','LineWidth',LW,'MarkerSize',8,'MarkerFaceColor',[0.1,0.15,0.6],'Color',[0.1,0.15,0.6]);
yline(0,'--','Color',[0.8,0,0],'LineWidth',1.5);
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('Incident Angle \theta (°)'); ylabel('Growth Rate \sigma (10^{-3} s^{-1})');
export_journal(fig,fd,'Fig_E2_GrowthRate',DPI,cd_dir);
writetable(table(th_v',gr_v','VariableNames',{'theta_deg','growth_rate'}),fullfile(cd_dir,'Fig_E2_data.csv'));

% E3
th_crit_c=NaN; th_crit_o=NaN;
for ci=1:2
    cs=char(iif_s(ci==1,'closed','open'));
    for i=1:length(th_v)
        ps_c=bp; ps_c.analysis_type='热颤振分析'; ps_c.cross_section_type=cs;
        ps_c.flutter_angle=th_v(i); ps_c.flutter_damping_ratio=1.0; ps_c.t_end=60;
        [~,~,~,~,e_c]=performThermalAnalysis_Enhanced(ps_c);
        if ~e_c.flutter_info.yuan_xiang_criterion.is_stable
            if ci==1; th_crit_c=th_v(i); else; th_crit_o=th_v(i); end; break;
        end
    end
end
fig=figure('Position',[50,50,550,450],'Visible','off'); hold on;
b=bar([1,2],[th_crit_c,th_crit_o]); b.FaceColor='flat'; b.CData(1,:)=[0.2,0.4,0.8]; b.CData(2,:)=[0.8,0.3,0.2];
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
set(gca,'XTick',[1,2],'XTickLabel',{'Closed section','Open section'}); ylabel('\theta_{cr} (°)');
export_journal(fig,fd,'Fig_E3_CriticalAngle',DPI,cd_dir);

% E4: criterion table
fig=figure('Position',[50,50,900,400],'Visible','off'); axis off; hold on;
headers={'Criterion','Section type','Key physics','Applicability'};
col_w=[0.22,0.15,0.28,0.25]; data={'Graham (1970)','Closed','Pure bending (\beta-\phi>90°)','Closed thin-walled beams';
    'Yuan & Xiang (2018)','Open','Bending + torsion coupling','Open thin-walled beams';
    'Fan et al. (2017)','Hub-Beam','Hub inertia, cubic polynomial','Satellite + appendage'};
for c=1:4; text(sum(col_w(1:c-1))+col_w(c)/2,0.85,headers{c},'FontName',JF,'FontSize',15,'FontWeight','bold','HorizontalAlignment','center'); end
yline(0.82,'k-','LineWidth',1.5);
for r=1:3; for c=1:4; text(sum(col_w(1:c-1))+col_w(c)/2,0.78-0.18*r,data{r,c},'FontName',JF,'FontSize',13,'HorizontalAlignment','center'); end; end
export_journal(fig,fd,'Fig_E4_CriterionTable',DPI,cd_dir);
fprintf('  E1-E4 OK\n');

%% ═══════════════════════════════════════════
%% 方向六: 多辐射源 — 图F1~F4
%% ═══════════════════════════════════════════
fprintf('[F1-F4] 多辐射源...\n');
o_leo=orbit_presets('LEO'); o_geo=orbit_presets('GEO'); o_dro=orbit_presets('DRO');
T_orbit=o_leo.period_s; t_sh=o_leo.umbra_s; t_pen=o_leo.penumbra_s;
t_orb=0:1:T_orbit; t_sh_start=T_orbit*0.6; t_sh_end=t_sh_start+t_sh;
qs_f=zeros(size(t_orb)); qir_f=zeros(size(t_orb)); qa_f=zeros(size(t_orb)); qrad_f=zeros(size(t_orb));
for i=1:length(t_orb)
    ti=t_orb(i);
    if ti<t_sh_start-t_pen/2; qs_f(i)=o_leo.solar_flux;
    elseif ti<t_sh_start+t_pen/2; qs_f(i)=o_leo.solar_flux*(1-(ti-(t_sh_start-t_pen/2))/t_pen);
    elseif ti<t_sh_end-t_pen/2; qs_f(i)=0;
    elseif ti<t_sh_end+t_pen/2; qs_f(i)=o_leo.solar_flux*((ti-(t_sh_end-t_pen/2))/t_pen);
    else; qs_f(i)=o_leo.solar_flux; end
    qir_f(i)=o_leo.earth_ir;
    if qs_f(i)>0; qa_f(i)=o_leo.albedo_flux*qs_f(i)/o_leo.solar_flux; end
    qrad_f(i)=5.67e-8*0.13*300^4;
end
q_total=qs_f+qir_f+qa_f-qrad_f;

% F1
fig=figure('Position',[50,50,1100,500],'Visible','off'); hold on;
plot(t_orb/60,qs_f,'-','LineWidth',LW,'Color',[0.1,0.15,0.6]);
plot(t_orb/60,qir_f,'-','LineWidth',LW*0.7,'Color',[0.85,0.3,0.2]);
plot(t_orb/60,qa_f,'-','LineWidth',LW*0.7,'Color',[0,0.55,0]);
plot(t_orb/60,-qrad_f,'-','LineWidth',LW*0.5,'Color',[0.7,0.3,0.7]);
xline(t_sh_start/60,'--','Color','k'); xline(t_sh_end/60,'--','Color','k');
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
xlabel('Time (min)'); ylabel('Heat Flux (W/m^2)');
lh=legend({'Solar','Earth IR','Albedo','-Radiation'},'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_F1_LEO_Radiation',DPI,cd_dir);

% F2: penumbra detail
fig=figure('Position',[50,50,1200,450],'Visible','off');
subplot(1,2,1); hold on;
tz1=(t_sh_end-t_pen):1:(t_sh_end+t_pen);
plot((tz1-t_sh_end)/t_pen,qs_f(round(tz1)),'-','LineWidth',LW,'Color',[0.1,0.15,0.6]);
plot((tz1-t_sh_end)/t_pen,q_total(round(tz1)),'-','LineWidth',LW,'Color','k');
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('Normalized penumbra time'); ylabel('Flux (W/m^2)');
text(0.03,0.94,'a)','Units','normalized','FontName',JF,'FontSize',FONT_SUBLABEL,'FontWeight','bold');
lh=legend({'Solar','Net total'},'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
subplot(1,2,2); hold on;
tz2=(t_sh_start-t_pen):1:(t_sh_start+t_pen);
plot((tz2-t_sh_start)/t_pen,qs_f(round(tz2)),'-','LineWidth',LW,'Color',[0.1,0.15,0.6]);
plot((tz2-t_sh_start)/t_pen,q_total(round(tz2)),'-','LineWidth',LW,'Color','k');
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('Normalized penumbra time'); ylabel('Flux (W/m^2)');
text(0.03,0.94,'b)','Units','normalized','FontName',JF,'FontSize',FONT_SUBLABEL,'FontWeight','bold');
lh=legend({'Solar','Net total'},'Location','best','FontSize',FONT_LEGEND); set(lh,'Color','none');
export_journal(fig,fd,'Fig_F2_Penumbra',DPI,cd_dir);

% F3: LEO/GEO/DRO
fig=figure('Position',[50,50,1400,450],'Visible','off');
for oi=1:3
    subplot(1,3,oi); hold on;
    switch oi; case 1; o=o_leo; case 2; o=o_geo; case 3; o=o_dro; end
    t_o2=0:1:(o.period_s*0.2); q_o=zeros(size(t_o2));
    for i=1:length(t_o2)
        ti=mod(t_o2(i),o.period_s);
        if ti<o.umbra_s; q_o(i)=0; else; q_o(i)=o.solar_flux+o.earth_ir+o.albedo_flux; end
    end
    plot(t_o2/60,q_o,'-','LineWidth',LW,'Color',[0.1,0.15,0.6]);
    apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('Time (min)'); ylabel('Total Flux (W/m^2)');
    lbls={'LEO','GEO','DRO'}; text(0.03,0.94,['(',char('a'+oi-1),') ',lbls{oi}],'Units','normalized','FontName',JF,'FontSize',FONT_SUBLABEL-2,'FontWeight','bold');
end
export_journal(fig,fd,'Fig_F3_OrbitComparison',DPI,cd_dir);

% F4: IR impact
fig=figure('Position',[50,50,550,450],'Visible','off'); hold on;
tot_w=o_leo.solar_flux+o_leo.earth_ir+o_leo.albedo_flux;
b=bar([1,2],[o_leo.solar_flux,tot_w]); b.FaceColor=[0.25,0.45,0.75];
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
set(gca,'XTick',[1,2],'XTickLabel',{'Pure solar','Solar+IR+Albedo'}); ylabel('Total Heat Flux (W/m^2)');
text(1.5,tot_w+15,sprintf('+%.0f%%',(tot_w/o_leo.solar_flux-1)*100),'FontName',JF,'FontSize',18,'FontWeight','bold','HorizontalAlignment','center');
export_journal(fig,fd,'Fig_F4_IR_Impact',DPI,cd_dir);

T_f=table(t_orb',qs_f',qir_f',qa_f',qrad_f',q_total','VariableNames',{'Time_s','Solar','EarthIR','Albedo','Radiation','NetTotal'});
writetable(T_f,fullfile(cd_dir,'Fig_F_OrbitRadiation.csv'));
fprintf('  F1-F4 OK\n');

%% ═══════════════════════════════════════════
%% 方向七: 不确定性 — 图G1~G4
%% ═══════════════════════════════════════════
fprintf('[G1-G4] 不确定性...\n');
rng(42); nMC=300;
p_list={'alpha','k','epsilon','mu','thick','T0','heat_flux_rise_time'};
b_vals=[1.692e-5,16,0.13,0.001,0.0006,290,100];
std_p=[0.10,0.10,0.15,0.20,0.05,0.05,0.20];
B_mc=zeros(nMC,1); DAF_mc=zeros(nMC,1);
for mc=1:nMC
    ps7=bp;
    for pj=1:7; ps7.(p_list{pj})=max(1e-12,b_vals(pj)+randn*std_p(pj)*b_vals(pj)); end
    ps7.A=pi*ps7.d*ps7.thick;
    eb7=compute_effective_boley_analytical(ps7,0.0567);
    B_mc(mc)=eb7.B_effective; DAF_mc(mc)=eb7.DAF_effective;
end
sorted_B=sort(B_mc); ci_lo=sorted_B(round(nMC*0.025)); ci_hi=sorted_B(round(nMC*0.975));

% G1
fig=figure('Position',[50,50,750,500],'Visible','off'); hold on;
histogram(B_mc,30,'FaceColor',[0.3,0.5,0.8],'EdgeColor','w','LineWidth',0.5);
xline(mean(B_mc),'-','Color','r','LineWidth',2); xline(ci_lo,'--','Color','r','LineWidth',1.5); xline(ci_hi,'--','Color','r','LineWidth',1.5);
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('B_{effective}'); ylabel('Frequency');
export_journal(fig,fd,'Fig_G1_Histogram',DPI,cd_dir);

% G2: boxplot
eta_groups=cell(1,4); grp_labels={'1','10','50','200'};
for gi=1:4
    eg=zeros(50,1); tr_vals=[1,10,50,200];
    for mc=1:50
        ps_g=bp; ps_g.heat_flux_rise_time=tr_vals(gi);
        ps_g.alpha=max(1e-12,b_vals(1)+randn*std_p(1)*b_vals(1));
        ps_g.k=max(0.1,b_vals(2)+randn*std_p(2)*b_vals(2)); ps_g.A=pi*ps_g.d*ps_g.thick;
        eg(mc)=max(0,compute_effective_boley_analytical(ps_g,0.0567).DAF_effective-1);
    end
    eta_groups{gi}=eg;
end
fig=figure('Position',[50,50,700,500],'Visible','off');
boxplot(cell2mat(eta_groups(:)'),'Labels',grp_labels);
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS); xlabel('\tau_r (s)'); ylabel('\eta (DAF-1)');
export_journal(fig,fd,'Fig_G2_BoxPlot',DPI,cd_dir);

% G3: sensitivity
sens_c=zeros(1,7);
for pj=1:7
    vp=b_vals(pj)*(1+std_p(pj)*randn(nMC,1)); Bs=zeros(nMC,1);
    for mc=1:nMC
        ps_s=bp; ps_s.(p_list{pj})=max(1e-12,vp(mc));
        if strcmp(p_list{pj},'thick'); ps_s.A=pi*ps_s.d*ps_s.thick; end
        Bs(mc)=compute_effective_boley_analytical(ps_s,0.0567).B_effective;
    end
    Rc=corrcoef(vp,Bs); sens_c(pj)=abs(Rc(1,2));
end
[s_s,idx]=sort(sens_c,'descend');
fig=figure('Position',[50,50,650,450],'Visible','off'); hold on;
barh(s_s,'FaceColor',[0.5,0.3,0.7]);
apply_style(gca,FONT_LABEL,FONT_TICK,LW_AXIS);
set(gca,'YTick',1:7,'YTickLabel',p_list(idx)); xlabel('|Correlation with B_{eff}|');
export_journal(fig,fd,'Fig_G3_Sensitivity',DPI,cd_dir);

% G4: flow
fig=figure('Position',[50,50,800,550],'Visible','off'); axis off; hold on;
flow={'Define uncertain parameters + PDFs','Generate N samples (LHS)','Run model for each sample','Collect output distributions','Compute: mean, std, 95% CI','Sensitivity indices (Sobol)','Report: worst/best case + bounds'};
for i=1:7
    yp=0.92-i*0.11;
    rectangle('Position',[0.1,yp-0.03,0.8,0.06],'EdgeColor',[0.3,0.5,0.7],'LineWidth',LW_AXIS,'Curvature',0.1);
    text(0.5,yp,flow{i},'FontName',JF,'FontSize',15,'HorizontalAlignment','center');
    if i<7; plot([0.5,0.5],[yp-0.03,yp-0.08],'k-','LineWidth',1.2); end
end
export_journal(fig,fd,'Fig_G4_UncertaintyFlow',DPI,cd_dir);

T_g=table((1:nMC)',B_mc,DAF_mc,'VariableNames',{'Sample','B_eff','DAF_eff'});
writetable(T_g,fullfile(cd_dir,'Fig_G_MonteCarlo.csv'));

fprintf('\n╔══════════════════════════════════════════╗\n');
fprintf('║  期刊规范重绘完成 — 27张图全部达标        ║\n');
fprintf('╚══════════════════════════════════════════╝\n');
end

%% ===== Helper functions =====
function apply_style(ax,fs_label,fs_tick,lw_axis)
    set(ax,'FontName','Times New Roman','FontSize',fs_tick,'LineWidth',lw_axis,...
        'Box','on','TickDir','in','Color','white','GridLineStyle','none');
    set(ax.XLabel,'FontSize',fs_label); set(ax.YLabel,'FontSize',fs_label);
end

function export_journal(fig,fd,tag,DPI,cd_dir)
    set(fig,'Color','white'); drawnow;
    exportgraphics(fig,fullfile(fd,[tag,'.png']),'Resolution',DPI,'BackgroundColor','white');
    exportgraphics(fig,fullfile(fd,[tag,'.tif']),'Resolution',DPI,'BackgroundColor','white');
    exportgraphics(fig,fullfile(fd,[tag,'.pdf']),'ContentType','vector','BackgroundColor','white');
    fprintf('  -> %s\n',tag);
end

function ps=set_g(ps,field,val); ps.(field)=val; end
function s=iif_s(c,t,f); if c; s=t; else; s=f; end; end
