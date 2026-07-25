function plate_export(result, outputDir)
% plate_export — 二维板后处理与导出模块 (Block 10)
%
% 导出内容:
%   1. 位移云图 (PNG 300 DPI + TIF 600 DPI)
%   2. 温度云图 (PNG 300 DPI + TIF 600 DPI)
%   3. 时程曲线 + FFT (PNG + TIF)
%   4. 热流 + 温度时程 (PNG + TIF)
%   5. 汇总 CSV
%   6. 时间序列 CSV
%   7. summary_report.txt
%
% 所有图片使用 Times New Roman, 坐标单位括号格式

if ~exist(outputDir, 'dir'), mkdir(outputDir); end

pp   = result.pp;
g    = pp.geom;
mesh = pp.mesh;
t_end_val = result.t(end);

fprintf('  [plate_export] 导出到: %s\n', outputDir);

%% ── Fig 1: 末时刻位移 + 温度云图 ──────────────────────────────────────
W_end = result.W_field(:, end) * 1000;
T_end = result.T_field(:, end);

fig1 = figure('Position', [50,50,1400,500], 'Color','w', 'Visible','off');

subplot(1,2,1);
surf(mesh.X, mesh.Y, reshape(W_end, g.nx+1, g.ny+1)', ...
    'FaceColor','interp','EdgeColor','none');
colormap(gca, jet); colorbar;
xlabel('x (m)','FontSize',14,'FontName','Times New Roman');
ylabel('y (m)','FontSize',14,'FontName','Times New Roman');
zlabel('Displacement (mm)','FontSize',14,'FontName','Times New Roman');
title(sprintf('Displacement w(x,y) at t=%.0f s', t_end_val), ...
    'FontSize',16,'FontWeight','bold','FontName','Times New Roman');
view(135,25);
set(gca,'FontSize',12,'FontName','Times New Roman');

subplot(1,2,2);
surf(mesh.X, mesh.Y, reshape(T_end, g.nx+1, g.ny+1)', ...
    'FaceColor','interp','EdgeColor','none');
colormap(gca, hot); colorbar;
xlabel('x (m)','FontSize',14,'FontName','Times New Roman');
ylabel('y (m)','FontSize',14,'FontName','Times New Roman');
zlabel('Temperature (K)','FontSize',14,'FontName','Times New Roman');
title(sprintf('Temperature T(x,y) at t=%.0f s', t_end_val), ...
    'FontSize',16,'FontWeight','bold','FontName','Times New Roman');
view(135,25);
set(gca,'FontSize',12,'FontName','Times New Roman');

exportgraphics(fig1, fullfile(outputDir,'2D_displacement_temperature.png'), 'Resolution',300);
exportgraphics(fig1, fullfile(outputDir,'2D_displacement_temperature.tif'), 'Resolution',600);
close(fig1);

%% ── Fig 2: 时程 + FFT ────────────────────────────────────────────────
fig2 = figure('Position',[50,50,1400,500],'Color','w','Visible','off');

