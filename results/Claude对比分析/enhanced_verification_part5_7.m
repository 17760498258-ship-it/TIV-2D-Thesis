% enhanced_verification_part5_7.m — Parts 5-7: 颤振稳定性 + 时变辐射 + 不确定性分析
clear; close all;
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
out_dir = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fig_dir = fullfile(out_dir, 'figures');
if ~exist(fig_dir,'dir'); mkdir(fig_dir); end
JF='Times New Roman'; dpi=300; do_png=true; do_tif=true;
fprintf('╔══════════════════════════════════════════════╗\n');
fprintf('║  深化验证 Part 5-7: 颤振+辐射+不确定性       ║\n');
fprintf('╚══════════════════════════════════════════════╝\n\n');

bp = struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.1,'t_end',200,...
    'is_coupled',true,'heat_flux_max',1350,'heat_flux_start_time',10,...
    'heat_flux_cyclic',false,'vsun',[-1;0;sqrt(3)],'include_gravity',false,...
    'cross_section_type','closed','analysis_type','热颤振分析','flutter_damping_ratio',1.0);
bp.G=bp.E/(2*(1+bp.nu));

%% ═══════════════════════════════════════════════════════════
%%  PART 5: 热颤振复特征值稳定性分析
%% ═══════════════════════════════════════════════════════════
fprintf('[Part 5] 热颤振复特征值稳定性分析...\n');

theta_vec=0:5:180; nTh=length(theta_vec);
growth_rate=zeros(1,nTh); freq_stab=zeros(1,nTh);

for i=1:nTh
    ps=bp; ps.flutter_angle=theta_vec(i); ps.t_end=150;
    try
        [~,~,~,~,extra]=performThermalAnalysis_Enhanced(ps);
        fi=extra.flutter_info;
        growth_rate(i)=fi.growth_rate;
        if isfield(fi,'frequency'); freq_stab(i)=fi.frequency;
        elseif isfield(fi.boley_info,'f_struct'); freq_stab(i)=fi.boley_info.f_struct;
        else; freq_stab(i)=0.057; end
    catch; growth_rate(i)=NaN; freq_stab(i)=NaN; end
end

% 增长率 vs 入射角 (复特征值实部)
fig=figure('Position',[50,50,1200,500],'Visible','off');
subplot(1,2,1); hold on;
yyaxis left;
plot(theta_vec,growth_rate*1000,'b-o','LineWidth',2,'MarkerSize',6,'MarkerFaceColor','b');
yline(0,'k--','LineWidth',1.5);
ylabel('Growth Rate \sigma (10^{-3}/s)','FontName',JF,'FontSize',12);
yyaxis right;
plot(theta_vec,freq_stab,'r-s','LineWidth',1.5,'MarkerSize',6,'MarkerFaceColor','r');
ylabel('Frequency f_1 (Hz)','FontName',JF,'FontSize',12);
xlabel('Incident Angle \theta (°)','FontName',JF,'FontSize',12);
title('Thermal Flutter Stability Analysis: \sigma(\theta) & \omega(\theta)','FontName',JF,'FontSize',12,'FontWeight','bold');

% 标注不稳定区域
unstable_idx=growth_rate>0;
if any(unstable_idx)
    x_region=theta_vec(unstable_idx);
    yl=ylim; patch([x_region(1),x_region(end),x_region(end),x_region(1)],...
        [yl(1),yl(1),yl(2),yl(2)],[1,0.8,0.8],'FaceAlpha',0.3,'EdgeColor','none');
end
text(theta_vec(round(nTh*0.7)),max(growth_rate)*1000*0.8,...
    sprintf('\\sigma_{max}=%.4f',max(growth_rate)),'FontSize',10,'FontWeight','bold');
grid on; set(gca,'FontName',JF,'FontSize',10);

% 闭口 vs 开口 临界入射角对比
theta_crit=zeros(1,2);
for ci=1:2
    if ci==1; cs_type='closed'; else; cs_type='open'; end
    for i=1:nTh
        ps_c=bp; ps_c.cross_section_type=cs_type; ps_c.flutter_angle=theta_vec(i); ps_c.t_end=100;
        [~,~,~,~,extra_c]=performThermalAnalysis_Enhanced(ps_c);
        yx=extra_c.flutter_info.yuan_xiang_criterion;
        if ~yx.is_stable; theta_crit(ci)=theta_vec(i); break; end
    end
end
subplot(1,2,2); hold on;
bar([1,2],theta_crit,'FaceColor','flat');
b=findobj(gca,'Type','bar'); b.CData(1,:)=[0.2,0.4,0.8]; b.CData(2,:)=[0.8,0.3,0.2];
set(gca,'XTick',[1,2],'XTickLabel',{'Closed Section','Open Section'});
ylabel('Critical Incident Angle \theta_{cr} (°)','FontName',JF,'FontSize',12);
title(sprintf('Flutter Onset: Closed=%.0f  vs Open=%.0f ',theta_crit(1),theta_crit(2)),...
    'FontName',JF,'FontSize',12,'FontWeight','bold');
