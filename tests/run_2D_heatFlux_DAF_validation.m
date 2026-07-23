%% run_2D_heatFlux_DAF_validation.m — 二维板四类热流+DAF-α+轨道适用性 综合验证
%  阶段1-9 集成: 热流模型 → 2D空间扩展 → DAF-α → 轨道分类 → 论文图
clear; clc;
addpath(genpath('src')); addpath(genpath('matlab_code'));
addpath('2D_plate_improvement_results');

outDir = '2D_heatFlux_DAF_results/figures';
if ~exist(outDir,'dir'), mkdir(outDir); end
diary(fullfile('2D_heatFlux_DAF_results','validation_report_2D_DAF_alpha.txt'));
fprintf('══════════════════════════════════════════════\n');
fprintf('  二维板四类热流+DAF-α+轨道适用性 综合验证\n');
fprintf('  日期: %s\n', datestr(now));
fprintf('══════════════════════════════════════════════\n');

%% ═══════════════════════════════════════════════════════════
%%  Part 1: 轨道适用性分类
%% ═══════════════════════════════════════════════════════════
fprintf('\n=== Part 1: 轨道适用性分类 ===\n');
orbit_report = classifyHeatFluxOrbitSuitability();

%% ═══════════════════════════════════════════════════════════
%%  Part 2: 四类热流 q(t) + 二维 q(x,y,t) 验证
%% ═══════════════════════════════════════════════════════════
fprintf('\n=== Part 2: 四类热流模型验证 ===\n');
t = 0:0.05:30;
pFlux.qMax=1400; pFlux.t0=1; pFlux.tauRise=8;
pFlux.theta=60; pFlux.useCosTheta=true; pFlux.expRatio=0.982;