subplot(1,2,1);
plot(result.t, result.w_center, 'b-','LineWidth',2,'DisplayName','Center');
hold on;
plot(result.t, result.w_corner, 'r--','LineWidth',2,'DisplayName','Corner');
plot(result.t, result.w_mid, 'g-.','LineWidth',1.5,'DisplayName','Mid-edge');
plot(result.t, result.w_max, 'k:','LineWidth',1.5,'DisplayName','Max');
hold off;
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Displacement (mm)','FontSize',14,'FontName','Times New Roman');
title('Displacement Time History','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
legend('Location','best','FontSize',12,'FontName','Times New Roman');
grid on;
set(gca,'FontSize',12,'FontName','Times New Roman');

subplot(1,2,2);
f_show = result.f_fft(result.f_fft <= min(5, max(result.f_fft)*0.8));
P_show = result.P1(1:length(f_show));
area(f_show, P_show,'FaceColor',[0.7 0.85 1],'EdgeColor','b','LineWidth',1);
hold on;
plot(result.f_main, result.P1(result.pk_idx+1), 'ro','MarkerSize',10,'MarkerFaceColor','r');
text(result.f_main*1.5, result.P1(result.pk_idx+1), ...
    sprintf('f_1=%.4f Hz', result.f_main), 'FontSize',12,'FontName','Times New Roman');
xlabel('Frequency (Hz)','FontSize',14,'FontName','Times New Roman');
ylabel('Amplitude','FontSize',14,'FontName','Times New Roman');
title('FFT Spectrum (Corner Point)','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
grid on;
set(gca,'FontSize',12,'FontName','Times New Roman');

exportgraphics(fig2, fullfile(outputDir,'time_history_FFT.png'), 'Resolution',300);
exportgraphics(fig2, fullfile(outputDir,'time_history_FFT.tif'), 'Resolution',600);
close(fig2);

%% ── Fig 3: 热流 + 温度 ───────────────────────────────────────────────
fig3 = figure('Position',[50,50,1200,400],'Color','w','Visible','off');

subplot(1,2,1);
plot(result.t, result.I_sun, 'r-','LineWidth',2);
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Heat Flux (W/m²)','FontSize',14,'FontName','Times New Roman');
title('Solar Heat Flux Input','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
grid on;
set(gca,'FontSize',12,'FontName','Times New Roman');

subplot(1,2,2);
plot(result.t, result.T_field(pp.obs.corner,:), 'b-','LineWidth',2,'DisplayName','Corner');
hold on;
plot(result.t, result.T_field(pp.obs.center,:), 'r--','LineWidth',2,'DisplayName','Center');
hold off;
xlabel('Time (s)','FontSize',14,'FontName','Times New Roman');
ylabel('Temperature (K)','FontSize',14,'FontName','Times New Roman');
title('Temperature History','FontSize',16,'FontWeight','bold','FontName','Times New Roman');
legend('Location','best','FontSize',12,'FontName','Times New Roman');
grid on;
set(gca,'FontSize',12,'FontName','Times New Roman');

exportgraphics(fig3, fullfile(outputDir,'heat_flux_temperature.png'), 'Resolution',300);
exportgraphics(fig3, fullfile(outputDir,'heat_flux_temperature.tif'), 'Resolution',600);
close(fig3);

%% ── CSV 导出 ─────────────────────────────────────────────────────────
% 时间序列
T_ts = table(result.t', result.w_center', result.w_corner', result.w_mid', ...
    result.w_max', result.T_field(pp.obs.corner,:)', ...
    result.T_field(pp.obs.center,:)', result.I_sun', ...
    'VariableNames', {'time_s','w_center_mm','w_corner_mm','w_mid_mm', ...
                      'w_max_mm','T_corner_K','T_center_K','heat_flux_W_m2'});
writetable(T_ts, fullfile(outputDir, 'time_series.csv'));

% 汇总
fid = fopen(fullfile(outputDir, 'summary.csv'), 'w', 'n', 'UTF-8');
fprintf(fid, 'parameter,value,unit\n');
fprintf(fid, 'Lx,%.4f,m\n', g.Lx);
fprintf(fid, 'Ly,%.4f,m\n', g.Ly);
fprintf(fid, 'thickness,%.6f,m\n', g.h);
fprintf(fid, 'E,%.2e,Pa\n', pp.matl.E);
fprintf(fid, 'density,%.0f,kg_m3\n', pp.matl.rho);
fprintf(fid, 'BC,%s,-\n', pp.bc.type);
fprintf(fid, 'qs_corner,%.6f,mm\n', result.qs_corner);
fprintf(fid, 'dyn_amplitude,%.6f,mm\n', result.dyn_amp);
fprintf(fid, 'max_total_disp,%.6f,mm\n', result.max_total);
fprintf(fid, 'f_main_FFT,%.6f,Hz\n', result.f_main);
fprintf(fid, 'f1_FEM_eig,%.6f,Hz\n', result.f1_FEM);
fprintf(fid, 'T_max,%.2f,K\n', result.T_max);
fprintf(fid, 'compute_time,%.2f,s\n', result.elapsed);
fclose(fid);

%% ── summary_report.txt ────────────────────────────────────────────────
fid2 = fopen(fullfile(outputDir, 'summary_report.txt'), 'w', 'n', 'UTF-8');
fprintf(fid2, '========================================================\n');
fprintf(fid2, '  二维板热致振动分析 — 结果报告\n');
fprintf(fid2, '========================================================\n\n');
fprintf(fid2, '【几何参数】\n');
fprintf(fid2, '  板尺寸: %.4f x %.4f m, 厚度: %.3f mm\n', g.Lx, g.Ly, g.h*1000);
fprintf(fid2, '  网格: %d x %d, 节点: %d, DOF: %d\n', g.nx, g.ny, g.nNodes, g.nDOF);
fprintf(fid2, '  边界条件: %s\n\n', pp.bc.type);
fprintf(fid2, '【材料参数】\n');
fprintf(fid2, '  E=%.1f GPa, ρ=%.0f kg/m³, ν=%.2f\n', pp.matl.E/1e9, pp.matl.rho, pp.matl.nu);
fprintf(fid2, '  α=%.2e /K, k=%.1f W/(m·K), c=%.0f J/(kg·K)\n', pp.matl.alpha, pp.matl.k, pp.matl.c);
fprintf(fid2, '  ε=%.2f, ζ=%.3f\n\n', pp.matl.epsilon, pp.matl.zeta);
fprintf(fid2, '【热流参数】\n');
fprintf(fid2, '  I_max=%.0f W/m², 模式=%s\n\n', pp.thermal.I_max, pp.thermal.heat_mode);
fprintf(fid2, '【求解参数】\n');
fprintf(fid2, '  dt=%.4f s, t_end=%.1f s, 步数=%d\n\n', pp.solver.dt, pp.solver.t_end, length(result.t));
fprintf(fid2, '【结果】\n');
fprintf(fid2, '  角点稳态热挠度: %.6f mm\n', result.qs_corner);
fprintf(fid2, '  角点动态振幅:   %.6f mm\n', result.dyn_amp);
fprintf(fid2, '  全场最大位移:   %.6f mm\n', result.max_total);
fprintf(fid2, '  FFT 主频:       %.6f Hz\n', result.f_main);
fprintf(fid2, '  FEM 基频:       %.6f Hz\n', result.f1_FEM);
fprintf(fid2, '  全场最高温度:   %.2f K\n', result.T_max);
fprintf(fid2, '  计算用时:       %.2f s\n', result.elapsed);
fprintf(fid2, '\n【理论假设简化说明】\n');
fprintf(fid2, '  1. 梁网格法 (grillage): 板弯曲用正交梁网格近似\n');
fprintf(fid2, '     - 刚度略偏刚 (FEM f1 高于理论值)\n');
fprintf(fid2, '     - 收敛性已验证 (见 TIV_2D_Plate_Design.md)\n');
fprintf(fid2, '  2. 温度场: 集中热容模型 + 稳态板厚温差\n');
fprintf(fid2, '     - 无面内热传导 (节点温度独立)\n');
fprintf(fid2, '     - 辐射散热包含顶面+底面\n');
fprintf(fid2, '  3. 热-结构耦合: 单向 (温度→热弯矩→位移)\n');
fprintf(fid2, '     - 未包含位移→角度变化→热流变化的反馈\n');
fprintf(fid2, '========================================================\n');
fclose(fid2);

fprintf('  [plate_export] 完成: %d 个文件\n', 9);
end
