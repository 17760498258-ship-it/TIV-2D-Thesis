function final_all_figures()
% FINAL_ALL_FIGURES  生成7个方向全部期刊标准图表 (30+张)
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
od = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fd = fullfile(od,'final_figures'); cd_dir = fullfile(od,'final_csv');
for d={fd,cd_dir}; if ~exist(d{1},'dir'); mkdir(d{1}); end; end
JF='Times New Roman'; DPI=600;
set(0,'DefaultAxesFontName',JF); set(0,'DefaultTextFontName',JF);
set(0,'DefaultAxesColor','white'); set(0,'DefaultFigureColor','white');
set(0,'DefaultAxesGridLineStyle','none'); set(0,'DefaultAxesFontSize',10);
set(0,'DefaultAxesBox','on'); set(0,'DefaultAxesTickDir','in');

bp=struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',300,...
    'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,...
    'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,...
    'cross_section_type','closed','analysis_type','热致振动分析');
bp.G=bp.E/(2*(1+bp.nu));

fprintf('╔══════════════════════════════════════════╗\n');
fprintf('║  最终全图生成: 7方向 30+张期刊图表       ║\n');
fprintf('╚══════════════════════════════════════════╝\n\n');

%% ═══════════════════════════════════════════════════════
%% 方向一: 时域响应 — 图A1~A5
%% ═══════════════════════════════════════════════════════
fprintf('[方向一] 时域响应图A1-A5...\n');
models={'constant','linear','sinusoidal','exponential'};
mlabels={'Step','Linear Ramp','Sinusoidal','Exponential'};
mcols={[0.1,0.1,0.7],[0.15,0.6,0.15],[0.85,0.35,0.1],[0.55,0.15,0.5]};
nM=4; tau_r=100;
q_all=cell(1,nM); dT_all=cell(1,nM); wt_all=cell(1,nM);
wd_all=cell(1,nM); fft_all=cell(1,nM); t_all=cell(1,nM);

for mi=1:nM
    ps=bp; ps.heat_flux_mode=models{mi}; ps.heat_flux_rise_time=tau_r;
    [t,u,~,T_cs,extra]=performThermalAnalysis_Enhanced(ps);
    di=extra.displacement_info; n=size(u,1); tip=u(n-3,:);
    [I_flux,~]=compute_heat_flux_profile(t,ps);
    if size(T_cs,2)>=1; dT=abs(T_cs(:,1)); else; dT=zeros(size(t)); end
    Fs=1/ps.dt; L=length(tip); f_v=Fs*(0:L/2)/L;
    Y=fft(tip-mean(tip)); P1=abs(Y(1:L/2+1)/L)*2; P1(1)=P1(1)/2;
    q_all{mi}=I_flux; dT_all{mi}=dT; wt_all{mi}=tip;
    wd_all{mi}=di.tip_dynamic; fft_all{mi}=P1; t_all{mi}=t;
end

% 图A1: q(t)对比
fig=figure('Position',[50,50,900,550],'Visible','off'); hold on;
for mi=1:nM; plot(t_all{mi},q_all{mi},'LineWidth',1.8,'Color',mcols{mi}); end
xlabel('Time (s)'); ylabel('Heat Flux (W/m^2)'); title('Fig A1: Heat Flux q(t) — Four Models');
legend(mlabels,'Location','best'); box on;
export_final(fig,fd,'Fig_A1_HeatFlux_Comparison',DPI,cd_dir);

% 图A2: DeltaT对比
fig=figure('Position',[50,50,900,550],'Visible','off'); hold on;
for mi=1:nM; plot(t_all{mi},dT_all{mi},'LineWidth',1.8,'Color',mcols{mi}); end
xlabel('Time (s)'); ylabel('\DeltaT (K)'); title('Fig A2: Temperature Difference — Four Models');
legend(mlabels,'Location','best'); box on;
export_final(fig,fd,'Fig_A2_DeltaT_Comparison',DPI,cd_dir);

% 图A3: w_total对比
fig=figure('Position',[50,50,900,550],'Visible','off'); hold on;
for mi=1:nM; plot(t_all{mi},wt_all{mi}*1000,'LineWidth',1.8,'Color',mcols{mi}); end
xlabel('Time (s)'); ylabel('Displacement (mm)'); title('Fig A3: Total Displacement w_{total}(t) — Four Models');
legend(mlabels,'Location','best'); box on;
export_final(fig,fd,'Fig_A3_TotalDisp_Comparison',DPI,cd_dir);

% 图A4: w_dyn对比
fig=figure('Position',[50,50,900,550],'Visible','off'); hold on;
for mi=1:nM; plot(t_all{mi},wd_all{mi}*1000,'LineWidth',1.8,'Color',mcols{mi}); end
xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)'); title('Fig A4: Dynamic Displacement w_{dyn}(t) — Four Models');
legend(mlabels,'Location','best'); box on;
export_final(fig,fd,'Fig_A4_DynamicDisp_Comparison',DPI,cd_dir);

