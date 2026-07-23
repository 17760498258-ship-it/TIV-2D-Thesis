function [I_sun_t, heat_flux_info] = compute_heat_flux_profile(t, params)
% compute_heat_flux_profile — 太阳热流时间历程 (独立模块)
%
% 支持的热流模式:
%   'constant' / 'step'      — 阶跃热流 (瞬间达到最大值)
%   'linear'  / 'ramp'       — 线性渐变 (模拟半影过渡)
%   'sinusoidal'             — 正弦渐变 (平滑过渡)
%   'exponential'            — 指数渐变 (快速上升后趋于平稳)
%
% 支持周期循环模式:
%   设置 params.heat_flux_cyclic = true
%   配合 params.orbit_period 和 params.shadow_ratio 使用
%
% 输入:
%   t      — 时间向量 (s)
%   params — 参数结构体:
%     .heat_flux_max        — 最大热流 (W/m²), 默认 1372
%     .heat_flux_mode       — 热流模式, 默认 'linear'
%     .heat_flux_rise_time  — 上升时间 (s), 默认 100
%     .heat_flux_start_time — 开始时间 (s), 默认 0
%     .heat_flux_cyclic     — 周期循环, 默认 false
%     .orbit_period         — 轨道周期 (s), 默认 5400
%     .shadow_ratio         — 阴影占比, 默认 0.35
%
% 输出:
%   I_sun_t       — 热流时间历程 (1 × nSteps) (W/m²)
%   heat_flux_info — 热流信息结构体
%
% 维度无关: 本函数只依赖时间 t, 与结构空间维度无关
% 一维/二维/三维均可直接调用

%% ── 参数提取 ────────────────────────────────────────────────────────
I_sun_max = 1372;
heat_flux_mode = 'linear';
rise_time = 100;
start_time = 0;
is_cyclic = false;
orbit_period = 5400;
shadow_ratio = 0.35;

if isfield(params, 'heat_flux_max')
    I_sun_max = params.heat_flux_max;
end
if isfield(params, 'heat_flux_mode')
    heat_flux_mode = params.heat_flux_mode;
end
if isfield(params, 'heat_flux_rise_time')
    rise_time = params.heat_flux_rise_time;
end
if isfield(params, 'heat_flux_start_time')
    start_time = params.heat_flux_start_time;
end
if isfield(params, 'heat_flux_cyclic')
    is_cyclic = params.heat_flux_cyclic;
end
if isfield(params, 'orbit_period')
    orbit_period = params.orbit_period;
end
if isfield(params, 'shadow_ratio')
    shadow_ratio = params.shadow_ratio;
end

%% ── 热流时间历程计算 ────────────────────────────────────────────────
tlen = length(t);
I_sun_t = zeros(1, tlen);

% 统一模式名
mode_lower = lower(heat_flux_mode);
if strcmp(mode_lower, 'ramp')
    mode_lower = 'linear';
elseif strcmp(mode_lower, 'step')
    mode_lower = 'constant';
end

switch mode_lower
    case 'constant'
        for i = 1:tlen
            if t(i) >= start_time
                I_sun_t(i) = I_sun_max;
            else
                I_sun_t(i) = 0;
            end
        end

    case 'linear'
        for i = 1:tlen
            ti = t(i);
            if is_cyclic
                t_in_cycle = mod(ti, orbit_period);
                shadow_time = orbit_period * shadow_ratio;
                penumbra_time = rise_time;
                if t_in_cycle < shadow_time - penumbra_time
                    I_sun_t(i) = 0;
                elseif t_in_cycle < shadow_time
                    tau = (t_in_cycle - (shadow_time - penumbra_time)) / penumbra_time;
                    I_sun_t(i) = I_sun_max * tau;
                elseif t_in_cycle < orbit_period - penumbra_time
                    I_sun_t(i) = I_sun_max;
                else
                    tau = (orbit_period - t_in_cycle) / penumbra_time;
                    I_sun_t(i) = I_sun_max * tau;
                end
            else
                if ti < start_time
                    I_sun_t(i) = 0;
                elseif ti < start_time + rise_time
                    tau = (ti - start_time) / rise_time;
                    I_sun_t(i) = I_sun_max * tau;
                else
                    I_sun_t(i) = I_sun_max;
                end
            end
        end

    case 'sinusoidal'
        for i = 1:tlen
            ti = t(i);
            if ti < start_time
                I_sun_t(i) = 0;
            elseif ti < start_time + rise_time
                tau = (ti - start_time) / rise_time;
                I_sun_t(i) = I_sun_max * sin(pi/2 * tau);
            else
                I_sun_t(i) = I_sun_max;
            end
        end

    case 'exponential'
        time_const = rise_time / 4;
        for i = 1:tlen
            ti = t(i);
            if ti < start_time
                I_sun_t(i) = 0;
            elseif ti < start_time + rise_time
                tau = (ti - start_time) / time_const;
                I_sun_t(i) = I_sun_max * (1 - exp(-tau));
            else
                I_sun_t(i) = I_sun_max;
            end
        end

    otherwise
        I_sun_t(:) = I_sun_max;
end

%% ── 统计信息 ────────────────────────────────────────────────────────
heat_flux_info = struct();
heat_flux_info.mode = heat_flux_mode;
heat_flux_info.max_value = I_sun_max;
heat_flux_info.rise_time = rise_time;
heat_flux_info.start_time = start_time;
heat_flux_info.is_cyclic = is_cyclic;
heat_flux_info.history = I_sun_t;
heat_flux_info.time = t;
heat_flux_info.mean_value = mean(I_sun_t);
heat_flux_info.max_actual = max(I_sun_t);
heat_flux_info.min_actual = min(I_sun_t);
heat_flux_info.std_value = std(I_sun_t);

if length(t) > 1
    dt_val = t(2) - t(1);
    dI_dt = zeros(1, tlen);
    dI_dt(1) = (I_sun_t(2) - I_sun_t(1)) / dt_val;
    dI_dt(end) = (I_sun_t(end) - I_sun_t(end-1)) / dt_val;
    for i = 2:tlen-1
        dI_dt(i) = (I_sun_t(i+1) - I_sun_t(i-1)) / (2*dt_val);
    end
    heat_flux_info.rate_history = dI_dt;
    heat_flux_info.max_rate = max(abs(dI_dt));
else
    heat_flux_info.max_rate = 0;
    heat_flux_info.rate_history = 0;
end

heat_flux_info.total_energy = trapz(t, I_sun_t);

end
