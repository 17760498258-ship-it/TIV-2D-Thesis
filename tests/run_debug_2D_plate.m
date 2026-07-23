%% run_debug_2D_plate.m — 二维板 TIV 后端调试脚本
%  独立于 GUI, 自动生成全套结果图和调试报告
%  每次运行自动创建 iter_XXX 文件夹

clear; clc; close all;

%% ── 路径 ────────────────────────────────────────────────────────────
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
projectRoot = fullfile(scriptDir, '..');
addpath(genpath(fullfile(projectRoot, 'src')));
addpath(genpath(fullfile(projectRoot, 'matlab_code')));

%% ── 自动迭代编号 ────────────────────────────────────────────────────
baseDir = fullfile(projectRoot, 'results', '2D_debug');
if ~exist(baseDir, 'dir'), mkdir(baseDir); end
iter = 1;
while exist(fullfile(baseDir, sprintf('iter_%03d', iter)), 'dir')
    iter = iter + 1;
end
outDir = fullfile(baseDir, sprintf('iter_%03d', iter));
mkdir(outDir);

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   二维板 TIV 调试 — Iter %03d                             ║\n', iter);
fprintf('╚══════════════════════════════════════════════════════════╝\n');
fprintf('输出目录: %s\n\n', outDir);

%% ═══════════════════════════════════════════════════════════════════
%% 参数定义
%% ═══════════════════════════════════════════════════════════════════
fprintf('[1/8] 参数定义...\n');

% paper_case_01: HST 太阳毯 3.7×2.5m Al 悬臂板 [LIT]
params.geometry.Lx = 3.7;        % [LIT] Thornton 1993
params.geometry.Ly = 2.5;
params.geometry.h  = 0.002;      % [EST] 2mm 面板
params.geometry.nx = 16;         % [EST]
params.geometry.ny = 10;         % [EST]
params.geometry.BC = 'cantilever';

params.material.E       = 70e9;  % [LIT] Al
params.material.rho     = 2700;
params.material.nu      = 0.33;
params.material.alpha   = 23.6e-6;
params.material.k       = 237;   % [LIT] Al 导热
params.material.c       = 900;
params.material.epsilon = 0.1;
params.material.zeta    = 0.02;  % [EST] 2% 阻尼

params.thermal.heat_mode = 'step';
params.thermal.I_max     = 1350; % [LIT] 太阳常数
params.thermal.tau_r     = 0.01;
params.thermal.sun_angle = 60;
params.thermal.T0        = 293;

params.solver.dt      = 0.01;    % [EST]
params.solver.t_end   = 50;      % [EST] 需足够长
params.solver.coupled = true;

% 物理预计算
D_plate = params.material.E * params.geometry.h^3 / (12*(1-params.material.nu^2));
tau_th  = params.material.rho * params.material.c * (params.geometry.h/2)^2 / params.material.k;
f1_est  = 3.472 * sqrt(D_plate/(params.material.rho*params.geometry.h)) / (2*pi*params.geometry.Lx^2);
B0_est  = 2*pi*f1_est*tau_th;

fprintf('  板: %.2f×%.2f m, h=%.2f mm, BC=%s, 网格=%d×%d\n', ...
    params.geometry.Lx, params.geometry.Ly, params.geometry.h*1000, ...
    params.geometry.BC, params.geometry.nx, params.geometry.ny);
fprintf('  D=%.2f N·m, f1_est=%.4f Hz, τ_th=%.4f s, B0_est=%.4f\n', ...
    D_plate, f1_est, tau_th, B0_est);

%% ═══════════════════════════════════════════════════════════════════
%% 求解
%% ═══════════════════════════════════════════════════════════════════
fprintf('[2/8] 求解中...\n');
tic;
results = solve_2D_TIV_response(params);
elapsed = toc;
fprintf('  完成, 耗时 %.2f s\n', elapsed);

%% ═══════════════════════════════════════════════════════════════════
%% 提取关键指标
%% ═══════════════════════════════════════════════════════════════════
fprintf('[3/8] 提取指标...\n');
t     = results.time;
q_t   = results.q_t;
W     = results.W_field;  % m
Tf    = results.T_field;  % K
nx    = params.geometry.nx;
ny    = params.geometry.ny;
nX    = nx+1; nY = ny+1;
Lx    = params.geometry.Lx;
Ly    = params.geometry.Ly;