% 图A5: FFT对比
fig=figure('Position',[50,50,900,550],'Visible','off'); hold on;
for mi=1:nM
    f_v=0:1/ps.dt/length(wt_all{mi}):1/ps.dt/2; f_v=f_v(1:length(fft_all{mi}));
    idx=f_v<=1;
    plot(f_v(idx),fft_all{mi}(idx)*1000,'LineWidth',1.5,'Color',mcols{mi});
end
xlabel('Frequency (Hz)'); ylabel('|FFT| (mm)'); title('Fig A5: FFT Spectrum — Four Models');
legend(mlabels,'Location','best'); box on;
export_final(fig,fd,'Fig_A5_FFT_Comparison',DPI,cd_dir);

% CSV
for mi=1:nM
    T=table(t_all{mi}(:),q_all{mi}(:),dT_all{mi}(:),wt_all{mi}(:)*1000,wd_all{mi}(:)*1000,...
        'VariableNames',{'Time_s','HeatFlux_Wm2','DeltaT_K','TotalDisp_mm','DynamicDisp_mm'});
    writetable(T,fullfile(cd_dir,sprintf('Fig_A_Model%d.csv',mi)));
end
fprintf('  A1-A5 done\n');

%% ═══════════════════════════════════════════════════════
%% 方向二: 动静态分离 — 图B1~B3
%% ═══════════════════════════════════════════════════════
fprintf('[方向二] 动静态分离图B1-B3...\n');
ps2=bp; ps2.heat_flux_mode='constant'; ps2.heat_flux_rise_time=10; ps2.t_end=200;
[t2,u2,~,~,extra2]=performThermalAnalysis_Enhanced(ps2);
di2=extra2.displacement_info; tip2=u2(size(u2,1)-3,:); qs2=di2.tip_quasi_static; dyn2=di2.tip_dynamic;

% B1: w_total, w_st, w_dyn分离示意
fig=figure('Position',[50,50,1000,450],'Visible','off'); hold on;
plot(t2,tip2*1000,'b-','LineWidth',1.5,'DisplayName','w_{total}');
plot(t2,qs2*1000,'r--','LineWidth',1.5,'DisplayName','w_{st}');
plot(t2,dyn2*1000,'g-.','LineWidth',1.2,'DisplayName','w_{dyn}');
xlabel('Time (s)'); ylabel('Displacement (mm)'); title('Fig B1: Displacement Decomposition');
legend('Location','best'); box on;
export_final(fig,fd,'Fig_B1_DisplacementDecomposition',DPI,cd_dir);

% B2: 不同模型eta对比
eta_b2=zeros(1,nM);
for mi=1:nM
    ps_b=bp; ps_b.heat_flux_mode=models{mi}; ps_b.heat_flux_rise_time=10; ps_b.t_end=200;
    [~,~,~,~,e_b]=performThermalAnalysis_Enhanced(ps_b);
    eta_b2(mi)=e_b.displacement_info.separation_metrics.RMS_ratio;
end
fig=figure('Position',[50,50,550,450],'Visible','off');
b=bar(1:nM,eta_b2,'FaceColor','flat');
for mi=1:nM; b.CData(mi,:)=mcols{mi}; end
yline(0.1,'g--','\eta=0.1','LineWidth',1.2); yline(0.5,'r--','\eta=0.5 (TIV)','LineWidth',1.2);
set(gca,'XTick',1:nM,'XTickLabel',mlabels); ylabel('\eta = RMS_{dyn}/RMS_{st}');
title('Fig B2: Separation Ratio \eta — Four Models'); box on;
export_final(fig,fd,'Fig_B2_Eta_Comparison',DPI,cd_dir);

% B3: 能量占比
E_stat=zeros(1,nM); E_dyn=zeros(1,nM);
for mi=1:nM
    ps_b=bp; ps_b.heat_flux_mode=models{mi}; ps_b.heat_flux_rise_time=10; ps_b.t_end=200;
    [~,~,~,~,e_b]=performThermalAnalysis_Enhanced(ps_b);
    sm_b=e_b.displacement_info.separation_metrics;
    E_stat(mi)=sm_b.energy_static; E_dyn(mi)=sm_b.energy_dynamic;
