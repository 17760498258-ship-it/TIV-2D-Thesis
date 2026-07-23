function [dt_new, info] = adapt_time_step(dt_curr, T0_new, T0_old, params)
% adapt_time_step — 自适应时间步长控制器 (v21 新增)
%
% 参考文献:
%   丁勇, 薛明德 (2002). 空间结构瞬态温度场的Fourier-有限元分析.
%   — 截面温差约1min达90%稳态 → 初始阶段需精细步长
%
%   段进 (2007). 大型空间结构热-动力学耦合有限元分析. 清华大学博士论文.
%   — Wilson-θ法 + 自适应步长策略
%
% 输入:
%   dt_curr — 当前步长 (s)
%   T0_new  — 当前步平均温度 (K), [1 × nNodes]
%   T0_old  — 上一步平均温度 (K)
%   params  — 参数结构体 (.dt 为基准步长)
%
% 输出:
%   dt_new — 新步长 (s)
%   info   — 结构体: .dT_max, .action, .reason

info = struct();
info.dT_max = 0;
info.action = 'hold';
info.reason = '';

% 基准步长
if isfield(params, 'dt')
    dt_base = params.dt;
else
    dt_base = 0.25;
end

% 步长范围
dt_min = dt_base * 0.2;
dt_max = dt_base * 5.0;

% 自适应开关
if ~isfield(params, 'use_adaptive_dt') || ~params.use_adaptive_dt
    dt_new = dt_curr;
    info.reason = '自适应关闭 — 使用固定步长';
    return;
end

% 计算温度变化
if isempty(T0_old) || isempty(T0_new)
    dt_new = dt_curr;
    info.reason = '首步 — 使用基准步长';
    return;
end

dT = abs(T0_new - T0_old);
dT_max = max(dT(:));
info.dT_max = dT_max;

% 阈值 (基于材料热特性自适应)
if isfield(params, 'k') && isfield(params, 'rho') && isfield(params, 'c')
    R = params.d / 2;
    tau_cond = params.rho * params.c * R^2 / params.k;
    T_threshold_high = max(0.5, 5.0 / max(tau_cond, 1));  % 快速加热阈值
    T_threshold_low  = T_threshold_high * 0.05;             % 慢速加热阈值
else
    T_threshold_high = 1.0;
    T_threshold_low  = 0.05;
end

% 自适应逻辑
if dT_max > T_threshold_high
    % 温度变化快 → 减小步长
    dt_new = dt_curr / 1.5;
    info.action = 'reduce';
    info.reason = sprintf('dT_max=%.2fK > %.2fK → 减小步长', dT_max, T_threshold_high);
elseif dT_max < T_threshold_low
    % 温度变化慢 → 增大步长
    dt_new = dt_curr * 1.2;
    info.action = 'increase';
    info.reason = sprintf('dT_max=%.4fK < %.4fK → 增大步长', dT_max, T_threshold_low);
else
    % 适中 → 保持
    dt_new = dt_curr;
    info.action = 'hold';
    info.reason = sprintf('dT_max=%.3fK 在范围内 → 保持步长', dT_max);
end

% 钳制范围
dt_new = max(dt_min, min(dt_max, dt_new));
if dt_new ~= dt_curr && (dt_new == dt_min || dt_new == dt_max)
    info.reason = [info.reason, ' (已达边界)'];
end

info.dt_new = dt_new;
info.dt_base = dt_base;
info.dt_min = dt_min;
info.dt_max = dt_max;
end