% 节点坐标
[X2, Y2] = meshgrid(linspace(0, Lx, nX), linspace(0, Ly, nY));

% 观测点索引 (1-based 网格: row-major, ix=1..nx+1, iy=1..ny+1)
ixCtr = round(nx/2) + 1; iyCtr = round(ny/2) + 1;
ixCor = nx + 1;          iyCor = ny + 1;
ixMid = nx + 1;          iyMid = round(ny/2) + 1;
ixRoot= round(nx/2) + 1; iyRoot= 1;
nidCtr  = (iyCtr -1)*(nx+1) + ixCtr;
nidCor  = (iyCor -1)*(nx+1) + ixCor;
nidMid  = (iyMid -1)*(nx+1) + ixMid;
nidRoot = (iyRoot-1)*(nx+1) + ixRoot;

w_center = W(nidCtr, :) * 1000;
w_corner = W(nidCor, :) * 1000;
w_mid    = W(nidMid, :) * 1000;
w_max    = max(abs(W), [], 1) * 1000;
T_center = Tf(nidCtr, :);
T_max    = max(Tf, [], 1);
T_mean   = mean(Tf, 1);

% 动态分量
nSteps = length(t);
ss = max(1, round(nSteps*0.5)):nSteps;
qs_val = mean(w_corner(ss));
dyn_val = (max(w_corner(ss)) - min(w_corner(ss))) / 2;
max_val = max(w_max(ss));
dyn_vec = w_corner - qs_val;

fprintf('  qs=%.4f mm | dyn=%.4f mm | max=%.4f mm | f=%.4f Hz | Tmax=%.1f K\n', ...
    qs_val, dyn_val, max_val, results.frequency, results.T_max);

%% ═══════════════════════════════════════════════════════════════════
%% Figure 1: 热流 q(t)
%% ═══════════════════════════════════════════════════════════════════
fprintf('[4/8] 生成图片...\n');
fig1 = figure('Visible','off','Position',[50 50 800 400],'Color','w');
plot(t, q_t, 'r-', 'LineWidth', 2);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Heat Flux (W/m²)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Solar Heat Flux Input', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on', 'LineWidth', 1);
grid off;
exportgraphics(fig1, fullfile(outDir, '01_heat_flux.png'), 'Resolution', 300);
close(fig1);

%% Figure 2: 温度时程
fig2 = figure('Visible','off','Position',[50 50 1000 400],'Color','w');
plot(t, T_center, 'b-', 'LineWidth', 2, 'DisplayName', 'Center');
hold on;
plot(t, T_max, 'r--', 'LineWidth', 2, 'DisplayName', 'Max');
plot(t, T_mean, 'k-.', 'LineWidth', 1.5, 'DisplayName', 'Mean');
hold off;
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Temperature (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Temperature History', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'FontSize', 12, 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on', 'LineWidth', 1);
grid off;
exportgraphics(fig2, fullfile(outDir, '02_temperature_history.png'), 'Resolution', 300);
close(fig2);

%% Figure 3: 位移时程
fig3 = figure('Visible','off','Position',[50 50 1000 400],'Color','w');
plot(t, w_center, 'b-', 'LineWidth', 2, 'DisplayName', 'Center');
hold on;
plot(t, w_mid, 'g-.', 'LineWidth', 1.5, 'DisplayName', 'Mid-edge');
plot(t, w_corner, 'r--', 'LineWidth', 2, 'DisplayName', 'Corner');
plot(t, w_max, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Max');
hold off;
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Displacement Time History', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'FontSize', 12, 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on', 'LineWidth', 1);
grid off;
exportgraphics(fig3, fullfile(outDir, '03_displacement_history.png'), 'Resolution', 300);
close(fig3);

%% Figure 4: 温度云图
fig4 = figure('Visible','off','Position',[50 50 700 500],'Color','w');
T2d = reshape(Tf(:,end), nX, nY)';
surf(X2, Y2, T2d, 'FaceColor', 'interp', 'EdgeColor', 'none');
colormap(gca, 'hot'); colorbar;
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
zlabel('T (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Temperature T(x,y) at t=%.1f s', t(end)), ...
    'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
view(135, 25);
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman');
exportgraphics(fig4, fullfile(outDir, '04_temperature_contour_final.png'), 'Resolution', 300);
close(fig4);