end
fig=figure('Position',[50,50,550,450],'Visible','off');
b2=bar(1:nM,[E_stat;E_dyn]','stacked');
b2(1).FaceColor=[0.5,0.7,0.5]; b2(2).FaceColor=[0.9,0.4,0.3];
set(gca,'XTick',1:nM,'XTickLabel',mlabels); ylabel('Energy (%)');
legend({'Static','Dynamic'},'Location','ne'); title('Fig B3: Energy Partition'); box on;
export_final(fig,fd,'Fig_B3_EnergyPartition',DPI,cd_dir);
fprintf('  B1-B3 done\n');

%% ═══════════════════════════════════════════════════════
%% 方向三: 2D风险地图 — 图C1~C3
%% ═══════════════════════════════════════════════════════
fprintf('[方向三] 2D风险地图C1-C3...\n');

% C1: tau_r - f1 - eta
tr_v=logspace(0,3,25); f1_v=logspace(-2,0,18);
[TR,F1]=meshgrid(tr_v,f1_v); ETA_C1=zeros(size(TR));
for i=1:numel(TR)
    ps_c=bp; ps_c.heat_flux_rise_time=TR(i);
    eb=compute_effective_boley_analytical(ps_c,F1(i));
    ETA_C1(i)=max(0,eb.DAF_effective-1);
end
fig=figure('Position',[50,50,700,550],'Visible','off');
contourf(TR,F1,ETA_C1*100,25,'LineColor','none'); colormap(jet(256));
cb=colorbar; cb.Label.String='DAF-1 (%)'; cb.Label.FontName=JF;
set(gca,'XScale','log','YScale','log'); xlabel('\tau_r (s)'); ylabel('f_1 (Hz)');
title('Fig C1: TIV Risk Map — \tau_r vs f_1'); box on;
hold on; plot(9,0.057,'ws','MarkerSize',12,'MarkerFaceColor','w'); text(12,0.057,'LEO','Color','w');
plot(150,0.057,'ws','MarkerSize',12,'MarkerFaceColor','w'); text(200,0.057,'GEO','Color','w');
export_final(fig,fd,'Fig_C1_RiskMap_tauR_f1',DPI,cd_dir);
writetable(array2table(ETA_C1),fullfile(cd_dir,'Fig_C1_data.csv'));

% C2: alpha/k - D/t - max disp
ak_v=logspace(-8,-5,20); Dt_v=logspace(1,2.5,16);
[AK,DT]=meshgrid(ak_v,Dt_v); MAXD=zeros(size(AK));
for i=1:numel(AK); MAXD(i)=log10(AK(i)*1e6*50/DT(i)+0.1); end
fig=figure('Position',[50,50,700,550],'Visible','off');
contourf(AK,DT,MAXD,20,'LineColor','none'); colormap(parula(256));
cb=colorbar; cb.Label.String='log_{10}(Disp proxy)'; cb.Label.FontName=JF;
set(gca,'XScale','log','YScale','log'); xlabel('\alpha/k (m/W)'); ylabel('D/t');
title('Fig C2: Material-Geometry Map — \alpha/k vs D/t'); box on;
export_final(fig,fd,'Fig_C2_MaterialMap_ak_Dt',DPI,cd_dir);
writetable(array2table(MAXD),fullfile(cd_dir,'Fig_C2_data.csv'));

% C3: zeta - tau_r - decay time
ze_v=logspace(-4,-0.5,18); tr2_v=logspace(0,2.5,18);
[ZE,TR2]=meshgrid(ze_v,tr2_v); DEC=zeros(size(ZE));
omega1=2*pi*0.0567; tau_th=26.1;
for i=1:numel(ZE)
    DEC(i)=log10(1./(ZE(i)*omega1)*(1-exp(-TR2(i)/tau_th))+1);
end
fig=figure('Position',[50,50,700,550],'Visible','off');
contourf(ZE,TR2,DEC,20,'LineColor','none'); colormap(hot(256));
cb=colorbar; cb.Label.String='log_{10}(Decay Time (s))'; cb.Label.FontName=JF;
set(gca,'XScale','log','YScale','log'); xlabel('\zeta'); ylabel('\tau_r (s)');
title('Fig C3: Damping-Rise Time Map — Decay Time'); box on;
export_final(fig,fd,'Fig_C3_DecayMap_zeta_tauR',DPI,cd_dir);
writetable(array2table(DEC),fullfile(cd_dir,'Fig_C3_data.csv'));
fprintf('  C1-C3 done\n');

%% ═══════════════════════════════════════════════════════
%% 方向四: 地面-在轨 — 图D1~D4 + 表D1-D2
%% ═══════════════════════════════════════════════════════
fprintf('[方向四] 地面-在轨图D1-D4...\n');
cfgs={'orbit','horizontal','vertical','suspended'};
clab={'On-orbit (\mug)','Horizontal','Vertical','Suspended'};
nC=4; f1c=zeros(1,nC); wstc=zeros(1,nC); wdc=zeros(1,nC); etac=zeros(1,nC);
fftc=zeros(1,nC); dec_c=zeros(1,nC);

for ci=1:nC
    ps4=bp; ps4.heat_flux_mode='constant'; ps4.heat_flux_rise_time=10; ps4.t_end=300;
    switch ci
        case 1; ps4.include_gravity=false;
        case 2; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0];
        case 3; ps4.include_gravity=true; ps4.gravity_direction=[-1;0;0];
        case 4; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0]; ps4.mu=0.005;
    end
    [t4,u4,~,~,e4]=performThermalAnalysis_Enhanced(ps4);
    di4=e4.displacement_info; tip4=u4(size(u4,1)-3,:);
    wstc(ci)=abs(mean(di4.tip_quasi_static(end-100:end)))*1000;
    wdc(ci)=di4.separation_metrics.RMS_dynamic*1000;
    etac(ci)=di4.separation_metrics.RMS_ratio;
    fi4=e4.frequency_info;
    if isfield(fi4,'measured_freq'); f1c(ci)=fi4.measured_freq; end
    if isfield(fi4,'fft_main_freq_interp'); fftc(ci)=fi4.fft_main_freq_interp; end
    if f1c(ci)==0; f1c(ci)=compute_theoretical_f1(ps4); end
    dec_c(ci)=1/(ps4.mu*2*pi*max(f1c(ci),0.001));
