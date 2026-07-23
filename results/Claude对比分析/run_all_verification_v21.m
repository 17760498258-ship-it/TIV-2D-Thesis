% run_all_verification_v21.m — v21全功能验证 + 期刊图表导出
% 输出: PNG/TIF图片 + DOCX对比表格
% 字体: Times New Roman (英文) + 宋体 (中文)
clear; clc; close all;
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

out_dir = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fig_dir = fullfile(out_dir, 'figures');
if ~exist(fig_dir,'dir'); mkdir(fig_dir); end

% 期刊图表样式设置
journal_font = 'Times New Roman';
journal_font_cn = '宋体';
journal_figsize = [100, 100, 900, 500];

fprintf('╔══════════════════════════════════════════════════╗\n');
fprintf('║   v21 全功能验证 + 期刊图表导出                    ║\n');
fprintf('╚══════════════════════════════════════════════════╝\n\n');

%% ── 基准参数 ────────────────────────────────────────────
p = struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.25,'t_end',200,...
    'is_coupled',true,'heat_flux_mode','constant','heat_flux_max',1350,...
    'heat_flux_rise_time',100,'heat_flux_start_time',0,'heat_flux_cyclic',false,...
    'orbit_period',5400,'shadow_ratio',0.35,'vsun',[-1;0;sqrt(3)],...
    'include_gravity',false,'g',9.81,'gravity_direction',[0;-1;0],...
    'cross_section_type','closed');
p.G = p.E/(2*(1+p.nu));
f1 = 0.0567;

% 导出配置
export_png = true;
export_tif = true;
dpi = 300;

%% ═══════════════════════════════════════════════════════
%%  1.1 热颤振判据对比
%% ═══════════════════════════════════════════════════════
fprintf('[1/10] 热颤振判据对比...\n');
theta_list = [30, 60, 80, 90, 100, 110, 130];
nT = length(theta_list);
closed_stable = zeros(1,nT); open_stable = zeros(1,nT);
for i = 1:nT
    pc = p; pc.analysis_type='热颤振分析'; pc.cross_section_type='closed';
    pc.flutter_angle=theta_list(i); pc.flutter_damping_ratio=1.0; pc.t_end=80;
    [~,~,~,~,ec]=performThermalAnalysis_Enhanced(pc);
    closed_stable(i)=ec.flutter_info.yuan_xiang_criterion.is_stable;
    po = p; po.analysis_type='热颤振分析'; po.cross_section_type='open';
    po.flutter_angle=theta_list(i); po.flutter_damping_ratio=1.0; po.t_end=80;
    [~,~,~,~,eo]=performThermalAnalysis_Enhanced(po);
    open_stable(i)=eo.flutter_info.yuan_xiang_criterion.is_stable;
end

