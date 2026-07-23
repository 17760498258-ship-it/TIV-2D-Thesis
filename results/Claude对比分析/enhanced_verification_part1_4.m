% enhanced_verification_part1_4.m — Parts 1-4: 时域响应 + 分离流程 + 2D地图 + 地面在轨对比
clear; close all;
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
out_dir = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fig_dir = fullfile(out_dir, 'figures');
if ~exist(fig_dir,'dir'); mkdir(fig_dir); end
JF='Times New Roman'; dpi=300; do_png=true; do_tif=true;
fprintf('╔══════════════════════════════════════════════╗\n');
fprintf('║  深化验证 Part 1-4: 时域+分离+2D地图+重力    ║\n');
fprintf('╚══════════════════════════════════════════════╝\n\n');

% 基准参数
bp = struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',300,...
    'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,...
    'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,...
    'cross_section_type','closed','analysis_type','热致振动分析');
bp.G=bp.E/(2*(1+bp.nu));

%% ═══════════════════════════════════════════════════════════
%%  PART 1: 四组热流模型时域响应 (6-panel figure per model)
%% ═══════════════════════════════════════════════════════════
fprintf('[Part 1] 时域响应对比...\n');
models={'constant','linear','sinusoidal','exponential'};
m_labels={'Step','Linear Ramp','Sinusoidal','Exponential'};
m_colors={[0.1,0.1,0.8],[0.2,0.6,0.2],[0.9,0.4,0.1],[0.6,0.2,0.6]};
tau_r=100;

for mi=1:4
    ps=bp; ps.heat_flux_mode=models{mi}; ps.heat_flux_rise_time=tau_r;
    [t,u,T0,T_cs,extra]=performThermalAnalysis_Enhanced(ps);
    di=extra.displacement_info; n=size(u,1); tip_disp=u(n-3,:);
    qs=di.tip_quasi_static; dyn=di.tip_dynamic;

    % 热流
    [I_flux,~]=compute_heat_flux_profile(t,ps);
    % 温差 (T_cs第1列为cos摄动幅值)
    if size(T_cs,2)>=1; dT_hist=abs(T_cs(:,1)); else; dT_hist=zeros(size(t)); end

    % FFT
    Fs=1/ps.dt; L=length(tip_disp); f_fft=Fs*(0:(L/2))/L;
    Y=fft(tip_disp-mean(tip_disp)); P2=abs(Y/L); P1=P2(1:L/2+1); P1(2:end-1)=2*P1(2:end-1);

    fig=figure('Position',[50,50,1200,800],'Visible','off');
    subplot(2,3,1); plot(t,I_flux,'LineWidth',1.5,'Color',m_colors{mi});
    xlabel('t (s)'); ylabel('q(t) (W/m^2)'); title('(a) Heat Flux'); grid on;
    set(gca,'FontName',JF,'FontSize',10);
    subplot(2,3,2); plot(t,dT_hist,'LineWidth',1.5,'Color',m_colors{mi});
    xlabel('t (s)'); ylabel('\DeltaT (K)'); title('(b) Temperature Difference'); grid on;
    set(gca,'FontName',JF,'FontSize',10);
    subplot(2,3,3); hold on;
    plot(t,tip_disp*1000,'b-','LineWidth',1.2,'DisplayName','Total');
    plot(t,qs*1000,'r--','LineWidth',1,'DisplayName','Quasi-static');
    plot(t,dyn*1000,'g-.','LineWidth',1,'DisplayName','Dynamic');
    xlabel('t (s)'); ylabel('w (mm)'); title('(c) Tip Displacement');
    legend('Location','best'); grid on; set(gca,'FontName',JF,'FontSize',10);
    subplot(2,3,4); plot(t,qs*1000,'r-','LineWidth',1.5);
    xlabel('t (s)'); ylabel('w_{st} (mm)'); title('(d) Quasi-static'); grid on;
    set(gca,'FontName',JF,'FontSize',10);
    subplot(2,3,5); plot(t,dyn*1000,'g-','LineWidth',1.5);
    xlabel('t (s)'); ylabel('w_{dyn} (mm)'); title('(e) Dynamic Component'); grid on;
    set(gca,'FontName',JF,'FontSize',10);
    subplot(2,3,6); plot(f_fft(f_fft<=2),P1(f_fft<=2)*1000,'b-','LineWidth',1.2);
    xlabel('f (Hz)'); ylabel('|FFT| (mm)'); title('(f) FFT Spectrum'); grid on;
    set(gca,'FontName',JF,'FontSize',10);
    sgtitle(sprintf('Time-Domain Response: %s Heat Flux',m_labels{mi}),'FontName',JF,'FontSize',14,'FontWeight','bold');

    fname=sprintf('Fig_P1_%s_TimeDomain',models{mi});
    export_fig(fig,fullfile(fig_dir,fname),do_png,do_tif,dpi); close(fig);
    fprintf('  %s: max_disp=%.2fmm eta=%.2f\n',m_labels{mi},max(abs(tip_disp))*1000,di.separation_metrics.RMS_ratio);