models = {'step','ramp','sinusoidal','exponential'};
names  = {'Step','Linear Ramp','Sinusoidal','Exponential'};
colors = {[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
styles = {'-','--','-.',':'};

% --- Fig 1: 四类热流 q(t) 对比 ---
fig1=figure('Visible','off','Position',[50 50 1000 420],'Color','w');
hold on;
for im=1:4
    q=heatFluxModel(t,models{im},pFlux);
    plot(t,q,'Color',colors{im},'LineStyle',styles{im},'LineWidth',2,'DisplayName',names{im});
    ok=~any(isnan(q))&&~any(isinf(q))&&min(q)>=-1e-9;
    fprintf('  %-12s: max=%.1f W/m², NaN=%d, Inf=%d, OK=%d\n',names{im},max(q),any(isnan(q)),any(isinf(q)),ok);
end
hold off; legend('Location','best','FontSize',12); grid on;
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Heat flux (W/m²)','FontSize',14,'FontName','Times New Roman');
title('Solar Heat Flux Models (I_{max}=1400 W/m², \tau_r=8 s, \theta=60°)',...
    'FontSize',15,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');
exportgraphics(fig1,fullfile(outDir,'Fig_heatFluxModels.png'),'Resolution',600);
exportgraphics(fig1,fullfile(outDir,'Fig_heatFluxModels.tif'),'Resolution',600);
close(fig1);

% --- Fig 2: 二维空间热流 q(x,y,t) 演示 ---
[Xd,Yd]=meshgrid(linspace(0,1,30),linspace(0,0.5,15));
p2D = pFlux; p2D.Lx=1; p2D.Ly=0.5;
spatialTypes = {'uniform','gradient_x','half_x','corner'};
spatialNames = {'Uniform','Gradient X','Half X','Corner'};

fig2=figure('Visible','off','Position',[50 50 1200 800],'Color','w');
for is=1:4
    subplot(2,2,is);
    p2D.spatialType = spatialTypes{is};
    q2d = heatFluxModel2D(Xd, Yd, 5, 'ramp', p2D);
    surf(Xd,Yd,q2d,'FaceColor','interp','EdgeColor','none');
    colormap(gca,'hot'); colorbar;
    xlabel('x (m)'); ylabel('y (m)'); zlabel('q (W/m²)');
    title(sprintf('Spatial: %s',spatialNames{is}),'FontSize',13,'FontWeight','bold');
    view(135,25); set(gca,'FontSize',11);
end
sgtitle('2D Spatial Heat Flux q(x,y,t) at t=5 s (Ramp, τ_r=8 s)',...
    'FontSize',15,'FontWeight','bold');
exportgraphics(fig2,fullfile(outDir,'Fig_heatFlux2D_spatial.png'),'Resolution',600);
exportgraphics(fig2,fullfile(outDir,'Fig_heatFlux2D_spatial.tif'),'Resolution',600);
close(fig2);
fprintf('  Part 2 完成: Fig_heatFluxModels + Fig_heatFlux2D_spatial\n');

%% ═══════════════════════════════════════════════════════════
%%  Part 3: 二维板四类热流 TIV 响应对比
%% ═══════════════════════════════════════════════════════════
fprintf('\n=== Part 3: 二维板四类热流 TIV 响应 ===\n');

pPlate.Lx=1.0; pPlate.Ly=0.5; pPlate.h=0.005; pPlate.nx=10; pPlate.ny=5;
pPlate.BC='cantilever'; pPlate.E=8e9; pPlate.rho=1800; pPlate.nu=0.3;
pPlate.alpha_T=40e-6; pPlate.k=0.6; pPlate.c=1000; pPlate.epsilon=0.7; pPlate.zeta=0.03;
pTherm.I_max=1400; pTherm.sun_angle=60; pTherm.T0=293;
sOpt.dt=0.05; sOpt.t_end=25; sOpt.enable_inplane=true;
sOpt.enable_radiation=true; sOpt.verbose=false;

results_cell = cell(1,4);
for im=1:4
    hm=models{im};
    fprintf('  运行 %s...', names{im});
    pp_i = plate_params('Lx',pPlate.Lx,'Ly',pPlate.Ly,'h',pPlate.h,...
        'nx',pPlate.nx,'ny',pPlate.ny,'BC',pPlate.BC,...
        'E',pPlate.E,'rho',pPlate.rho,'nu',pPlate.nu,...
        'alpha',pPlate.alpha_T,'k',pPlate.k,'c',pPlate.c,...
        'epsilon',pPlate.epsilon,'zeta',pPlate.zeta,...
        'T0',pTherm.T0,'I_max',pTherm.I_max,'heat_mode',hm,...
        'dt',sOpt.dt,'t_end',sOpt.t_end);
    tv=0:pp_i.solver.dt:pp_i.solver.t_end;
    pF=pFlux; pF.qMax=pTherm.I_max;
    if strcmp(hm,'step'), pF.tauRise=0.01; else pF.tauRise=8; end
    Is=heatFluxModel(tv,hm,pF);
    r=plate_solver_2D_robust(pp_i,Is,tv,sOpt);
    results_cell{im}=r;
    fprintf(' qs=%.2fmm, dyn=%.2fmm, DAF=%.4f, dT=%.4fK\n',...
        r.qs_corner,r.dyn_amp,r.DAF_actual,r.T_diff_max);
end

% --- Fig 3: 四类热流下角点位移 w(t) 对比 ---
fig3=figure('Visible','off','Position',[50 50 1000 420],'Color','w');
hold on;
for im=1:4
    plot(results_cell{im}.t,results_cell{im}.w_corner,...
        'Color',colors{im},'LineStyle',styles{im},'LineWidth',2,'DisplayName',names{im});
end
hold off; legend('Location','best','FontSize',12); grid on;
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Corner displacement (mm)','FontSize',14,'FontName','Times New Roman');
title('Corner Displacement Under Four Heat Flux Models','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');
exportgraphics(fig3,fullfile(outDir,'Fig_centerDisplacement_4models.png'),'Resolution',600);
exportgraphics(fig3,fullfile(outDir,'Fig_centerDisplacement_4models.tif'),'Resolution',600);
close(fig3);

% --- Fig 4: ΔT 对比 ---
fig4=figure('Visible','off','Position',[50 50 1000 420],'Color','w');
hold on;
for im=1:4
    plot(results_cell{im}.t,max(results_cell{im}.T_diff,[],1),...
        'Color',colors{im},'LineStyle',styles{im},'LineWidth',2,'DisplayName',names{im});
end
hold off; legend('Location','best','FontSize',12); grid on;
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Through-thickness \DeltaT (K)','FontSize',14,'FontName','Times New Roman');
title('Through-Thickness \DeltaT Under Four Heat Flux Models','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');
exportgraphics(fig4,fullfile(outDir,'Fig_deltaT_4models.png'),'Resolution',600);
exportgraphics(fig4,fullfile(outDir,'Fig_deltaT_4models.tif'),'Resolution',600);
close(fig4);

% --- Fig 5: DAF 柱状对比 ---
fig5=figure('Visible','off','Position',[50 50 600 420],'Color','w');
dafVals=cellfun(@(x)x.DAF_actual,results_cell);
bar(categorical(names),dafVals,'FaceColor',[0.3 0.6 0.9]);
ylabel('DAF_{corner}','FontSize',14,'FontName','Times New Roman');
title('DAF Comparison Across Heat Flux Models','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on'); grid on;
for i=1:4, text(i,dafVals(i)+0.02,sprintf('%.4f',dafVals(i)),'HorizontalAlignment','center','FontSize',11); end
exportgraphics(fig5,fullfile(outDir,'Fig_DAF_4models.png'),'Resolution',600);
exportgraphics(fig5,fullfile(outDir,'Fig_DAF_4models.tif'),'Resolution',600);
close(fig5);
fprintf('  Part 3 完成: Fig_centerDisplacement + Fig_deltaT + Fig_DAF\n');

%% ═══════════════════════════════════════════════════════════
%%  Part 4: DAF-α 扫描 (α_th + α_dyn + α_inplane)
%% ═══════════════════════════════════════════════════════════
fprintf('\n=== Part 4: DAF-α 扫描分析 ===\n');
tauRiseList=[0.001,0.01,0.05,0.1,0.5,1,3,5,8,15,30,60,120];
pThermDAF=pTherm; pThermDAF.heat_mode='ramp';
da=computeDAFAlpha2D(tauRiseList,pPlate,pThermDAF,sOpt);

% 补充 alpha_inplane
h_plate=pPlate.h; k_plate=pPlate.k; rho_plate=pPlate.rho; c_plate=pPlate.c;
a_thermal=k_plate/(rho_plate*c_plate);
tau_thickness=(h_plate/2)^2/a_thermal;
L_char=min(pPlate.Lx,pPlate.Ly);
tau_inplane=L_char^2/a_thermal;
alpha_th=tauRiseList/tau_thickness;
alpha_dyn=tauRiseList/da.T1;
alpha_inplane=tauRiseList/tau_inplane;

fprintf('  τ_thickness=%.4fs, τ_inplane=%.1fs, T1=%.4fs\n',tau_thickness,tau_inplane,da.T1);
fprintf('  DAF_corner: [%.4f, %.4f]\n',min(da.DAF_corner),max(da.DAF_corner));

% --- Fig 6: DAF-α (α_th 横轴) ---
fig6=figure('Visible','off','Position',[50 50 1100 420],'Color','w');
subplot(1,2,1);
semilogx(alpha_th,da.DAF_corner,'b-o','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','b'); hold on;
semilogx(alpha_th,da.DAF_center,'r-s','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','r');
semilogx(alpha_th,da.DAF_max,'k-^','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','k');
semilogx(alpha_th,da.DAF_est,'g--','LineWidth',1.5); hold off;
legend({'DAF_{corner}','DAF_{center}','DAF_{max}','DAF_{est}'},'Location','best','FontSize',11); grid on;
xlabel('\alpha_{th} = \tau_r / \tau_{thickness}','FontSize',14,'FontName','Times New Roman');
ylabel('Dynamic Amplification Factor','FontSize',14,'FontName','Times New Roman');
title(sprintf('DAF-\\alpha (Thermal Diffusion) | B=%.1f',da.Boley_B),'FontSize',14,'FontWeight','bold');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');

subplot(1,2,2);
semilogx(alpha_dyn,da.DAF_corner,'b-o','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','b'); hold on;
semilogx(alpha_dyn,da.DAF_est,'g--','LineWidth',1.5); hold off;
legend({'DAF_{corner}','DAF_{est}'},'Location','best','FontSize',11); grid on;
xlabel('\alpha_{dyn} = \tau_r / T_1','FontSize',14,'FontName','Times New Roman');
ylabel('Dynamic Amplification Factor','FontSize',14,'FontName','Times New Roman');
title(sprintf('DAF-\\alpha (Structural) | T_1=%.4f s',da.T1),'FontSize',14,'FontWeight','bold');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');
exportgraphics(fig6,fullfile(outDir,'Fig_DAF_alpha_th_dyn.png'),'Resolution',600);
exportgraphics(fig6,fullfile(outDir,'Fig_DAF_alpha_th_dyn.tif'),'Resolution',600);
close(fig6);

% --- Fig 7: 三种 α 对比 ---
fig7=figure('Visible','off','Position',[50 50 1000 380],'Color','w');
semilogx(alpha_th,da.DAF_corner,'b-o','LineWidth',2,'MarkerSize',8,'DisplayName','DAF vs α_{th}'); hold on;
semilogx(alpha_dyn,da.DAF_corner,'r-s','LineWidth',2,'MarkerSize',8,'DisplayName','DAF vs α_{dyn}');
semilogx(alpha_inplane,da.DAF_corner,'g-^','LineWidth',2,'MarkerSize',8,'DisplayName','DAF vs α_{inplane}');
hold off; legend('Location','best','FontSize',12); grid on;
xlabel('\alpha = \tau_r / \tau_{char}','FontSize',14,'FontName','Times New Roman');
ylabel('DAF_{corner}','FontSize',14,'FontName','Times New Roman');
title('DAF-α: Comparison of Three Characteristic Time Definitions','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');
exportgraphics(fig7,fullfile(outDir,'Fig_DAF_alpha_3defs.png'),'Resolution',600);
exportgraphics(fig7,fullfile(outDir,'Fig_DAF_alpha_3defs.tif'),'Resolution',600);
close(fig7);
fprintf('  Part 4 完成: Fig_DAF_alpha_th_dyn + Fig_DAF_alpha_3defs\n');

%% ═══════════════════════════════════════════════════════════
%%  Part 5: 验证报告
%% ═══════════════════════════════════════════════════════════
fprintf('\n=== Part 5: 验证总结 ===\n');
fprintf('\n--- 热流模型 ---\n');
for im=1:4
    r=results_cell{im};
    ok_all = r.max_total>0 && ~isnan(r.qs_corner) && r.DAF_actual>=1.0 && r.T_diff_max>0;
    fprintf('  %-12s: OK=%d | qs=%.2fmm | DAF=%.4f | dT=%.4fK | f1=%.3fHz\n',...
        names{im},ok_all,r.qs_corner,r.DAF_actual,r.T_diff_max,r.f1_FEM);
end

fprintf('\n--- DAF-α ---\n');
fprintf('  τ_thickness = ρc(h/2)²/k = %.4f s\n', tau_thickness);
fprintf('  τ_inplane   = L_char²/a    = %.1f s\n', tau_inplane);
fprintf('  T₁ = 1/f₁                   = %.4f s\n', da.T1);
fprintf('  Boley B = %.2f\n', da.Boley_B);
fprintf('  DAF_corner 范围 [%.4f, %.4f], 全部正值=%d\n', min(da.DAF_corner), max(da.DAF_corner), all(da.DAF_corner>0));
fprintf('  α_th 定义清晰: 是 (热扩散)\n');
fprintf('  α_dyn 定义清晰: 是 (结构周期)\n');
fprintf('  α_inplane 定义清晰: 是 (面内扩散)\n');

fprintf('\n--- 轨道适用性 ---\n');
fprintf('  推荐主模型: Sinusoidal (C¹连续, 最接近半影物理)\n');
fprintf('  保守对照:   Step (理论最坏情况上界)\n');
fprintf('  工程简化:   Ramp (展示简化误差)\n');
fprintf('  热惯性:     Exponential (热响应等效, 非几何模型)\n');

%% ── 保存数据 ──────────────────────────────────────────────
save(fullfile('2D_heatFlux_DAF_results','validation_data.mat'),...
    'results_cell','da','pPlate','pTherm','pFlux','tauRiseList',...
    'tau_thickness','tau_inplane','alpha_th','alpha_dyn','alpha_inplane','orbit_report');
fprintf('\n  validation_data.mat saved.\n');

fprintf('\n══════════════════════════════════════════════\n');
fprintf('  验证完成! 图片: %s\n', fullfile(pwd,outDir));
fprintf('══════════════════════════════════════════════\n');
diary off;
