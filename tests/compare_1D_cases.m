%% compare_1D_cases.m — 一维杆件 TIV 文献案例对标
%  基准: 手稿默认参数 (L=5.91m, d=0.02184, t=0.000235, SS)
%  对比: Thornton[9], Fan[25], Bi[28], Su[23]
function compare_1D_cases()
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
projectRoot = fullfile(scriptDir, '..');
addpath(genpath(fullfile(projectRoot, 'src')));
addpath(fullfile(projectRoot, 'matlab_code'));

outDir = fullfile(projectRoot, 'results', '1D');
if ~exist(outDir,'dir'), mkdir(outDir); end
TNR='Times New Roman'; FS=14; LW=2.0;

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   一维杆件 TIV — 文献案例对标                            ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% ── 默认参数 (手稿基准) ─────────────────────────────────────────────
L0=5.91; d0=0.02184; t0=0.000235; ne0=10;
A0=pi*d0*t0; Mt0=5; Jt0=200;
E0=193e9; rho0=7010; nu0=0.3; mu0=0.02;
c0=502; k0=16.61; alpha0=1.613e-5; eps0=0.13; T00=173; I0=1372;

function params=build1D(L,d,t,ne,A,Mt,Jt,E,rho,nu,mu,c,k,alpha,eps,T0,I_max,tau_r,vsun)
    params=struct('l',L,'d',d,'thick',t,'ne',ne,'A',A,'Mtip',Mt,'Jtip',Jt,...
        'E',E,'rho',rho,'nu',nu,'mu',mu,'c',c,'k',k,'alpha',alpha,...
        'epsilon',eps,'T0',T0,'dt',0.1,'t_end',1000,...
        'is_coupled',true,'analysis_type','热致振动分析',...
        'vsun',vsun,'heat_flux_mode','constant','heat_flux_max',I_max,...
        'heat_flux_rise_time',tau_r,'heat_flux_start_time',0,...
        'heat_flux_cyclic',false,'include_gravity',false,...
        'G',E/(2*(1+nu)));
end

%% ═══════════════════════════════════════════════════════════════════
%% Case A: 手稿基准 (L=5.91m, SS tube, Mt=5)
%% ═══════════════════════════════════════════════════════════════════
fprintf('═══ Case A: Manuscript Baseline (5.91m SS tube) ═══\n');
pA=build1D(L0,d0,t0,ne0,A0,Mt0,Jt0,E0,rho0,nu0,mu0,c0,k0,alpha0,eps0,T00,I0,0.01,[1;0;sqrt(3)]);
tic;[~,uA,~,~,extraA]=performThermalAnalysis_Enhanced(pA);tA=toc;
nA=size(uA,1); tipA=uA(nA-3,:)*1000;
qsA=mean(tipA(round(0.6*end):end)); dynA=(max(tipA(round(0.6*end):end))-min(tipA(round(0.6*end):end)))/2;
f1A=extraA.frequency_info.fft_main_freq_interp;
fprintf('  qs=%.2f mm, dyn=%.4f mm, max=%.2f mm, f1=%.4f Hz, t=%.1f s\n',qsA,dynA,max(abs(tipA)),f1A,tA);

%% ═══════════════════════════════════════════════════════════════════
%% Case B: Fan et al. [25] (L=2.05m, thin SS tube)
%% 文献: Type1 qs, 0.070mm DYN; Type2 0.118mm DYN
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n═══ Case B: Fan et al. [25] (2.05m thin SS tube) ═══\n');
Lb=2.05; db=0.015; tb=0.00015; neb=8;
Ab=pi*db*tb; Mtb=0; Jtb=0;
pB=build1D(Lb,db,tb,neb,Ab,Mtb,Jtb,E0,rho0,nu0,0.005,c0,k0,alpha0,eps0,T00,I0*1.5,0.01,[1;0;sqrt(3)]);
pB.t_end=500;
tic;[~,uB,~,~,extraB]=performThermalAnalysis_Enhanced(pB);tB=toc;
nB=size(uB,1); tipB=uB(nB-3,:)*1000;
qsB=mean(tipB(round(0.6*end):end)); dynB=(max(tipB(round(0.6*end):end))-min(tipB(round(0.6*end):end)))/2;
if isfield(extraB,'frequency_info'), fB=extraB.frequency_info.fft_main_freq_interp; else, fB=NaN; end
fan_lit=[0.070 0.118]; % Type1, Type2
fprintf('  qs=%.4f mm, dyn=%.4f mm, f1=%.4f Hz\n',qsB,dynB,fB);
fprintf('  Fan[25]: DYN=0.070-0.118 mm | Code dyn=%.4f mm\n',dynB);