text(1,theta_crit(1)+2,sprintf('%.0f',theta_crit(1)),'FontSize',12,'FontWeight','bold','HorizontalAlignment','center');
text(2,theta_crit(2)+2,sprintf('%.0f',theta_crit(2)),'FontSize',12,'FontWeight','bold','HorizontalAlignment','center');
grid on; set(gca,'FontName',JF,'FontSize',11);

sgtitle('Part 5: Thermal Flutter Stability — Complex Eigenvalue Analysis','FontName',JF,'FontSize',14,'FontWeight','bold');
export_fig(fig,fullfile(fig_dir,'Fig_P5_FlutterStability'),do_png,do_tif,dpi); close(fig);
fprintf('  Closed cr=%.0f  Open cr=%.0f \n',theta_crit(1),theta_crit(2));

%% ═══════════════════════════════════════════════════════════
%%  PART 6: 时变多辐射源 + 地影过渡热流
%% ═══════════════════════════════════════════════════════════
fprintf('\n[Part 6] 时变多辐射源+地影过渡...\n');

o_leo=orbit_presets('LEO');
T_orbit=o_leo.period_s; t_shadow=o_leo.umbra_s; t_pen=o_leo.penumbra_s;
t_orb=0:1:T_orbit;  % 一个完整轨道周期

% 地影模型: 出影->日照->入影->地影->出影
t_shadow_start=T_orbit*0.6; t_shadow_end=t_shadow_start+t_shadow;
q_total=zeros(size(t_orb));
q_sun=zeros(size(t_orb)); q_ir=zeros(size(t_orb)); q_albedo=zeros(size(t_orb)); q_rad=zeros(size(t_orb));

for i=1:length(t_orb)
    ti=t_orb(i);
    % 轨道位置 (简化为圆形)
    phase=2*pi*ti/T_orbit;
    % 太阳直射: 出影段线性过渡
    if ti<t_shadow_start-t_pen/2; q_sun(i)=o_leo.solar_flux;
    elseif ti<t_shadow_start+t_pen/2
        frac=(ti-(t_shadow_start-t_pen/2))/t_pen;
        q_sun(i)=o_leo.solar_flux*(1-frac);  % 入影线性过渡
    elseif ti<t_shadow_end-t_pen/2; q_sun(i)=0;  % 地影段
    elseif ti<t_shadow_end+t_pen/2
        frac=(ti-(t_shadow_end-t_pen/2))/t_pen;
        q_sun(i)=o_leo.solar_flux*frac;  % 出影线性过渡
    else; q_sun(i)=o_leo.solar_flux; end
    % 地球IR: 恒定
    q_ir(i)=o_leo.earth_ir;
    % 反照: 仅在日照区
    if q_sun(i)>0; q_albedo(i)=o_leo.albedo_flux*q_sun(i)/o_leo.solar_flux; end
    % 辐射散热 (简化: 300K黑体)
    q_rad(i)=5.67e-8*0.13*300^4;
    q_total(i)=q_sun(i)+q_ir(i)+q_albedo(i)-q_rad(i);
end

fig=figure('Position',[50,50,1200,600],'Visible','off');
subplot(2,2,1); hold on;
plot(t_orb/60,q_sun,'b-','LineWidth',1.5);
plot(t_orb/60,q_ir,'r-','LineWidth',1);
plot(t_orb/60,q_albedo,'g-','LineWidth',1);
plot(t_orb/60,-q_rad,'m-','LineWidth',0.8);
xlabel('Time (min)','FontName',JF,'FontSize',11); ylabel('Heat Flux (W/m^2)','FontName',JF,'FontSize',11);
title('(a) LEO Radiation Components (1 Orbit)','FontName',JF,'FontSize',12,'FontWeight','bold');
legend({'Solar','Earth IR','Albedo','-Radiation'},'Location','best','FontSize',8);
grid on; set(gca,'FontName',JF,'FontSize',10);
xline(t_shadow_start/60,'k--','LineWidth',1); xline(t_shadow_end/60,'k--','LineWidth',1);

subplot(2,2,2); hold on;
plot(t_orb/60,q_total,'k-','LineWidth',2);
yline(0,'r-','LineWidth',1);
xlabel('Time (min)','FontName',JF,'FontSize',11); ylabel('Net Heat Flux (W/m^2)','FontName',JF,'FontSize',11);
title('(b) Net Heat Flux q_{total}(t)','FontName',JF,'FontSize',12,'FontWeight','bold');
grid on; set(gca,'FontName',JF,'FontSize',10);
xline(t_shadow_start/60,'k--'); xline(t_shadow_end/60,'k--');