end

%% ═══════════════════════════════════════════════════════════
%%  PART 2: 动静态分离完整流程 (documented step-by-step)
%% ═══════════════════════════════════════════════════════════
fprintf('\n[Part 2] 动静态分离完整流程...\n');
ps=bp; ps.heat_flux_mode='constant'; ps.heat_flux_rise_time=10; ps.t_end=200;
[t,u,T0,T_cs,extra]=performThermalAnalysis_Enhanced(ps);
di=extra.displacement_info; tip_disp=u(size(u,1)-3,:); qs=di.tip_quasi_static;
dyn=di.tip_dynamic; sm=di.separation_metrics;

% 分离流程示意图
fig=figure('Position',[50,50,1200,900],'Visible','off');

% Step 1: 总位移
subplot(3,3,1); plot(t,tip_disp*1000,'b-','LineWidth',1.2);
title('Step 1: Total Displacement w_{total}(t)'); xlabel('t(s)'); ylabel('mm');
grid on; set(gca,'FontName',JF,'FontSize',9);

% Step 2: 准静态分离
subplot(3,3,2); plot(t,qs*1000,'r-','LineWidth',1.2);
title('Step 2: Quasi-static w_{st}(t)=K^{-1}P_T(t)'); xlabel('t(s)'); ylabel('mm');
grid on; set(gca,'FontName',JF,'FontSize',9);

% Step 3: 动态 = 总 - 静态
subplot(3,3,3); plot(t,dyn*1000,'g-','LineWidth',1.2);
title('Step 3: Dynamic w_{dyn}=w_{total}-w_{st}'); xlabel('t(s)'); ylabel('mm');
grid on; set(gca,'FontName',JF,'FontSize',9);

% Step 4: RMS
ss=round(length(t)*0.7):length(t);
subplot(3,3,4); hold on;
plot(t(ss),qs(ss)*1000,'r-','LineWidth',1);
yline(mean(qs(ss))*1000,'r--',sprintf('mean=%.2f',mean(qs(ss))*1000));
yline((mean(qs(ss))+std(qs(ss)))*1000,'r:',sprintf('RMS=%.2f',sm.RMS_static*1000));
title(sprintf('Step 4: RMS_{st}=%.4f mm',sm.RMS_static*1000)); xlabel('t(s)');
grid on; set(gca,'FontName',JF,'FontSize',9);

% Step 5: 动态RMS
subplot(3,3,5); hold on;
plot(t(ss),dyn(ss)*1000,'g-','LineWidth',1);
yline(std(dyn(ss))*1000,'g--',sprintf('RMS=%.2f',sm.RMS_dynamic*1000));
title(sprintf('Step 5: RMS_{dyn}=%.4f mm',sm.RMS_dynamic*1000)); xlabel('t(s)');
grid on; set(gca,'FontName',JF,'FontSize',9);

% Step 6: 分离比
subplot(3,3,6);
bar([1,2],[sm.RMS_static,sm.RMS_dynamic]*1000,'FaceColor',[0.3,0.5,0.8]);
set(gca,'XTickLabel',{'RMS_{st}','RMS_{dyn}'});
title(sprintf('Step 6: eta=%.3f (%s)',sm.RMS_ratio,sm.separation_class));
ylabel('mm'); grid on; set(gca,'FontName',JF,'FontSize',10);

% Step 7: 能量
subplot(3,3,7); pie([sm.energy_static,sm.energy_dynamic],{'Static','Dynamic'});
title(sprintf('Step 7: Energy E_{dyn}=%.1f%%',sm.energy_dynamic));

