%% run_2D_plate_improved_demo.m — 传统二维板热致振动代码演示脚本
%  阶段1: 完善传统二维板单元热-结构耦合代码
%  方法: 梁网格FEM + 瞬态温度场 + Newmark-β + Boley诊断
%  不包含ANCF方法
%
%  运行方式:
%    cd('D:\CC——matlab\TIV_manuscript_Code')
%    run('run_2D_plate_improved_demo.m')

clear; clc;
addpath(genpath('src')); addpath(genpath('matlab_code'));
addpath('2D_plate_improvement_results');

outDir='2D_plate_improvement_results/figures';
if ~exist(outDir,'dir'), mkdir(outDir); end
diary('2D_plate_improvement_results/run_log.txt');
fprintf('=== 传统二维板热致振动代码改进演示 ===\n');
fprintf('日期: %s\n\n', datestr(now));

%% ═══════════════════════════════════════════════════════════
%%  案例定义 (3个对比案例)
%% ═══════════════════════════════════════════════════════════
fprintf('\n========== 构建案例 ==========\n');

% Case A: 类GFRP板 (低导热→可观温差→显著热变形)
fprintf('Case A: 类GFRP板 (低导热, 可观热效应)\n');
ppA = plate_params('Lx',1.0,'Ly',0.5,'h',0.005,'nx',12,'ny',6,'BC','cantilever',...
    'E',8e9,'rho',1800,'nu',0.3,'alpha',40e-6,'k',0.6,'c',1000,...
    'epsilon',0.7,'zeta',0.03,'T0',293,'I_max',1400,'heat_mode','step','dt',0.05,'t_end',25);

% Case B: 铝合金薄板 (实际航天材料, 高导热)
fprintf('Case B: 铝合金薄板 (高导热, 小热变形)\n');
ppB = plate_params('Lx',0.5,'Ly',0.3,'h',0.002,'nx',10,'ny',5,'BC','cantilever',...
    'E',70e9,'rho',2700,'nu',0.33,'alpha',23.6e-6,'k',237,'c',900,...
    'epsilon',0.15,'zeta',0.02,'T0',293,'I_max',1400,'heat_mode','step','dt',0.02,'t_end',15);

% Case C: 类聚合物厚板 (斜坡热流模拟半影区)
fprintf('Case C: 类聚合物厚板 (斜坡热流, 半影区模拟)\n');
ppC = plate_params('Lx',0.8,'Ly',0.4,'h',0.006,'nx',10,'ny',5,'BC','cantilever',...
    'E',4e9,'rho',1500,'nu',0.35,'alpha',55e-6,'k',0.4,'c',1100,...
    'epsilon',0.8,'zeta',0.04,'T0',293,'I_max',1400,'heat_mode','ramp (linear)','dt',0.05,'t_end',30);
ppC.thermal.tau_r = 8;

%% ═══════════════════════════════════════════════════════════
%%  求解
%% ═══════════════════════════════════════════════════════════
fprintf('\n========== 求解 ==========\n');

fprintf('\n--- Case A: GFRP ---\n');
tvA = 0:ppA.solver.dt:ppA.solver.t_end;
[IsA,~] = plate_heat_flux(tvA, ppA, 60);
rA = plate_solver_2D_robust(ppA, IsA, tvA);

fprintf('\n--- Case B: Aluminum ---\n');
tvB = 0:ppB.solver.dt:ppB.solver.t_end;
[IsB,~] = plate_heat_flux(tvB, ppB, 60);
rB = plate_solver_2D_robust(ppB, IsB, tvB);

fprintf('\n--- Case C: Polymer Ramp ---\n');
tvC = 0:ppC.solver.dt:ppC.solver.t_end;
[IsC,~] = plate_heat_flux(tvC, ppC, 60);
rC = plate_solver_2D_robust(ppC, IsC, tvC);

