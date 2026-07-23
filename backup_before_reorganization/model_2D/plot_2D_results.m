function plot_2D_results(result, outputDir)
% plot_2D_results — 二维板结果可视化与导出
%  兼容 result.pp (旧) 和 result.params (新)

if ~exist(outputDir,'dir'), mkdir(outputDir); end

%% ── 兼容性: 提取几何参数 ────────────────────────────────────────────
if isfield(result,'pp')&&isstruct(result.pp)&&isfield(result.pp,'geom')
    g=result.pp.geom;
elseif isfield(result,'params')
    p=result.params;
    g.Lx=p.geometry.Lx; g.Ly=p.geometry.Ly; g.h=p.geometry.h;
    g.nx=p.geometry.nx; g.ny=p.geometry.ny; g.nDOF=3*(g.nx+1)*(g.ny+1);
else, error('plot_2D_results: 缺少几何参数'); end

nX=g.nx+1; nY=g.ny+1;
% 计算观测节点
ixC=round(g.nx/2)+1; iyC=round(g.ny/2)+1; nidC=(iyC-1)*(g.nx+1)+ixC;
ixK=g.nx+1; iyK=g.ny+1; nidK=(iyK-1)*(g.nx+1)+ixK;

fprintf('  [plot_2D] 导出到: %s\n', outputDir);

%% Fig 1: 热流 + 温度 ──────────────────────────────────────────────────
fig1=figure('Visible','off','Position',[50 50 1200 400],'Color','w');
subplot(1,2,1); plot(result.time,result.q_t,'r-','LineWidth',2);
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Heat Flux (W/m²)','FontSize',14,'FontName','Times New Roman');
title('Solar Heat Flux Input','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');grid off;

subplot(1,2,2); plot(result.time,result.T_field(nidC,:),'b-','LineWidth',2,'DisplayName','Center');
hold on; plot(result.time,result.T_field(nidK,:),'r--','LineWidth',2,'DisplayName','Corner');
hold off; legend('Location','best','FontSize',12);
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Temperature (K)','FontSize',14,'FontName','Times New Roman');
title('Temperature History','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');grid off;
exportgraphics(fig1,fullfile(outputDir,'Fig1_heat_flux_temperature.png'),'Resolution',300);
exportgraphics(fig1,fullfile(outputDir,'Fig1_heat_flux_temperature.tif'),'Resolution',600);
close(fig1);

%% Fig 2: 位移时程 ─────────────────────────────────────────────────────
fig2=figure('Visible','off','Position',[50 50 1200 400],'Color','w');
subplot(1,2,1); hold on;
plot(result.time,result.W_field(nidK,:)*1000,'b-','LineWidth',2,'DisplayName','Corner');
plot(result.time,result.W_field(nidC,:)*1000,'r--','LineWidth',1.5,'DisplayName','Center');
hold off; legend('Location','best','FontSize',12);
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Displacement (mm)','FontSize',14,'FontName','Times New Roman');
title('Displacement Time History','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');grid off;

subplot(1,2,2); hold on;
wK=result.W_field(nidK,:)*1000; nS=length(result.time); ss=max(1,round(nS*0.4)):nS;
qsV=mean(wK(ss));
plot(result.time,wK,'b-','LineWidth',1.5,'DisplayName','Total');
yline(qsV,'r--','LineWidth',1.5,'DisplayName',sprintf('qs=%.2f mm',qsV));
plot(result.time,wK-qsV,'g-','LineWidth',1,'DisplayName','Dynamic');
hold off; legend('Location','best','FontSize',12);
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Displacement (mm)','FontSize',14,'FontName','Times New Roman');
title('Total / Quasi-static / Dynamic','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');grid off;
exportgraphics(fig2,fullfile(outputDir,'Fig2_displacement_history.png'),'Resolution',300);
exportgraphics(fig2,fullfile(outputDir,'Fig2_displacement_history.tif'),'Resolution',600);
close(fig2);

%% Fig 3: 云图 ──────────────────────────────────────────────────────────
[X2,Y2]=meshgrid(linspace(0,g.Lx,nX),linspace(0,g.Ly,nY));
fig3=figure('Visible','off','Position',[50 50 1200 450],'Color','w');
subplot(1,2,1); surf(X2,Y2,reshape(result.W_field(:,end)*1000,nX,nY)',...
    'FaceColor','interp','EdgeColor','none');