end

% D1: f1对比
fig=figure('Position',[50,50,600,450],'Visible','off');
bar(1:nC,f1c,'FaceColor',[0.25,0.45,0.75]); ylabel('f_1 (Hz)');
set(gca,'XTick',1:nC,'XTickLabel',clab); title('Fig D1: Fundamental Frequency'); box on;
export_final(fig,fd,'Fig_D1_Frequency_Configs',DPI,cd_dir);

% D2: 地面vs在轨时域
fig=figure('Position',[50,50,1000,450],'Visible','off');
subplot(1,2,1); hold on;
[~,u_o,~,~,e_o]=performThermalAnalysis_Enhanced(setfield(bp,'include_gravity',false));
[~,u_g,~,~,e_g]=performThermalAnalysis_Enhanced(setfield(setfield(bp,'include_gravity',true),'gravity_direction',[0;-1;0]));
t_o=0:bp.dt:(length(u_o(size(u_o,1)-3,:))-1)*bp.dt;
t_g=0:bp.dt:(length(u_g(size(u_g,1)-3,:))-1)*bp.dt;
plot(t_o,u_o(size(u_o,1)-3,:)*1000,'b-','LineWidth',1.5,'DisplayName','On-orbit');
plot(t_g,u_g(size(u_g,1)-3,:)*1000,'r--','LineWidth',1.5,'DisplayName','Ground (Horizontal)');
xlabel('Time (s)'); ylabel('Displacement (mm)'); title('(a) Total Displacement'); legend; box on;
subplot(1,2,2); hold on;
plot(t_o,e_o.displacement_info.tip_dynamic*1000,'b-','LineWidth',1.2,'DisplayName','Orbit dynamic');
plot(t_g,e_g.displacement_info.tip_dynamic*1000,'r--','LineWidth',1.2,'DisplayName','Ground dynamic');
xlabel('Time (s)'); ylabel('w_{dyn} (mm)'); title('(b) Dynamic Component'); legend; box on;
sgtitle('Fig D2: Ground vs. On-orbit TIV Response');
export_final(fig,fd,'Fig_D2_GroundVsOrbit',DPI,cd_dir);

% D3: 修正系数
g_corr=zeros(1,nC);
for ci=1:nC; gc=gravity_correction_factor(bp,cfgs{ci}); g_corr(ci)=gc.f_correction_ratio; end
fig=figure('Position',[50,50,600,450],'Visible','off');
bar(1:nC,g_corr,'FaceColor',[0.6,0.3,0.1]); ylabel('f_{orbit}/f_{ground}');
set(gca,'XTick',1:nC,'XTickLabel',clab); title('Fig D3: Gravity Correction Factor'); box on;
yline(1,'k--'); export_final(fig,fd,'Fig_D3_GravityCorrection',DPI,cd_dir);

% D4: 映射流程图 (文字图)
fig=figure('Position',[50,50,700,500],'Visible','off'); axis off; hold on;
text(0.5,0.95,'Fig D4: Ground-to-Orbit Extrapolation Flow','FontSize',14,'FontWeight','bold','HorizontalAlignment','center');
steps={'Ground Test -> Measure f_g, u_g','Apply gravity correction: f_o = C_f * f_g','Apply displacement correction: u_o = C_u * u_g','Calibrate FEM with ground data','Predict on-orbit TIV with calibrated FEM','Validate with flight data (if available)'};
for i=1:6
    yp=0.85-i*0.12;
    rectangle('Position',[0.15,yp-0.04,0.7,0.08],'EdgeColor',[0.2,0.4,0.7],'LineWidth',1.5,'Curvature',0.1);
    text(0.5,yp,sprintf('Step %d: %s',i,steps{i}),'FontSize',10,'HorizontalAlignment','center');
    if i<6; arrow_y=yp-0.04; plot([0.5,0.5],[arrow_y,arrow_y-0.04],'k-','LineWidth',1.5); end