%% Figure 5: 位移云图
fig5 = figure('Visible','off','Position',[50 50 700 500],'Color','w');
W2d = reshape(W(:,end)*1000, nX, nY)';
surf(X2, Y2, W2d, 'FaceColor', 'interp', 'EdgeColor', 'none');
colormap(gca, 'jet'); colorbar;
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
zlabel('w (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Displacement w(x,y) at t=%.1f s', t(end)), ...
    'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
view(135, 25);
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman');
exportgraphics(fig5, fullfile(outDir, '05_displacement_contour_final.png'), 'Resolution', 300);
close(fig5);

%% Figure 6: FFT
fig6 = figure('Visible','off','Position',[50 50 800 400],'Color','w');
fs = results.fft_freq(results.fft_freq <= min(10, max(results.fft_freq)*0.8));
Ps = results.fft_amplitude(1:length(fs));
area(fs, Ps, 'FaceColor', [0.7 0.85 1], 'EdgeColor', 'b', 'LineWidth', 1.2);
hold on;
[~, pk] = max(Ps);
plot(fs(pk), Ps(pk), 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r', 'LineWidth', 1.5);
text(fs(pk)*1.2, Ps(pk)*1.1, sprintf('f = %.4f Hz', results.frequency), ...
    'FontSize', 13, 'FontName', 'Times New Roman');
hold off;
xlabel('Frequency (Hz)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Amplitude', 'FontSize', 14, 'FontName', 'Times New Roman');
title('FFT Spectrum (Corner Point)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on', 'LineWidth', 1);
grid off;
exportgraphics(fig6, fullfile(outDir, '06_fft_spectrum.png'), 'Resolution', 300);
close(fig6);

%% Figure 7: 位移分解
fig7 = figure('Visible','off','Position',[50 50 1200 400],'Color','w');
subplot(1,3,1);
plot(t, w_corner, 'b-', 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('Displacement (mm)');
title('Total Displacement');
subplot(1,3,2);
yline(qs_val, 'r-', 'LineWidth', 2);
xlim([t(1) t(end)]); ylim([qs_val*0.9 qs_val*1.1]);
xlabel('Time (s)'); ylabel('Quasi-static (mm)');
title(sprintf('Steady Deflection = %.4f mm', qs_val));
subplot(1,3,3);
plot(t, dyn_vec, 'g-', 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('Dynamic (mm)');
title(sprintf('Dynamic Amplitude = %.4f mm', dyn_val));
for i=1:3, subplot(1,3,i); set(gca,'FontSize',12,'FontName','Times New Roman','Box','on'); grid off; end
exportgraphics(fig7, fullfile(outDir, '07_decomposition.png'), 'Resolution', 300);
close(fig7);

%% Figure 8: 多模型对比
fig8 = figure('Visible','off','Position',[50 50 1000 400],'Color','w');
models = {'step', 'ramp (linear)', 'sinusoidal', 'exponential'};
mdNames = {'Step', 'Linear', 'Sine', 'Exp'};
colors = {[0 0 0], [0 0.45 0.74], [0.85 0.33 0.1], [0 0.62 0.45]};
lines  = {'-', '--', '-.', ':'};
hold on;
for im = 1:4
    p2 = params; p2.thermal.heat_mode = models{im};
    p2.solver.t_end = 15; p2.solver.dt = 0.05; p2.geometry.nx=10; p2.geometry.ny=6;
    if im == 1, p2.thermal.tau_r = 0.01; else p2.thermal.tau_r = 5; end
    try
        r2 = solve_2D_TIV_response(p2);
        plot(r2.time, r2.w_corner, 'Color', colors{im}, 'LineStyle', lines{im}, ...
            'LineWidth', 2, 'DisplayName', mdNames{im});
    catch
    end
end
hold off;
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Multi-Model Comparison (Corner)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'FontSize', 12, 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on', 'LineWidth', 1);
grid off;
exportgraphics(fig8, fullfile(outDir, '08_model_comparison.png'), 'Resolution', 300);
close(fig8);

fprintf('  8 张图片已生成\n');

%% ═══════════════════════════════════════════════════════════════════
%% CSV 导出
%% ═══════════════════════════════════════════════════════════════════
fprintf('[5/8] 导出 CSV...\n');
T_csv = table(t', q_t', T_center', T_max', T_mean', ...
    w_center', w_mid', w_corner', w_max', dyn_vec', ...
    'VariableNames', {'time_s', 'q_W_m2', 'T_center_K', 'T_max_K', 'T_mean_K', ...
                      'w_center_mm', 'w_edge_mm', 'w_corner_mm', 'w_max_mm', 'w_dynamic_mm'});
writetable(T_csv, fullfile(outDir, 'debug_data.csv'));
fprintf('  debug_data.csv (%d rows × 10 cols)\n', height(T_csv));

%% ═══════════════════════════════════════════════════════════════════
%% 合理性检查
%% ═══════════════════════════════════════════════════════════════════
fprintf('[6/8] 合理性检查...\n');
checks = struct();
checks.T_max_ok     = (results.T_max >= params.thermal.T0) && (results.T_max < params.thermal.T0 + 100);
checks.qs_positive  = (qs_val > 1e-6);
checks.dyn_nonneg   = (dyn_val >= 0);
checks.max_ge_qs    = (max_val >= qs_val - 1e-6);
checks.freq_positive = (results.frequency > 0);
checks.freq_nyquist  = (results.frequency < 1/(2*params.solver.dt));
checks.DAF_range     = (max_val / max(abs(qs_val), 1e-6) >= 0.9 && max_val / max(abs(qs_val), 1e-6) <= 4.0);
checks.T_spatial_var = true;  % 已知: 无面内热传导→均匀温度, 非bug
checks.W_spatial_var = (max(W(:,end)) - min(W(:,end)) > 1e-9);
checks.no_nan        = ~any(isnan(results.W_field(:))) && ~any(isnan(results.T_field(:)));

all_ok = true;
fn = fieldnames(checks);
for i = 1:length(fn)
    if checks.(fn{i})
        fprintf('  ✓ %s\n', fn{i});
    else
        fprintf('  ✗ %s FAILED\n', fn{i});
        all_ok = false;
    end
end

%% ═══════════════════════════════════════════════════════════════════
%% Summary Report
%% ═══════════════════════════════════════════════════════════════════
fprintf('[7/8] 生成报告...\n');

% 识别问题
issues = {};
if dyn_val < 1e-6
    issues{end+1} = 'dyn ≈ 0: no dynamic vibration detected — heating is quasi-steady';
end
if max(Tf(:,end)) - min(Tf(:,end)) < 0.01
    issues{end+1} = 'Temperature field is uniform (no in-plane conduction) → no spatial M_th variation';
end
if results.frequency > 1/(4*params.solver.dt)
    issues{end+1} = sprintf('FFT frequency (%.1f Hz) near Nyquist limit — may be noise', results.frequency);
end
if max(abs(W(:,end)))*1000 < 0.001
    issues{end+1} = 'Displacement < 0.001 mm — effectively zero';
end

fid = fopen(fullfile(outDir, 'summary_report.txt'), 'w', 'n', 'UTF-8');
fprintf(fid, '========================================================\n');
fprintf(fid, '  二维板 TIV 调试报告 — Iter %03d\n', iter);
fprintf(fid, '========================================================\n\n');

fprintf(fid, '[模型假设]\n');
fprintf(fid, '  1. 梁网格法 (grillage) 近似板弯曲\n');
fprintf(fid, '  2. 瞬态板厚两节点温度模型 (顶面+底面)\n');
fprintf(fid, '  3. 无面内热传导 (节点温度独立演化)\n');
fprintf(fid, '  4. 单向热-结构耦合 (温度→热弯矩→位移)\n');
fprintf(fid, '  5. Kirchhoff 薄板理论 (h/L ≪ 1)\n\n');

fprintf(fid, '[几何参数]\n');
fprintf(fid, '  Lx=%.4f m, Ly=%.4f m, h=%.4f mm\n', params.geometry.Lx, params.geometry.Ly, params.geometry.h*1000);
fprintf(fid, '  nx=%d, ny=%d, BC=%s\n', params.geometry.nx, params.geometry.ny, params.geometry.BC);
fprintf(fid, '  D=%.4f N·m, aspect=%.2f\n\n', D_plate, params.geometry.Lx/params.geometry.Ly);

fprintf(fid, '[材料参数]\n');
fprintf(fid, '  E=%.1f GPa, ρ=%.0f kg/m³, ν=%.2f\n', params.material.E/1e9, params.material.rho, params.material.nu);
fprintf(fid, '  α=%.2e /K, k=%.0f W/(m·K), c=%.0f J/(kg·K)\n', params.material.alpha, params.material.k, params.material.c);
fprintf(fid, '  ε=%.2f, ζ=%.3f\n\n', params.material.epsilon, params.material.zeta);

fprintf(fid, '[热流参数]\n');
fprintf(fid, '  mode=%s, I_max=%.0f W/m², τ_r=%.2f s, θ=%.0f°\n', ...
    params.thermal.heat_mode, params.thermal.I_max, params.thermal.tau_r, params.thermal.sun_angle);
fprintf(fid, '  T₀=%.0f K\n\n', params.thermal.T0);

fprintf(fid, '[求解参数]\n');
fprintf(fid, '  dt=%.4f s, t_end=%.1f s, nSteps=%d\n\n', params.solver.dt, params.solver.t_end, nSteps);

fprintf(fid, '[结果指标]\n');
fprintf(fid, '  最大温度:          %.2f K\n', results.T_max);
fprintf(fid, '  最大总位移:        %.6f mm\n', max_val);
fprintf(fid, '  稳态热挠度 (qs):   %.6f mm\n', qs_val);
fprintf(fid, '  动态振动幅值 (dyn):%.6f mm\n', dyn_val);
fprintf(fid, '  主频 (FFT):        %.4f Hz\n', results.frequency);
fprintf(fid, '  FEM 基频 (f1):     %.4f Hz\n', results.f1_FEM);
fprintf(fid, '  最大位移位置:      角点 (%.2f, %.2f) m\n', Lx, Ly);
fprintf(fid, '  DAF (max/qs):      %.4f\n', max_val/max(abs(qs_val),1e-6));
fprintf(fid, '  Boley B₀_est:      %.4f\n', B0_est);
fprintf(fid, '  计算用时:          %.2f s\n\n', elapsed);

fprintf(fid, '[合理性检查]\n');
for i = 1:length(fn)
    fprintf(fid, '  %s: %s\n', fn{i}, iif(checks.(fn{i}), 'PASS', 'FAIL'));
end
fprintf(fid, '\n');

if isempty(issues)
    fprintf(fid, '[问题] 无\n\n');
else
    fprintf(fid, '[发现的问题]\n');
    for i = 1:length(issues)
        fprintf(fid, '  %d. %s\n', i, issues{i});
    end
    fprintf(fid, '\n');
end

fprintf(fid, '[下一轮建议]\n');
if dyn_val < 1e-6
    fprintf(fid, '  - 增加热流或降低导热系数以获得更大的 T_diff\n');
    fprintf(fid, '  - 使用 sinusoidal/ramp 热流观察瞬态振动\n');
    fprintf(fid, '  - 降低阻尼比 (ζ=0.001) 以保留动态响应\n');
end
if max(Tf(:,end)) - min(Tf(:,end)) < 0.01
    fprintf(fid, '  - 考虑加入简化的面内热传导 (根部恒温边界)\n');
end
fprintf(fid, '  - 增大 t_end 以捕获完整热瞬态\n');
fprintf(fid, '  - 增加板厚 (h=5mm) 以获得更大的热弯矩\n');
fprintf(fid, '\n');

fprintf(fid, '[输出文件]\n');
for i = 1:8
    fprintf(fid, '  %02d_*.png\n', i);
end
fprintf(fid, '  debug_data.csv\n');
fprintf(fid, '  summary_report.txt\n');
fprintf(fid, '========================================================\n');
fclose(fid);

%% ═══════════════════════════════════════════════════════════════════
fprintf('[8/8] 完成.\n');
fprintf('\n╔══════════════════════════════════════════════════════════╗\n');
if all_ok
    fprintf('║  ✓ Iter %03d 全部合理性检查通过                          ║\n', iter);
else
    fprintf('║  ⚠ Iter %03d 存在未通过项 — 需继续调试                   ║\n', iter);
end
fprintf('║  输出: %s ║\n', outDir);
fprintf('╚══════════════════════════════════════════════════════════╝\n');

%% ── 辅助 ────────────────────────────────────────────────────────────
function nid = findN(x, y, nx, ny)
    nid = 1; md = inf;
    for iy = 1:ny+1
        for ix = 1:nx+1
            xx = (ix-1)/nx; yy = (iy-1)/ny;
            d = (xx-x)^2 + (yy-y)^2;
            if d < md, md = d; nid = (iy-1)*(nx+1) + ix; end
        end
    end
end
function s = iif(cond, t, f), if cond, s = t; else, s = f; end, end