% 出影/入影 半影段放大
subplot(2,2,3); hold on;
t_zoom1=(t_shadow_end-t_pen):1:(t_shadow_end+t_pen);
plot((t_zoom1-t_shadow_end)/t_pen,q_sun(round(t_zoom1)),'b-','LineWidth',2);
plot((t_zoom1-t_shadow_end)/t_pen,q_total(round(t_zoom1)),'k-','LineWidth',2);
xlabel('Normalized Penumbra Time','FontName',JF,'FontSize',11);
ylabel('Heat Flux (W/m^2)','FontName',JF,'FontSize',11);
title('(c) Exit Eclipse (Penumbra)','FontName',JF,'FontSize',12,'FontWeight','bold');
legend({'Solar','Net Total'},'FontSize',8); grid on; set(gca,'FontName',JF,'FontSize',10);

subplot(2,2,4); hold on;
t_zoom2=(t_shadow_start-t_pen):1:(t_shadow_start+t_pen);
plot((t_zoom2-t_shadow_start)/t_pen,q_sun(round(t_zoom2)),'b-','LineWidth',2);
plot((t_zoom2-t_shadow_start)/t_pen,q_total(round(t_zoom2)),'k-','LineWidth',2);
xlabel('Normalized Penumbra Time','FontName',JF,'FontSize',11);
ylabel('Heat Flux (W/m^2)','FontName',JF,'FontSize',11);
title('(d) Enter Eclipse (Penumbra)','FontName',JF,'FontSize',12,'FontWeight','bold');
legend({'Solar','Net Total'},'FontSize',8); grid on; set(gca,'FontName',JF,'FontSize',10);

sgtitle('Part 6: Time-Varying Multi-Radiation Heat Flux with Eclipse Transitions','FontName',JF,'FontSize',14,'FontWeight','bold');
export_fig(fig,fullfile(fig_dir,'Fig_P6_TimeVaryingRadiation'),do_png,do_tif,dpi); close(fig);
fprintf('  LEO orbit: T=%.0fs, umbra=%.0fs, penumbra=%.0fs\n',T_orbit,t_shadow,t_pen);

%% ═══════════════════════════════════════════════════════════
%%  PART 7: 蒙特卡洛不确定性分析
%% ═══════════════════════════════════════════════════════════
fprintf('\n[Part 7] 蒙特卡洛不确定性分析...\n');

rng(42);  % 可重复性
n_MC=200;
params_list={'alpha','k','epsilon','mu','thick','T0','heat_flux_rise_time'};
nP2=length(params_list);
base_vals=[1.692e-5,16,0.13,0.001,0.0006,290,100];
std_pct=[0.10,0.10,0.15,0.20,0.05,0.05,0.20];  % 不确定性百分比

B_MC=zeros(n_MC,1); DAF_MC=zeros(n_MC,1);
for mc=1:n_MC
    ps=bp;
    for pj=1:nP2
        pert=(randn*std_pct(pj))*base_vals(pj);
        val=base_vals(pj)+pert;
        if strcmp(params_list{pj},'thick'); val=max(1e-6,val); end
        ps.(params_list{pj})=val;
    end
    ps.A=pi*ps.d*ps.thick;
    eb=compute_effective_boley_analytical(ps,0.0567);
    B_MC(mc)=eb.B_effective; DAF_MC(mc)=eb.DAF_effective;
end

fig=figure('Position',[50,50,1200,500],'Visible','off');
subplot(2,3,1);
histogram(B_MC,25,'FaceColor',[0.3,0.5,0.8],'EdgeColor','w');
xline(mean(B_MC),'r-','LineWidth',2); xline(mean(B_MC)+2*std(B_MC),'r--');
xline(mean(B_MC)-2*std(B_MC),'r--');
xlabel('B_{effective}','FontName',JF,'FontSize',11);
title(sprintf('B: mean=%.1f  std=%.1f (cv=%.1f%%)',mean(B_MC),std(B_MC),std(B_MC)/mean(B_MC)*100),...
    'FontName',JF,'FontSize',10,'FontWeight','bold');
set(gca,'FontName',JF,'FontSize',9); grid on;

subplot(2,3,2);
histogram(DAF_MC,25,'FaceColor',[0.8,0.4,0.2],'EdgeColor','w');
xline(mean(DAF_MC),'r-','LineWidth',2);
xline(mean(DAF_MC)+2*std(DAF_MC),'r--'); xline(mean(DAF_MC)-2*std(DAF_MC),'r--');
xlabel('DAF_{effective}','FontName',JF,'FontSize',11);
title(sprintf('DAF: mean=%.4f  std=%.4f',mean(DAF_MC),std(DAF_MC)),...
    'FontName',JF,'FontSize',10,'FontWeight','bold');
