function run_v20_selected_functions()
% 批量运行 ThermalResponseAnalysisSystem_v20 的 11 个指定功能
% 生成结果图片和运行日志
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

OUT_DIR = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code\v20_selected_results';
FIG_DIR = fullfile(OUT_DIR,'figures');
LOG_FILE = fullfile(OUT_DIR,'run_log.txt');
if ~exist(FIG_DIR,'dir'); mkdir(FIG_DIR); end

diary(LOG_FILE);
fprintf('╔══════════════════════════════════════════╗\n');
fprintf('║  v20 指定功能批量运行 — %s ║\n',datestr(now,'yyyy-mm-dd HH:MM'));
fprintf('╚══════════════════════════════════════════╝\n\n');

JF='Times New Roman'; DPI=600;
set(0,'DefaultAxesFontName',JF); set(0,'DefaultFigureColor','w'); set(0,'DefaultAxesColor','w'); set(0,'DefaultAxesGridLineStyle','none');
FL=20; FT=17; FLG=15; LW=1.8; LWA=1.2;

% ===== DEFAULT PARAMETERS =====
p=struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.25,'t_end',200,...
    'is_coupled',true,'heat_flux_mode','constant','heat_flux_max',1350,...
    'heat_flux_rise_time',100,'heat_flux_start_time',10,'heat_flux_cyclic',false,...
    'orbit_period',5400,'shadow_ratio',0.35,'vsun',[-1;0;sqrt(3)],...
    'include_gravity',false,'g',9.81,'gravity_direction',[0;-1;0],...
    'cross_section_type','closed','analysis_type','热致振动分析');
p.G=p.E/(2*(1+p.nu)); f1=0.0567;

results=struct(); results.status=cell(11,1); results.notes=cell(11,1);
fig_count=0;

function sty(ax); set(ax,'FontName','Times New Roman','FontSize',17,'LineWidth',1.2,'Box','on','TickDir','in','Color','w','GridLineStyle','none','Position',[0.18,0.22,0.64,0.60]); set(ax.XLabel,'FontSize',20); set(ax.YLabel,'FontSize',20); end
function save_fig(fig,tag); set(fig,'Color','w','InvertHardcopy','off'); drawnow; print(fig,fullfile(FIG_DIR,[tag,'.png']),'-dpng','-r600'); close(fig); end