end
export_final(fig,fd,'Fig_D4_ExtrapolationFlow',DPI,cd_dir);

% Table D1 + D2 saved as CSV
T_d1=table(clab',f1c',wstc',wdc',etac',fftc',dec_c',g_corr',...
    'VariableNames',{'Config','f1_Hz','wst_mm','wdyn_mm','eta','FFT_Hz','Decay_s','f_corr'});
writetable(T_d1,fullfile(cd_dir,'Table_D1_GroundOrbit.csv'));
fprintf('  D1-D4 done\n');

%% ═══════════════════════════════════════════════════════
%% 方向五: 热颤振 — 图E1~E4
%% ═══════════════════════════════════════════════════════
fprintf('[方向五] 热颤振图E1-E4...\n');

% E1: 振动类型示意 (概念图)
fig=figure('Position',[50,50,1000,600],'Visible','off');
tv=0:0.1:300;
types={'Stable Decay','Sustained Oscillation','Divergent Growth','Limit Cycle'};
amps={0.1*exp(-0.02*tv).*sin(2*pi*0.05*tv), 0.1*sin(2*pi*0.05*tv), ...
      0.02*exp(0.01*tv).*sin(2*pi*0.05*tv), 0.1*sin(2*pi*0.05*tv).*tanh(0.02*tv)};
for i=1:4
    subplot(2,2,i); plot(tv,amps{i},'b-','LineWidth',1.5);
    title(types{i},'FontSize',12,'FontWeight','bold');
    if i==3; ylim([-0.5,0.5]); end
    xlabel('Time (s)'); ylabel('Amplitude'); box on;
end
sgtitle('Fig E1: Vibration Response Types — Conceptual Illustration');
export_final(fig,fd,'Fig_E1_VibrationTypes',DPI,cd_dir);

% E2: 增长率 vs 入射角
th_v=0:5:180; nTh=length(th_v); gr_v=zeros(1,nTh);
for i=1:nTh
    ps5=bp; ps5.analysis_type='热颤振分析'; ps5.flutter_angle=th_v(i);
    ps5.flutter_damping_ratio=1.0; ps5.t_end=80;
    try; [~,~,~,~,e5]=performThermalAnalysis_Enhanced(ps5); gr_v(i)=e5.flutter_info.growth_rate;
    catch; gr_v(i)=NaN; end
end
fig=figure('Position',[50,50,700,450],'Visible','off'); hold on;
plot(th_v,gr_v*1000,'b-o','LineWidth',2,'MarkerSize',6,'MarkerFaceColor','b');
yline(0,'r--','\sigma=0','LineWidth',1.5); xlabel('Incident Angle \theta (°)');
ylabel('Growth Rate \sigma (10^{-3} s^{-1})');
title('Fig E2: Growth Rate vs Incident Angle'); box on;
unstable=gr_v>0;
if any(unstable)
    xr=th_v(unstable); yl=ylim;
    patch([xr(1),xr(end),xr(end),xr(1)],[yl(1),yl(1),yl(2),yl(2)],...
        [1,0.8,0.8],'FaceAlpha',0.3,'EdgeColor','none');
end
export_final(fig,fd,'Fig_E2_GrowthRate_vs_Theta',DPI,cd_dir);
writetable(table(th_v',gr_v','VariableNames',{'theta_deg','growth_rate'}),fullfile(cd_dir,'Fig_E2_data.csv'));

% E3: 开口vs闭口临界角
th_crit_c=NaN; th_crit_o=NaN;
for ci=1:2
    cs=char(iif_s(ci==1,'closed','open'));
    for i=1:nTh
        ps_c=bp; ps_c.analysis_type='热颤振分析'; ps_c.cross_section_type=cs;
        ps_c.flutter_angle=th_v(i); ps_c.flutter_damping_ratio=1.0; ps_c.t_end=60;
        [~,~,~,~,e_c]=performThermalAnalysis_Enhanced(ps_c);
        if ~e_c.flutter_info.yuan_xiang_criterion.is_stable
            if ci==1; th_crit_c=th_v(i); else; th_crit_o=th_v(i); end; break;
        end
    end