%% ═══════════════════════════════════════════════════════════
%%  结果汇总
%% ═══════════════════════════════════════════════════════════
fprintf('\n========== 结果汇总 ==========\n');
fprintf('%-20s %12s %12s %12s\n','指标','Case A(GFRP)','Case B(Al)','Case C(Poly)');
fprintf('%-20s %12.4f %12.4f %12.4f\n','qs (mm)',rA.qs_corner,rB.qs_corner,rC.qs_corner);
fprintf('%-20s %12.4f %12.4f %12.4f\n','dyn (mm)',rA.dyn_amp,rB.dyn_amp,rC.dyn_amp);
fprintf('%-20s %12.4f %12.4f %12.4f\n','max (mm)',rA.max_total,rB.max_total,rC.max_total);
fprintf('%-20s %12.4f %12.4f %12.4f\n','f1 (Hz)',rA.f1_FEM,rB.f1_FEM,rC.f1_FEM);
fprintf('%-20s %12.4f %12.4f %12.4f\n','T_diff_max (K)',rA.T_diff_max,rB.T_diff_max,rC.T_diff_max);
fprintf('%-20s %12.2f %12.2f %12.2f\n','T_max (K)',rA.T_max,rB.T_max,rC.T_max);
fprintf('%-20s %12.2f %12.2f %12.2f\n','Boley B',rA.Boley_B,rB.Boley_B,rC.Boley_B);
fprintf('%-20s %12s %12s %12s\n','TIV判定',rA.boley_level,rB.boley_level,rC.boley_level);
fprintf('%-20s %12.2f %12.2f %12.2f\n','耗时 (s)',rA.elapsed,rB.elapsed,rC.elapsed);

%% ═══════════════════════════════════════════════════════════
%%  生成图片 (使用 Case A: 效果最显著)
%% ═══════════════════════════════════════════════════════════
R = rA;  % 使用GFRP案例
g = R.pp.geom;  nX = g.nx+1;  nY = g.ny+1;
X2 = R.X_mat;  Y2 = R.Y_mat;

ixC=round(g.nx/2)+1; iyC=round(g.ny/2)+1; nidC=(iyC-1)*(g.nx+1)+ixC;
ixK=g.nx+1; iyK=g.ny+1; nidK=(iyK-1)*(g.nx+1)+ixK;
ixM=g.nx+1; iyM=round(g.ny/2)+1; nidM=(iyM-1)*(g.nx+1)+ixM;

fprintf('\n========== 生成图片 ==========\n');

%% Fig01: 二维板网格图
fprintf('Fig01: 网格图...\n');
fig1=figure('Visible','off','Position',[50 50 900 600],'Color','w');
hold on;
elemConn=R.pp.mesh.elemConn; nodeCoords=R.pp.mesh.nodeCoords;
nElem=size(elemConn,1);
for ie=1:nElem
    xy=nodeCoords(elemConn(ie,:),:);
    patch(xy(:,1),xy(:,2),'w','FaceColor',[0.85 0.92 1],'EdgeColor',[0.2 0.2 0.6],'LineWidth',0.7);
end
bc_nodes=find(nodeCoords(:,2)<1e-6);
plot(nodeCoords(bc_nodes,1),nodeCoords(bc_nodes,2),'rs','MarkerSize',8,'MarkerFaceColor','r');
plot(nodeCoords(nidC,1),nodeCoords(nidC,2),'go','MarkerSize',10,'MarkerFaceColor','g');
plot(nodeCoords(nidK,1),nodeCoords(nidK,2),'mo','MarkerSize',10,'MarkerFaceColor','m');
plot(nodeCoords(nidM,1),nodeCoords(nidM,2),'co','MarkerSize',10,'MarkerFaceColor','c');
text(nodeCoords(nidC,1)+0.03,nodeCoords(nidC,2)+0.03,'Center','FontSize',11);
text(nodeCoords(nidK,1)+0.03,nodeCoords(nidK,2)+0.03,'Corner','FontSize',11);
text(nodeCoords(nidM,1)+0.03,nodeCoords(nidM,2)+0.03,'MidEdge','FontSize',11);
hold off; axis equal; grid on;
xlabel('x (m)','FontSize',14,'FontName','Times New Roman');
ylabel('y (m)','FontSize',14,'FontName','Times New Roman');
title(sprintf('2D Plate Mesh: %.2f×%.2f m, h=%.1f mm, %d×%d Elements\nBC: %s, DOF=%d',...
    g.Lx,g.Ly,g.h*1000,g.nx,g.ny,R.pp.bc.type,g.nDOF),...
    'FontSize',15,'FontWeight','bold','FontName','Times New Roman');
