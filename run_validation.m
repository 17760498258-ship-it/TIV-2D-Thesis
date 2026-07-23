%% run_validation.m — TIV 热致振动核心计算验证脚本
%  功能：不启动 GUI，验证所有核心计算函数
%  输出：最大总位移、稳态热挠度、动态振幅、温度峰值、主频、计算用时
%  自动保存 time-displacement 曲线图 (PNG) 和结果数据 (CSV)
%
%  用法：在 MATLAB 中直接运行本脚本，或在命令行执行：
%        matlab -batch "run('D:\CC——matlab\TIV_manuscript_Code\run_validation.m')"

%% ===== 初始化 =====
clear; clc; close all;

% 鲁棒路径设置：从脚本所在目录定位 matlab_code 文件夹
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;  % F9 逐段运行时的 fallback
end
addpath(fullfile(scriptDir, 'matlab_code'));

% 输出目录
outputDir = fullfile(scriptDir, 'validation_output');
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   TIV 热致振动核心计算 — 非 GUI 验证脚本 v2.0         ║\n');
fprintf('║   项目: 大型空间结构热致振动分析                       ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% ===== 1. 默认参数（与手稿 §4.1 一致）=====
fprintf('【Step 1/5】加载默认参数...\n');

% ---- 几何参数 ----
L   = 5.91;       % m,  管长
d   = 0.02184;    % m,  截面直径
t_w = 0.000235;   % m,  壁厚
ne  = 10;         % 单元数
A   = pi * d * t_w;  % m², 截面积

% ---- 末端条件 ----
Mt  = 5;          % kg, 末端集中质量
Jt  = 200;        % kg·m², 末端转动惯量

% ---- 力学参数 ----
E_mod   = 193e9;  % Pa, 弹性模量 (不锈钢)
rho_val = 7010;   % kg/m³, 密度
nu      = 0.3;    % 泊松比
mu      = 0.02;   % 阻尼系数

% ---- 热学参数 ----
c_p     = 502;       % J/(kg·K), 比热容
k_val   = 16.61;     % W/(m·K), 导热系数
alpha_th= 1.613e-5;  % /K, 热膨胀系数
epsilon = 0.13;      % 发射率
T0_init = 173;       % K, 初始温度

% ---- 热流参数 ----
I_max = 1372;        % W/m², 太阳常数
vsun  = [1; 0; sqrt(3)];  % 太阳方向向量 (60° 入射角)
tau_r = 8.0;         % s, 热流上升时间 (LEO 轨道)

% ---- 求解参数 ----
dt_val    = 0.1;     % s, 时间步长
t_end_val = 1000;    % s, 总仿真时间

fprintf('  几何: L=%.2f m, d=%.5f m, t=%.6f m, A=%.4e m²\n', L, d, t_w, A);
fprintf('  材料: E=%.0f GPa, ρ=%.0f kg/m³, c=%.0f J/(kg·K), k=%.2f W/(m·K)\n', ...
    E_mod/1e9, rho_val, c_p, k_val);
fprintf('  热流: I_max=%.0f W/m², τ_r=%.1f s, T₀=%.0f K\n', I_max, tau_r, T0_init);
fprintf('  求解: dt=%.2f s, t_end=%.0f s, ne=%d\n\n', dt_val, t_end_val, ne);

%% ===== 2. 理论预计算（解析公式）=====
fprintf('【Step 2/5】理论分析 (FEM 特征值)...\n');

% 截面惯性矩
Iy = pi * d^3 * t_w / 8;

% FEM 特征值基频 (调用独立模块 compute_theoretical_f1)
p_theory = struct('l',L,'d',d,'thick',t_w,'ne',ne,'A',A,...
    'E',E_mod,'rho',rho_val,'Mtip',Mt,'Jtip',Jt);
f1_theory = compute_theoretical_f1(p_theory);
omega1_theory = 2 * pi * f1_theory;
T1_theory = 1 / f1_theory;

% 热特征时间 (Boley 经典定义)
R = d / 2;
tau_th = rho_val * c_p * R^2 / k_val;

% Boley 数
B0 = omega1_theory * tau_th;
DAF_step_max = 1 + 1 / sqrt(1 + B0^2);

% 四类模型的 f(α) 频谱衰减因子
x = omega1_theory * tau_r;
alpha_val = tau_r / tau_th;

f_lin = abs(sin(x/2) / max(x/2, eps));

r_sin = 2 * x / pi;
if abs(r_sin - 1) < 0.05
    f_sin = sqrt(1 + pi^2/4) / 2;
else
    f_sin = sqrt(max(0, 1 + r_sin^2 - 2*r_sin*sin(x))) / abs(1 - r_sin^2);
end

f_exp = 1 / sqrt(1 + (x/4)^2);

fprintf('  结构基频 f₁ = %.5f Hz, 周期 T₁ = %.3f s\n', f1_theory, T1_theory);
fprintf('  热特征时间 τ_th = %.4f s\n', tau_th);
fprintf('  Boley 数 B₀ = %.4f\n', B0);
fprintf('  阶跃 DAF 上限 = %.4f\n', DAF_step_max);
fprintf('  α = τ_r/τ_th = %.4f, x = ω₁·τ_r = %.4f\n', alpha_val, x);
fprintf('  频谱因子: f_lin=%.6f, f_sin=%.6f, f_exp=%.6f\n\n', f_lin, f_sin, f_exp);

%% ===== 3. FEM 仿真（四类热流模型）=====
fprintf('【Step 3/5】FEM 耦合热-结构仿真...\n');

models     = {'constant', 'linear', 'sinusoidal', 'exponential'};
modelNames = {'阶跃(Step)', '线性(Linear)', '正弦(Sine)', '指数(Exp)'};
tau_r_vals = [0.01, tau_r, tau_r, tau_r];  % 阶跃用极短上升时间

% 理论 DAF 列表（用于对比）
DAF_theory_list = [DAF_step_max, ...
    1 + 1/sqrt(1 + (f_lin*B0)^2), ...
    1 + 1/sqrt(1 + (f_sin*B0)^2), ...
    1 + 1/sqrt(1 + (f_exp*B0)^2)];

results = struct();
allPassed = true;

for im = 1:4
    fprintf('  [%d/4] %s 模型...', im, modelNames{im});

    % 构造参数结构体
    p = struct();
    p.l = L;  p.d = d;  p.thick = t_w;  p.ne = ne;
    p.A = A;  p.Mtip = Mt;  p.Jtip = Jt;
    p.E = E_mod;  p.rho = rho_val;  p.nu = nu;  p.mu = mu;
    p.c = c_p;  p.k = k_val;  p.alpha = alpha_th;
    p.epsilon = epsilon;  p.T0 = T0_init;
    p.dt = dt_val;  p.t_end = t_end_val;
    p.is_coupled = true;
    p.analysis_type = '热致振动分析';
    p.vsun = vsun;
    p.heat_flux_mode = models{im};
    p.heat_flux_max = I_max;
    p.heat_flux_rise_time = tau_r_vals(im);
    p.heat_flux_start_time = 0;
    p.heat_flux_cyclic = false;
    p.include_gravity = false;
    p.G = E_mod / (2 * (1 + nu));

    tic;
    try
        [t, u, T0_arr, T_cs, extra] = performThermalAnalysis_Enhanced(p);
        elapsed = toc;

        % 提取末端位移 (z 方向, 第 n-3 个自由度)
        n_dof = size(u, 1);
        tip_disp_m = u(n_dof - 3, :);          % m
        tip_disp_mm = tip_disp_m * 1000;        % mm

        % ---- 提取位移分解 ----
        if isfield(extra, 'displacement_info')
            di = extra.displacement_info;
            qs_mean_m  = di.quasi_static_disp;       % 稳态热挠度 (m)
            dyn_amp_m  = di.dynamic_amplitude;       % 动态振幅 (m)
            DAF_fem    = di.amplification_factor;
            max_total_m= di.max_total_disp;          % 最大总位移 (m)
        else
            % 手动分解 (备用)
            stable_start = round(length(t) * 0.8);
            qs_mean_m = mean(tip_disp_m(stable_start:end));
            tip_dyn = tip_disp_m - qs_mean_m;
            dyn_amp_m = (max(tip_dyn(stable_start:end)) - min(tip_dyn(stable_start:end))) / 2;
            max_total_m = max(abs(tip_disp_m(stable_start:end)));
            if abs(qs_mean_m) > 1e-15
                DAF_fem = max_total_m / abs(qs_mean_m);
            else
                DAF_fem = 1;
            end
        end

        % ---- 提取频率 ----
        if isfield(extra, 'frequency_info') && ...
           isfield(extra.frequency_info, 'fft_main_freq_interp')
            f_meas = extra.frequency_info.fft_main_freq_interp;
        else
            f_meas = f1_theory;
        end

        % ---- 提取温度 ----
        if ~isempty(T0_arr)
            T_max = max(T0_arr(:));
            T_tip_end = T0_arr(end, end);
            T_tip_time = T0_arr(:, end);         % 末端节点温度时间序列
        else
            T_max = NaN;
            T_tip_end = NaN;
            T_tip_time = [];
        end

        % ---- 提取热流时间序列 ----
        if isfield(extra, 'heat_flux_info') && ...
           isfield(extra.heat_flux_info, 'history')
            flux_time = extra.heat_flux_info.history(:);
        else
            flux_time = [];
        end

        % 存储结果
        results(im).name       = modelNames{im};
        results(im).model      = models{im};
        results(im).t          = t;
        results(im).tip_m      = tip_disp_m;
        results(im).tip_mm     = tip_disp_mm;
        results(im).qs_mm      = qs_mean_m * 1000;     % mm
        results(im).dyn_mm     = dyn_amp_m * 1000;     % mm
        results(im).max_total_mm = max_total_m * 1000; % mm
        results(im).DAF_fem    = DAF_fem;
        results(im).f_meas     = f_meas;
        results(im).T_max      = T_max;
        results(im).T_tip_end  = T_tip_end;
        results(im).T_time     = T_tip_time;
        results(im).flux       = flux_time;
        results(im).elapsed    = elapsed;
        results(im).error      = '';

        fprintf(' ✓ (%.1fs)\n', elapsed);

    catch ME
        elapsed = toc;
        results(im).name  = modelNames{im};
        results(im).model = models{im};
        results(im).error = ME.message;
        results(im).elapsed = elapsed;
        results(im).tip_m  = []; results(im).tip_mm = [];
        results(im).qs_mm = NaN; results(im).dyn_mm = NaN;
        results(im).max_total_mm = NaN; results(im).DAF_fem = NaN;
        results(im).f_meas = NaN; results(im).T_max = NaN;
        results(im).T_tip_end = NaN; results(im).T_time = [];
        results(im).flux = []; results(im).t = [];
        allPassed = false;
        fprintf(' ✗ 错误: %s\n', ME.message);
    end
end

fprintf('\n');

%% ===== 4. 输出结果汇总表 =====
fprintf('【Step 4/5】结果汇总...\n\n');

fprintf('╔══════════════════════════════════════════════════════════════════════════════════╗\n');
fprintf('║                          TIV 核心计算验证结果                                   ║\n');
fprintf('╠══════════════╤══════════════╤══════════════╤══════════════╤══════════╤══════════╣\n');
fprintf('║ %-12s │ %12s │ %12s │ %12s │ %8s │ %8s ║\n', ...
    '模型', '稳态挠度(mm)', '动态振幅(mm)', '最大总位移(mm)', 'DAF_FEM', 'f₁(Hz)');
fprintf('╟──────────────┼──────────────┼──────────────┼──────────────┼──────────┼──────────╢\n');

for im = 1:4
    r = results(im);
    if isempty(r.error)
        fprintf('║ %-12s │ %12.2f │ %12.4f │ %12.2f │ %8.4f │ %8.4f ║\n', ...
            r.name, r.qs_mm, r.dyn_mm, r.max_total_mm, r.DAF_fem, r.f_meas);
    else
        fprintf('║ %-12s │ %12s │ %12s │ %12s │ %8s │ %8s ║\n', ...
            r.name, 'ERROR', 'ERROR', 'ERROR', '-', '-');
    end
end

fprintf('╠══════════════╧══════════════╧══════════════╧══════════════╧══════════╧══════════╣\n');
fprintf('║  理论参考值                                                                     ║\n');
fprintf('║  f₁ = %.5f Hz  |  τ_th = %.4f s  |  B₀ = %.4f  |  DAF_step = %.4f          ║\n', ...
    f1_theory, tau_th, B0, DAF_step_max);
fprintf('╚══════════════════════════════════════════════════════════════════════════════════╝\n\n');

% 温度与用时汇总
fprintf('── 温度与性能 ──────────────────────────────────────────\n');
fprintf('%-16s %12s %12s %12s\n', '模型', '末端温度(K)', '最高温度(K)', '计算用时(s)');
fprintf('%s\n', repmat('-', 1, 56));
for im = 1:4
    r = results(im);
    if isempty(r.error)
        fprintf('%-16s %12.2f %12.2f %12.1f\n', ...
            r.name, r.T_tip_end, r.T_max, r.elapsed);
    end
end
fprintf('\n');

%% ===== 5. 保存曲线图和导出 CSV =====
fprintf('【Step 5/5】保存图表和数据...\n');

% ---- 5a. 期刊级 Time-Displacement 曲线 (PNG + TIF, 600 DPI) ----
fig = figure('Position', [100, 100, 1400, 600], 'Visible', 'off', 'Color', 'w');

% 期刊配色 (ColorBrewer-inspired, 色盲友好)
journalColors = {
    [0.00 0.00 0.00],   % Black: Step
    [0.00 0.45 0.74],   % Blue: Linear
    [0.85 0.33 0.10],   % Red: Sinusoidal
    [0.00 0.62 0.45]    % Teal: Exponential
};
journalLines = {'-', '--', '-.', ':'};
journalLW    = [2.0, 1.8, 1.8, 1.8];

ax = axes('Parent', fig);
hold(ax, 'on');
legendEntries = {};
for im = 1:4
    r = results(im);
    if isempty(r.error)
        plot(ax, r.t, r.tip_mm, ...
            'Color', journalColors{im}, ...
            'LineStyle', journalLines{im}, ...
            'LineWidth', journalLW(im));
        legendEntries{end+1} = r.name;
    end
end
hold(ax, 'off');

% 期刊标准格式化
xlabel(ax, 'Time (s)', 'FontSize', 16, 'FontName', 'Times New Roman');
ylabel(ax, 'Tip Displacement (mm)', 'FontSize', 16, 'FontName', 'Times New Roman');
title(ax, 'Thermally Induced Vibration — Tip Displacement History', ...
    'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend(ax, legendEntries, 'Location', 'northeast', ...
    'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'off');
grid(ax, 'on');
set(ax, 'FontSize', 13, 'FontName', 'Times New Roman', ...
    'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in');

% 保存 PNG (300 DPI) 和 TIF (600 DPI)
pngPath = fullfile(outputDir, 'time_displacement.png');
tifPath = fullfile(outputDir, 'time_displacement.tif');
exportgraphics(fig, pngPath, 'Resolution', 300, 'ContentType', 'image');
exportgraphics(fig, tifPath, 'Resolution', 600, 'ContentType', 'image');
fprintf('  图表已保存:\n');
fprintf('    PNG (300 DPI): %s\n', pngPath);
fprintf('    TIF (600 DPI): %s\n', tifPath);
close(fig);

% ---- 5b. 导出汇总 CSV ----
csvPath = fullfile(outputDir, 'validation_summary.csv');
fid = fopen(csvPath, 'w', 'n', 'UTF-8');
fprintf(fid, ['model,', ...
    'quasi_static_mm,dynamic_amplitude_mm,max_total_mm,', ...
    'DAF_FEM,DAF_theory,', ...
    'frequency_Hz,theory_frequency_Hz,', ...
    'tip_temperature_K,max_temperature_K,', ...
    'compute_time_s,error\n']);
for im = 1:4
    r = results(im);
    if isempty(r.error)
        fprintf(fid, '%s,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.2f,%.2f,%.2f,\n', ...
            r.model, r.qs_mm, r.dyn_mm, r.max_total_mm, r.DAF_fem, ...
            DAF_theory_list(im), r.f_meas, f1_theory, r.T_tip_end, r.T_max, r.elapsed);
    else
        fprintf(fid, '%s,,,,,,,,,,%s\n', r.model, strrep(r.error, ',', ';'));
    end
end
fclose(fid);
fprintf('  汇总数据已导出: %s\n', csvPath);

% ---- 5c. 导出详细时间序列 (所有成功模型) ----
% 列: time_s, displacement_m, displacement_mm, temperature_K, heat_flux_W_m2
for im = 1:4
    r = results(im);
    if isempty(r.error) && ~isempty(r.t)
        tsPath = fullfile(outputDir, sprintf('timeseries_%s.csv', r.model));

        % 组装数据列
        t_col = r.t(:);
        d_m  = r.tip_m(:);    % displacement_m
        d_mm = r.tip_mm(:);   % displacement_mm

        % 温度 (如果可用)
        if ~isempty(r.T_tip_end) && isfield(r, 'T_time') && ~isempty(r.T_time)
            T_col = r.T_time(:);
        else
            T_col = NaN(size(t_col));
        end

        % 热流 (如果可用)
        if isfield(r, 'flux') && ~isempty(r.flux)
            flux_col = r.flux(:);
        else
            flux_col = NaN(size(t_col));
        end

        T_ts = table(t_col, d_m, d_mm, T_col, flux_col, ...
            'VariableNames', {'time_s', 'displacement_m', 'displacement_mm', ...
                              'temperature_K', 'heat_flux_W_m2'});
        writetable(T_ts, tsPath);
        fprintf('  时间序列已导出: %s (%d 行)\n', tsPath, height(T_ts));
    end
end

%% ===== 完成 =====
nSuccess = sum(cellfun(@(x) isempty(x), {results.error}));
fprintf('\n');
fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║  ✓ 验证完成！%d/4 模型计算成功                          ║\n', nSuccess);
fprintf('║  输出目录: %-45s ║\n', outputDir);
fprintf('╚══════════════════════════════════════════════════════════╝\n');