% Step 8: FFT对比
subplot(3,3,8);
Fs=1/ps.dt; L=length(tip_disp); f_v=Fs*(0:L/2)/L;
Yt=fft(tip_disp-mean(tip_disp)); Ys=fft(qs-mean(qs)); Yd=fft(dyn-mean(dyn));
hold on; plot(f_v(f_v<=2),abs(Yt(1:length(f_v(f_v<=2)))/L)*1000,'b-');
plot(f_v(f_v<=2),abs(Yd(1:length(f_v(f_v<=2)))/L)*1000,'g-');
xlabel('f(Hz)'); ylabel('|FFT|(mm)'); title('Step 8: FFT Spectrum');
legend('Total','Dynamic'); grid on; set(gca,'FontName',JF,'FontSize',9);
xlim([0,1]);

% Step 9: 标准判据
subplot(3,3,9); axis off; text(0.05,0.9,'Step 9: TIV Classification','FontSize',12,'FontWeight','bold');
text(0.05,0.7,sprintf('eta=%.3f',sm.RMS_ratio),'FontSize',11);
if sm.RMS_ratio<0.1; text(0.05,0.5,'eta<0.1: Quasi-static dominant','FontSize',10,'Color',[0,0.6,0]);
elseif sm.RMS_ratio<0.5; text(0.05,0.5,'0.1<eta<0.5: Mixed response','FontSize',10,'Color',[0.9,0.6,0]);
else; text(0.05,0.5,'eta>0.5: Dynamic significant!','FontSize',10,'Color',[0.8,0,0]);
end
text(0.05,0.3,sprintf('Classification: %s',sm.separation_class),'FontSize',11,'FontWeight','bold');
if sm.TIV_alert; text(0.05,0.1,'TIV ALERT: True','FontSize',11,'Color','r','FontWeight','bold');
else; text(0.05,0.1,'TIV ALERT: False','FontSize',11,'Color',[0,0.5,0]); end

sgtitle('Dynamic/Static Separation — Complete Workflow (Han 2022 Method)','FontName',JF,'FontSize',14,'FontWeight','bold');
export_fig(fig,fullfile(fig_dir,'Fig_P2_SeparationWorkflow'),do_png,do_tif,dpi); close(fig);
fprintf('  Complete: eta=%.3f class=%s\n',sm.RMS_ratio,sm.separation_class);

%% ═══════════════════════════════════════════════════════════
%%  PART 3: 2D参数风险地图
%% ═══════════════════════════════════════════════════════════
fprintf('\n[Part 3] 2D参数风险地图...\n');

% --- Map 1: tau_r vs f1 -> eta (TIV risk map) ---
tau_r_vec=logspace(0,3,15); f1_vec=logspace(-2,0,12);
[TR,F1]=meshgrid(tau_r_vec,f1_vec);
ETA=zeros(size(TR));
for i=1:numel(TR)
    ps2=bp; ps2.heat_flux_rise_time=TR(i);
    eb=compute_effective_boley_analytical(ps2,F1(i));
    % 用解析eta估算: eta ~ DAF-1 (近似)
    ETA(i)=eb.DAF_effective-1;
end
fig=figure('Position',[50,50,900,400],'Visible','off');
subplot(1,2,1);
contourf(TR,F1,ETA,20,'LineColor','none'); colorbar;
set(gca,'XScale','log','YScale','log');
xlabel('\tau_r (s)','FontName',JF,'FontSize',12); ylabel('f_1 (Hz)','FontName',JF,'FontSize',12);
title('(a) TIV Risk Map: DAF-1 vs \tau_r & f_1','FontName',JF,'FontSize',12,'FontWeight','bold');
set(gca,'FontName',JF,'FontSize',10);
% Mark typical orbits
hold on; plot(9,0.057,'ro','MarkerSize',10,'MarkerFaceColor','r'); text(15,0.057,'LEO','FontSize',9,'Color','r');
plot(150,0.057,'bs','MarkerSize',10,'MarkerFaceColor','b'); text(200,0.057,'GEO','FontSize',9,'Color','b');

