%% run_2D_TIV_optimized_demo.m — 二维结构热致振动代码优化演示
%  基于文献: Boley(1956), Pandey(2017), Hamza-Cherif(2012), Bicer(2022)
%  方法: 传统梁网格FEM + 瞬态温度场 + Newmark-β + Boley诊断
%  不含ANCF方法
%
%  运行: cd('D:\CC——matlab\TIV_manuscript_Code'); run('run_2D_TIV_optimized_demo.m')

clear; clc;
addpath(genpath('src')); addpath(genpath('matlab_code'));
addpath('2D_plate_improvement_results');

outDir = '2D_TIV_optimized_results/figures';
if ~exist(outDir,'dir'), mkdir(outDir); end
diary(fullfile('2D_TIV_optimized_results','run_log.txt'));
fprintf('══════════════════════════════════════════════════\n');
fprintf('  二维结构热致振动代码优化演示\n');
fprintf('  日期: %s\n', datestr(now));
fprintf('  方法: 梁网格FEM + 瞬态温度场 + Newmark-β\n');
fprintf('  不含ANCF\n');
fprintf('══════════════════════════════════════════════════\n\n');

%% ═══════════════════════════════════════════════════════════
%%  案例1: GFRP板 (低导热→可观温差→显著热变形) —— 主展示案例
%% ═══════════════════════════════════════════════════════════
fprintf('=== Case 1: GFRP板 (h=5mm, k=0.6W/mK) ===\n');
pp = plate_params('Lx',1.0,'Ly',0.5,'h',0.005,'nx',14,'ny',7,'BC','cantilever',...
    'E',8e9,'rho',1800,'nu',0.3,'alpha',40e-6,'k',0.6,'c',1000,...
    'epsilon',0.7,'zeta',0.03,'T0',293,'I_max',1400,'heat_mode','step',...
    'dt',0.05,'t_end',25);

tv = 0:pp.solver.dt:pp.solver.t_end;
[Is, sun] = plate_heat_flux(tv, pp, 60);

fprintf('  板: %.2f×%.2f m, h=%.1f mm, DOF=%d\n', pp.geom.Lx, pp.geom.Ly, pp.geom.h*1000, pp.geom.nDOF);
fprintf('  I_eff=%.0f W/m² (I_max=%.0f, θ=%.0f°)\n', Is(end), pp.thermal.I_max, sun.theta_deg);

R = plate_solver_2D_robust(pp, Is, tv);

fprintf('\n=== 关键结果 ===\n');
fprintf('  qs=%.2f mm | dyn=%.2f mm | max=%.2f mm\n', R.qs_corner, R.dyn_amp, R.max_total);
fprintf('  f1_FEM=%.3f Hz | τ_th=%.4f s | B=%.2f\n', R.f1_FEM, R.tau_th, R.Boley_B);
fprintf('  T_max=%.2f K | ΔT_max=%.4f K\n', R.T_max, R.T_diff_max);
fprintf('  DAF_est=%.4f | DAF_act=%.4f | [%s]\n', R.DAF_est, R.DAF_actual, R.boley_level);

%% ═══════════════════════════════════════════════════════════
%%  生成全部8张结果图
%% ═══════════════════════════════════════════════════════════
g = R.pp.geom; nX = g.nx+1; nY = g.ny+1;
X2 = R.X_mat; Y2 = R.Y_mat;
nc = R.pp.mesh.nodeCoords;

ixC=round(g.nx/2)+1; iyC=round(g.ny/2)+1; nidC=(iyC-1)*(g.nx+1)+ixC;
ixK=g.nx+1; iyK=g.ny+1; nidK=(iyK-1)*(g.nx+1)+ixK;
ixM=g.nx+1; iyM=round(g.ny/2)+1; nidM=(iyM-1)*(g.nx+1)+ixM;

fprintf('\n=== 生成图片 ===\n');

%% Fig01: 二维结构网格图
fprintf('  Fig01: 网格图...\n');
fig1=figure('Visible','off','Position',[50 50 900 600],'Color','w'); hold on;
ec=R.pp.mesh.elemConn;
for ie=1:size(ec,1)
    xy=nc(ec(ie,:),:);
    patch(xy(:,1),xy(:,2),'w','FaceColor',[0.85 0.92 1],'EdgeColor',[0.2 0.2 0.6],'LineWidth',0.7);