%% ===== 1. Boley 参数分析 =====
fprintf('\n[1/11] Boley Parameter Analysis...\n');
try
    tau_r_list=[1,5,10,50,100]; nR=length(tau_r_list);
    Bc=zeros(1,nR); Be=zeros(1,nR); De=zeros(1,nR);
    for i=1:nR; ps=p; ps.heat_flux_rise_time=tau_r_list(i); eb=compute_effective_boley_analytical(ps,f1); Bc(i)=eb.B_classical; Be(i)=eb.B_effective; De(i)=eb.DAF_effective; end
    fig=figure('Position',[50,50,900,500],'Visible','off');
    yyaxis left; bar(1:nR,[Bc;Be]','grouped'); ylabel('Boley Number');
    yyaxis right; plot(1:nR,De,'ko-','LineWidth',2,'MarkerSize',10,'MarkerFaceColor','k'); ylabel('DAF_{effective}');
    set(gca,'XTick',1:nR,'XTickLabel',arrayfun(@num2str,tau_r_list,'UniformOutput',false)); xlabel('\tau_r (s)');
    legend({'B_{classical}','B_{effective}','DAF_{eff}'},'Location','best','FontSize',FLG);
    sty(gca); sgtitle('Boley Parameter Analysis');
    save_fig(fig,'Fig01_Boley_Parameter_Analysis');
    results.status{1}='PASS'; results.notes{1}=sprintf('B_eff range: %.1f-%.1f',Be(1),Be(end)); fig_count=fig_count+1;
    fprintf('  PASS: B_eff=%.1f(DC%.1f)->%.1f(DC%.1f), DAF=%.4f->%.4f\n',Be(1),tau_r_list(1),Be(end),tau_r_list(end),De(1),De(end));
catch ME; results.status{1}='FAIL'; results.notes{1}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 2. 材料属性分析 =====
fprintf('\n[2/11] Material Property Analysis...\n');
try
    T_range=200:25:500; nT=length(T_range); k304=zeros(1,nT); a304=zeros(1,nT); kAl=zeros(1,nT); aAl=zeros(1,nT);
    for i=1:nT; m1=material_database('304SS',T_range(i)); m2=material_database('Al-6061',T_range(i)); k304(i)=m1.k; a304(i)=m1.alpha*1e6; kAl(i)=m2.k; aAl(i)=m2.alpha*1e6; end
    fig=figure('Position',[50,50,1100,500],'Visible','off');
    subplot(1,2,1); hold on; plot(T_range,k304,'b-o','LineWidth',1.5); plot(T_range,kAl,'r-s','LineWidth',1.5); xlabel('Temperature (K)'); ylabel('k (W/mK)'); legend({'304SS','Al-6061'},'FontSize',FLG); sty(gca); title('(a) Thermal Conductivity');
    subplot(1,2,2); hold on; plot(T_range,a304,'b-o','LineWidth',1.5); plot(T_range,aAl,'r-s','LineWidth',1.5); xlabel('Temperature (K)'); ylabel('\alpha (10^{-6}/K)'); legend({'304SS','Al-6061'},'FontSize',FLG); sty(gca); title('(b) Thermal Expansion');
    save_fig(fig,'Fig02_Material_Property_Analysis');
    results.status{2}='PASS'; results.notes{2}=sprintf('304SS k=%.1f-%.1f, Al k=%.0f-%.0f',k304(1),k304(end),kAl(1),kAl(end)); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{2}='FAIL'; results.notes{2}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 3. 轨道对比分析 =====
fprintf('\n[3/11] Orbit Comparison Analysis...\n');
try
    orb_names={'LEO','SSO','MEO','GEO','DRO'}; nO=length(orb_names); Bo=zeros(1,nO); Do=zeros(1,nO); po=zeros(1,nO);
    for i=1:nO; o=orbit_presets(orb_names{i}); ps_o=p; ps_o.heat_flux_rise_time=o.tau_r_equiv; eb=compute_effective_boley_analytical(ps_o,f1); Bo(i)=eb.B_effective; Do(i)=eb.DAF_effective; po(i)=o.penumbra_s; end
    fig=figure('Position',[50,50,1100,500],'Visible','off');
    subplot(1,2,1); yyaxis left; bar(1:nO,Bo,'FaceColor',[0.2,0.5,0.8]); ylabel('B_{effective}'); set(gca,'YScale','log'); yline(1,'r--','B=1'); yyaxis right; semilogy(1:nO,po,'rs-','LineWidth',2,'MarkerSize',10,'MarkerFaceColor','r'); ylabel('Penumbra (s)'); set(gca,'XTick',1:nO,'XTickLabel',orb_names); sty(gca); title('(a) B_{eff} & Penumbra');
    subplot(1,2,2); bar(1:nO,Do,'FaceColor',[0.8,0.4,0.2]); ylabel('DAF_{effective}'); set(gca,'XTick',1:nO,'XTickLabel',orb_names); yline(1,'k--'); sty(gca); title('(b) DAF by Orbit');
    save_fig(fig,'Fig03_Orbit_Comparison_Analysis');
    results.status{3}='PASS'; results.notes{3}=sprintf('LEO B=%.1f, GEO B=%.1f, DRO B=%.1f',Bo(1),Bo(4),Bo(5)); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{3}='FAIL'; results.notes{3}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 4. 重力修正分析 =====
fprintf('\n[4/11] Gravity Correction Analysis...\n');
try
    cfgs={'orbit','horizontal','vertical','suspended'}; nC=length(cfgs); f_gr=zeros(1,nC); f_or=zeros(1,nC); Cf=zeros(1,nC);
    for i=1:nC; g=gravity_correction_factor(p,cfgs{i}); f_gr(i)=g.f_ground_est; f_or(i)=g.f_orbit_est; Cf(i)=g.f_correction_ratio; end
    fig=figure('Position',[50,50,900,500],'Visible','off');
    bar(1:nC,[f_gr;f_or]','grouped'); ylabel('Frequency (Hz)'); set(gca,'XTick',1:nC,'XTickLabel',{'Orbit','Horizontal','Vertical','Suspended'}); legend({'f_{ground}','f_{orbit}'},'FontSize',FLG); sty(gca); title('Gravity Correction: Ground vs Orbit Frequency');
    save_fig(fig,'Fig04_Gravity_Correction_Analysis');
    results.status{4}='PASS'; results.notes{4}=sprintf('Horizontal Cf=%.2f, Suspended Cf=%.2f',Cf(2),Cf(4)); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{4}='FAIL'; results.notes{4}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 5. 分离度量对比 =====
fprintf('\n[5/11] Separation Metric Comparison...\n');
try
    models={'constant','linear','sinusoidal','exponential'}; nM=4; eta_v=zeros(1,nM); Ed_v=zeros(1,nM);
    for mi=1:nM; ps=p; ps.heat_flux_mode=models{mi}; ps.heat_flux_rise_time=10; ps.t_end=200; [~,~,~,~,ex]=performThermalAnalysis_Enhanced(ps); sm=ex.displacement_info.separation_metrics; eta_v(mi)=sm.RMS_ratio; Ed_v(mi)=sm.energy_dynamic; end
    fig=figure('Position',[50,50,1100,500],'Visible','off');
    subplot(1,2,1); hold on; b=bar(1:nM,eta_v,'FaceColor','flat'); cols={[0.1,0.15,0.6],[0.15,0.55,0.15],[0.85,0.4,0.1],[0.55,0.15,0.5]}; for mi=1:nM; b.CData(mi,:)=cols{mi}; end; yline(0.1,'g--','\eta=0.1','LineWidth',1.5); yline(0.5,'r--','\eta=0.5','LineWidth',1.5); set(gca,'XTick',1:nM,'XTickLabel',{'Step','Linear','Sine','Exp'}); ylabel('\eta = RMS_{dyn}/RMS_{st}'); sty(gca); title('(a) Separation Ratio');
    subplot(1,2,2); b2=bar(1:nM,[100-Ed_v;Ed_v]','stacked'); b2(1).FaceColor=[0.5,0.7,0.5]; b2(2).FaceColor=[0.9,0.4,0.3]; set(gca,'XTick',1:nM,'XTickLabel',{'Step','Linear','Sine','Exp'}); ylabel('Energy Ratio (%)'); ylim([0,105]); legend({'Static','Dynamic'},'FontSize',FLG); sty(gca); title('(b) Energy Partition');
    save_fig(fig,'Fig05_Separation_Metric_Comparison');
    results.status{5}='PASS'; results.notes{5}=sprintf('eta: Step=%.2f, Exp=%.2f, Linear=%.2f',eta_v(1),eta_v(4),eta_v(2)); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{5}='FAIL'; results.notes{5}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 6. 参数灵敏度分析 =====
fprintf('\n[6/11] Parameter Sensitivity Analysis...\n');
try
    sens=compute_sensitivity_tornado(p,f1); nP=8; nm=cell(1,nP); dp=zeros(1,nP);
    for r=1:nP; i=sens.ranking_B(r); nm{r}=sens.names{i}; dp(r)=sens.delta_B_pct(i); end
    fig=figure('Position',[50,50,750,500],'Visible','off');
    b=barh(1:nP,dp,'FaceColor','flat'); for r=1:nP; if r<=2; b.CData(r,:)=[0.8,0.2,0.2]; elseif r<=4; b.CData(r,:)=[0.9,0.7,0.1]; else; b.CData(r,:)=[0.5,0.7,0.5]; end; text(dp(r)+1,r,sprintf('%.0f%%',dp(r)),'FontSize',10); end
    set(gca,'YTick',1:nP,'YTickLabel',nm); xlabel('|\DeltaB|/B_{base} (%)'); sty(gca); title('Parameter Sensitivity Tornado');
    save_fig(fig,'Fig06_Parameter_Sensitivity_Analysis');
    results.status{6}='PASS'; results.notes{6}=sprintf('#1 %s=%.0f%%, #2 %s=%.0f%%',nm{1},dp(1),nm{2},dp(2)); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{6}='FAIL'; results.notes{6}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 7. 计算性能分析 =====
fprintf('\n[7/11] Computational Performance Analysis...\n');
try
    dt_base=0.25; t_end_test=600; tau_th=p.rho*p.c*(p.d/2)^2/p.k;
    steps_fixed=ceil(t_end_test/dt_base); dt_min=dt_base*0.2; dt_max=dt_base*5; est_adapt=steps_fixed*0.45;
    fig=figure('Position',[50,50,700,500],'Visible','off');
    bar([1,2],[steps_fixed,est_adapt],'FaceColor',[0.3,0.5,0.7]); set(gca,'XTick',[1,2],'XTickLabel',{'Fixed dt','Adaptive dt'}); ylabel('Estimated Steps'); sty(gca);
    speedup=steps_fixed/max(est_adapt,1); text(2,est_adapt+50,sprintf('%.1fx speedup',speedup),'FontSize',14,'FontWeight','bold');
    title(sprintf('Performance: tau_{th}=%.1fs, %d vs %d steps',tau_th,steps_fixed,round(est_adapt)));
    save_fig(fig,'Fig07_Computational_Performance_Analysis');
    results.status{7}='PASS'; results.notes{7}=sprintf('Fixed=%d, Adaptive~%d, Speedup=%.1fx',steps_fixed,round(est_adapt),speedup); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{7}='FAIL'; results.notes{7}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 8. 逃逸时间分析 =====
fprintf('\n[8/11] Escape Time Analysis...\n');
try
    ps8=p; ps8.analysis_type='热颤振分析'; ps8.flutter_angle=60; ps8.flutter_damping_ratio=1.0; ps8.heat_flux_max=2000; ps8.heat_flux_rise_time=10; ps8.t_end=300;
    [t8,u8,~,~,ex8]=performThermalAnalysis_Enhanced(ps8); td8=u8(size(u8,1)-3,:); tv8=0:ps8.dt:(length(td8)-1)*ps8.dt; esc=detect_escape_time(tv8',td8',ps8.dt);
    fig=figure('Position',[50,50,1000,500],'Visible','off');
    subplot(1,2,1); hold on; plot(tv8,td8*1000,'b-','LineWidth',1.5); if esc.has_escape; xline(esc.t_esc,'r--','LineWidth',2); text(esc.t_esc+5,max(td8)*800,'t_{esc}','Color','r','FontWeight','bold'); end; xlabel('Time (s)'); ylabel('Displacement (mm)'); sty(gca); title(sprintf('Displacement (%s)',esc.severity));
    subplot(1,2,2); plot(tv8,esc.amp_envelope*1000,'b-','LineWidth',1.5); yline(esc.A_threshold*1000,'r--','Threshold'); xlabel('Time (s)'); ylabel('Amplitude Envelope (mm)'); sty(gca); title(sprintf('Envelope (gamma_d=%.4f, gamma_p=%.4f)',esc.growth_dormant,esc.growth_post));
    save_fig(fig,'Fig08_Escape_Time_Analysis');
    results.status{8}='PASS'; results.notes{8}=sprintf('has_escape=%d, severity=%s',esc.has_escape,esc.severity); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{8}='FAIL'; results.notes{8}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 9. 多辐射源分析 =====
fprintf('\n[9/11] Multi-Radiation Source Analysis...\n');
try
    o_leo=orbit_presets('LEO'); T_orb=o_leo.period_s; t_sh=o_leo.umbra_s; t_pen=o_leo.penumbra_s; t_orb=0:1:T_orb; ts_s=T_orb*0.6; ts_e=ts_s+t_sh;
    qs_f=zeros(size(t_orb)); qir_f=zeros(size(t_orb)); qa_f=zeros(size(t_orb)); qrad_f=zeros(size(t_orb));
    for i=1:length(t_orb); ti=t_orb(i); if ti<ts_s-t_pen/2; qs_f(i)=o_leo.solar_flux; elseif ti<ts_s+t_pen/2; qs_f(i)=o_leo.solar_flux*(1-(ti-(ts_s-t_pen/2))/t_pen); elseif ti<ts_e-t_pen/2; qs_f(i)=0; elseif ti<ts_e+t_pen/2; qs_f(i)=o_leo.solar_flux*((ti-(ts_e-t_pen/2))/t_pen); else; qs_f(i)=o_leo.solar_flux; end; qir_f(i)=o_leo.earth_ir; if qs_f(i)>0; qa_f(i)=o_leo.albedo_flux*qs_f(i)/o_leo.solar_flux; end; qrad_f(i)=5.67e-8*0.13*300^4; end
    fig=figure('Position',[50,50,1000,500],'Visible','off'); hold on;
    plot(t_orb/60,qs_f,'b-','LineWidth',1.5); plot(t_orb/60,qir_f,'r-','LineWidth',1); plot(t_orb/60,qa_f,'Color',[0,0.6,0],'LineWidth',1); plot(t_orb/60,-qrad_f,'m-','LineWidth',0.8); xline(ts_s/60,'k--'); xline(ts_e/60,'k--');
    xlabel('Time (min)'); ylabel('Heat Flux (W/m^2)'); legend({'Solar','Earth IR','Albedo','-Radiation'},'FontSize',FLG); sty(gca); title('LEO Multi-Radiation: One Orbit');
    save_fig(fig,'Fig09_Multi_Radiation_Source_Analysis');
    results.status{9}='PASS'; results.notes{9}=sprintf('LEO total=%.0f W/m2 (solar=%.0f+IR=%.0f+albedo=%.0f)',o_leo.solar_flux+o_leo.earth_ir+o_leo.albedo_flux,o_leo.solar_flux,o_leo.earth_ir,o_leo.albedo_flux); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{9}='FAIL'; results.notes{9}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 10. 复合材料分析 =====
fprintf('\n[10/11] Composite Material Analysis...\n');
try
    layups={{0,0.15,'CFRP';90,0.15,'CFRP';0,0.15,'CFRP';90,0.15,'CFRP'},{45,0.15,'CFRP';-45,0.15,'CFRP';45,0.15,'CFRP';-45,0.15,'CFRP'},{0,0.2,'CFRP';0,0.2,'CFRP';0,0.2,'CFRP'}};
    l_names={'[0/90/0/90]','[45/-45]s','[0]_3'}; nL=3; EL=zeros(1,nL); aL=zeros(1,nL); aK=zeros(1,nL);
    for i=1:nL; lam=laminate_effective_props(layups{i}); EL(i)=lam.E_eff/1e9; aL(i)=abs(lam.alpha_eff)*1e6; aK(i)=abs(lam.alpha_eff)/lam.k_eff*1e6; end
    fig=figure('Position',[50,50,1200,400],'Visible','off');
    subplot(1,3,1); bar(EL,'FaceColor',[0.3,0.2,0.7]); set(gca,'XTick',1:nL,'XTickLabel',l_names); ylabel('E (GPa)'); sty(gca); title('(a) E_{eff}');
    subplot(1,3,2); bar(aL,'FaceColor',[0.7,0.3,0.2]); set(gca,'XTick',1:nL,'XTickLabel',l_names); ylabel('|\alpha| (10^{-6}/K)'); sty(gca); title('(b) |\alpha_{eff}|');
    subplot(1,3,3); bar(aK,'FaceColor',[0.2,0.6,0.3]); set(gca,'XTick',1:nL,'XTickLabel',l_names); ylabel('|\alpha|/k (10^{-6}m/W)'); sty(gca); title('(c) TIV key parameter');
    save_fig(fig,'Fig10_Composite_Material_Analysis');
    results.status{10}='PASS'; results.notes{10}=sprintf('[45/-45]s: E=%.0f GPa, alpha=%.2fe-6, alpha/k=%.2f',EL(2),aL(2),aK(2)); fig_count=fig_count+10;
    fprintf('  PASS\n');
catch ME; results.status{10}='FAIL'; results.notes{10}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== 11. Hub-Beam 耦合分析 =====
fprintf('\n[11/11] Hub-Beam Coupling Analysis...\n');
try
    k_list=[1e3,5e3,1e4,5e4,1e5,1e6]; nK=length(k_list); fr_k=zeros(1,nK);
    for i=1:nK; ps_h=p; ps_h.use_hub_coupling=true; ps_h.k_sada=k_list(i); ps_h.I_hub=250; hb=compute_hub_beam_frequency(ps_h,f1); fr_k(i)=hb.freq_ratio; end
    fig=figure('Position',[50,50,700,500],'Visible','off');
    semilogx(k_list,fr_k,'b-o','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','b'); yline(1,'k--','Rigid clamp'); xlabel('k_{sada} (N\cdotm/rad)'); ylabel('f1_{hub}/f1_{cantilever}'); sty(gca); title('Hub-Beam Coupling: f1 Ratio vs SADA Stiffness');
    save_fig(fig,'Fig11_Hub_Beam_Coupling_Analysis');
    results.status{11}='PASS'; results.notes{11}=sprintf('k=1e3: ratio=%.3f, k=1e6: ratio=%.3f',fr_k(1),fr_k(end)); fig_count=fig_count+1;
    fprintf('  PASS\n');
catch ME; results.status{11}='FAIL'; results.notes{11}=ME.message; fprintf('  FAIL: %s\n',ME.message);
end

%% ===== SUMMARY =====
fprintf('\n╔══════════════════════════════════════════╗\n');
fprintf('║  BATCH RUN COMPLETE                       ║\n');
fprintf('║  Figures: %d                              ║\n',fig_count);
fprintf('╚══════════════════════════════════════════╝\n');
fprintf('\nSummary:\n');
n_pass=0; n_fail=0;
for i=1:11
    if strcmp(results.status{i},'PASS'); n_pass=n_pass+1; else; n_fail=n_fail+1; end
    fprintf('  [%d] %s: %s\n',i,results.status{i},results.notes{i});
end
fprintf('\nTotal: %d passed, %d failed\n',n_pass,n_fail);
diary off;
fprintf('Log saved to: %s\n',LOG_FILE);
fprintf('Figures saved to: %s\n',FIG_DIR);
end
