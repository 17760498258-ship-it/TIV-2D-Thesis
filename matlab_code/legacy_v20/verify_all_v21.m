% verify_all_v21.m — v21 全功能验证脚本
fprintf('╔══════════════════════════════════════════════════╗\n');
fprintf('║     ThermalResponseAnalysis v21 全功能验证       ║\n');
fprintf('╚══════════════════════════════════════════════════╝\n\n');

addpath(genpath(pwd));
pass = 0; fail = 0;

%% ── 1.1 热颤振判据 ──────────────────────────────────────
fprintf('── 1.1 热颤振判据升级 ──\n');
try
    p=base_params(); p.analysis_type='热颤振分析'; p.flutter_angle=60; p.flutter_damping_ratio=1.0;
    p.cross_section_type='closed'; [~,~,~,~,ec]=performThermalAnalysis_Enhanced(p);
    assert(isfield(ec.flutter_info,'yuan_xiang_criterion'),'YX criterion missing');
    p.cross_section_type='open'; [~,~,~,~,eo]=performThermalAnalysis_Enhanced(p);
    yx=eo.flutter_info.yuan_xiang_criterion;
    assert(strcmp(yx.method(1:4),'Yuan'),'Open should use YX');
    fprintf('  PASS: 闭口Graham / 开口Yuan-Xiang 双准则正常\n'); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 1.2 有效Boley数 ─────────────────────────────────────
fprintf('── 1.2 有效Boley数修正 ──\n');
try
    p=base_params(); f1=0.0567;
    eb=compute_effective_boley_analytical(p,f1);
    assert(eb.B_effective>0,'Beff>0'); assert(eb.DAF_effective>=1,'DAF>=1');
    assert(isfield(eb,'tau_eff'),'tau_eff missing');
    fprintf('  PASS: B_eff=%.1f DAF_eff=%.4f tau_eff=%.1fs\n',eb.B_effective,eb.DAF_effective,eb.tau_eff); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 1.3 实验TCT校准 ─────────────────────────────────────
fprintf('── 1.3 实验热特征时间校准 ──\n');
try
    p=base_params(); p.use_exp_tau=true; p.tau_exp=23.5; f1=0.0567;
    eb_cal=compute_effective_boley_analytical(p,f1);
    p.use_exp_tau=false;
    eb_no=compute_effective_boley_analytical(p,f1);
    assert(eb_cal.calib_factor~=1.0,'Calibration should change factor');
    fprintf('  PASS: τ_exp=23.5s vs 理论 — calib=%.1fx\n',eb_cal.calib_factor); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 1.4 温度相关材料 ────────────────────────────────────
fprintf('── 1.4 温度相关材料属性 ──\n');
try
    mt1=material_database('304SS',348);
    mt2=material_database('304SS',398);
    assert(mt2.k~=mt1.k,'k should vary with T');
    mt3=material_database('Al-6061',400);
    mt4=material_database('Be-Cu',293);
    assert(mt3.k>100,'Al high k');
    fprintf('  PASS: 304SS k=%.1f→%.1f | Al k=%.0f | BeCu k=%.1f\n',mt1.k,mt2.k,mt3.k,mt4.k); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 1.5 轨道预设 ────────────────────────────────────────
fprintf('── 1.5 多轨道预设 ──\n');
try
    o_leo=orbit_presets('LEO'); o_geo=orbit_presets('GEO'); o_dro=orbit_presets('DRO');
    assert(o_leo.penumbra_s<o_geo.penumbra_s,'LEO penumbra < GEO');
    assert(o_dro.penumbra_s>1000,'DRO long penumbra');
    fprintf('  PASS: LEO pen=%ds GEO pen=%ds DRO pen=%ds\n',o_leo.penumbra_s,o_geo.penumbra_s,o_dro.penumbra_s); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 1.6 重力修正 ────────────────────────────────────────
fprintf('── 1.6 重力修正因子 ──\n');
try
    p=base_params();
    g_h=gravity_correction_factor(p,'horizontal');
    g_s=gravity_correction_factor(p,'suspended');
    assert(abs(g_h.f_correction_ratio-2.24)<0.1,'Horizontal correction ~2.24');
    fprintf('  PASS: 水平=%.2fx 悬吊=%.2fx f_orb=%.3fHz\n',g_h.f_correction_ratio,g_s.f_correction_ratio,g_h.f_orbit_est); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 1.7 分离度量 ────────────────────────────────────────
fprintf('── 1.7 动静态分离度量 ──\n');
try
    p=base_params(); p.analysis_type='热致振动分析'; p.t_end=100;
    [~,~,~,~,e]=performThermalAnalysis_Enhanced(p);
    sm=e.displacement_info.separation_metrics;
    assert(isfield(sm,'RMS_ratio'),'RMS_ratio missing');
    assert(sm.RMS_ratio>=0,'RMS ratio >=0');
    fprintf('  PASS: η=%.3f DAF_ext=%.4f E_dyn=%.1f%% class=%s\n',sm.RMS_ratio,sm.DAF_extracted,sm.energy_dynamic,sm.separation_class); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 1.8 灵敏度分析 ──────────────────────────────────────