fig=figure('Position',journal_figsize,'Visible','off');
hold on;
plot(theta_list,closed_stable,'bo-','LineWidth',2,'MarkerSize',10,'MarkerFaceColor','b');
plot(theta_list,open_stable,'rs--','LineWidth',2,'MarkerSize',10,'MarkerFaceColor','r');
xline(90,'k--','LineWidth',1.5);
ylim([-0.1,1.2]); xlim([20,140]);
xlabel('Incident Angle \theta (°)','FontName',journal_font,'FontSize',14);
ylabel('Stability (1=Stable, 0=Flutter)','FontName',journal_font,'FontSize',14);
title('Thermal Flutter Criterion: Graham vs. Yuan & Xiang (2018)','FontName',journal_font,'FontSize',14,'FontWeight','bold');
legend({'Graham (Closed section)','Yuan-Xiang (Open section)','\theta=90°'},'Location','sw','FontName',journal_font,'FontSize',12);
grid on; set(gca,'FontName',journal_font,'FontSize',12);
export_fig(fig, fullfile(fig_dir,'Fig1_FlutterCriterion'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  1.2 有效Boley数对比
%% ═══════════════════════════════════════════════════════
fprintf('[2/10] 有效Boley数对比...\n');
tau_r_list = [1, 5, 10, 50, 100];
nR = length(tau_r_list);
B_cla=zeros(1,nR); B_eff=zeros(1,nR); DAF_eff=zeros(1,nR);
for i=1:nR
    ps=p; ps.heat_flux_rise_time=tau_r_list(i);
    eb=compute_effective_boley_analytical(ps,f1);
    B_cla(i)=eb.B_classical; B_eff(i)=eb.B_effective; DAF_eff(i)=eb.DAF_effective;
end
fig=figure('Position',journal_figsize,'Visible','off');
yyaxis left; bar(1:nR,[B_cla;B_eff]','grouped'); ylabel('Boley Number','FontName',journal_font,'FontSize',14);
yyaxis right; plot(1:nR,DAF_eff,'ko-','LineWidth',2,'MarkerSize',10,'MarkerFaceColor','k');
ylabel('DAF_{effective}','FontName',journal_font,'FontSize',14);
set(gca,'XTick',1:nR,'XTickLabel',arrayfun(@num2str,tau_r_list,'UniformOutput',false));
xlabel('\tau_r (s)','FontName',journal_font,'FontSize',14);
title('Effective Boley Number (Wang et al. 2022)','FontName',journal_font,'FontSize',14,'FontWeight','bold');
legend({'B_{classical}','B_{effective}','DAF_{eff}'},'Location','best','FontName',journal_font,'FontSize',11);
grid on; set(gca,'FontName',journal_font,'FontSize',12);
export_fig(fig, fullfile(fig_dir,'Fig2_EffectiveBoley'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  1.3 实验TCT校准
%% ═══════════════════════════════════════════════════════
fprintf('[3/10] 实验TCT校准对比...\n');
tau_exp_list = [0.8, 17.0, 23.5, 26.1];
nE = length(tau_exp_list);
B_exp=zeros(1,nE); DAF_exp=zeros(1,nE);
labels_exp = {'0.8 (Theory)','17.0 (Exp1)','23.5 (Exp2)','26.1 (Theory-Rad)'};
for i=1:nE
    ps=p; ps.use_exp_tau=true; ps.tau_exp=tau_exp_list(i);
    eb=compute_effective_boley_analytical(ps,f1);
    B_exp(i)=eb.B_effective; DAF_exp(i)=eb.DAF_effective;
end
fig=figure('Position',journal_figsize,'Visible','off');
yyaxis left; bar(1:nE,B_exp,'FaceColor',[0.3,0.5,0.8]); ylabel('B_{effective}','FontName',journal_font,'FontSize',14);
yyaxis right; plot(1:nE,DAF_exp,'ro-','LineWidth',2,'MarkerSize',10,'MarkerFaceColor','r');
ylabel('DAF_{effective}','FontName',journal_font,'FontSize',14);
set(gca,'XTick',1:nE,'XTickLabel',labels_exp,'FontName',journal_font,'FontSize',10);
title('Experimental TCT Calibration (Fan et al. 2020)','FontName',journal_font,'FontSize',14,'FontWeight','bold');
legend({'B_{effective}','DAF_{eff}'},'Location','best','FontName',journal_font,'FontSize',12);
grid on;
export_fig(fig, fullfile(fig_dir,'Fig3_ExpTCT'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  1.4 温度相关材料
%% ═══════════════════════════════════════════════════════
fprintf('[4/10] 温度相关材料对比...\n');
T_range=200:25:500; nT2=length(T_range);
k_304=zeros(1,nT2); a_304=zeros(1,nT2); k_al=zeros(1,nT2); a_al=zeros(1,nT2);
for i=1:nT2
    m1=material_database('304SS',T_range(i)); m2=material_database('Al-6061',T_range(i));
    k_304(i)=m1.k; a_304(i)=m1.alpha*1e6; k_al(i)=m2.k; a_al(i)=m2.alpha*1e6;
end
fig=figure('Position',journal_figsize,'Visible','off');
subplot(1,2,1); hold on;
plot(T_range,k_304,'b-o','LineWidth',1.5,'MarkerSize',6);
plot(T_range,k_al,'r-s','LineWidth',1.5,'MarkerSize',6);
xlabel('Temperature (K)','FontName',journal_font,'FontSize',12);
ylabel('k (W/mK)','FontName',journal_font,'FontSize',12);
title('(a) Thermal Conductivity','FontName',journal_font,'FontSize',12,'FontWeight','bold');
legend({'304SS','Al-6061'},'FontName',journal_font,'FontSize',10); grid on;
set(gca,'FontName',journal_font,'FontSize',11);
subplot(1,2,2); hold on;
plot(T_range,a_304,'b-o','LineWidth',1.5,'MarkerSize',6);
plot(T_range,a_al,'r-s','LineWidth',1.5,'MarkerSize',6);
xlabel('Temperature (K)','FontName',journal_font,'FontSize',12);
ylabel('\alpha (10^{-6}/K)','FontName',journal_font,'FontSize',12);
title('(b) Thermal Expansion Coefficient','FontName',journal_font,'FontSize',12,'FontWeight','bold');
legend({'304SS','Al-6061'},'FontName',journal_font,'FontSize',10); grid on;
set(gca,'FontName',journal_font,'FontSize',11);
export_fig(fig, fullfile(fig_dir,'Fig4_TempMaterial'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  1.5 多轨道对比
%% ═══════════════════════════════════════════════════════
fprintf('[5/10] 多轨道对比...\n');
orb_names={'LEO','SSO','MEO','GEO','DRO'};
nO=length(orb_names);
B_orb=zeros(1,nO); DAF_orb=zeros(1,nO); pen_orb=zeros(1,nO);
for i=1:nO
    o=orbit_presets(orb_names{i}); ps=p; ps.heat_flux_rise_time=o.tau_r_equiv;
    eb=compute_effective_boley_analytical(ps,f1);
    B_orb(i)=eb.B_effective; DAF_orb(i)=eb.DAF_effective; pen_orb(i)=o.penumbra_s;
end
fig=figure('Position',journal_figsize,'Visible','off');
subplot(1,2,1); hold on;
yyaxis left; bar(1:nO,B_orb,'FaceColor',[0.2,0.5,0.8]); ylabel('B_{effective}','FontName',journal_font,'FontSize',12);
set(gca,'YScale','log'); yline(1,'r--','B=1','LineWidth',1.5);
yyaxis right; semilogy(1:nO,pen_orb,'rs-','LineWidth',2,'MarkerSize',10,'MarkerFaceColor','r');
ylabel('Penumbra (s)','FontName',journal_font,'FontSize',12);
set(gca,'XTick',1:nO,'XTickLabel',orb_names,'FontName',journal_font,'FontSize',12);
title('(a) B_{effective} and Penumbra by Orbit','FontName',journal_font,'FontSize',12,'FontWeight','bold');
grid on;
subplot(1,2,2); hold on;
bar(1:nO,DAF_orb,'FaceColor',[0.8,0.4,0.2]); ylabel('DAF_{effective}','FontName',journal_font,'FontSize',12);
yline(1.0,'k--','DAF=1','LineWidth',1);
set(gca,'XTick',1:nO,'XTickLabel',orb_names,'FontName',journal_font,'FontSize',12);
title('(b) DAF by Orbit (Jiang et al. 2025)','FontName',journal_font,'FontSize',12,'FontWeight','bold');
grid on;
export_fig(fig, fullfile(fig_dir,'Fig5_OrbitComparison'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  1.6 重力修正
%% ═══════════════════════════════════════════════════════
fprintf('[6/10] 重力修正对比...\n');
modes={'horizontal','vertical','suspended','orbit'};
nM=length(modes); f_corr=zeros(1,nM); f_gr=zeros(1,nM); f_orb=zeros(1,nM);
for i=1:nM
    g=gravity_correction_factor(p,modes{i});
    f_corr(i)=g.f_correction_ratio; f_gr(i)=g.f_ground_est; f_orb(i)=g.f_orbit_est;
end
fig=figure('Position',journal_figsize,'Visible','off');
bar(1:nM,[f_gr;f_orb]','grouped'); ylabel('Frequency (Hz)','FontName',journal_font,'FontSize',14);
set(gca,'XTick',1:nM,'XTickLabel',{'Horizontal','Vertical','Suspended','Orbit'},'FontName',journal_font,'FontSize',12);
legend({'f_{ground}','f_{orbit}'},'FontName',journal_font,'FontSize',12);
title('Gravity Correction (Fan et al. 2020)','FontName',journal_font,'FontSize',14,'FontWeight','bold');
grid on;
export_fig(fig, fullfile(fig_dir,'Fig6_GravityCorrection'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  1.7 分离度量
%% ═══════════════════════════════════════════════════════
fprintf('[7/10] 分离度量对比...\n');
models={'constant','linear','sinusoidal','exponential'};
nMod=length(models); eta_arr=zeros(1,nMod); E_dyn=zeros(1,nMod); DAF_e=zeros(1,nMod);
for i=1:nMod
    ps=p; ps.heat_flux_mode=models{i}; ps.analysis_type='热致振动分析'; ps.t_end=150;
    [~,~,~,~,e]=performThermalAnalysis_Enhanced(ps);
    sm=e.displacement_info.separation_metrics;
    eta_arr(i)=sm.RMS_ratio; E_dyn(i)=sm.energy_dynamic; DAF_e(i)=sm.DAF_extracted;
end
fig=figure('Position',journal_figsize,'Visible','off');
subplot(1,2,1); hold on;
b=bar(1:nMod,eta_arr,'FaceColor','flat'); cols=[0.8,0.2,0.2;0.2,0.6,0.2;0.2,0.6,0.2;0.9,0.6,0.2];
for i=1:nMod; b.CData(i,:)=cols(i,:); end
yline(0.1,'g--','\eta=0.1','LineWidth',1.5); yline(0.5,'r--','\eta=0.5 (TIV)','LineWidth',1.5);
ylabel('\eta = RMS_{dyn}/RMS_{st}','FontName',journal_font,'FontSize',12);
set(gca,'XTick',1:nMod,'XTickLabel',{'Step','Linear','Sine','Exp'},'FontName',journal_font,'FontSize',12);
title('(a) Separation Ratio \eta','FontName',journal_font,'FontSize',12,'FontWeight','bold'); grid on;
subplot(1,2,2); hold on;
bar(1:nMod,[100-E_dyn;E_dyn]','stacked'); ylabel('Energy %','FontName',journal_font,'FontSize',12);
set(gca,'XTick',1:nMod,'XTickLabel',{'Step','Linear','Sine','Exp'},'FontName',journal_font,'FontSize',12);
legend({'Static','Dynamic'},'FontName',journal_font,'FontSize',10);
title('(b) Energy Partition','FontName',journal_font,'FontSize',12,'FontWeight','bold'); grid on;
export_fig(fig, fullfile(fig_dir,'Fig7_SeparationMetrics'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  1.8 灵敏度Tornado
%% ═══════════════════════════════════════════════════════
fprintf('[8/10] 灵敏度Tornado...\n');
sens=compute_sensitivity_tornado(p,f1);
nP2=8; names_show=cell(1,nP2); pct_show=zeros(1,nP2);
for r=1:nP2; i=sens.ranking_B(r); names_show{r}=sens.names{i}; pct_show(r)=sens.delta_B_pct(i); end
fig=figure('Position',journal_figsize,'Visible','off');
b=barh(1:nP2,pct_show,'FaceColor','flat');
for r=1:nP2
    if r<=2; b.CData(r,:)=[0.8,0.2,0.2]; elseif r<=4; b.CData(r,:)=[0.9,0.7,0.1]; else; b.CData(r,:)=[0.5,0.7,0.5]; end
    text(pct_show(r)+1,r,sprintf('%.0f%%',pct_show(r)),'FontName',journal_font,'FontSize',10,'FontWeight','bold');
end
set(gca,'YTick',1:nP2,'YTickLabel',names_show,'FontName',journal_font,'FontSize',11);
xlabel('|\DeltaB| / B_{base} (%)','FontName',journal_font,'FontSize',14);
title('Parameter Sensitivity Tornado (Boley Number)','FontName',journal_font,'FontSize',14,'FontWeight','bold');
grid on;
export_fig(fig, fullfile(fig_dir,'Fig8_SensitivityTornado'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  2.2 多辐射源对比
%% ═══════════════════════════════════════════════════════
fprintf('[9/10] 多辐射源对比...\n');
o_leo=orbit_presets('LEO'); o_geo=orbit_presets('GEO'); o_dro=orbit_presets('DRO');
orbs={'LEO','GEO','DRO'}; solar=[o_leo.solar_flux,o_geo.solar_flux,o_dro.solar_flux];
ir=[o_leo.earth_ir,o_geo.earth_ir,o_dro.earth_ir]; alb=[o_leo.albedo_flux,o_geo.albedo_flux,o_dro.albedo_flux];
fig=figure('Position',journal_figsize,'Visible','off');
bar(1:3,[solar;ir;alb]','stacked'); ylabel('Heat Flux (W/m^2)','FontName',journal_font,'FontSize',14);
set(gca,'XTick',1:3,'XTickLabel',orbs,'FontName',journal_font,'FontSize',12);
legend({'Solar Direct','Earth IR','Albedo'},'FontName',journal_font,'FontSize',12,'Location','nw');
title('Multi-Radiation Source Composition (Jiang et al. 2025)','FontName',journal_font,'FontSize',14,'FontWeight','bold');
grid on;
export_fig(fig, fullfile(fig_dir,'Fig9_MultiRadiation'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  2.3 复合材料铺层
%% ═══════════════════════════════════════════════════════
fprintf('[10/10] 复合材料铺层对比...\n');
layups={{0,0.15,'CFRP';90,0.15,'CFRP';0,0.15,'CFRP';90,0.15,'CFRP'},...
    {45,0.15,'CFRP';-45,0.15,'CFRP';45,0.15,'CFRP';-45,0.15,'CFRP'},...
    {0,0.2,'CFRP';0,0.2,'CFRP';0,0.2,'CFRP'}};
lay_names={'[0/90/0/90]','[45/-45]s','[0]_3'};
nL=length(layups); E_l=zeros(1,nL); a_l=zeros(1,nL); ak_l=zeros(1,nL);
for i=1:nL; lam=laminate_effective_props(layups{i}); E_l(i)=lam.E_eff/1e9; a_l(i)=abs(lam.alpha_eff); ak_l(i)=abs(lam.alpha_eff)/lam.k_eff; end
fig=figure('Position',journal_figsize,'Visible','off');
subplot(1,3,1); bar(E_l,'FaceColor',[0.3,0.2,0.7]); ylabel('E (GPa)','FontName',journal_font,'FontSize',12);
set(gca,'XTick',1:nL,'XTickLabel',lay_names,'FontName',journal_font,'FontSize',11); title('(a) E_{eff}','FontName',journal_font,'FontSize',12,'FontWeight','bold'); grid on;
subplot(1,3,2); bar(a_l*1e6,'FaceColor',[0.7,0.3,0.2]); ylabel('|\alpha| (10^{-6}/K)','FontName',journal_font,'FontSize',12);
set(gca,'XTick',1:nL,'XTickLabel',lay_names,'FontName',journal_font,'FontSize',11); title('(b) |\alpha_{eff}|','FontName',journal_font,'FontSize',12,'FontWeight','bold'); grid on;
subplot(1,3,3); bar(ak_l*1e6,'FaceColor',[0.2,0.6,0.3]); ylabel('|\alpha|/k (10^{-6}m/W)','FontName',journal_font,'FontSize',12);
set(gca,'XTick',1:nL,'XTickLabel',lay_names,'FontName',journal_font,'FontSize',11); title('(c) |\alpha|/k (TIV key)','FontName',journal_font,'FontSize',12,'FontWeight','bold'); grid on;
export_fig(fig, fullfile(fig_dir,'Fig10_Composite'), export_png, export_tif, dpi);
close(fig);

%% ═══════════════════════════════════════════════════════
%%  生成DOCX汇总表
%% ═══════════════════════════════════════════════════════
fprintf('\n生成DOCX汇总表...\n');
docx_path = fullfile(out_dir, 'v21_验证结果汇总表.docx');

% 收集所有表格数据
tables = {};

% Table 1: 热颤振判据
t1 = cell(nT+1,4); t1(1,:) = {'θ(°)','Graham(闭口)','Yuan-Xiang(开口)','差异'};
for i=1:nT; t1{i+1,1}=theta_list(i); t1{i+1,2}=iif_str(closed_stable(i),'稳定','颤振'); t1{i+1,3}=iif_str(open_stable(i),'稳定','颤振'); t1{i+1,4}=iif_str(closed_stable(i)~=open_stable(i),'⚠差异','一致'); end
tables{1} = {t1, 'Table 1: Flutter Criterion Comparison'};

% Table 2: 有效Boley
t2 = cell(nR+1,6); t2(1,:) = {'τ_r(s)','τ_th(s)','τ_eff(s)','B_classical','B_effective','DAF_effective'};
for i=1:nR; eb=compute_effective_boley_analytical(p,f1); ps2=p; ps2.heat_flux_rise_time=tau_r_list(i); eb2=compute_effective_boley_analytical(ps2,f1); t2{i+1,1}=tau_r_list(i); t2{i+1,2}=sprintf('%.1f',eb2.tau_th); t2{i+1,3}=sprintf('%.1f',eb2.tau_eff); t2{i+1,4}=sprintf('%.1f',eb2.B_classical); t2{i+1,5}=sprintf('%.1f',eb2.B_effective); t2{i+1,6}=sprintf('%.4f',eb2.DAF_effective); end
tables{2} = {t2, 'Table 2: Effective Boley Number'};

% Table 3: 轨道对比
t3 = cell(nO+1,7); t3(1,:) = {'轨道','半影(s)','τ_eff(s)','B_effective','DAF_eff','总热流(W/m²)','TIV评估'};
for i=1:nO; o=orbit_presets(orb_names{i}); t3{i+1,1}=orb_names{i}; t3{i+1,2}=o.penumbra_s; t3{i+1,3}=sprintf('%.1f',sqrt(26.1^2+o.tau_r_equiv^2)); t3{i+1,4}=sprintf('%.1f',B_orb(i)); t3{i+1,5}=sprintf('%.4f',DAF_orb(i)); t3{i+1,6}=sprintf('%.0f',o.solar_flux+o.earth_ir+o.albedo_flux); t3{i+1,7}=o.tiv_severity; end
tables{3} = {t3, 'Table 3: Orbit Comparison'};

% Table 4: 重力修正
t4 = cell(nM+1,5); t4(1,:) = {'试验模式','f_ground(Hz)','f_orbit(Hz)','修正比','位移修正'};
for i=1:nM; g=gravity_correction_factor(p,modes{i}); t4{i+1,1}=modes{i}; t4{i+1,2}=sprintf('%.4f',g.f_ground_est); t4{i+1,3}=sprintf('%.4f',g.f_orbit_est); t4{i+1,4}=sprintf('%.2f',g.f_correction_ratio); t4{i+1,5}=sprintf('%.1f',g.disp_correction); end
tables{4} = {t4, 'Table 4: Gravity Correction'};

% Table 5: 分离度量
t5 = cell(nMod+1,6); t5(1,:) = {'热流模型','η','DAF_ext','DAF_theory','E_dyn%','分离等级'};
for i=1:nMod; t5{i+1,1}=models{i}; t5{i+1,2}=sprintf('%.3f',eta_arr(i)); t5{i+1,3}=sprintf('%.4f',DAF_e(i)); t5{i+1,4}=sprintf('%.4f',1+1/sqrt(1+33.7^2)); t5{i+1,5}=sprintf('%.1f',E_dyn(i)); t5{i+1,6}=iif_str(eta_arr(i)>0.5,'动态显著','准静态'); end
tables{5} = {t5, 'Table 5: Separation Metrics'};

% Table 6: 复合材料
t6 = cell(nL+2,6); t6(1,:) = {'铺层','E(GPa)','α(10^{-6}/K)','k(W/mK)','α/k(10^{-6}m/W)','TIV评估'};
for i=1:nL; t6{i+1,1}=lay_names{i}; t6{i+1,2}=sprintf('%.0f',E_l(i)); t6{i+1,3}=sprintf('%.2f',a_l(i)*1e6); t6{i+1,4}=sprintf('%.1f',10.0); t6{i+1,5}=sprintf('%.4f',ak_l(i)*1e6); t6{i+1,6}=iif_str(ak_l(i)*1e6<0.1,'★最优','标准'); end
mt=material_database('Al-6061',293); t6{nL+2,1}='Al-6061(参考)'; t6{nL+2,2}=sprintf('%.0f',mt.E/1e9); t6{nL+2,3}=sprintf('%.2f',mt.alpha*1e6); t6{nL+2,4}=sprintf('%.0f',mt.k); t6{nL+2,5}=sprintf('%.4f',mt.alpha/mt.k*1e6); t6{nL+2,6}='基准';
tables{6} = {t6, 'Table 6: Composite Laminate'};

% 写入DOCX
try
    write_tables_to_docx(docx_path, tables);
    fprintf('  DOCX已保存: %s\n', docx_path);
catch ME
    fprintf('  DOCX保存失败(无Word COM): %s\n', ME.message);
    % 备选: 保存为CSV
    for i = 1:length(tables)
        csv_path = fullfile(out_dir, sprintf('Table%d.csv', i));
        writecell(tables{i}{1}, csv_path);
    end
    fprintf('  已保存CSV备用文件\n');
end

fprintf('\n╔══════════════════════════════════════════════════╗\n');
fprintf('║  全部验证完成!                                    ║\n');
fprintf('║  PNG/TIF图片: %s\n', fig_dir);
fprintf('║  DOCX表格: %s\n', docx_path);
fprintf('╚══════════════════════════════════════════════════╝\n');


%% ═══════════════════════════════════════════════════════
%%  辅助函数
%% ═══════════════════════════════════════════════════════
function export_fig(fig, base_path, do_png, do_tif, dpi)
    set(fig, 'Color', 'white');
    drawnow;
    if do_png
        print(fig, [base_path, '.png'], '-dpng', ['-r', num2str(dpi)]);
    end
    if do_tif
        print(fig, [base_path, '.tif'], '-dtiff', ['-r', num2str(dpi)]);
    end
end

function s = iif_str(cond, t, f)
    if cond; s = t; else; s = f; end
end

function write_tables_to_docx(docx_path, tables)
    % 使用Word COM接口写入表格
    try
        word = actxserver('Word.Application');
        word.Visible = false;
        doc = word.Documents.Add;

        % 标题
        sel = word.Selection;
        sel.Font.Name = 'Times New Roman';
        sel.Font.Size = 16;
        sel.Font.Bold = true;
        sel.TypeText('v21 Thermal Response Analysis — Verification Results');
        sel.TypeParagraph;
        sel.TypeText(datestr(now, 'yyyy-mm-dd HH:MM'));
        sel.TypeParagraph; sel.TypeParagraph;

        for t = 1:length(tables)
            tbl_data = tables{t}{1};
            tbl_title = tables{t}{2};

            % 表格标题
            sel.Font.Size = 12;
            sel.Font.Bold = true;
            sel.TypeText(tbl_title);
            sel.TypeParagraph;

            [nr, nc] = size(tbl_data);
            tbl = doc.Tables.Add(sel.Range, nr, nc);
            tbl.Borders.Enable = true;

            for r = 1:nr
                for c = 1:nc
                    tbl.Cell(r, c).Range.Text = num2str(tbl_data{r,c});
                    if r == 1
                        tbl.Cell(r, c).Range.Font.Bold = true;
                    end
                end
            end

            sel.TypeParagraph;
        end

        doc.SaveAs2(docx_path);
        doc.Close;
        word.Quit;
    catch ME
        error('Word COM failed: %s', ME.message);
    end
end
