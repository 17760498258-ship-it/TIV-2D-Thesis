function sep = compute_separation_metrics(tip_disp, quasi_static, t, Boley_number)
% compute_separation_metrics — 动静态分离量化指标 (v21 新增)
%
% 参考文献:
%   Han Ruoyu (2022). 环形天线热-结构分析与优化研究.
%   — RMS分离比 η = RMS_dyn / RMS_st 作为标准化TIV指标
%
%   Wang J, et al. (2022). Acta Astronautica.
%   — DAF = u_max / u_static_mean 实验提取方法
%
% 输入:
%   tip_disp     — 总端部位移时程 (m)
%   quasi_static — 准静态位移时程 (m)
%   t            — 时间向量 (s)
%   Boley_number — Boley数 (可选, 用于理论DAF)
%
% 输出:
%   sep — 结构体: .RMS_static, .RMS_dynamic, .RMS_ratio,
%         .DAF_extracted, .DAF_theory, .energy_static,
%         .energy_dynamic, .separation_class, .TIV_alert

sep = struct();

% 稳态区间 (后30%)
tlen = length(t);
ss_start = max(1, round(tlen * 0.7));
ss_end = tlen;

% 动态分量
tip_dynamic = tip_disp - quasi_static;

% RMS 计算 (稳态区间)
RMS_static  = std(quasi_static(ss_start:ss_end));
RMS_dynamic = std(tip_dynamic(ss_start:ss_end));
RMS_total   = std(tip_disp(ss_start:ss_end));

% 分离比 η (Han 2022)
if RMS_static > 1e-12
    sep.RMS_ratio = RMS_dynamic / RMS_static;
else
    sep.RMS_ratio = Inf;
end

% DAF 提取 (Wang 2022 方法)
u_static_mean = mean(quasi_static(ss_start:ss_end));
u_max = max(abs(tip_disp(ss_start:ss_end)));
if abs(u_static_mean) > 1e-12
    sep.DAF_extracted = u_max / abs(u_static_mean);
else
    sep.DAF_extracted = 1.0;
end

% 理论 DAF
if nargin >= 4 && Boley_number > 0
    sep.DAF_theory = 1 + 1 / sqrt(1 + Boley_number^2);
else
    sep.DAF_theory = NaN;
end

% DAF 误差
if ~isnan(sep.DAF_theory)
    sep.DAF_error_pct = abs(sep.DAF_extracted - sep.DAF_theory) / max(sep.DAF_theory, 1e-6) * 100;
else
    sep.DAF_error_pct = NaN;
end

% 能量分配 (基于RMS² ∝ 能量)
E_static  = RMS_static^2;
E_dynamic = RMS_dynamic^2;
E_total   = E_static + E_dynamic;
if E_total > 1e-20
    sep.energy_static  = E_static / E_total * 100;  % 百分比
    sep.energy_dynamic = E_dynamic / E_total * 100;
else
    sep.energy_static  = 100;
    sep.energy_dynamic = 0;
end

% 分离等级判定 (Han 2022 标准)
if sep.RMS_ratio < 0.1
    sep.separation_class = '准静态主导';
    sep.TIV_alert = false;
    sep.alert_color = [0.2, 0.6, 0.2];  % 绿色
elseif sep.RMS_ratio < 0.5
    sep.separation_class = '混合响应';
    sep.TIV_alert = true;
    sep.alert_color = [0.9, 0.7, 0.1];  % 黄色
else
    sep.separation_class = '动态显著 ⚠';
    sep.TIV_alert = true;
    sep.alert_color = [0.8, 0.2, 0.2];  % 红色
end

% 存储分量
sep.RMS_static  = RMS_static;
sep.RMS_dynamic = RMS_dynamic;
sep.RMS_total   = RMS_total;
sep.u_static_mean = u_static_mean;
sep.u_max = u_max;
sep.tip_dynamic = tip_dynamic;

% 峰值统计
sep.dynamic_peak_to_peak = max(tip_dynamic(ss_start:ss_end)) - min(tip_dynamic(ss_start:ss_end));
sep.static_range = max(quasi_static(ss_start:ss_end)) - min(quasi_static(ss_start:ss_end));
end