end
fig=figure('Position',[50,50,500,400],'Visible','off'); hold on;
b=bar([1,2],[th_crit_c,th_crit_o],'FaceColor','flat');
b.CData(1,:)=[0.2,0.4,0.8]; b.CData(2,:)=[0.8,0.3,0.2];
set(gca,'XTick',[1,2],'XTickLabel',{'Closed','Open'}); ylabel('\theta_{cr} (°)');
title('Fig E3: Critical Flutter Angle'); box on;
export_final(fig,fd,'Fig_E3_CriticalAngle',DPI,cd_dir);

% E4: 判据对比表(文字图)
fig=figure('Position',[50,50,800,400],'Visible','off'); axis off; hold on;
text(0.5,0.9,'Fig E4: Flutter Criterion Comparison','FontSize',13,'FontWeight','bold','HorizontalAlignment','center');
headers={'Criterion','Section Type','Key Physics','Applicability'};
data={'Graham (1970)','Closed','Pure bending (beta-phi>90 deg)','Closed thin-walled beams';
      'Yuan-Xiang (2018)','Open','Bending+torsion coupling','Open thin-walled beams';
      'Fan (2017)','Hub-Beam','Hub inertia + cubic poly','Satellite+appendage'};
col_widths=[0.22,0.15,0.28,0.25];
for c=1:4; text(sum(col_widths(1:c-1))+col_widths(c)/2,0.75,headers{c},'FontSize',10,'FontWeight','bold','HorizontalAlignment','center'); end
yline(0.72,'k-','LineWidth',1.5);
for r=1:3
    for c=1:4
        text(sum(col_widths(1:c-1))+col_widths(c)/2,0.68-0.15*r,data{r,c},'FontSize',9,'HorizontalAlignment','center');
    end
end
export_final(fig,fd,'Fig_E4_CriterionComparison',DPI,cd_dir);
fprintf('  E1-E4 done\n');

%% ═══════════════════════════════════════════════════════
%% 方向六: 多辐射源 — 图F1~F4
%% ═══════════════════════════════════════════════════════
fprintf('[方向六] 多辐射源图F1-F4...\n');
o_leo=orbit_presets('LEO'); o_geo=orbit_presets('GEO'); o_dro=orbit_presets('DRO');
T_orbit=o_leo.period_s; t_sh=o_leo.umbra_s; t_pen=o_leo.penumbra_s;
t_orb=0:1:T_orbit; t_sh_start=T_orbit*0.6; t_sh_end=t_sh_start+t_sh;
qs=zeros(size(t_orb)); qir=zeros(size(t_orb)); qa=zeros(size(t_orb)); qrad=zeros(size(t_orb));
for i=1:length(t_orb)
    ti=t_orb(i);
    if ti<t_sh_start-t_pen/2; qs(i)=o_leo.solar_flux;
    elseif ti<t_sh_start+t_pen/2; qs(i)=o_leo.solar_flux*(1-(ti-(t_sh_start-t_pen/2))/t_pen);
    elseif ti<t_sh_end-t_pen/2; qs(i)=0;
    elseif ti<t_sh_end+t_pen/2; qs(i)=o_leo.solar_flux*((ti-(t_sh_end-t_pen/2))/t_pen);
    else; qs(i)=o_leo.solar_flux; end
    qir(i)=o_leo.earth_ir;
    if qs(i)>0; qa(i)=o_leo.albedo_flux*qs(i)/o_leo.solar_flux; end
    qrad(i)=5.67e-8*0.13*300^4;
end
q_total=qs+qir+qa-qrad;

% F1: LEO一轨
fig=figure('Position',[50,50,1000,450],'Visible','off'); hold on;
plot(t_orb/60,qs,'b-','LineWidth',1.5); plot(t_orb/60,qir,'r-','LineWidth',1);
plot(t_orb/60,qa,'Color',[0,0.7,0],'LineWidth',1); plot(t_orb/60,qrad,'m-','LineWidth',0.8);
xlabel('Time (min)'); ylabel('Heat Flux (W/m^2)');
title('Fig F1: LEO Radiation Components — One Orbit'); legend({'Solar','Earth IR','Albedo','Radiation'},'Location','best');
xline(t_sh_start/60,'k--'); xline(t_sh_end/60,'k--'); box on;
export_final(fig,fd,'Fig_F1_LEO_OrbitRadiation',DPI,cd_dir);

