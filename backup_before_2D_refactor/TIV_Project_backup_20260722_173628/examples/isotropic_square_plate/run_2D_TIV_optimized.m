%% run_2D_TIV_optimized.m — 二维板热致振动综合分析系统
%  集成: 四类热流 + 2D空间热流 + DAF-α + 频域能量 + 轨道适用性
%  方法: 梁网格FEM + 瞬态温度场 + Newmark-β + Boley诊断
%  不含ANCF | 基于 v20 DAF-α & 频域理论迁移
clear; clc;
addpath(genpath('src')); addpath(genpath('matlab_code'));
addpath('2D_plate_improvement_results');

outDir = '2D_TIV_optimized_results/figures';
if ~exist(outDir,'dir'), mkdir(outDir); end
diary(fullfile('2D_TIV_optimized_results','final_2D_TIV_optimization_report.txt'));
fprintf('══════════════════════════════════════════════\n');
fprintf('  二维板热致振动综合分析系统\n');
fprintf('  日期: %s\n', datestr(now));
fprintf('══════════════════════════════════════════════\n');

%% ═══════════════════════════════════════════
%%  Part 1: 一维→二维理论映射
%% ═══════════════════════════════════════════
fprintf('\n=== Part 1: 一维→二维理论映射 ===\n');
fprintf('  v20 一维梁              →  二维板\n');
fprintf('  ─────────────────────────────────────\n');
fprintf('  端位移 u_tip(t)          →  板中心挠度 w_center(t)\n');
fprintf('  最大位移 max|u|          →  全场最大挠度 max|w(x,y,t)|\n');
fprintf('  截面温差 ΔT_cs          →  板厚温差 ΔT_thickness\n');
fprintf('  热流 q(t)               →  二维热流 q(x,y,t)\n');
fprintf('  f1 (EB梁)               →  f1,f2,f3 (板FEM特征值)\n');
fprintf('  DAF = 1+f/√(f²+B₀²)     →  DAF_corner = max|w|/|w^qs|\n');
fprintf('  α = τr/(ρcR²/k)         →  α_th = τr/(ρc(h/2)²/k)\n');
fprintf('  |H(ω)| SDOF             →  |H_multi(ω)| MDOF\n');
fprintf('  FFT(u_tip)              →  FFT(q) + FFT(F_th) + FFT(w)\n');

%% ═══════════════════════════════════════════
%%  Part 2: 四类热流模型验证
%% ═══════════════════════════════════════════
fprintf('\n=== Part 2: 热流模型验证 ===\n');
t = 0:0.05:30;
pF.qMax=1400; pF.t0=1; pF.tauRise=8; pF.theta=60; pF.useCosTheta=true;

