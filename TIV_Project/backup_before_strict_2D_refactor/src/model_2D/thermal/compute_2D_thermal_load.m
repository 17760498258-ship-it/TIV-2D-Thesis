function [I_eff, sun_info] = compute_2D_thermal_load(t_vec, pp, sun_angle_deg)
% plate_heat_flux — 二维板热流模型模块
%
% 支持:
%   - 4 种热流模式: step, ramp, sinusoidal, exponential
%   - 太阳入射角 (板面法向量 vs 太阳方向)
%   - 地影过渡 (通过 orbit 子结构体控制)
%
% 输入:
%   t_vec         — 时间向量 (s)
%   pp            — plate_params 输出结构体
%   sun_angle_deg — 太阳入射角 (°), 0=垂直照射, 90=平行
%                   (可选, 默认 0 = 垂直照射)
%
% 输出:
%   I_eff    — 有效热流 (1×nSteps, W/m²), 已包含入射角修正
%   sun_info — 太阳信息结构体
%
% 公式:
%   I_eff(t) = I_sun(t) × sin(θ_sun) × f_penumbra(t)
%   其中 θ_sun 为太阳方向与板面夹角

if nargin < 3
    sun_angle_deg = 0;
end

%% ── 时间热流 (复用独立模块) ─────────────────────────────────────────
p_flux = struct('heat_flux_mode', pp.thermal.heat_mode, ...
    'heat_flux_max', pp.thermal.I_max, ...
    'heat_flux_rise_time', 8.0, ...       % 默认 LEO τ_r
    'heat_flux_start_time', 0, ...
    'heat_flux_cyclic', false);

% 支持通过 pp 覆盖热流参数
if isfield(pp.thermal, 'tau_r')
    p_flux.heat_flux_rise_time = pp.thermal.tau_r;
end
if isfield(pp.thermal, 'cyclic') && pp.thermal.cyclic
    p_flux.heat_flux_cyclic = true;
    if isfield(pp.thermal, 'orbit_period')
        p_flux.orbit_period = pp.thermal.orbit_period;
    end
    if isfield(pp.thermal, 'shadow_ratio')
        p_flux.shadow_ratio = pp.thermal.shadow_ratio;
    end
end

[I_raw, hf_info] = compute_heat_flux_profile(t_vec, p_flux);

%% ── 太阳入射角修正 ──────────────────────────────────────────────────
theta_sun = sun_angle_deg * pi / 180;  % rad
sin_theta = max(sin(theta_sun), 1e-6);  % 避免除零

% 有效热流 = 垂直分量 × 时间历程
I_eff = I_raw * sin_theta;

%% ── 地影过渡 (简化模型) ─────────────────────────────────────────────
% 如果启用周期模式, 计算地影衰减
if p_flux.heat_flux_cyclic
    nSteps = length(t_vec);
    f_penumbra = ones(1, nSteps);
    % 地影衰减已包含在 compute_heat_flux_profile 中
    I_eff = I_eff .* f_penumbra;
end

%% ── 输出信息 ────────────────────────────────────────────────────────
sun_info = struct();
sun_info.theta_deg   = sun_angle_deg;
sun_info.sin_theta   = sin_theta;
sun_info.I_max_raw   = pp.thermal.I_max;
sun_info.I_max_eff   = pp.thermal.I_max * sin_theta;
sun_info.mode        = hf_info.mode;
sun_info.rise_time   = hf_info.rise_time;
sun_info.mean_value  = mean(I_eff);
sun_info.history     = I_eff;
sun_info.raw_history = I_raw;

end

%% 别名
function varargout = compute_2D_thermal_load(varargin)
    [varargout{1:nargout}] = plate_heat_flux(varargin{:});
end