set(gca,'FontName',JF,'FontSize',9); grid on;

% 一阶灵敏度 (相关系数)
subplot(2,3,3);
sensitivity_corr=zeros(1,nP2);
for pj=1:nP2
    vals_pert=base_vals(pj)*(1+std_pct(pj)*randn(n_MC,1));
    ps_sens=bp; B_sens=zeros(n_MC,1);
    for mc=1:n_MC
        ps_sens.(params_list{pj})=max(1e-12,vals_pert(mc));
        if strcmp(params_list{pj},'thick'); ps_sens.A=pi*ps_sens.d*ps_sens.thick; end
        eb_s=compute_effective_boley_analytical(ps_sens,0.0567);
        B_sens(mc)=eb_s.B_effective;
    end
    R=corrcoef(vals_pert,B_sens);
    sensitivity_corr(pj)=abs(R(1,2));
end
[sorted_sens,idx_s]=sort(sensitivity_corr,'descend');
barh(1:nP2,sorted_sens,'FaceColor',[0.5,0.3,0.7]);
set(gca,'YTick',1:nP2,'YTickLabel',params_list(idx_s));
xlabel('|Correlation with B_{eff}|','FontName',JF,'FontSize',10);
title('(c) 1st-Order Sensitivity (Correlation)','FontName',JF,'FontSize',10,'FontWeight','bold');
grid on; set(gca,'FontName',JF,'FontSize',9);

% 95%置信区间
subplot(2,3,4);
sorted_B=sort(B_MC); ci_low=sorted_B(round(n_MC*0.025)); ci_high=sorted_B(round(n_MC*0.975));
hold on;
histogram(B_MC,20,'FaceColor',[0.6,0.6,0.8],'EdgeColor','w');
xline(ci_low,'r-','LineWidth',1.5); xline(ci_high,'r-','LineWidth',1.5);
xline(mean(B_MC),'b-','LineWidth',2);
xlabel('B_{effective}','FontName',JF,'FontSize',10);
title(sprintf('95%% CI: [%.1f, %.1f]',ci_low,ci_high),'FontName',JF,'FontSize',10,'FontWeight','bold');
set(gca,'FontName',JF,'FontSize',9); grid on;

% 最不利组合
subplot(2,3,5);
[~,worst_idx]=max(DAF_MC); [~,best_idx]=min(DAF_MC);
bar([1,2],[DAF_MC(worst_idx),DAF_MC(best_idx)],'FaceColor',[0.8,0.2,0.2]);
set(gca,'XTick',[1,2],'XTickLabel',{'Worst Case','Best Case'});
ylabel('DAF_{eff}','FontName',JF,'FontSize',10);
title('(e) Extreme Cases','FontName',JF,'FontSize',10,'FontWeight','bold');
grid on; set(gca,'FontName',JF,'FontSize',10);

% 收敛性
subplot(2,3,6);
cum_mean_B=cumsum(B_MC)./(1:n_MC)';
plot(1:n_MC,cum_mean_B,'b-','LineWidth',1.5);
xlabel('MC Samples','FontName',JF,'FontSize',10); ylabel('Running Mean B_{eff}','FontName',JF,'FontSize',10);
title(sprintf('(f) Convergence (n=%d)',n_MC),'FontName',JF,'FontSize',10,'FontWeight','bold');
grid on; set(gca,'FontName',JF,'FontSize',9);

sgtitle('Part 7: Monte Carlo Uncertainty Analysis (n=200)','FontName',JF,'FontSize',14,'FontWeight','bold');
export_fig(fig,fullfile(fig_dir,'Fig_P7_MonteCarlo'),do_png,do_tif,dpi); close(fig);

fprintf('  B_eff: mean=%.1f +/- %.1f (95%% CI: [%.1f, %.1f])\n',mean(B_MC),2*std(B_MC),ci_low,ci_high);
fprintf('  DAF:   mean=%.4f +/- %.4f\n',mean(DAF_MC),2*std(DAF_MC));
fprintf('  Top 3 sensitive: %s, %s, %s\n',params_list{idx_s(1)},params_list{idx_s(2)},params_list{idx_s(3)});
fprintf('\nParts 5-7 complete.\n');

function export_fig(fig, base_path, do_png, do_tif, dpi)
    set(fig,'Color','white'); drawnow;
    if do_png; print(fig,[base_path,'.png'],'-dpng',['-r',num2str(dpi)]); end
    if do_tif; print(fig,[base_path,'.tif'],'-dtiff',['-r',num2str(dpi)]); end
end