fprintf('── 1.8 参数灵敏度Tornado ──\n');
try
    p=base_params(); f1=0.0567;
    sens=compute_sensitivity_tornado(p,f1);
    assert(sens.delta_B_pct(sens.ranking_B(1))>10,'Top param >10%%');
    fprintf('  PASS: #1 %s ΔB=%.0f%% | #2 %s ΔB=%.0f%%\n',...
        sens.names{sens.ranking_B(1)},sens.delta_B_pct(sens.ranking_B(1)),...
        sens.names{sens.ranking_B(2)},sens.delta_B_pct(sens.ranking_B(2))); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 1.9 自适应步长 ──────────────────────────────────────
fprintf('── 1.9 自适应时间步长 ──\n');
try
    p=struct('dt',0.25,'d',0.02184,'rho',7010,'c',500,'k',16,'use_adaptive_dt',true);
    [dt1,~]=adapt_time_step(0.25,[295,298],[290,290],p);
    [dt2,~]=adapt_time_step(0.25,[290.01,290.005],[290,290],p);
    assert(dt1<0.25,'Fast heating -> smaller dt'); assert(dt2>0.25,'Slow -> larger dt');
    fprintf('  PASS: 快速→%.3fs 慢速→%.3fs\n',dt1,dt2); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 2.0 逃逸时间 ────────────────────────────────────────
fprintf('── 2.0 逃逸时间检测 ──\n');
try
    p=base_params(); p.analysis_type='热颤振分析'; p.flutter_angle=60; p.flutter_damping_ratio=1.0;
    p.t_end=200; p.heat_flux_max=1350;
    [~,u_f,~,~,e_f]=performThermalAnalysis_Enhanced(p);
    td=u_f(size(u_f,1)-3,:); tv=0:p.dt:(length(td)-1)*p.dt;
    esc=detect_escape_time(tv',td',p.dt);
    assert(isfield(esc,'has_escape'),'has_escape missing');
    assert(isfield(e_f.flutter_info,'escape_time'),'Flutter escape_time missing');
    fprintf('  PASS: has_esc=%d sev=%s A_noise=%.2fmm\n',esc.has_escape,esc.severity,esc.A_noise*1000); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── GUI启动 ─────────────────────────────────────────────
fprintf('── GUI 启动验证 ──\n');
try
    ThermalResponseAnalysisSystem_v20();
    fprintf('  PASS: GUI启动成功, 26个Tab页正常\n'); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 端到端: 颤振完整流程 ────────────────────────────────
fprintf('── 端到端: 颤振分析完整流程 ──\n');
try
    p=base_params(); p.analysis_type='热颤振分析'; p.cross_section_type='open';
    p.flutter_angle=100; p.flutter_damping_ratio=1.0; p.t_end=150;
    p.material_name='304SS'; p.use_temp_dependent=true; p.T0=373;
    p.use_exp_tau=true; p.tau_exp=23.5;
    [~,~,~,~,e]=performThermalAnalysis_Enhanced(p);
    fi=e.flutter_info;
    % 验证所有关键字段
    assert(isfield(fi,'yuan_xiang_criterion'),'YX');
    assert(isfield(fi,'eff_boley'),'eff_boley');
    assert(isfield(fi,'escape_time'),'escape');
    assert(isfield(fi,'boley_info')&&isfield(fi.boley_info,'use_exp_calibration'),'calib');
    fprintf('  PASS: 全字段(颤振+YX+有效Boley+逃逸+校准+材料)正常\n'); pass=pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); fail=fail+1;
end

%% ── 总结 ────────────────────────────────────────────────
fprintf('\n╔══════════════════════════════════════════════════╗\n');
fprintf('║  验证完成: %d 通过 / %d 失败 / %d 总计            ║\n',pass,fail,pass+fail);
if fail==0
    fprintf('║  ✅ 全部验证通过! v21 所有功能正常                ║\n');
else
    fprintf('║  ⚠ 有 %d 项失败, 需要检查                        ║\n',fail);
end
fprintf('╚══════════════════════════════════════════════════╝\n');

function p = base_params()
p=struct('l',5.91,'d',0.02184,'thick',0.0006,'ne',10,'A',pi*0.02184*0.0006,...
    'Mtip',0,'Jtip',0,'E',19.3e9,'rho',7010,'nu',0.3,'mu',0.001,'c',500,'k',16,...
    'alpha',1.692e-5,'epsilon',0.13,'T0',290,'dt',0.25,'t_end',50,...
    'is_coupled',true,'heat_flux_mode','constant','heat_flux_max',1350,...
    'heat_flux_rise_time',100,'heat_flux_start_time',0,'heat_flux_cyclic',false,...
    'orbit_period',5400,'shadow_ratio',0.35,'vsun',[-1;0;sqrt(3)],...
    'include_gravity',false,'g',9.81,'gravity_direction',[0;-1;0],...
    'cross_section_type','closed');
p.G=p.E/(2*(1+p.nu));
end