% --- Map 2: alpha/k vs D/t -> max displacement ---
ak_vec=logspace(-8,-5,12); Dt_vec=logspace(1,3,12);
[AK,DT]=meshgrid(ak_vec,Dt_vec);
MAX_DISP=zeros(size(AK));
for i=1:numel(AK)
    ps3=bp; ps3.alpha=AK(i)*ps3.k;  % alpha from alpha/k ratio
    ps3.d=DT(i)*ps3.thick; ps3.A=pi*ps3.d*ps3.thick;
    eb=compute_effective_boley_analytical(ps3,0.0567);
    % 位移 ∝ alpha * T_c * L^2 / d
    MAX_DISP(i)=AK(i)*1e6*100/DT(i);  % 无量纲化
end
subplot(1,2,2);
contourf(AK,DT,log10(MAX_DISP+1),20,'LineColor','none'); colorbar;
set(gca,'XScale','log','YScale','log');
xlabel('\alpha/k (m/W)','FontName',JF,'FontSize',12); ylabel('D/t','FontName',JF,'FontSize',12);
title('(b) Material-Geometry Map: \alpha/k vs D/t','FontName',JF,'FontSize',12,'FontWeight','bold');
set(gca,'FontName',JF,'FontSize',10);
hold on; plot(1.0e-6,90,'ro','MarkerSize',10,'MarkerFaceColor','r'); text(1.2e-6,90,'304SS','FontSize',9);
plot(0.15e-6,90,'bs','MarkerSize',10,'MarkerFaceColor','b'); text(0.2e-6,90,'Al-6061','FontSize',9);

export_fig(fig,fullfile(fig_dir,'Fig_P3_2D_RiskMaps'),do_png,do_tif,dpi); close(fig);

% --- Map 3: damping vs tau_r -> decay time ---
zeta_vec=logspace(-4,-0.5,12); tr2_vec=logspace(0,2.5,12);
[ZETA,TR2]=meshgrid(zeta_vec,tr2_vec);
DECAY=zeros(size(ZETA));
for i=1:numel(ZETA)
    omega1=2*pi*0.0567;
    % 衰减时间 ∝ 1/(zeta*omega1) * (1-exp(-tau_r/tau_th半经验))
    tau_th_est=26.1;
    DECAY(i)=1./(ZETA(i)*omega1)*(1-exp(-TR2(i)/tau_th_est));
end
fig=figure('Position',[50,50,500,400],'Visible','off');
contourf(ZETA,TR2,log10(DECAY),20,'LineColor','none'); colorbar;
set(gca,'XScale','log','YScale','log');
xlabel('Damping \zeta','FontName',JF,'FontSize',12); ylabel('\tau_r (s)','FontName',JF,'FontSize',12);
title('(c) Damping-Rise Time Map: Decay Time','FontName',JF,'FontSize',12,'FontWeight','bold');
set(gca,'FontName',JF,'FontSize',10);
export_fig(fig,fullfile(fig_dir,'Fig_P3c_DampingRiseTimeMap'),do_png,do_tif,dpi); close(fig);
fprintf('  3 risk maps generated\n');

%% ═══════════════════════════════════════════════════════════
%%  PART 4: 地面-在轨四类构型对比
%% ═══════════════════════════════════════════════════════════
fprintf('\n[Part 4] 地面-在轨四类构型对比...\n');
configs={'orbit','horizontal','vertical','suspended'};
c_labels={'On-orbit (mu-gravity)','Horizontal Cantilever','Vertical Hanging','Soft Suspended'};
nC=4; f_vals=zeros(1,nC); w_st=zeros(1,nC); w_dyn=zeros(1,nC);
eta_vals=zeros(1,nC); f_fft_peak=zeros(1,nC); decay_t=zeros(1,nC);

for ci=1:nC
    ps4=bp; ps4.heat_flux_mode='constant'; ps4.heat_flux_rise_time=10; ps4.t_end=300;
    if ci==1; ps4.include_gravity=false;
    elseif ci==2; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0];
    elseif ci==3; ps4.include_gravity=true; ps4.gravity_direction=[-1;0;0];
    else; ps4.include_gravity=true; ps4.gravity_direction=[0;-1;0]; ps4.mu=0.005; end
    [t,u,~,~,extra]=performThermalAnalysis_Enhanced(ps4);
    di=extra.displacement_info; tip=u(size(u,1)-3,:);
    w_st(ci)=abs(mean(di.tip_quasi_static(end-100:end)))*1000;
    w_dyn(ci)=di.separation_metrics.RMS_dynamic*1000;
    eta_vals(ci)=di.separation_metrics.RMS_ratio;
    fi_temp=extra.frequency_info;