colormap(gca,'jet'); colorbar; view(135,25);
xlabel('x (m)','FontSize',14,'FontName','Times New Roman');
ylabel('y (m)','FontSize',14,'FontName','Times New Roman');
zlabel('w (mm)','FontSize',14,'FontName','Times New Roman');
title(sprintf('Displacement w(x,y) at t=%.0f s',result.time(end)),...
    'FontSize',16,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman');
subplot(1,2,2); surf(X2,Y2,reshape(result.T_field(:,end),nX,nY)',...
    'FaceColor','interp','EdgeColor','none');
colormap(gca,'hot'); colorbar; view(135,25);
xlabel('x (m)','FontSize',14,'FontName','Times New Roman');
ylabel('y (m)','FontSize',14,'FontName','Times New Roman');
zlabel('T (K)','FontSize',14,'FontName','Times New Roman');
title(sprintf('Temperature T(x,y) at t=%.0f s',result.time(end)),...
    'FontSize',16,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman');
exportgraphics(fig3,fullfile(outputDir,'Fig3_fields_contour.png'),'Resolution',300);
exportgraphics(fig3,fullfile(outputDir,'Fig3_fields_contour.tif'),'Resolution',600);
close(fig3);

%% Fig 4: FFT ───────────────────────────────────────────────────────────
fig4=figure('Visible','off','Position',[50 50 800 400],'Color','w');
fs=result.fft_freq(result.fft_freq<=min(10,max(result.fft_freq)*0.8));
Ps=result.fft_amplitude(1:length(fs));
area(fs,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b');
hold on; [~,pk]=max(Ps);
plot(fs(pk),Ps(pk),'ro','MarkerSize',10,'MarkerFaceColor','r');
text(fs(pk)*1.2,Ps(pk)*1.1,sprintf('f=%.4f Hz',result.frequency),'FontSize',13);
hold off;
xlabel('Frequency (Hz)','FontSize',14,'FontName','Times New Roman');
ylabel('Amplitude','FontSize',14,'FontName','Times New Roman');
title('FFT Spectrum (Corner Point)','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
set(gca,'FontSize',13,'FontName','Times New Roman','Box','on');grid off;
exportgraphics(fig4,fullfile(outputDir,'Fig4_FFT.png'),'Resolution',300);
exportgraphics(fig4,fullfile(outputDir,'Fig4_FFT.tif'),'Resolution',600);
close(fig4);

%% CSV 导出 ─────────────────────────────────────────────────────────────
T_ts=table(result.time',result.q_t',result.W_field(nidK,:)'*1000,...
    result.W_field(nidC,:)'*1000,result.T_field(nidC,:)',result.T_field(nidK,:)',...
    'VariableNames',{'time_s','heat_flux_W_m2','w_corner_mm','w_center_mm','T_center_K','T_corner_K'});
writetable(T_ts,fullfile(outputDir,'time_series.csv'));

%% 汇总 ─────────────────────────────────────────────────────────────────
fid=fopen(fullfile(outputDir,'summary_report.txt'),'w','n','UTF-8');
fprintf(fid,'=== 2D Plate TIV Export Report ===\n\n');
fprintf(fid,'[Geometry] %.2f x %.2f m, h=%.2f mm, mesh %d x %d, DOF=%d\n',...
    g.Lx,g.Ly,g.h*1000,g.nx,g.ny,g.nDOF);
fprintf(fid,'[Results]\n');
fprintf(fid,'  qs = %.4f mm\n',result.steady_deflection);
fprintf(fid,'  dyn = %.4f mm\n',result.dynamic_amplitude);
fprintf(fid,'  max = %.4f mm\n',result.total_displacement_max);
fprintf(fid,'  f_main = %.4f Hz\n',result.frequency);
fprintf(fid,'  T_max = %.1f K\n',result.T_max);
fprintf(fid,'  elapsed = %.2f s\n',result.elapsed);
fprintf(fid,'========================================================\n');
fclose(fid);
fprintf('  [plot_2D] 完成\n');
end