end
bn=find(nc(:,2)<1e-6);
plot(nc(bn,1),nc(bn,2),'rs','MarkerSize',8,'MarkerFaceColor','r');
plot(nc(nidC,1),nc(nidC,2),'go','MarkerSize',10,'MarkerFaceColor','g');
text(nc(nidC,1)+0.03,nc(nidC,2)+0.03,'Center','FontSize',11);
plot(nc(nidK,1),nc(nidK,2),'mo','MarkerSize',10,'MarkerFaceColor','m');
text(nc(nidK,1)+0.03,nc(nidK,2)+0.03,'Corner','FontSize',11);
plot(nc(nidM,1),nc(nidM,2),'co','MarkerSize',10,'MarkerFaceColor','c');
text(nc(nidM,1)+0.03,nc(nidM,2)+0.03,'MidEdge','FontSize',11);
hold off; axis equal; grid on;
xlabel('x (m)','FontSize',14,'FontName','Times New Roman');
ylabel('y (m)','FontSize',14,'FontName','Times New Roman');
title(sprintf('2D Plate Mesh: %.2f×%.2f m, h=%.1f mm, %d×%d, DOF=%d, BC: %s',...
    g.Lx,g.Ly,g.h*1000,g.nx,g.ny,g.nDOF,R.pp.bc.type),...
    'FontSize',15,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');
exportgraphics(fig1,fullfile(outDir,'Fig01_2D_Mesh.png'),'Resolution',600); close(fig1);

%% Fig02: 时变热流输入曲线
fprintf('  Fig02: 热流...\n');
fig2=figure('Visible','off','Position',[50 50 1100 400],'Color','w');
subplot(1,2,1);
plot(R.t,R.I_sun,'r-','LineWidth',2); grid on;
xlabel('Time (s)','FontSize',14); ylabel('Heat Flux (W/m^2)','FontSize',14);
title('Solar Heat Flux Input (Step)','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
subplot(1,2,2);
yyaxis left; plot(R.t,R.I_sun,'r-','LineWidth',1.5); ylabel('Heat Flux (W/m^2)');
yyaxis right; plot(R.t,max(R.T_diff,[],1),'b-','LineWidth',1.5); ylabel('Max ΔT_{through} (K)');
xlabel('Time (s)','FontSize',14);
title('Heat Flux vs Through-Thickness ΔT','FontSize',15,'FontWeight','bold');
legend({'I_{eff}','ΔT_{max}'},'Location','best','FontSize',11); grid on;
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig2,fullfile(outDir,'Fig02_Heat_Flux_Time_History.png'),'Resolution',600); close(fig2);

%% Fig03: 二维温度场云图
fprintf('  Fig03: 温度场...\n');
fig3=figure('Visible','off','Position',[50 50 1200 450],'Color','w');
subplot(1,2,1);
surf(X2,Y2,reshape(R.T_field(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(gca,'hot'); cb=colorbar; cb.Label.String='T_{avg} (K)'; cb.Label.FontSize=14;
view(135,25); xlabel('x (m)'); ylabel('y (m)'); zlabel('T (K)');
title(sprintf('Avg Temperature at t=%.0f s (T_{avg}=%.2fK)',R.t(end),R.T_max),...
    'FontSize',15,'FontWeight','bold'); set(gca,'FontSize',13);
subplot(1,2,2);
surf(X2,Y2,reshape(R.T_diff(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(gca,'jet'); cb=colorbar; cb.Label.String='ΔT_{through} (K)'; cb.Label.FontSize=14;
view(135,25); xlabel('x (m)'); ylabel('y (m)'); zlabel('ΔT (K)');
title(sprintf('Through-Thickness ΔT at t=%.0f s (max=%.4fK)',R.t(end),R.T_diff_max),...
    'FontSize',15,'FontWeight','bold'); set(gca,'FontSize',13);
exportgraphics(fig3,fullfile(outDir,'Fig03_Temperature_Field.png'),'Resolution',600); close(fig3);

%% Fig04: 关键点温度响应
fprintf('  Fig04: 关键点温度...\n');
fig4=figure('Visible','off','Position',[50 50 1000 400],'Color','w');
subplot(1,2,1); hold on;
plot(R.t,R.T_field(nidC,:),'b-','LineWidth',2,'DisplayName','Center');
plot(R.t,R.T_field(nidK,:),'r--','LineWidth',2,'DisplayName','Corner');
plot(R.t,R.T_field(nidM,:),'g-.','LineWidth',1.5,'DisplayName','MidEdge');
plot(R.t,max(R.T_field,[],1),'k:','LineWidth',1.5,'DisplayName','Max');
hold off; legend('Location','best','FontSize',11); grid on;
xlabel('Time (s)'); ylabel('Temperature (K)');
title('Key Point Temperature History','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
subplot(1,2,2); hold on;
plot(R.t,R.T_diff(nidC,:),'b-','LineWidth',2,'DisplayName','Center ΔT');
plot(R.t,R.T_diff(nidK,:),'r--','LineWidth',2,'DisplayName','Corner ΔT');
hold off; legend('Location','best','FontSize',11); grid on;
xlabel('Time (s)'); ylabel('ΔT_{through} (K)');
title('Key Point Through-Thickness ΔT','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig4,fullfile(outDir,'Fig04_Key_Point_Temperature_Response.png'),'Resolution',600); close(fig4);

%% Fig05: 二维位移场云图
fprintf('  Fig05: 位移场...\n');
fig5=figure('Visible','off','Position',[50 50 1200 450],'Color','w');
We=reshape(R.W_field(:,end)*1000,nX,nY)';
subplot(1,2,1);
surf(X2,Y2,We,'FaceColor','interp','EdgeColor','none');
colormap(gca,'jet'); cb=colorbar; cb.Label.String='w (mm)'; cb.Label.FontSize=14;
view(135,25); xlabel('x (m)'); ylabel('y (m)'); zlabel('w (mm)');
title(sprintf('Displacement at t=%.0f s\nqs=%.1f | dyn=%.1f | max=%.1f mm',...
    R.t(end),R.qs_corner,R.dyn_amp,R.max_total),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13);
subplot(1,2,2);
contourf(X2,Y2,We,20,'LineColor','none');
colormap(gca,'jet'); cb=colorbar; cb.Label.String='w (mm)'; cb.Label.FontSize=14;
axis equal; xlabel('x (m)'); ylabel('y (m)');
title(sprintf('Displacement Contour at t=%.0f s',R.t(end)),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig5,fullfile(outDir,'Fig05_Displacement_Field.png'),'Resolution',600); close(fig5);

%% Fig06: 关键点位移响应
fprintf('  Fig06: 关键点位移...\n');
fig6=figure('Visible','off','Position',[50 50 1000 400],'Color','w');
subplot(1,2,1); hold on;
plot(R.t,R.w_corner,'b-','LineWidth',2,'DisplayName','Corner');
plot(R.t,R.w_center,'r--','LineWidth',1.5,'DisplayName','Center');
plot(R.t,R.w_mid,'g-.','LineWidth',1.5,'DisplayName','MidEdge');
plot(R.t,R.w_max,'k-','LineWidth',1,'DisplayName','Max|w|');
hold off; legend('Location','best','FontSize',11); grid on;
xlabel('Time (s)'); ylabel('Displacement (mm)');
title('Key Point Displacement History','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
subplot(1,2,2); hold on;
wK=R.w_corner; nS=length(R.t); ss=max(1,round(nS*0.4)):nS; qsV=mean(wK(ss));
plot(R.t,wK,'b-','LineWidth',1.5,'DisplayName','Total w(t)');
yline(qsV,'r--','LineWidth',1.5,'DisplayName',sprintf('qs=%.2f mm',qsV));
plot(R.t,wK-qsV,'g-','LineWidth',1,'DisplayName','Dynamic');
hold off; legend('Location','best','FontSize',11); grid on;
xlabel('Time (s)'); ylabel('Displacement (mm)');
title(sprintf('Total / Quasi-static / Dynamic (DAF=%.4f)',R.DAF_actual),...
    'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig6,fullfile(outDir,'Fig06_Key_Point_Displacement_Response.png'),'Resolution',600); close(fig6);

%% Fig07: 动态振动分量
fprintf('  Fig07: 动态振动...\n');
fig7=figure('Visible','off','Position',[50 50 1000 400],'Color','w');
subplot(1,2,1);
dynC=R.w_corner-R.qs_corner;
plot(R.t,dynC,'b-','LineWidth',1.5); hold on;
yline(R.dyn_amp,'b:','LineWidth',1); yline(-R.dyn_amp,'b:','LineWidth',1); hold off;
legend({'Corner Dynamic','±dyn_{amp}'},'Location','best','FontSize',11); grid on;
xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)');
title(sprintf('Dynamic Vibration Component | dyn_{amp}=%.2f mm',R.dyn_amp),...
    'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
subplot(1,2,2);
plot(R.t,R.w_max,'k-','LineWidth',2); grid on;
xlabel('Time (s)'); ylabel('Max|w| (mm)');
title(sprintf('Displacement Envelope\nqs=%.1f, dyn=%.1f, max=%.1f mm',...
    R.qs_corner,R.dyn_amp,R.max_total),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig7,fullfile(outDir,'Fig07_Dynamic_Vibration_Component.png'),'Resolution',600); close(fig7);

%% Fig08: FFT频谱 + Boley诊断
fprintf('  Fig08: FFT+Boley...\n');
fig8=figure('Visible','off','Position',[50 50 1200 450],'Color','w');
subplot(1,2,1);
if ~isnan(R.f_main)
    fr=R.f_fft(R.f_fft<=min(5,max(R.f_fft)*0.8)); Pr=R.P1(1:length(fr));
    area(fr,Pr,'FaceColor',[0.7 0.85 1],'EdgeColor','b'); hold on;
    [~,pk]=max(Pr(2:end));
    plot(fr(pk+1),Pr(pk+1),'ro','MarkerSize',10,'MarkerFaceColor','r');
    text(fr(pk+1)*1.3,Pr(pk+1)*1.1,sprintf('f=%.3f Hz',R.f_main),'FontSize',12); hold off;
else
    text(0.5,0.5,'No significant peak (quasi-static)','FontSize',14,'HorizontalAlignment','center');
end
xlabel('Frequency (Hz)'); ylabel('Amplitude');
title('FFT Spectrum (Corner Point)','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on'); grid on;

subplot(1,2,2); axis off; hold on;
diag={...
    '══ Boley Parameter Diagnosis ══';'';
    sprintf('  τ_{th} = ρc(h/2)²/k = %.4f s',R.tau_th);'';
    sprintf('  f₁ (FEM) = %.4f Hz',R.f1_FEM);'';
    sprintf('  B = τ_{th}·2πf₁ = %.4f',R.Boley_B);'';
    sprintf('  DAF_{max}^{theory} = 1+1/√(1+B²) = %.4f',R.DAF_est);'';
    sprintf('  DAF_{actual} = w_{max}/|qs| = %.4f',R.DAF_actual);'';
    sprintf('  TIV Severity: %s',R.boley_level);'';
    '────────────────────────────────';'';
    '  Theory: Boley (1956)';...
    '  B<1: TIV significant';...
    '  B≥10: Quasi-static dominant';...
    sprintf('  Time: %.2f s',R.elapsed)};
for i=1:length(diag)
    text(0.05,0.95-(i-1)*0.045,diag{i},'FontSize',12,'FontName','Courier New','VerticalAlignment','top');
end
hold off;
title('Boley Parameter Diagnosis','FontSize',15,'FontWeight','bold');
exportgraphics(fig8,fullfile(outDir,'Fig08_FFT_Response.png'),'Resolution',600); close(fig8);

%% ═══════════════════════════════════════════════════════════
%%  数据导出
%% ═══════════════════════════════════════════════════════════
fprintf('\n=== 数据导出 ===\n');
Tcsv=table(R.t',R.I_sun',R.w_corner',R.w_center',R.w_mid',R.w_max',...
    R.T_field(nidC,:)',R.T_field(nidK,:)',max(R.T_diff,[],1)',...
    'VariableNames',{'t_s','I_Wm2','w_corner_mm','w_center_mm','w_mid_mm','w_max_mm',...
    'T_center_K','T_corner_K','dT_max_K'});
writetable(Tcsv,fullfile('2D_TIV_optimized_results','time_series.csv'));
save(fullfile('2D_TIV_optimized_results','results_data.mat'),'R','pp');
fprintf('  time_series.csv + results_data.mat saved\n');

fprintf('\n══════════════════════════════════════════════════\n');
fprintf('  完成! 图片: %s\n', fullfile(pwd,outDir));
fprintf('══════════════════════════════════════════════════\n');
diary off;