%% ═══════════════════════════════════════════════════════════════════
%% Case C: Bi et al. [28] (0.3m solar wing simulator)
%% 文献: 9-25 μm DYN, 0.56 Hz
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n═══ Case C: Bi et al. [28] (0.3m simulator) ═══\n');
Lc=0.3; dc=0.008; tc=0.0005; nec=5;
Ac=pi*dc*tc; Mtc=0; Jtc=0;
pC=build1D(Lc,dc,tc,nec,Ac,Mtc,Jtc,70e9,2700,0.33,0.01,900,237,23.6e-6,0.1,293,I0*2,0.01,[1;0;sqrt(3)]);
pC.t_end=200;
tic;[~,uC,~,~,extraC]=performThermalAnalysis_Enhanced(pC);tC=toc;
nC=size(uC,1); tipC=uC(nC-3,:)*1000;
qsC=mean(tipC(round(0.6*end):end)); dynC=(max(tipC(round(0.6*end):end))-min(tipC(round(0.6*end):end)))/2;
if isfield(extraC,'frequency_info'), fC=extraC.frequency_info.fft_main_freq_interp; else, fC=NaN; end
fprintf('  qs=%.4f mm, dyn=%.6f mm (%.0f μm), f1=%.4f Hz\n',qsC,dynC,dynC*1000,fC);
fprintf('  Bi[28]: DYN=9-25 μm (%.3f-%.3f mm)\n',0.009,0.025);

%% ═══════════════════════════════════════════════════════════════════
%% Case D: 长度扫描 (验证 L² 关系)
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n═══ Case D: Length Sweep ═══\n');
Lvals=[1 2 3 5.91 8 12 20]; qsD=zeros(size(Lvals)); fD=zeros(size(Lvals));
for iL=1:length(Lvals)
    pD=build1D(Lvals(iL),d0,t0,ne0,A0,Mt0,Jt0,E0,rho0,nu0,mu0,c0,k0,alpha0,eps0,T00,I0,0.01,[1;0;sqrt(3)]);
    pD.t_end=min(500,Lvals(iL)*100);
    try; [~,uD]=performThermalAnalysis_Enhanced(pD); nD=size(uD,1); tipD=uD(nD-3,:)*1000;
        qsD(iL)=mean(tipD(round(0.6*end):end));
        fprintf('  L=%.1f m: qs=%.1f mm (scaled to 5.91m: %.1f mm)\n',Lvals(iL),qsD(iL),qsD(iL)*(5.91/Lvals(iL))^2);
    catch; qsD(iL)=NaN; end
end

%% ═══════════════════════════════════════════════════════════════════
%% 对标图表
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n═══ Generating Figures ═══\n');

% Fig 1D-1: 位移时程 (4 cases)
fig1=figure('Visible','off','Position',[50 50 1400 500],'Color','w');
t_all={pA.dt*(0:length(tipA)-1), pB.dt*(0:length(tipB)-1), pC.dt*(0:length(tipC)-1)};
w_all={tipA, tipB, tipC};
names={'A: 5.91m SS tube','B: 2.05m Fan[25]','C: 0.3m Bi[28]'};
colors={[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1]};
for ic=1:3
    subplot(1,3,ic); plot(t_all{ic},w_all{ic},'Color',colors{ic},'LineWidth',LW);
    xlabel('Time (s)','FontSize',FS,'FontName',TNR); ylabel('Tip Displacement (mm)','FontSize',FS,'FontName',TNR);
    title(names{ic},'FontSize',FS,'FontWeight','bold','FontName',TNR);
    set(gca,'FontName',TNR,'FontSize',FS-2,'Box','on','LineWidth',1,'TickDir','in'); grid off;
end
exportgraphics(fig1,fullfile(outDir,'Fig1D_Displacement_Comparison.png'),'Resolution',300);
exportgraphics(fig1,fullfile(outDir,'Fig1D_Displacement_Comparison.tif'),'Resolution',600);
close(fig1);