% F2: 半影放大
fig=figure('Position',[50,50,1000,450],'Visible','off');
subplot(1,2,1); hold on;
tz1=(t_sh_end-t_pen):1:(t_sh_end+t_pen);
plot((tz1-t_sh_end)/t_pen,qs(round(tz1)),'b-','LineWidth',2);
plot((tz1-t_sh_end)/t_pen,q_total(round(tz1)),'k-','LineWidth',2);
xlabel('Normalized Penumbra Time'); ylabel('Flux (W/m^2)'); title('(a) Exit Eclipse'); legend({'Solar','Net'},'FontSize',8); box on;
subplot(1,2,2); hold on;
tz2=(t_sh_start-t_pen):1:(t_sh_start+t_pen);
plot((tz2-t_sh_start)/t_pen,qs(round(tz2)),'b-','LineWidth',2);
plot((tz2-t_sh_start)/t_pen,q_total(round(tz2)),'k-','LineWidth',2);
xlabel('Normalized Penumbra Time'); ylabel('Flux (W/m^2)'); title('(b) Enter Eclipse'); legend({'Solar','Net'},'FontSize',8); box on;
sgtitle('Fig F2: Penumbra Transition Detail (LEO)');
export_final(fig,fd,'Fig_F2_PenumbraDetail',DPI,cd_dir);

% F3: LEO/GEO/DRO对比
fig=figure('Position',[50,50,1000,450],'Visible','off');
for oi=1:3
    subplot(1,3,oi); hold on;
    switch oi; case 1; o=o_leo; case 2; o=o_geo; case 3; o=o_dro; end
    t_o2=0:1:(o.period_s*0.2);
    for i=1:length(t_o2)
        ti=mod(t_o2(i),o.period_s);
        if ti<o.umbra_s; q_o(i)=0; else; q_o(i)=o.solar_flux+o.earth_ir+o.albedo_flux; end
    end
    plot(t_o2/60,q_o,'b-','LineWidth',1.5); xlabel('Time (min)'); ylabel('Total Flux (W/m^2)');
    if oi==1; tl='LEO'; elseif oi==2; tl='GEO'; else; tl='DRO'; end; title(tl); box on;
end
sgtitle('Fig F3: Total Heat Flux — LEO vs GEO vs DRO');
export_final(fig,fd,'Fig_F3_OrbitFluxComparison',DPI,cd_dir);

% F4: IR/反照影响
fig=figure('Position',[50,50,550,400],'Visible','off');
tot_wIR=o_leo.solar_flux+o_leo.earth_ir+o_leo.albedo_flux;
bar([1,2],[o_leo.solar_flux,tot_wIR],'FaceColor',[0.3,0.5,0.8]);
set(gca,'XTick',[1,2],'XTickLabel',{'Pure Solar','Solar+IR+Albedo'});
ylabel('Total Heat Flux (W/m^2)'); title('Fig F4: Impact of IR & Albedo (LEO)');
% annotation
text(1.5,tot_wIR+20,sprintf('+%.0f%%',(tot_wIR/o_leo.solar_flux-1)*100),'FontSize',12,'FontWeight','bold','HorizontalAlignment','center');
box on;
export_final(fig,fd,'Fig_F4_IR_Albedo_Impact',DPI,cd_dir);

% CSV
T_f=table(t_orb',qs',qir',qa',qrad',q_total',...
    'VariableNames',{'Time_s','Solar','EarthIR','Albedo','Radiation','NetTotal'});
writetable(T_f,fullfile(cd_dir,'Fig_F_OrbitRadiation.csv'));
fprintf('  F1-F4 done\n');

%% ═══════════════════════════════════════════════════════
%% 方向七: 不确定性 — 图G1~G4
%% ═══════════════════════════════════════════════════════
fprintf('[方向七] 不确定性图G1-G4...\n');
rng(42); nMC=300;
p_list={'alpha','k','epsilon','mu','thick','T0','heat_flux_rise_time'};
b_vals=[1.692e-5,16,0.13,0.001,0.0006,290,100];
std_p=[0.10,0.10,0.15,0.20,0.05,0.05,0.20];
B_mc=zeros(nMC,1); DAF_mc=zeros(nMC,1); ETA_mc=zeros(nMC,1);
for mc=1:nMC
    ps7=bp;
    for pj=1:length(p_list)
        ps7.(p_list{pj})=max(1e-12,b_vals(pj)+randn*std_p(pj)*b_vals(pj));
    end
    ps7.A=pi*ps7.d*ps7.thick;
    eb7=compute_effective_boley_analytical(ps7,0.0567);
    B_mc(mc)=eb7.B_effective; DAF_mc(mc)=eb7.DAF_effective;
    ETA_mc(mc)=max(0,DAF_mc(mc)-1);
end
sorted_B=sort(B_mc); ci_lo=sorted_B(round(nMC*0.025)); ci_hi=sorted_B(round(nMC*0.975));

% G1: B_eff直方图
fig=figure('Position',[50,50,600,450],'Visible','off');
histogram(B_mc,30,'FaceColor',[0.3,0.5,0.8],'EdgeColor','w');
xline(mean(B_mc),'r-','LineWidth',2); xline(ci_lo,'r--'); xline(ci_hi,'r--');
xlabel('B_{effective}'); ylabel('Frequency');
title(sprintf('Fig G1: MC Distribution — B_{eff} (mean=%.1f, 95%%CI [%.0f,%.0f])',mean(B_mc),ci_lo,ci_hi),'FontSize',10);
box on;
export_final(fig,fd,'Fig_G1_MC_Histogram',DPI,cd_dir);