if isfield(fi_temp,'measured_freq'); f_vals(ci)=fi_temp.measured_freq;
elseif isfield(fi_temp,'fft_main_freq_interp'); f_vals(ci)=fi_temp.fft_main_freq_interp;
else; f_vals(ci)=compute_theoretical_f1(ps4); end
    freq_i=extra.frequency_info;
    if isfield(freq_i,'fft_main_freq_interp'); f_fft_peak(ci)=freq_i.fft_main_freq_interp; end
    gcf_i=gravity_correction_factor(ps4,configs{ci});
    decay_t(ci)=1/(ps4.mu*2*pi*f_vals(ci));
end

fig=figure('Position',[50,50,1200,800],'Visible','off');
subplot(2,3,1); bar(1:nC,f_vals,'FaceColor',[0.3,0.5,0.8]);
set(gca,'XTick',1:nC,'XTickLabel',c_labels); ylabel('f_1 (Hz)');
title('(a) Fundamental Frequency'); grid on; set(gca,'FontName',JF,'FontSize',9);
subplot(2,3,2); bar(1:nC,w_st,'FaceColor',[0.8,0.4,0.2]);
set(gca,'XTick',1:nC,'XTickLabel',c_labels); ylabel('w_{st} (mm)');
title('(b) Max Quasi-static Displacement'); grid on; set(gca,'FontName',JF,'FontSize',9);
subplot(2,3,3); bar(1:nC,w_dyn,'FaceColor',[0.2,0.6,0.3]);
set(gca,'XTick',1:nC,'XTickLabel',c_labels); ylabel('RMS_{dyn} (mm)');
title('(c) Dynamic RMS Amplitude'); grid on; set(gca,'FontName',JF,'FontSize',9);
subplot(2,3,4); bar(1:nC,eta_vals,'FaceColor',[0.7,0.3,0.3]);
yline(0.1,'g--'); yline(0.5,'r--');
set(gca,'XTick',1:nC,'XTickLabel',c_labels); ylabel('\eta');
title('(d) Separation Ratio'); grid on; set(gca,'FontName',JF,'FontSize',9);
subplot(2,3,5); bar(1:nC,f_fft_peak,'FaceColor',[0.5,0.3,0.7]);
set(gca,'XTick',1:nC,'XTickLabel',c_labels); ylabel('FFT Peak (Hz)');
title('(e) FFT Dominant Frequency'); grid on; set(gca,'FontName',JF,'FontSize',9);
subplot(2,3,6); bar(1:nC,decay_t,'FaceColor',[0.3,0.6,0.6]);
set(gca,'XTick',1:nC,'XTickLabel',c_labels); ylabel('Decay Time (s)');
title('(f) Vibration Decay Time'); grid on; set(gca,'FontName',JF,'FontSize',9);
sgtitle('Ground-to-Orbit Extrapolation: 4 Configurations Comparison','FontName',JF,'FontSize',14,'FontWeight','bold');
export_fig(fig,fullfile(fig_dir,'Fig_P4_GroundOrbit'),do_png,do_tif,dpi); close(fig);

% 外推系数汇总
fprintf('  Ground-to-Orbit Extrapolation Coefficients:\n');
fprintf('  %-25s %8s %8s %8s %8s\n','Configuration','f1(Hz)','w_st(mm)','w_dyn(mm)','eta');
for ci=1:nC
    fprintf('  %-25s %8.3f %8.2f %8.3f %8.3f\n',c_labels{ci},f_vals(ci),w_st(ci),w_dyn(ci),eta_vals(ci));
end

fprintf('\nParts 1-4 complete.\n');

function export_fig(fig, base_path, do_png, do_tif, dpi)
    set(fig,'Color','white'); drawnow;
    if do_png; print(fig,[base_path,'.png'],'-dpng',['-r',num2str(dpi)]); end
    if do_tif; print(fig,[base_path,'.tif'],'-dtiff',['-r',num2str(dpi)]); end
end