legend({'Elements','Fixed(y=0)','Center','Corner','MidEdge'},'Location','ne','FontSize',10);
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');
exportgraphics(fig1,fullfile(outDir,'Fig01_2D_Plate_Mesh.png'),'Resolution',600);
close(fig1);

%% Fig02: 热流输入时程
fprintf('Fig02: 热流时程...\n');
fig2=figure('Visible','off','Position',[50 50 1100 400],'Color','w');
subplot(1,2,1);
plot(R.t,R.I_sun,'r-','LineWidth',2);
xlabel('Time (s)','FontSize',14); ylabel('Heat Flux (W/m^2)','FontSize',14);
title('Solar Heat Flux Input (Step)','FontSize',15,'FontWeight','bold'); grid on;
set(gca,'FontSize',13,'Box','on');
subplot(1,2,2);
yyaxis left; plot(R.t,R.I_sun,'r-','LineWidth',1.5); ylabel('Heat Flux (W/m^2)');
yyaxis right; plot(R.t,max(R.T_diff,[],1),'b-','LineWidth',1.5); ylabel('Max ΔT_{through} (K)');
xlabel('Time (s)','FontSize',14);
title('Heat Flux vs Through-Thickness ΔT','FontSize',15,'FontWeight','bold');
legend({'I_{eff}','ΔT_{max}'},'Location','best','FontSize',11); grid on;
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig2,fullfile(outDir,'Fig02_Heat_Flux_Time_History.png'),'Resolution',600);
close(fig2);