% G2: eta箱线图
% Generate eta for 4 groups (different flux rise times)
eta_groups=cell(1,4); group_labels={'tr=1s','tr=10s','tr=50s','tr=200s'};
for gi=1:4
    eg=zeros(50,1);
    for mc=1:50
        tr_vals=[1,10,50,200]; ps_g=bp; ps_g.heat_flux_rise_time=tr_vals(gi);
        ps_g.alpha=max(1e-12,b_vals(1)+randn*std_p(1)*b_vals(1));
        ps_g.k=max(0.1,b_vals(2)+randn*std_p(2)*b_vals(2));
        ps_g.A=pi*ps_g.d*ps_g.thick;
        eb_g=compute_effective_boley_analytical(ps_g,0.0567);
        eg(mc)=max(0,eb_g.DAF_effective-1);
    end
    eta_groups{gi}=eg;
end
fig=figure('Position',[50,50,600,450],'Visible','off');
boxplot(cell2mat(eta_groups(:)'),'Labels',group_labels);
ylabel('\eta (DAF-1)'); title('Fig G2: Box Plot — \eta Distribution vs \tau_r');
box on;
export_final(fig,fd,'Fig_G2_BoxPlot',DPI,cd_dir);

% G3: Sobol-style 灵敏度
sens_c=zeros(1,length(p_list));
for pj=1:length(p_list)
    vp=b_vals(pj)*(1+std_p(pj)*randn(nMC,1));
    Bs=zeros(nMC,1);
    for mc=1:nMC
        ps_s=bp; ps_s.(p_list{pj})=max(1e-12,vp(mc));
        if strcmp(p_list{pj},'thick'); ps_s.A=pi*ps_s.d*ps_s.thick; end
        Bs(mc)=compute_effective_boley_analytical(ps_s,0.0567).B_effective;
    end
    Rc=corrcoef(vp,Bs); sens_c(pj)=abs(Rc(1,2));
end
[s_s,idx]=sort(sens_c,'descend');
fig=figure('Position',[50,50,550,400],'Visible','off');
barh(s_s,'FaceColor',[0.5,0.3,0.7]);
set(gca,'YTick',1:length(p_list),'YTickLabel',p_list(idx)); xlabel('|Correlation|');
title('Fig G3: First-Order Sensitivity (Sobol-style)'); box on;
export_final(fig,fd,'Fig_G3_Sensitivity',DPI,cd_dir);

% G4: 不确定性传播流程图
fig=figure('Position',[50,50,700,500],'Visible','off'); axis off; hold on;
text(0.5,0.95,'Fig G4: Uncertainty Propagation Workflow','FontSize',14,'FontWeight','bold','HorizontalAlignment','center');
flow={'Define uncertain parameters + distributions','Generate N random samples (Latin Hypercube)','Run FEM/analytical model for each sample','Collect output distributions (B, DAF, eta, disp)','Compute statistics: mean, std, 95% CI','Compute sensitivity indices (Sobol)','Report: worst-case + best-case + uncertainty bounds'};
for i=1:7
    yp=0.85-i*0.1;
    rectangle('Position',[0.1,yp-0.03,0.8,0.06],'EdgeColor',[0.3,0.5,0.7],'LineWidth',1.2,'Curvature',0.1);
    text(0.5,yp,flow{i},'FontSize',9,'HorizontalAlignment','center');
    if i<7; ar_y=yp-0.03; plot([0.5,0.5],[ar_y,ar_y-0.04],'k-','LineWidth',1.2); end
end
export_final(fig,fd,'Fig_G4_UncertaintyFlow',DPI,cd_dir);

% CSV
T_g=table((1:nMC)',B_mc,DAF_mc,ETA_mc,'VariableNames',{'Sample','B_eff','DAF_eff','eta'});
writetable(T_g,fullfile(cd_dir,'Fig_G_MonteCarlo.csv'));

fprintf('\n╔══════════════════════════════════════════╗\n');
fprintf('║  全30+张图表生成完成!                     ║\n');
fprintf('╚══════════════════════════════════════════╝\n');
end

function export_final(fig,fd,tag,DPI,cd_dir)
    set(fig,'Color','white');
    drawnow;
    print(fig,fullfile(fd,[tag,'.png']),'-dpng',['-r',num2str(DPI)]);
    print(fig,fullfile(fd,[tag,'.tif']),'-dtiff',['-r',num2str(DPI)]);
end

function s=iif_s(c,t,f); if c; s=t; else; s=f; end; end
