%% ============================================================
%  完整可运行代码：频谱因子 f(α) 对比图 (单栏期刊图)
%% ============================================================
clear; clc; close all;

%% 1. 生成频率轴与四条曲线的占位数据（请替换为你的实际数据）
omega_vec = logspace(-2, 2, 500);   % 1e-2 ~ 1e2 rad/s

% 占位数据：请替换为实际计算的 f_step, f_lin, f_sin_exact, f_exp
f_step = 1 ./ (1 + (omega_vec/0.5).^2);      % Step 模型示意
f_lin  = 1 ./ (1 + (omega_vec/1.0).^2);      % Linear 模型示意
f_sin_exact = 1 ./ (1 + (omega_vec/1.5).^2); % Sinusoidal 模型示意
f_exp  = 1 ./ (1 + (omega_vec/2.0).^2);      % Exponential 模型示意

omega1 = 0.5;  % 特征频率 f1 的位置

%% 2. 图形参数统一设置（期刊级）
fs_label = 14;      % 轴标签字号
fs_tick  = 12;      % 刻度字号
fs_title = 14;      % 子图标题字号
fs_leg   = 10;      % 图例字号
lw_base  = 1.5;     % 基础线宽
lw_step  = 2.0;     % Step 基准线稍粗

% 颜色定义（请按你手稿配色修改）
c_step = [0.2 0.2 0.2];   % Step: 深灰/黑
c_lin  = [0.85 0.33 0.10];% Linear: 橙红
c_sin  = [0.13 0.55 0.13];% Sinusoidal: 绿
c_exp  = [0.20 0.40 0.60];% Exponential: 蓝

% 线型
ls_step = '-';
ls_lin  = '--';
ls_sin  = '-.';
ls_exp  = ':';

%% 3. 创建 Figure 和 Axes（关键：必须先创建 ax_c1！）
figW = 8.5;   % 单栏宽度 (cm)
figH = 6.5;   % 高度 (cm)

fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 figW figH]);
ax_c1 = axes('Parent', fig);   % <-- 这里创建 ax_c1，解决你的报错

%% 4. 绘图
hold(ax_c1, 'on');

plot(ax_c1, omega_vec, f_step, ls_step, 'Color', c_step, 'LineWidth', lw_step, 'DisplayName', 'Step (Baseline)');
plot(ax_c1, omega_vec, f_lin,  ls_lin,  'Color', c_lin,  'LineWidth', lw_base, 'DisplayName', 'Linear');
plot(ax_c1, omega_vec, f_sin_exact, ls_sin, 'Color', c_sin, 'LineWidth', lw_base, 'DisplayName', 'Sinusoidal');
plot(ax_c1, omega_vec, f_exp,  ls_exp,  'Color', c_exp,  'LineWidth', lw_base, 'DisplayName', 'Exponential');

% 特征频率标注线
xline(ax_c1, omega1, 'k--', 'HandleVisibility', 'off', 'Alpha', 0.5, 'LineWidth', 0.8);
text(ax_c1, omega1 * 1.15, 2e-3, '$f_1$', 'Interpreter', 'latex', ...
     'FontSize', fs_tick, 'FontName', 'Times New Roman', 'Color', 'k');

%% 5. 坐标轴精细控制
set(ax_c1, ...
    'XScale', 'log', ...
    'YScale', 'log', ...
    'XLim',   [1e-2, 1e2], ...
    'YLim',   [1e-3, 2], ...
    'XTick',  [1e-2, 1e-1, 1e0, 1e1, 1e2], ...
    'YTick',  [1e-3, 1e-2, 1e-1, 1e0, 1e1], ...
    'FontSize', fs_tick, ...
    'FontName', 'Times New Roman', ...
    'Box', 'off', ...
    'TickDir', 'out', ...
    'TickLength', [0.015 0.025], ...
    'LineWidth', 0.8);

xlabel(ax_c1, 'Frequency (rad/s)', 'Interpreter', 'latex', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel(ax_c1, 'Spectral Factor $f(\alpha)$', 'Interpreter', 'latex', 'FontSize', fs_label, 'FontName', 'Times New Roman');

title(ax_c1, '(a) Heat Flux Input Spectrum $|Q(\omega)|$', ...
      'Interpreter', 'latex', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');

%% 6. 图例
legend(ax_c1, 'Location', 'northwest', 'Box', 'off', 'FontSize', fs_leg, 'FontName', 'Times New Roman');

%% 7. 留白压缩与导出
set(ax_c1, 'LooseInset', get(ax_c1, 'TightInset') * 0.8);

% 导出 TIF (600 DPI)
exportgraphics(fig, 'Fig_Spectrum_f_alpha.tif', 'Resolution', 600, 'ContentType', 'image');
disp('图片已导出: Fig_Spectrum_f_alpha.tif');