models={'step','ramp','sinusoidal','exponential'};
names={'Step','Ramp','Sinusoidal','Exponential'};
cols={[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
stys={'-','--','-.',':'};

% Fig 1: 四类热流 q(t)
fig1=figure('Visible','off','Position',[50 50 1000 400],'Color','w'); hold on;
for im=1:4
    q=heatFluxModel(t,models{im},pF);
    plot(t,q,'Color',cols{im},'LineStyle',stys{im},'LineWidth',2,'DisplayName',names{im});
    fprintf('  %-12s: max=%.1f, NaN=%d, OK=%d\n',names{im},max(q),any(isnan(q)),~any(isnan(q)));
end
hold off; legend('Location','best','FontSize',12); grid on;
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Heat flux (W/m²)','FontSize',14,'FontName','Times New Roman');
title('Four Solar Heat Flux Models','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');
exportgraphics(fig1,fullfile(outDir,'Fig1_heatFlux_q_t.png'),'Resolution',600);
exportgraphics(fig1,fullfile(outDir,'Fig1_heatFlux_q_t.tif'),'Resolution',600);
close(fig1); fprintf('  Fig1 saved\n');

%% ═══════════════════════════════════════════
%%  Part 3: 二维板四类热流响应对比
%% ═══════════════════════════════════════════
fprintf('\n=== Part 3: 二维板 TIV 响应 ===\n');
pPl.Lx=1.0; pPl.Ly=0.5; pPl.h=0.005; pPl.nx=10; pPl.ny=5; pPl.BC='cantilever';
pPl.E=8e9; pPl.rho=1800; pPl.nu=0.3; pPl.alpha_T=40e-6;
pPl.k=0.6; pPl.c=1000; pPl.epsilon=0.7; pPl.zeta=0.03;
pTh.I_max=1400; pTh.sun_angle=60; pTh.T0=293;
sOpt.dt=0.05; sOpt.t_end=25; sOpt.enable_inplane=true;
sOpt.enable_radiation=true; sOpt.verbose=false;

results=cell(1,4); freqResults=cell(1,4);
for im=1:4
    hm=models{im}; fprintf('  %s...',names{im});
    pp=plate_params('Lx',pPl.Lx,'Ly',pPl.Ly,'h',pPl.h,'nx',pPl.nx,'ny',pPl.ny,'BC',pPl.BC,...
        'E',pPl.E,'rho',pPl.rho,'nu',pPl.nu,'alpha',pPl.alpha_T,'k',pPl.k,'c',pPl.c,...
        'epsilon',pPl.epsilon,'zeta',pPl.zeta,'T0',pTh.T0,'I_max',pTh.I_max,...
        'heat_mode',hm,'dt',sOpt.dt,'t_end',sOpt.t_end);
    tv=0:pp.solver.dt:pp.solver.t_end;
    pFi=pF; pFi.qMax=pTh.I_max;
    if strcmp(hm,'step'), pFi.tauRise=0.01; end
    Is=heatFluxModel(tv,hm,pFi);
    r=plate_solver_2D_robust(pp,Is,tv,sOpt);
    results{im}=r;

    % 频域能量
    sd.t=tv; sd.q_heatFlux=Is; sd.w_center=r.w_center; sd.w_corner=r.w_corner; sd.modelType=hm;
    mp.naturalFrequencies=[r.f1_FEM, r.f_modes(2:min(3,end))'];
    mp.dampingRatio=pPl.zeta;
    fr=computeFrequencyEnergy2D(sd,mp,struct('deltaF_frac',0.15,'verbose',false));
    freqResults{im}=fr;

    fprintf(' qs=%.1fmm DAF=%.3f dT=%.3fK f1=%.2fHz E_f1=%.1f%%\n',...
        r.qs_corner,r.DAF_actual,r.T_diff_max,r.f1_FEM,fr.energyRatio_response_near_fi(1));
end

% Fig 2: 位移 w_corner(t) 对比
fig2=figure('Visible','off','Position',[50 50 1000 400],'Color','w'); hold on;
for im=1:4
    plot(results{im}.t,results{im}.w_corner,'Color',cols{im},'LineStyle',stys{im},...
        'LineWidth',2,'DisplayName',sprintf('%s (DAF=%.3f)',names{im},results{im}.DAF_actual));
end
hold off; legend('Location','best','FontSize',11); grid on;
xlabel('Time (s)','FontSize',14); ylabel('Corner displacement (mm)','FontSize',14);
title('Corner Displacement Under Four Heat Flux Models','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig2,fullfile(outDir,'Fig2_w_corner_4models.png'),'Resolution',600);
exportgraphics(fig2,fullfile(outDir,'Fig2_w_corner_4models.tif'),'Resolution',600);
close(fig2);

% Fig 3: 频域能量对比 (中心挠度频谱)
fig3=figure('Visible','off','Position',[50 50 1200 450],'Color','w');
for im=1:4
    subplot(2,2,im);
    fr=freqResults{im}; r=results{im};
    f_cut=fr.f_axis(fr.f_axis<=min(5,max(fr.f_axis)*0.6));
    s_cut=fr.spectrum_wc(1:length(f_cut));
    area(f_cut,s_cut,'FaceColor',cols{im},'EdgeColor',cols{im},'FaceAlpha',0.5); hold on;
    for j=1:length(r.f_modes)
        if r.f_modes(j)<=max(f_cut)
            xline(r.f_modes(j),'r--','LineWidth',1.2);
            text(r.f_modes(j)*1.05,max(s_cut)*0.9,sprintf('f_%d',j),'FontSize',9,'Color','r');
        end
    end
    hold off; grid on;
    xlabel('Frequency (Hz)'); ylabel('Amplitude');
    title(sprintf('%s | E_f_1=%.1f%%',names{im},fr.energyRatio_response_near_fi(1)),'FontSize',12);
    set(gca,'FontSize',11,'Box','on');
end
sgtitle('Displacement Spectrum with Natural Frequencies','FontSize',15,'FontWeight','bold');
exportgraphics(fig3,fullfile(outDir,'Fig3_spectrum_4models.png'),'Resolution',600);
exportgraphics(fig3,fullfile(outDir,'Fig3_spectrum_4models.tif'),'Resolution',600);
close(fig3);

%% ═══════════════════════════════════════════
%%  Part 4: DAF-α + 频域联合分析
%% ═══════════════════════════════════════════
fprintf('\n=== Part 4: DAF-α + 频域联合 ===\n');

% 提取指标
daf_vals=cellfun(@(x)x.DAF_actual,results);
eRatio_vals=cellfun(@(x)x.energyRatio_response_near_fi(1),freqResults);
dT_vals=cellfun(@(x)x.T_diff_max,results);
tau_r_used=[0.01,8,8,8];  % Step用0.01, 其余用8s
alpha_dyn_vals=tau_r_used/(1/results{1}.f1_FEM);

fprintf('  Model       DAF     E_f1(%%%)   dT(K)   α_dyn\n');
for im=1:4
    fprintf('  %-12s %.4f  %6.2f    %.4f  %.2f\n',...
        names{im},daf_vals(im),eRatio_vals(im),dT_vals(im),alpha_dyn_vals(im));
end

% Fig 4: DAF-α + 频域联合图
fig4=figure('Visible','off','Position',[50 50 1000 420],'Color','w');
subplot(1,2,1);
for im=1:4
    semilogx(alpha_dyn_vals(im),daf_vals(im),'o','Color',cols{im},...
        'MarkerSize',14,'MarkerFaceColor',cols{im},'DisplayName',names{im}); hold on;
end
hold off; legend('Location','best','FontSize',11); grid on;
xlabel('\alpha_{dyn} = \tau_r / T_1','FontSize',14,'FontName','Times New Roman');
ylabel('DAF_{corner}','FontSize',14,'FontName','Times New Roman');
title('DAF vs \alpha_{dyn}','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');

subplot(1,2,2);
for im=1:4
    plot(eRatio_vals(im),daf_vals(im),'s','Color',cols{im},...
        'MarkerSize',14,'MarkerFaceColor',cols{im},'DisplayName',names{im}); hold on;
end
hold off; legend('Location','best','FontSize',11); grid on;
xlabel('Energy Ratio near f_1 (%)','FontSize',14,'FontName','Times New Roman');
ylabel('DAF_{corner}','FontSize',14,'FontName','Times New Roman');
title('DAF vs Energy Ratio near f_1','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig4,fullfile(outDir,'Fig4_DAF_alpha_frequency.png'),'Resolution',600);
exportgraphics(fig4,fullfile(outDir,'Fig4_DAF_alpha_frequency.tif'),'Resolution',600);
close(fig4);

%% ═══════════════════════════════════════════
%%  Part 5: 轨道适用性总结
%% ═══════════════════════════════════════════
fprintf('\n=== Part 5: 轨道适用性 ===\n');
classifyHeatFluxOrbitSuitability();

%% ═══════════════════════════════════════════
%%  Part 6: 验证总结
%% ═══════════════════════════════════════════
fprintf('\n=== Part 6: 最终验证 ===\n');
all_ok=true;
for im=1:4
    r=results{im}; fr=freqResults{im};
    ok_disp=r.max_total>0&&~isnan(r.qs_corner);
    ok_daf=r.DAF_actual>=1.0;
    ok_freq=~isnan(fr.energyRatio_response_near_fi(1));
    ok=ok_disp&&ok_daf&&ok_freq;
    all_ok=all_ok&&ok;
    fprintf('  %-12s: disp=%d DAF=%d freq=%d → %s\n',names{im},ok_disp,ok_daf,ok_freq,myok(ok));
end
fprintf('\n  综合: %s\n',myok(all_ok));

% 论文图清单
fprintf('\n=== 论文图清单 ===\n');
fprintf('  Fig1_heatFlux_q_t:         四类热流 q(t) → Methodology\n');
fprintf('  Fig2_w_corner_4models:     位移响应对比 → Results 核心\n');
fprintf('  Fig3_spectrum_4models:     位移频谱+固有频率 → Results\n');
fprintf('  Fig4_DAF_alpha_frequency:  DAF vs α_dyn + energyRatio → Discussion\n');

%% ── 保存 ──────────────────────────────────────────────────
save(fullfile('2D_TIV_optimized_results','results_data.mat'),...
    'results','freqResults','daf_vals','eRatio_vals','alpha_dyn_vals');
fprintf('\n  results_data.mat saved.\n');
fprintf('\n══════════════════════════════════════════════\n  完成!\n══════════════════════════════════════════════\n');
diary off;

function s=myok(x)
    if x, s='✅ OK'; else, s='❌ FAIL'; end
end