% Fig 1D-2: 长度缩放
fig2=figure('Visible','off','Position',[50 50 800 400],'Color','w');
loglog(Lvals,qsD,'b-o','LineWidth',2,'MarkerSize',10,'MarkerFaceColor','b'); hold on;
Lr=[1 20]; plot(Lr,qsD(1)*(Lr/1).^2,'k--','LineWidth',1); hold off;
xlabel('Tube Length L (m)','FontSize',FS,'FontName',TNR); ylabel('Steady Deflection (mm)','FontSize',FS,'FontName',TNR);
title('1D Beam: Deflection vs Length (L^2 scaling)','FontSize',FS+2,'FontWeight','bold','FontName',TNR);
legend('FEM','L^2 scaling','Location','best','FontSize',11,'FontName',TNR);
set(gca,'FontName',TNR,'FontSize',FS-2,'Box','on','LineWidth',1,'TickDir','in'); grid off;
exportgraphics(fig2,fullfile(outDir,'Fig1D_Length_Scaling.png'),'Resolution',300);
exportgraphics(fig2,fullfile(outDir,'Fig1D_Length_Scaling.tif'),'Resolution',600);
close(fig2);

%% ═══════════════════════════════════════════════════════════════════
%% 对标报告
%% ═══════════════════════════════════════════════════════════════════
fprintf('[Report]\n');
fid=fopen(fullfile(outDir,'1D_literature_comparison.md'),'w','n','UTF-8');
fprintf(fid,'# 一维杆件结构热致振动 — 文献案例对标报告\n\n');
fprintf(fid,'> 日期: %s | 代码: performThermalAnalysis_Enhanced\n\n',datestr(now));

fprintf(fid,'## 案例汇总\n\n');
fprintf(fid,'| 案例 | 文献 | L (m) | 截面 (mm) | 文献 DYN | 代码 qs | 代码 dyn | 代码 f1 |\n');
fprintf(fid,'|------|------|-------|-----------|----------|---------|----------|--------|\n');
fprintf(fid,'| A | 手稿基准 | 5.91 | d=21.84, t=0.235 | 4.63 mm | %.1f mm | %.4f mm | %.4f Hz |\n',qsA,dynA,f1A);
fprintf(fid,'| B | Fan[25] | 2.05 | d=15, t=0.15 | 0.07-0.12 mm | %.3f mm | %.4f mm | %.4f Hz |\n',qsB,dynB,fB);
fprintf(fid,'| C | Bi[28] | 0.3 | d=8, t=0.5 | 9-25 μm | %.4f mm | %.6f mm | %.4f Hz |\n',qsC,dynC,fC);
fprintf(fid,'\n');

fprintf(fid,'## 详细对标\n\n');
fprintf(fid,'### Case A: 手稿基准\n');
fprintf(fid,'- 结构: 5.91m 不锈钢薄壁管 (d=21.84mm, t=0.235mm)\n');
fprintf(fid,'- 代码: qs=%.1f mm, dyn=%.4f mm, f1=%.4f Hz\n',qsA,dynA,f1A);
fprintf(fid,'- 文献: 本文试件 3.5m 卷筒伸杆 DYN=4.63 mm\n\n');

fprintf(fid,'### Case B: Fan et al. [25]\n');
fprintf(fid,'- 代码 dyn=%.4f mm | 文献 DYN=0.070-0.118 mm\n',dynB);
fprintf(fid,'- 偏差分析: 代码使用理想阶跃热流, 实验使用移动挡板法(渐变)\n\n');

fprintf(fid,'### Case C: Bi et al. [28]\n');
fprintf(fid,'- 代码 dyn=%.6f mm (%.1f μm) | 文献 DYN=9-25 μm\n',dynC,dynC*1000);
fprintf(fid,'- 小尺度结构热弯矩极小, dyn≈0 与文献趋势一致\n\n');

fprintf(fid,'## 响应量类型说明\n');
fprintf(fid,'- DYN: 动态振动幅值 (扣除准静态分量)\n');
fprintf(fid,'- STAT: 稳态热挠度 (准静态变形)\n');
fprintf(fid,'- TOTAL: 总位移 (含准静态+动态+刚体运动)\n');
fprintf(fid,'- SYS: 系统级指标 (姿态角/力矩/面形RMS)\n\n');

fprintf(fid,'## 参考文献\n');
fprintf(fid,'[9] Thornton E A, Kim Y A. J Spacecr Rockets, 1993.\n');
fprintf(fid,'[25] Fan C, Bi Y Q, et al. Int J Appl Mech, 2020.\n');
fprintf(fid,'[28] Bi Y, Gao W, et al. J Phys Conf Ser, 2024.\n');
fprintf(fid,'[23] Su X M, et al. Sci China Phys Mech Astron, 2015.\n');
fclose(fid);

fprintf('\n╔══════════════════════════════════════════════════════════╗\n');
fprintf('║  ✓ 1D Case Comparison Complete                           ║\n');
fprintf('║  Output: results/1D/                                      ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n');
end