%% Fig03: 温度场云图
fprintf('Fig03: 温度场云图...\n');
fig3=figure('Visible','off','Position',[50 50 1200 450],'Color','w');
subplot(1,2,1);
surf(X2,Y2,reshape(R.T_field(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(gca,'hot'); cb=colorbar; cb.Label.String='T_{avg} (K)'; cb.Label.FontSize=14;
view(135,25); xlabel('x (m)'); ylabel('y (m)'); zlabel('T (K)');
title(sprintf('Average Temperature at t=%.0f s',R.t(end)),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13);
subplot(1,2,2);
surf(X2,Y2,reshape(R.T_diff(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(gca,'jet'); cb=colorbar; cb.Label.String='ΔT_{through} (K)'; cb.Label.FontSize=14;
view(135,25); xlabel('x (m)'); ylabel('y (m)'); zlabel('ΔT (K)');
title(sprintf('Through-Thickness ΔT at t=%.0f s',R.t(end)),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13);
exportgraphics(fig3,fullfile(outDir,'Fig03_Temperature_Field.png'),'Resolution',600);
close(fig3);

%% Fig04: 关键点温度响应
fprintf('Fig04: 关键点温度...\n');
fig4=figure('Visible','off','Position',[50 50 1000 400],'Color','w');
subplot(1,2,1); hold on;
plot(R.t,R.T_field(nidC,:),'b-','LineWidth',2,'DisplayName','Center');
plot(R.t,R.T_field(nidK,:),'r--','LineWidth',2,'DisplayName','Corner');
plot(R.t,R.T_field(nidM,:),'g-.','LineWidth',1.5,'DisplayName','MidEdge');
plot(R.t,max(R.T_field,[],1),'k:','LineWidth',1.5,'DisplayName','Max');
hold off; legend('Location','best','FontSize',11);
xlabel('Time (s)'); ylabel('Temperature (K)');
title('Key Point Temperature History','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on'); grid on;
subplot(1,2,2); hold on;
plot(R.t,R.T_diff(nidC,:),'b-','LineWidth',2,'DisplayName','Center ΔT');
plot(R.t,R.T_diff(nidK,:),'r--','LineWidth',2,'DisplayName','Corner ΔT');
hold off; legend('Location','best','FontSize',11);
xlabel('Time (s)'); ylabel('ΔT_{through} (K)');
title('Through-Thickness ΔT','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on'); grid on;
exportgraphics(fig4,fullfile(outDir,'Fig04_Key_Point_Temperature_Response.png'),'Resolution',600);
close(fig4);

%% Fig05: 位移场云图
fprintf('Fig05: 位移场云图...\n');
fig5=figure('Visible','off','Position',[50 50 1200 450],'Color','w');
W_end=reshape(R.W_field(:,end)*1000,nX,nY)';
subplot(1,2,1);
surf(X2,Y2,W_end,'FaceColor','interp','EdgeColor','none');
colormap(gca,'jet'); cb=colorbar; cb.Label.String='w (mm)'; cb.Label.FontSize=14;
view(135,25); xlabel('x (m)'); ylabel('y (m)'); zlabel('w (mm)');
title(sprintf('Displacement at t=%.0f s\nqs=%.2f | dyn=%.2f | max=%.2f mm',...
    R.t(end),R.qs_corner,R.dyn_amp,R.max_total),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13);
subplot(1,2,2);
contourf(X2,Y2,W_end,20,'LineColor','none');
colormap(gca,'jet'); cb=colorbar; cb.Label.String='w (mm)'; cb.Label.FontSize=14;
axis equal; xlabel('x (m)'); ylabel('y (m)');
title(sprintf('Displacement Contour at t=%.0f s',R.t(end)),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on');
exportgraphics(fig5,fullfile(outDir,'Fig05_Displacement_Field.png'),'Resolution',600);
close(fig5);

%% Fig06: 关键点位移响应
fprintf('Fig06: 关键点位移...\n');
fig6=figure('Visible','off','Position',[50 50 1000 400],'Color','w');
subplot(1,2,1); hold on;
plot(R.t,R.w_corner,'b-','LineWidth',2,'DisplayName','Corner');
plot(R.t,R.w_center,'r--','LineWidth',1.5,'DisplayName','Center');
plot(R.t,R.w_mid,'g-.','LineWidth',1.5,'DisplayName','MidEdge');
plot(R.t,R.w_max,'k-','LineWidth',1,'DisplayName','Max|w|');
hold off; legend('Location','best','FontSize',11);
xlabel('Time (s)'); ylabel('Displacement (mm)');
title('Key Point Displacement History','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on'); grid on;
subplot(1,2,2); hold on;
wK=R.w_corner; nS=length(R.t); ss=max(1,round(nS*0.4)):nS; qsV=mean(wK(ss));
plot(R.t,wK,'b-','LineWidth',1.5,'DisplayName','Total');
yline(qsV,'r--','LineWidth',1.5,'DisplayName',sprintf('qs=%.2f mm',qsV));
plot(R.t,wK-qsV,'g-','LineWidth',1,'DisplayName','Dynamic');
hold off; legend('Location','best','FontSize',11);
xlabel('Time (s)'); ylabel('Displacement (mm)');
title(sprintf('Total / QS / Dynamic (DAF=%.4f)',R.DAF_actual),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on'); grid on;
exportgraphics(fig6,fullfile(outDir,'Fig06_Key_Point_Displacement_Response.png'),'Resolution',600);
close(fig6);

%% Fig07: 动态振动分量
fprintf('Fig07: 动态振动...\n');
fig7=figure('Visible','off','Position',[50 50 1000 400],'Color','w');
subplot(1,2,1);
dyn_corner=R.w_corner-R.qs_corner;
plot(R.t,dyn_corner,'b-','LineWidth',1.5,'DisplayName','Corner Dyn'); hold on;
yline(R.dyn_amp,'b:','LineWidth',1); yline(-R.dyn_amp,'b:','LineWidth',1); hold off;
legend('Location','best','FontSize',11);
xlabel('Time (s)'); ylabel('Dynamic Displacement (mm)');
title(sprintf('Dynamic Vibration | dyn_{amp}=%.2f mm',R.dyn_amp),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on'); grid on;
subplot(1,2,2);
plot(R.t,R.w_max,'k-','LineWidth',2);
xlabel('Time (s)'); ylabel('Max|w| (mm)');
title(sprintf('Displacement Envelope\nqs=%.2f, dyn=%.2f, max=%.2f mm',...
    R.qs_corner,R.dyn_amp,R.max_total),'FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on'); grid on;
exportgraphics(fig7,fullfile(outDir,'Fig07_Dynamic_Vibration_Component.png'),'Resolution',600);
close(fig7);

%% Fig08: FFT + Boley诊断
fprintf('Fig08: FFT+Boley...\n');
fig8=figure('Visible','off','Position',[50 50 1200 450],'Color','w');
subplot(1,2,1);
if ~isnan(R.f_main)
    fr=R.f_fft(R.f_fft<=min(5,max(R.f_fft)*0.8)); Pr=R.P1(1:length(fr));
    area(fr,Pr,'FaceColor',[0.7 0.85 1],'EdgeColor','b'); hold on;
    [~,pk]=max(Pr(2:end));
    plot(fr(pk+1),Pr(pk+1),'ro','MarkerSize',10,'MarkerFaceColor','r');
    text(fr(pk+1)*1.3,Pr(pk+1)*1.1,sprintf('f=%.3f Hz',R.f_main),'FontSize',12);
    hold off;
else
    text(0.5,0.5,'No significant peak (quasi-static)','FontSize',14,'HorizontalAlignment','center');
end
xlabel('Frequency (Hz)'); ylabel('Amplitude');
title('FFT Spectrum (Corner Point)','FontSize',15,'FontWeight','bold');
set(gca,'FontSize',13,'Box','on'); grid on;
subplot(1,2,2); axis off; hold on;
diag={...
    '══ Boley Parameter Diagnosis ══';'';
    sprintf('  τ_{th} = %.4f s',R.tau_th);'';
    sprintf('  f₁ = %.4f Hz',R.f1_FEM);'';
    sprintf('  B = τ_{th}·2πf₁ = %.4f',R.Boley_B);'';
    sprintf('  DAF_{max} = 1+1/√(1+B²) = %.4f',R.DAF_est);'';
    sprintf('  DAF_{actual} = %.4f',R.DAF_actual);'';
    sprintf('  TIV: %s',R.boley_level);'';
    '──────────────────────────────';'';
    '  Ref: Boley (1956)';...
    '  B<1: TIV significant';...
    '  B≥10: Quasi-static dominant'};
for i=1:length(diag)
    text(0.05,0.95-(i-1)*0.045,diag{i},'FontSize',12,'FontName','Courier New','VerticalAlignment','top');
end
hold off;
title('Boley Parameter Diagnosis','FontSize',15,'FontWeight','bold');
exportgraphics(fig8,fullfile(outDir,'Fig08_FFT_Response.png'),'Resolution',600);
close(fig8);

%% ═══════════════════════════════════════════════════════════
%%  数据导出
%% ═══════════════════════════════════════════════════════════
fprintf('\n========== 数据导出 ==========\n');
for ic=1:3
    eval(sprintf('R=r%c;','A'+ic-1));
    Tcsv=table(R.t',R.I_sun',R.w_corner',R.w_center',...
        R.T_field(round(end/2),:)',max(R.T_diff,[],1)',...
        'VariableNames',{'time_s','heat_flux_Wm2','w_corner_mm','w_center_mm','T_mid_K','dT_max_K'});
    fname=sprintf('2D_plate_improvement_results/case%s_time_series.csv',char('A'+ic-1));
    writetable(Tcsv,fname);
    fprintf('  %s saved (%d rows)\n',fname,height(Tcsv));
end
save('2D_plate_improvement_results/results_data.mat','rA','rB','rC','ppA','ppB','ppC');
fprintf('  results_data.mat saved\n');

%% ═══════════════════════════════════════════════════════════
fprintf('\n========== 完成 ==========\n');
fprintf('输出目录: %s\n',fullfile(pwd,outDir));
fprintf('图片数量: 8\n');
fprintf('数据文件: 3 CSV + 1 MAT\n');
diary off;
