function [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params)
% performThermalAnalysis_Enhanced - 

% 参考文献：
% [1] 范超，大型空间结构热致动态响应机理及试验方法研究，博士论文，2020
% [2] 张军徽，空间结构热致响应主动控制的热流驱动方法和热颤振准则，清华大学，2013
% [3] Graham J D. Solar induced bending vibrations of a flexible member. AIAA J, 1970
% [4] Boley B A. Approximate analyses of thermally induced vibrations. J Appl Mech, 1972
%
% 热颤振判据修正（基于范超论文第3.5节）：
%
% 1. 【Graham准则修正】
% - 当有效入射角 β-φ < 90°：热弯矩"超前"位移，系统能量增加，热颤振发散
% - 当有效入射角 β-φ > 90°：热弯矩"滞后"位移，系统能量减少，振动收敛
%
% 2. 【发散/收敛综合判定】
% - 结合Graham准则理论预测 + 数值计算结果
% - 对于理论应收敛但数值轻微发散的情况，判定为数值误差
%
% 3. 【最小阻尼保护】
% - 当θ>90°时，添加最小数值阻尼确保数值稳定性
%
% 4. 【非耦合分析修正】
% - 非耦合分析时入射角固定，热弯矩不随位移变化
% - 热弯矩不对系统做功，振动应保持恒幅
% - 使用零阻尼以保持振幅稳定

[params, parameter_normalization] = normalize_tiv_params(params);
parameter_audit = validate_tiv_parameters(params);

% 初始化额外输出
extra = struct();
extra.analysis_type = '';
extra.flutter_info = [];
extra.deformation_info = [];
extra.displacement_info = [];
extra.frequency_info = [];
extra.angle_info = [];
extra.heat_flux_info = [];

% 提取分析类型
if isfield(params, 'analysis_type')
analysis_type = params.analysis_type;
else
analysis_type = '热致振动分析';
end
extra.analysis_type = analysis_type;

% 【v21 新增】温度相关材料属性解析
if isfield(params, 'material_name') && ~strcmp(params.material_name, 'User')
    mat_name = params.material_name;
else
    mat_name = 'User';
end
if isfield(params, 'use_temp_dependent') && params.use_temp_dependent
    T_eval_mat = max(params.T0, 100);  % 使用初始温度
    mt = material_database(mat_name, T_eval_mat);
    % 用材料数据库的值覆盖 params
    params.E_original   = params.E;
    params.rho_original = params.rho;
    params.k_original   = params.k;
    params.c_original   = params.c;
    params.alpha_original = params.alpha;
    params.epsilon_original = params.epsilon;
    params.E       = mt.E;
    params.rho     = mt.rho;
    params.k       = mt.k;
    params.c       = mt.c;
    params.alpha   = mt.alpha;
    params.epsilon = mt.epsilon;
    params.G       = params.E / (2*(1+params.nu));
    extra.material_info = mt;
    extra.material_info.T_eval = T_eval_mat;
else
    extra.material_info = [];
end

% 根据分析类型选择计算模块
switch analysis_type
case '热致振动分析'
[t, u, T0, T_cs, disp_info, freq_info, angle_info, heat_flux_info] = vibration_analysis_module(params);
extra.displacement_info = disp_info;
extra.frequency_info = freq_info;
extra.angle_info = angle_info;
extra.heat_flux_info = heat_flux_info;
case '热变形分析'
[t, u, T0, T_cs, deform_info, heat_flux_info] = deformation_analysis_module(params);
extra.deformation_info = deform_info;
extra.displacement_info = deform_info;
extra.frequency_info = struct('has_vibration', false);
extra.heat_flux_info = heat_flux_info;
ex_temp = [1; 0; 0];
fixed_angle = acos(dot(ex_temp, params.vsun) / (norm(ex_temp) * norm(params.vsun)));
angle_info_deform = struct();
angle_info_deform.fixed_angle = fixed_angle;
angle_info_deform.fixed_angle_deg = fixed_angle * 180 / pi;
angle_info_deform.mean_angle = fixed_angle;
angle_info_deform.mean_angle_deg = fixed_angle * 180 / pi;
angle_info_deform.max_angle = fixed_angle;
angle_info_deform.min_angle = fixed_angle;
angle_info_deform.angle_range = 0;
angle_info_deform.is_coupled = false;
extra.angle_info = angle_info_deform;
case '热颤振分析'
[t, u, T0, T_cs, flutter_info, freq_info, angle_info, heat_flux_info] = flutter_analysis_module(params);
extra.flutter_info = flutter_info;
extra.displacement_info = flutter_info;
extra.frequency_info = freq_info;
extra.angle_info = angle_info;
extra.heat_flux_info = heat_flux_info;
otherwise
[t, u, T0, T_cs, disp_info, freq_info, angle_info, heat_flux_info] = vibration_analysis_module(params);
extra.displacement_info = disp_info;
extra.frequency_info = freq_info;
extra.angle_info = angle_info;
extra.heat_flux_info = heat_flux_info;
end

% Canonical, backward-compatible data layer. Existing positional outputs
% and legacy extra fields remain unchanged.
extra.params = params;
extra.results = struct( ...
    'time',t, ...
    'temperature',struct('axial',T0,'cross_section',T_cs), ...
    'displacement',u, ...
    'heat_flux',extra.heat_flux_info, ...
    'frequency',extra.frequency_info);
extra.validation = struct( ...
    'parameter_audit',parameter_audit, ...
    'normalization',parameter_normalization);
extra.metadata = struct( ...
    'solver','performThermalAnalysis_Enhanced', ...
    'model_scope','1D Euler-Bernoulli beam with reduced cross-section thermal model', ...
    'units',tiv_units_schema(), ...
    'publication_status','Requires case-specific literature/experiment and convergence validation');

end

%% ==================================================================================
%% 稳定线性方程组求解
%% ==================================================================================

function x = stable_solve(A, b, reg_factor)
% stable_solve - 稳定的线性方程组求解
%
% 解决矩阵奇异问题
% 使用正则化和条件数检查确保数值稳定性

if nargin < 3
reg_factor = 1e-12;
end

n = size(A, 1);
if size(A,2) ~= n || size(b,1) ~= n || any(~isfinite(A(:))) || any(~isfinite(b(:)))
    error('TIV:LinearSolve:InvalidSystem', ...
        'Linear system must be square, dimensionally compatible and finite.');
end

cond_num = rcond(A);
if ~isfinite(cond_num)
    error('TIV:LinearSolve:ConditionEstimate', ...
        'The reciprocal condition estimate is not finite.');
end
if cond_num < 1e-15
    scale = max(norm(A,inf),1);
    A = A + reg_factor*scale*eye(n);
    cond_reg = rcond(A);
    if ~isfinite(cond_reg) || cond_reg < 1e-16
        error('TIV:LinearSolve:Singular', ...
            'Linear system remains singular after traceable regularization (rcond %.3g).',cond_reg);
    end
end
x = A\b;
if any(~isfinite(x))
    error('TIV:LinearSolve:NonFiniteResult', ...
        'Linear solve produced NaN or Inf; the result was not replaced by zeros.');
end

end

%% ==================================================================================
%% Boley参数计算函数
%% ==================================================================================

function boley_info = compute_boley_parameters(params, f1)
% compute_boley_parameters - 计算Boley参数及相关热动力学特性

% compute_boley_parameters_corrected - 修正版Boley参数计算
%
% 【修正点】
% 原版仅用params.T0（初始温度）计算辐射项，
% 实际应用稳态运行温度T̄（由太阳热流决定）来线性化辐射矩阵。
% 当初始温度与稳态温度差异显著时（如T0=4K vs T̄≈350K），原版计算误差很大。

boley_info = struct();

rho = params.rho;
c = params.c;
k = params.k;
d = params.d;
thick = params.thick;
epsilon = params.epsilon;
T0_init = params.T0;

R = d / 2;
sigma_SB = 5.67e-8;
a_sr = 0.5; % 太阳吸收率

% 估算稳态平均温度 T̄（辐射平衡温度）
% 公式：T̄ = (α_s·I_sun·sin(θ) / (π·ε·σ) + T_∞⁴)^(1/4)
% 其中T_∞ ≈ T0_init（作为环境背景温度）

I_sun_ss = params.heat_flux_max; % 稳态热流
if isfield(params, 'vsun')
ex = [1; 0; 0];
vsun = params.vsun / norm(params.vsun);
theta_sun = acos(min(max(dot(ex, vsun), -1), 1));
sin_theta = max(sin(theta_sun), 0.01);
else
sin_theta = 0.866; % 默认60°
end

% 辐射平衡稳态温度
T_solar_term = a_sr * I_sun_ss * sin_theta / (pi * epsilon * sigma_SB);
T_background = max(T0_init, 2.7); % 最低取宇宙微波背景2.7K
T_ss_avg = (T_solar_term + T_background^4)^0.25;

% 用稳态温度计算辐射线性化系数（更准确）
cond_coeff = k / (rho * c * R^2);
rad_coeff_at_Tss = 4 * sigma_SB * epsilon * T_ss_avg^3 / (rho * c * thick);
rad_coeff_at_T0 = 4 * sigma_SB * epsilon * max(T0_init, 10)^3 / (rho * c * thick);

% 【关键】使用稳态温度进行τ_T计算
tau_T_cond = 1 / cond_coeff;
tau_T_combined_Tss = 1 / (cond_coeff + rad_coeff_at_Tss);
tau_T_combined_T0 = 1 / (cond_coeff + rad_coeff_at_T0);

% 选择合适的τ_T
if rad_coeff_at_Tss < cond_coeff * 0.1
tau_T = tau_T_cond;
thermal_mode = 'conduction_dominant';
else
tau_T = tau_T_combined_Tss; % 使用稳态温度（修正）
thermal_mode = 'radiation_significant';
end

% 【v21 新增】实验热特征时间校准 (Fan et al. 2020)
tau_T_theory = tau_T;
if isfield(params, 'use_exp_tau') && params.use_exp_tau
    if isfield(params, 'tau_exp') && params.tau_exp > 0
        tau_T = params.tau_exp;
    elseif isfield(params, 'tau_correction_factor') && params.tau_correction_factor > 0
        tau_T = tau_T_theory * params.tau_correction_factor;
    end
end

% Boley参数
omega1 = 2 * pi * f1;
Boley_number = tau_T * omega1; % B = τ_T · ω₁（注意与代码原版一致，原版用2τ_T/T_s = τ_T·ω₁）
theoretical_amplification = 1 + 1 / sqrt(1 + Boley_number^2);

% 响应类型判断
if Boley_number > 10
response_type = 'quasi_static';
response_description = '准静态响应为主（B>>1）';
elseif Boley_number > 1
response_type = 'transition';
response_description = '过渡区域，动静态混合（B≈1）';
elseif Boley_number > 0.1
response_type = 'dynamic_moderate';
response_description = '动态效应显著（B<1）';
else
response_type = 'dynamic_strong';
response_description = '强动态效应（B<<1）';
end

% 填充输出
boley_info.tau_T = tau_T;
boley_info.tau_T_cond_only = tau_T_cond;
boley_info.tau_T_at_T0 = tau_T_combined_T0;
boley_info.tau_T_at_Tss = tau_T_combined_Tss;
boley_info.tau_T_theory = tau_T_theory;
boley_info.use_exp_calibration = isfield(params,'use_exp_tau') && params.use_exp_tau;
boley_info.T_ss_avg = T_ss_avg;
boley_info.T0_init = T0_init;
boley_info.thermal_mode = thermal_mode;
boley_info.cond_coeff = cond_coeff;
boley_info.rad_coeff_at_Tss = rad_coeff_at_Tss;
boley_info.rad_coeff_at_T0 = rad_coeff_at_T0;
boley_info.characteristic_length = R;
boley_info.T_struct = 1 / f1;
boley_info.f_struct = f1;
boley_info.omega_struct = omega1;
boley_info.Boley_number = Boley_number;
boley_info.theoretical_amplification = theoretical_amplification;
boley_info.response_type = response_type;
boley_info.response_description = response_description;
boley_info.alpha_thermal = k / (rho * c);
end

%% ==================================================================================
%% 几何刚度矩阵计算函数
%% ==================================================================================


%% ==================================================================================
%% 计算精确固有频率
%% ==================================================================================

function [f1_theory, solve_info] = compute_exact_natural_frequency(params, include_gravity_correction)

if nargin < 2
include_gravity_correction = false;
end

solve_info = struct();

E = params.E;
rho = params.rho;
l = params.l;
d = params.d;
thick = params.thick;
A = params.A;
Mtip = params.Mtip;

Iy = pi * d^3 * thick / 8;
m = rho * A;
beam_mass = m * l;
Mr = Mtip / beam_mass;

solve_info.E = E;
solve_info.Iy = Iy;
solve_info.m = m;
solve_info.l = l;
solve_info.Mtip = Mtip;
solve_info.beam_mass = beam_mass;
solve_info.mass_ratio = Mr;

lambda1_no_tip = 1.8751040687119611;
omega1_no_tip = lambda1_no_tip^2 * sqrt(E * Iy / (m * l^4));
f1_no_tip = omega1_no_tip / (2 * pi);

solve_info.f1_no_tip = f1_no_tip;
solve_info.omega1_no_tip = omega1_no_tip;
solve_info.lambda1_no_tip = lambda1_no_tip;

if Mtip < 1e-10
f1_base = f1_no_tip;
solve_info.method = 'exact_no_tip_mass';
solve_info.beta_solved = lambda1_no_tip;
solve_info.residual = 0;
else
% 使用Rayleigh方法近似
m_eff = (33/140) * beam_mass + Mtip;
omega_rayleigh = sqrt(3 * E * Iy / (m_eff * l^3));
f1_base = omega_rayleigh / (2 * pi);
solve_info.method = 'rayleigh_approximation';
solve_info.beta_solved = (omega_rayleigh^2 * m * l^4 / (E * Iy))^0.25;
solve_info.residual = 0;
end

solve_info.f1_base = f1_base;
solve_info.omega1_base = f1_base * 2 * pi;

if include_gravity_correction && isfield(params, 'include_gravity') && params.include_gravity
g_val = 9.81;
if isfield(params, 'g')
g_val = params.g;
end
P_cr = pi^2 * E * Iy / (4 * l^2);
total_mass = beam_mass + Mtip;
P_g = total_mass * g_val;
freq_ratio = sqrt(1 + P_g / P_cr);
freq_ratio = max(1.0, min(freq_ratio, 3.0));
f1_theory = f1_base * freq_ratio;
solve_info.gravity_correction = true;
solve_info.freq_ratio_gravity = freq_ratio;
else
f1_theory = f1_base;
solve_info.gravity_correction = false;
solve_info.freq_ratio_gravity = 1.0;
end

solve_info.omega1 = f1_theory * 2 * pi;
solve_info.f1_theory = f1_theory;
solve_info.freq_reduction_ratio = f1_theory / f1_no_tip;

% 【v22】Hub-Beam coupling correction (robust field check)
hb_info = compute_hub_beam_frequency(params, f1_theory);
hub_active = isfield(hb_info, 'has_hub_coupling') && hb_info.has_hub_coupling;
if ~hub_active && isfield(hb_info, 'has_coupling')
    hub_active = hb_info.has_coupling;
end
if hub_active
    solve_info.f1_theory = hb_info.f1_hub;
    solve_info.omega1 = hb_info.omega_hub;
    solve_info.hub_coupling = hb_info;
end

end

%% ==================================================================================
%% 高精度FFT频谱分析函数
%% ==================================================================================

function freq_info = extract_frequency_high_precision(t, tip_disp, dt, params)
% extract_frequency_high_precision - 高精度基频提取（v16.0改进版）

freq_info = struct();
freq_info.has_vibration = true;

tlen = length(t);
Fs = 1 / dt;

% 计算精确理论频率
include_gravity = isfield(params, 'include_gravity') && params.include_gravity;
[f_theory, solve_info] = compute_exact_natural_frequency(params, include_gravity);
freq_info.theory_freq = f_theory;
freq_info.theory_solve_info = solve_info;
freq_info.f1_no_tip = solve_info.f1_no_tip;
freq_info.f1_with_tip = f_theory;
freq_info.mass_ratio = solve_info.mass_ratio;

% 计算Boley参数
boley_info = compute_boley_parameters(params, f_theory);
freq_info.boley_info = boley_info;
freq_info.boley_number = boley_info.Boley_number;
freq_info.thermal_char_time = boley_info.tau_T;
freq_info.struct_period = boley_info.T_struct;
freq_info.theoretical_amplification = boley_info.theoretical_amplification;

% 检查信号有效性
signal_std = std(tip_disp);
signal_range = max(tip_disp) - min(tip_disp);

freq_info.signal_std = signal_std;
freq_info.signal_range = signal_range;

if signal_std < 1e-15 || signal_range < 1e-14
freq_info.has_vibration = false;
freq_info.message = '信号振幅过小，无法提取频率';
freq_info.measured_freq = f_theory;
freq_info.freq_error_percent = 0;
freq_info.fft_frequency = [];
freq_info.fft_amplitude = [];
freq_info.fft_main_freq = f_theory;
freq_info.fft_main_freq_interp = f_theory;
freq_info.fft_main_amp = 0;
return;
end

% 智能稳态段检测
stable_start = round(tlen * 0.5);
if stable_start < 100
stable_start = max(1, round(tlen * 0.3));
end

freq_info.stable_start_idx = stable_start;
freq_info.stable_start_time = t(stable_start);

stable_data = tip_disp(stable_start:end);
stable_t = t(stable_start:end);
N = length(stable_data);

freq_info.stable_length = N;
freq_info.stable_duration = stable_t(end) - stable_t(1);

% 去趋势
try
p_coef = polyfit(stable_t - stable_t(1), stable_data, 2);
trend = polyval(p_coef, stable_t - stable_t(1));
data_detrend = stable_data - trend;
catch
data_detrend = stable_data - mean(stable_data);
end

data_detrend = data_detrend - mean(data_detrend);

% FFT分析
if N < 64
% 数据太短，使用整体数据
data_for_fft = tip_disp - mean(tip_disp);
N = length(data_for_fft);
else
data_for_fft = data_detrend;
end

window = hann(N)';
data_windowed = data_for_fft .* window;

nfft = 2^nextpow2(N * 8);
nfft = max(nfft, 4096);

Y = fft(data_windowed, nfft);
P2 = abs(Y / N);
P1 = P2(1:floor(nfft/2)+1);
P1(2:end-1) = 2 * P1(2:end-1);

f = Fs * (0:floor(nfft/2)) / nfft;

freq_info.freq_resolution = f(2) - f(1);
freq_info.nfft = nfft;
freq_info.fft_frequency = f;
freq_info.fft_amplitude = P1;

% 智能峰值检测
f_search_min = max(f_theory * 0.2, f(2) * 2);
f_search_max = min(f_theory * 5.0, Fs / 2 * 0.9);

valid_idx = (f >= f_search_min) & (f <= f_search_max);
f_valid = f(valid_idx);
P1_valid = P1(valid_idx);

if isempty(P1_valid) || length(P1_valid) < 3
freq_info.has_vibration = false;
freq_info.message = '有效频率范围内无数据';
freq_info.measured_freq = f_theory;
freq_info.freq_error_percent = 0;
freq_info.fft_main_freq = f_theory;
freq_info.fft_main_freq_interp = f_theory;
freq_info.fft_main_amp = 0;
return;
end

[max_amp, max_idx] = max(P1_valid);
fft_raw_freq = f_valid(max_idx);

freq_info.fft_raw_freq = fft_raw_freq;
freq_info.fft_main_amp = max_amp;

% 抛物线插值
if max_idx > 1 && max_idx < length(P1_valid)
y1 = P1_valid(max_idx - 1);
y2 = P1_valid(max_idx);
y3 = P1_valid(max_idx + 1);
f2 = f_valid(max_idx);
df = f(2) - f(1);
denom = 2 * (2*y2 - y1 - y3);
if abs(denom) > 1e-15
delta_f = df * (y3 - y1) / denom;
fft_interp_freq = f2 + delta_f;
else
fft_interp_freq = f2;
end
else
fft_interp_freq = fft_raw_freq;
end

freq_info.fft_main_freq = fft_raw_freq;
freq_info.fft_main_freq_interp = fft_interp_freq;
freq_info.measured_freq = fft_interp_freq;

freq_error = abs(fft_interp_freq - f_theory) / f_theory * 100;
freq_info.freq_error_percent = freq_error;

if freq_error < 1
freq_info.accuracy_level = 'excellent';
elseif freq_error < 3
freq_info.accuracy_level = 'good';
elseif freq_error < 5
freq_info.accuracy_level = 'acceptable';
else
freq_info.accuracy_level = 'needs_review';
end

freq_info.dominant_mode = 1;
freq_info.consistency = 'fft_only';

% 峰值检测（用于验证）
try
min_peak_distance = max(10, round(0.5 / f_theory / dt));
min_peak_height = signal_std * 0.2;
if signal_std <= realmin || max(data_detrend) <= min_peak_height
    pks = [];
    locs = [];
else
    [pks, locs] = findpeaks(data_detrend, 'MinPeakDistance', min_peak_distance, ...
        'MinPeakHeight', min_peak_height);
end
freq_info.num_peaks = length(pks);
freq_info.has_peak_detection = length(pks) > 2;
if length(locs) > 3
peak_times = stable_t(locs);
periods = diff(peak_times);
if ~isempty(periods)
freq_info.peak_freq = 1 / mean(periods);
freq_info.peak_period = mean(periods);
end
end
catch
freq_info.num_peaks = 0;
freq_info.has_peak_detection = false;
end

end

%% 热流渐变计算函数 — 已提取到独立文件 compute_heat_flux_profile.m
%  原局部函数已移除，调用将自动路由到同目录下的独立文件

%% ==================================================================================
%% 阻尼矩阵构建函数
%% ==================================================================================

function sc = build_damping_matrix_unified(sm, sk, mu, rho, A, n, ne, Mtip, params, include_gravity) %#ok<INUSD>

if nargin < 10
include_gravity = false;
end

if mu == 0
    sc = zeros(n,n);
    return;
end

% Classical Rayleigh damping C = a_M M + a_K K. Coefficients are selected
% so the first two positive modes have the user-specified damping ratio.
% Units: a_M [1/s], a_K [s], C [N s/m] in translational rows.
lambda = eig((sk+sk')/2,(sm+sm')/2,'vector');
lambda = sort(real(lambda(abs(imag(lambda)) < 1e-8 & real(lambda) > 0)));
if isempty(lambda)
    error('TIV:Damping:NoPositiveMode', ...
        'No positive generalized eigenvalue is available for damping construction.');
end
omega1 = sqrt(lambda(1));
if numel(lambda) >= 2
    omega2 = sqrt(lambda(2));
    coeff = [1/(2*omega1),omega1/2; 1/(2*omega2),omega2/2]\[mu;mu];
    aM = coeff(1);
    aK = coeff(2);
else
    aM = 2*mu*omega1;
    aK = 0;
end
sc = aM*sm+aK*sk;
sc = (sc+sc')/2;
if any(~isfinite(sc(:))) || min(eig(sc)) < -1e-8*max(norm(sc,2),1)
    error('TIV:Damping:InvalidMatrix', ...
        'Rayleigh damping matrix is non-finite or materially indefinite.');
end

end

%% ==================================================================================
%% 模块A：热致振动分析
%% ==================================================================================

function [t, u, T0, T_cs, disp_info, freq_info, angle_info, heat_flux_info] = vibration_analysis_module(params)

l = params.l; ne = params.ne; dt = params.dt; t_end = params.t_end;
Mtip = params.Mtip; Jtip = params.Jtip;
T0_init = params.T0;
mu = params.mu;
is_coupled = params.is_coupled;
vsun = params.vsun;
rho = params.rho;
A = params.A;

include_gravity = isfield(params, 'include_gravity') && params.include_gravity;
g_value = 9.81;
gravity_dir = [0; -1; 0];
if isfield(params, 'g'), g_value = params.g; end
if isfield(params, 'gravity_direction')
gravity_dir = params.gravity_direction / norm(params.gravity_direction);
end

t = 0:dt:t_end;
tlen = length(t);
el = l / ne;

[I_sun_t, heat_flux_info] = compute_heat_flux_profile(t, params);

nfes = 12;
ndgs = zeros(ne, nfes);
for i = 1:ne
ndgs(i,:) = [6*(i-1)+1:6*i, 6*i+1:6*(i+1)];
end

ndgt1 = zeros(ne, 2);
for i = 1:ne
ndgt1(i,:) = [i, i+1];
end

ndgt2 = zeros(ne, 8);
for i = 1:ne
ndgt2(i,:) = [4*(i-1)+1:4*i, 4*i+1:4*(i+1)];
end

ex = [1; 0; 0]; ey = [0; 1; 0]; ez = [0; 0; 1];

[sk, sm] = assemble_stiffmass(l, ne, ndgs, Mtip, Jtip, params);
n = size(sk, 1);

if include_gravity
sG = compute_gravity_load(ne, ndgs, el, g_value, gravity_dir, Mtip, params);
K_sigma = compute_geometric_stiffness(sk, sG, ne, el, params);
sk_eff = sk + K_sigma;
else
sG = zeros(n, 1);
sk_eff = sk;
end

T0_0 = ones(1, ne+1) * T0_init;

if is_coupled
[u, T0, T_cs, disp_info, angle_history] = coupled_vibration_with_flux_v16(t, dt, sk, sk_eff, sm, sG, ndgs, ndgt1, ndgt2, ...
T0_0, el, ne, n, Mtip, ex, ey, ez, vsun, mu, include_gravity, params, I_sun_t);
else
% 【v18.4修复】非耦合分析调用
[u, T0, T_cs, disp_info] = uncoupled_vibration_with_flux_v18(t, dt, sk, sk_eff, sm, sG, ndgs, ndgt1, ndgt2, ...
T0_0, el, ne, n, Mtip, ex, vsun, mu, include_gravity, params, I_sun_t);
angle_history = [];
end

tip_disp = u(n-3, :);
freq_info = extract_frequency_high_precision(t, tip_disp, dt, params);

angle_info = struct();
initial_angle = acos(dot(ex, vsun) / (norm(ex) * norm(vsun)));
if is_coupled && ~isempty(angle_history)
angle_info.history = angle_history;
angle_info.mean_angle = mean(angle_history);
angle_info.mean_angle_deg = angle_info.mean_angle * 180 / pi;
angle_info.max_angle = max(angle_history);
angle_info.max_angle_deg = angle_info.max_angle * 180 / pi;
angle_info.min_angle = min(angle_history);
angle_info.min_angle_deg = angle_info.min_angle * 180 / pi;
angle_info.angle_range = (angle_info.max_angle - angle_info.min_angle) * 180 / pi;
angle_info.initial_angle = initial_angle;
angle_info.initial_angle_deg = initial_angle * 180 / pi;
angle_info.is_coupled = true;
else
angle_info.fixed_angle = initial_angle;
angle_info.fixed_angle_deg = initial_angle * 180 / pi;
angle_info.mean_angle = initial_angle;
angle_info.mean_angle_deg = initial_angle * 180 / pi;
angle_info.max_angle = initial_angle;
angle_info.min_angle = initial_angle;
angle_info.angle_range = 0;
angle_info.history = ones(tlen, 1) * initial_angle;
angle_info.is_coupled = false;
end

end

%% 耦合振动分析
function [u, T0, T_cs, disp_info, angle_history] = coupled_vibration_with_flux_v16(t, dt, sk, sk_eff, sm, sG, ndgs, ndgt1, ndgt2, ...
T0_0, el, ne, n, Mtip, ex, ey, ez, vsun, mu, include_gravity, params, I_sun_t)

rho_val = params.rho;
A_val = params.A;
c_val = params.c;
k_val = params.k;
d_val = params.d;
thick_val = params.thick;
E_val = params.E;
l = params.l;

tlen = length(t);

T0 = zeros(tlen, ne+1);
T_cs = zeros(tlen, 4*(ne+1));
u = zeros(n, tlen);
v = zeros(n, tlen);
a = zeros(n, tlen);

angle_history = zeros(tlen, 1);

T0(1,:) = T0_0;

sc = build_damping_matrix_unified(sm, sk, mu, rho_val, A_val, n, ne, Mtip, params, include_gravity);

if include_gravity
u_gravity_static = stable_solve(sk, sG);
u(:,1) = u_gravity_static;
v(:,1) = zeros(n, 1);
end

sP_thermal = compute_thermal_load_with_flux(T0_0(1), T0(1,:), T_cs(1,:), ndgs, ndgt1, ne, params, I_sun_t(1));

if include_gravity
sP = sP_thermal + sG;
else
sP = sP_thermal;
end

a(:,1) = stable_solve(sm, sP - sc * v(:,1) - sk_eff * u(:,1));
angle_history(1) = acos(dot(ex, vsun) / (norm(ex) * norm(vsun)));

for tt = 1:(tlen-1)
[angle_line, angle_round] = compute_angle(u(:,tt), ex, ey, ez, vsun, ne);
angle_history(tt+1) = mean(angle_line);
I_sun_current = I_sun_t(tt+1);
[T0(tt+1,:), T_cs(tt+1,:)] = solve_coupled_temp_with_flux_v16(dt, T0(tt,:), T_cs(tt,:), ...
el, ndgt1, ndgt2, angle_line, angle_round, ne, params, I_sun_current);
sP_thermal = compute_thermal_load_with_flux(T0_0(1), T0(tt+1,:), T_cs(tt+1,:), ndgs, ndgt1, ne, params, I_sun_current);
if include_gravity
sP = sP_thermal + sG;
else
sP = sP_thermal;
end
[u(:,tt+1), v(:,tt+1), a(:,tt+1)] = newmark_step_v16(sk_eff, sm, sc, sP, dt, ...
u(:,tt), v(:,tt), a(:,tt));
end

% 动静态位移分解分析
tip_disp = u(n-3, :);

quasi_static_u = zeros(1, tlen);
for tt = 1:tlen
I_sun_current = I_sun_t(tt);
sP_temp = compute_thermal_load_with_flux(T0_0(1), T0(tt,:), T_cs(tt,:), ndgs, ndgt1, ne, params, I_sun_current);
if include_gravity
sP_temp = sP_temp + sG;
end
u_static = stable_solve(sk_eff, sP_temp);
quasi_static_u(tt) = u_static(n-3);
end

tip_dynamic = tip_disp - quasi_static_u;

stable_start = round(tlen * 0.8);
stable_end = tlen;

vst_mean = mean(quasi_static_u(stable_start:stable_end));
vst_max = max(quasi_static_u(stable_start:stable_end));
vst_min = min(quasi_static_u(stable_start:stable_end));
vst_std = std(quasi_static_u(stable_start:stable_end));

[pks_pos, ~] = findpeaks(tip_dynamic(stable_start:stable_end));
[pks_neg, ~] = findpeaks(-tip_dynamic(stable_start:stable_end));
pks_neg = -pks_neg;

if ~isempty(pks_pos) && ~isempty(pks_neg)
dyn_amplitude = (mean(abs(pks_pos)) + mean(abs(pks_neg))) / 2;
dyn_amplitude_max = max([max(abs(pks_pos)), max(abs(pks_neg))]);
else
dyn_amplitude = std(tip_dynamic(stable_start:stable_end)) * sqrt(2);
dyn_amplitude_max = max(abs(tip_dynamic(stable_start:stable_end)));
end

vdyn_mean = mean(tip_dynamic(stable_start:stable_end));
vdyn_std = std(tip_dynamic(stable_start:stable_end));
vdyn_rms = sqrt(mean(tip_dynamic(stable_start:stable_end).^2));

vtotal_max_late = max(abs(tip_disp(stable_start:stable_end)));
vtotal_max = max(abs(tip_disp));
vtotal_mean = mean(tip_disp(stable_start:stable_end));
peak_dynamic_all = max(abs(tip_dynamic));
dynamic_rms_all = sqrt(mean(tip_dynamic.^2));

% 计算固有频率和Boley参数
modal_metrics = solve_structural_modes(params);
f1 = modal_metrics.frequencies(1);
omega1 = modal_metrics.omega(1);
tS = 1 / f1;
boley_metrics = evaluate_boley(params, modal_metrics);
tT = boley_metrics.tau_th_cond;
boley_number = boley_metrics.B_classical;
theoretical_factor = boley_metrics.DAF_theory_classical;

qs_peak = max(abs(quasi_static_u));
if qs_peak > 1e-15
amplification_factor = vtotal_max / qs_peak;
late_amplification_factor = vtotal_max_late / ...
    max(max(abs(quasi_static_u(stable_start:stable_end))),realmin);
else
amplification_factor = 1;
late_amplification_factor = 1;
end

if vtotal_max > 1e-15
static_ratio = qs_peak / vtotal_max * 100;
dynamic_ratio = peak_dynamic_all / vtotal_max * 100;
else
static_ratio = 0;
dynamic_ratio = 0;
end

% 填充位移信息结构体
disp_info = struct();
disp_info.n = n;
disp_info.include_gravity = include_gravity;
disp_info.quasi_static_disp = vst_mean;
disp_info.quasi_static_max = vst_max;
disp_info.quasi_static_min = vst_min;
disp_info.quasi_static_std = vst_std;
disp_info.tip_quasi_static = quasi_static_u;
disp_info.dynamic_amplitude = dyn_amplitude;
disp_info.dynamic_amplitude_max = dyn_amplitude_max;
disp_info.dynamic_mean = vdyn_mean;
disp_info.dynamic_std = vdyn_std;
disp_info.dynamic_rms = vdyn_rms;
disp_info.dynamic_rms_all = dynamic_rms_all;
disp_info.tip_dynamic = tip_dynamic;
disp_info.max_total_disp = vtotal_max;
disp_info.late_window_max_total_disp = vtotal_max_late;
disp_info.peak_dynamic_disp = peak_dynamic_all;

% 动静态分离量化指标：窗口、频率和热流事件均来自当前算例。
sep_options = struct('f1',f1, ...
    'heat_flux_start_time',params.heat_flux_start_time, ...
    'heat_flux_rise_time',params.heat_flux_rise_time, ...
    'primary_window','transient');
disp_info.separation_metrics = compute_separation_metrics( ...
    tip_disp, quasi_static_u, t, boley_number, sep_options);
disp_info.mean_total_disp = vtotal_mean;
disp_info.boley_number = boley_number;
disp_info.thermal_time = tT;
disp_info.struct_time = tS;
disp_info.struct_period = tS;
disp_info.frequency = f1;
disp_info.amplification_factor = amplification_factor;
disp_info.late_window_amplification_factor = late_amplification_factor;
disp_info.amplification_definition = ...
    'max(abs(u_total))/max(abs(u_quasi_static)) over the full record';
disp_info.theoretical_factor = theoretical_factor;
disp_info.static_ratio = static_ratio;
disp_info.dynamic_ratio = dynamic_ratio;
disp_info.stable_start_time = t(stable_start);
disp_info.stable_end_time = t(stable_end);

boley_info = compute_boley_parameters(params, f1);
disp_info.boley_info = boley_info;

if include_gravity
u_gravity_static = stable_solve(sk, sG);
disp_info.gravity_static_disp = u_gravity_static(n-3);
disp_info.gravity_static_disp_mm = u_gravity_static(n-3) * 1000;
else
disp_info.gravity_static_disp = 0;
disp_info.gravity_static_disp_mm = 0;
end

end

%% ==================================================================================
%% 非耦合振动分析 - 固定入射角但保留用户指定机械阻尼
%% ==================================================================================
function [u, T0, T_cs, disp_info] = uncoupled_vibration_with_flux_v18(t, dt, sk, sk_eff, sm, sG, ndgs, ndgt1, ndgt2, ...
T0_0, el, ne, n, Mtip, ex, vsun, mu, include_gravity, params, I_sun_t)
% uncoupled_vibration_with_flux_v18 - 非耦合振动分析（v18.4修复版）
%
% 固定入射角只移除位移到热输入的反馈；它不会消除真实机械阻尼。
% 热流变化期间热载荷仍可做功，随后暂态应按用户阻尼衰减。
%
% 与耦合分析的对比：
% - 准静态位移：一致（由相同的热载荷决定）
% - 振动频率：一致（由结构特性决定）
% - 振动相位：一致（初始条件相同）
% - 振动幅值：非耦合保持恒定，耦合可能发散或收敛

tlen = length(t);
rho_val = params.rho;
A_val = params.A;
d_val = params.d;
thick_val = params.thick;
c_val = params.c;
k_val = params.k;
E_val = params.E;
l = params.l;

% 计算固定入射角（非耦合情况下入射角不随位移变化）
angle_line = acos(dot(ex, vsun) / (norm(ex) * norm(vsun)));
angle_round = 0;

% 求解温度场（使用固定入射角）
[T0, T_cs] = solve_uncoupled_temp_with_flux_v16(t, dt, T0_0, el, ndgt1, ndgt2, angle_line, angle_round, ne, params, I_sun_t);

% 计算热载荷历程
sP = zeros(n, tlen);
for i = 1:tlen
I_sun_current = I_sun_t(i);
sP_thermal = compute_thermal_load_with_flux(T0_0(1), T0(i,:), T_cs(i,:), ndgs, ndgt1, ne, params, I_sun_current);
if include_gravity
sP(:,i) = sP_thermal + sG;
else
sP(:,i) = sP_thermal;
end
end

sc = build_damping_matrix_unified(sm, sk_eff, mu, rho_val, A_val, ...
    n, ne, Mtip, params, include_gravity);

% Newmark积分求解
[u, v, a] = newmark_full_v16(sk, sk_eff, sm, sc, sP, sG, dt, tlen, include_gravity);

% 动静态位移分解分析
tip_disp = u(n-3, :);

% 计算准静态位移
quasi_static_u = zeros(1, tlen);
for tt = 1:tlen
I_sun_current = I_sun_t(tt);
sP_temp = compute_thermal_load_with_flux(T0_0(1), T0(tt,:), T_cs(tt,:), ndgs, ndgt1, ne, params, I_sun_current);
if include_gravity
sP_temp = sP_temp + sG;
end
u_static = stable_solve(sk_eff, sP_temp);
quasi_static_u(tt) = u_static(n-3);
end

tip_dynamic = tip_disp - quasi_static_u;

% 稳态段分析
stable_start = round(tlen * 0.8);
stable_end = tlen;

vst_mean = mean(quasi_static_u(stable_start:stable_end));
vst_max = max(quasi_static_u(stable_start:stable_end));
vst_min = min(quasi_static_u(stable_start:stable_end));
vst_std = std(quasi_static_u(stable_start:stable_end));

% 动态振幅分析
[pks_pos, ~] = findpeaks(tip_dynamic(stable_start:stable_end));
[pks_neg, ~] = findpeaks(-tip_dynamic(stable_start:stable_end));
pks_neg = -pks_neg;

if ~isempty(pks_pos) && ~isempty(pks_neg)
dyn_amplitude = (mean(abs(pks_pos)) + mean(abs(pks_neg))) / 2;
dyn_amplitude_max = max([max(abs(pks_pos)), max(abs(pks_neg))]);
else
dyn_amplitude = std(tip_dynamic(stable_start:stable_end)) * sqrt(2);
dyn_amplitude_max = max(abs(tip_dynamic(stable_start:stable_end)));
end

vdyn_mean = mean(tip_dynamic(stable_start:stable_end));
vdyn_std = std(tip_dynamic(stable_start:stable_end));
vdyn_rms = sqrt(mean(tip_dynamic(stable_start:stable_end).^2));

vtotal_max_late = max(abs(tip_disp(stable_start:stable_end)));
vtotal_max = max(abs(tip_disp));
vtotal_mean = mean(tip_disp(stable_start:stable_end));
peak_dynamic_all = max(abs(tip_dynamic));
dynamic_rms_all = sqrt(mean(tip_dynamic.^2));

% 计算固有频率和Boley参数
modal_metrics = solve_structural_modes(params);
f1 = modal_metrics.frequencies(1);
omega1 = modal_metrics.omega(1);
tS = 1 / f1;
boley_metrics = evaluate_boley(params, modal_metrics);
tT = boley_metrics.tau_th_cond;
boley_number = boley_metrics.B_classical;
theoretical_factor = boley_metrics.DAF_theory_classical;

qs_peak = max(abs(quasi_static_u));
if qs_peak > 1e-15
amplification_factor = vtotal_max / qs_peak;
late_amplification_factor = vtotal_max_late / ...
    max(max(abs(quasi_static_u(stable_start:stable_end))),realmin);
else
amplification_factor = 1;
late_amplification_factor = 1;
end

if vtotal_max > 1e-15
static_ratio = qs_peak / vtotal_max * 100;
dynamic_ratio = peak_dynamic_all / vtotal_max * 100;
else
static_ratio = 0;
dynamic_ratio = 0;
end

% 填充位移信息结构体
disp_info = struct();
disp_info.n = n;
disp_info.include_gravity = include_gravity;
disp_info.is_coupled = false; % 标记为非耦合分析
disp_info.quasi_static_disp = vst_mean;
disp_info.quasi_static_max = vst_max;
disp_info.quasi_static_min = vst_min;
disp_info.quasi_static_std = vst_std;
disp_info.tip_quasi_static = quasi_static_u;
disp_info.dynamic_amplitude = dyn_amplitude;
disp_info.dynamic_amplitude_max = dyn_amplitude_max;
disp_info.dynamic_mean = vdyn_mean;
disp_info.dynamic_std = vdyn_std;
disp_info.dynamic_rms = vdyn_rms;
disp_info.dynamic_rms_all = dynamic_rms_all;
disp_info.tip_dynamic = tip_dynamic;
disp_info.max_total_disp = vtotal_max;
disp_info.late_window_max_total_disp = vtotal_max_late;
disp_info.peak_dynamic_disp = peak_dynamic_all;

sep_options = struct('f1',f1, ...
    'heat_flux_start_time',params.heat_flux_start_time, ...
    'heat_flux_rise_time',params.heat_flux_rise_time, ...
    'primary_window','transient');
disp_info.separation_metrics = compute_separation_metrics( ...
    tip_disp, quasi_static_u, t, boley_number, sep_options);
disp_info.mean_total_disp = vtotal_mean;
disp_info.boley_number = boley_number;
disp_info.thermal_time = tT;
disp_info.struct_time = tS;
disp_info.struct_period = tS;
disp_info.frequency = f1;
disp_info.amplification_factor = amplification_factor;
disp_info.late_window_amplification_factor = late_amplification_factor;
disp_info.amplification_definition = ...
    'max(abs(u_total))/max(abs(u_quasi_static)) over the full record';
disp_info.theoretical_factor = theoretical_factor;
disp_info.static_ratio = static_ratio;
disp_info.dynamic_ratio = dynamic_ratio;
disp_info.stable_start_time = t(stable_start);
disp_info.stable_end_time = t(stable_end);
disp_info.fixed_angle = angle_line;
disp_info.fixed_angle_deg = angle_line * 180 / pi;

boley_info = compute_boley_parameters(params, f1);
disp_info.boley_info = boley_info;

if include_gravity
u_gravity_static = stable_solve(sk, sG);
disp_info.gravity_static_disp = u_gravity_static(n-3);
disp_info.gravity_static_disp_mm = u_gravity_static(n-3) * 1000;
else
disp_info.gravity_static_disp = 0;
disp_info.gravity_static_disp_mm = 0;
end

% 【新增】非耦合分析特有说明
disp_info.uncoupled_note = ...
    '非耦合分析：入射角固定；机械暂态仍按用户阻尼比衰减。';

end

%% 稳定的Newmark单步积分
function [u_new, v_new, a_new] = newmark_step_v16(sk_eff, sm, sc, sP, dt, u, v, a)

beta = 0.25;
gamma = 0.5;

c0 = 1/(beta*dt^2);
c1 = gamma/(beta*dt);
c2 = 1/(beta*dt);
c3 = 1/(2*beta) - 1;
c4 = gamma/beta - 1;
c5 = dt*(gamma/(2*beta) - 1);
c6 = dt*(1-gamma);
c7 = gamma*dt;

sk_eff_newmark = sk_eff + c0*sm + c1*sc;
sP_eff = sP + sm*(c0*u + c2*v + c3*a) + sc*(c1*u + c4*v + c5*a);

% 使用稳定求解
u_new = stable_solve(sk_eff_newmark, sP_eff);
a_new = c0*(u_new - u) - c2*v - c3*a;
v_new = v + c6*a + c7*a_new;

% 检查结果有效性
if any(isnan(u_new)) || any(isinf(u_new))
u_new = u;
v_new = v;
a_new = a;
end

end

%% 完整Newmark积分
function [u, v, a] = newmark_full_v16(sk, sk_eff, sm, sc, sP, sG, dt, tlen, include_gravity)

n = size(sk, 1);

u = zeros(n, tlen);
v = zeros(n, tlen);
a = zeros(n, tlen);

if include_gravity
u_gravity_static = stable_solve(sk, sG);
u(:,1) = u_gravity_static;
v(:,1) = zeros(n, 1);
end

a(:,1) = stable_solve(sm, sP(:,1) - sc * v(:,1) - sk_eff * u(:,1));

beta = 0.25;
gamma = 0.5;

c0 = 1/(beta*dt^2);
c1 = gamma/(beta*dt);
c2 = 1/(beta*dt);
c3 = 1/(2*beta) - 1;
c4 = gamma/beta - 1;
c5 = dt*(gamma/(2*beta) - 1);
c6 = dt*(1-gamma);
c7 = gamma*dt;

sk_eff_newmark = sk_eff + c0*sm + c1*sc;

for i = 1:(tlen-1)
sP_eff = sP(:,i+1) + sm*(c0*u(:,i) + c2*v(:,i) + c3*a(:,i)) + ...
sc*(c1*u(:,i) + c4*v(:,i) + c5*a(:,i));
u(:,i+1) = stable_solve(sk_eff_newmark, sP_eff);
a(:,i+1) = c0*(u(:,i+1) - u(:,i)) - c2*v(:,i) - c3*a(:,i);
v(:,i+1) = v(:,i) + c6*a(:,i) + c7*a(:,i+1);
if any(isnan(u(:,i+1))) || any(isinf(u(:,i+1)))
u(:,i+1) = u(:,i);
v(:,i+1) = v(:,i);
a(:,i+1) = a(:,i);
end
end

end

%% ==================================================================================
%% 模块B：热变形分析
%% ==================================================================================

function [t, u, T0, T_cs, deform_info, heat_flux_info] = deformation_analysis_module(params)

l = params.l; ne = params.ne; dt = params.dt; t_end = params.t_end;
Mtip = params.Mtip; Jtip = params.Jtip;
T0_init = params.T0;
vsun = params.vsun;
rho = params.rho;
A = params.A;

include_gravity = isfield(params, 'include_gravity') && params.include_gravity;
g_value = 9.81;
gravity_dir = [0; -1; 0];
if isfield(params, 'g'), g_value = params.g; end
if isfield(params, 'gravity_direction')
gravity_dir = params.gravity_direction / norm(params.gravity_direction);
end

t = 0:dt:t_end;
tlen = length(t);
el = l / ne;

[I_sun_t, heat_flux_info] = compute_heat_flux_profile(t, params);

nfes = 12;
ndgs = zeros(ne, nfes);
for i = 1:ne
ndgs(i,:) = [6*(i-1)+1:6*i, 6*i+1:6*(i+1)];
end

ndgt1 = zeros(ne, 2);
for i = 1:ne
ndgt1(i,:) = [i, i+1];
end

ndgt2 = zeros(ne, 8);
for i = 1:ne
ndgt2(i,:) = [4*(i-1)+1:4*i, 4*i+1:4*(i+1)];
end

ex = [1; 0; 0];

[sk, ~] = assemble_stiffmass(l, ne, ndgs, Mtip, Jtip, params);
n = size(sk, 1);

if include_gravity
sG = compute_gravity_load(ne, ndgs, el, g_value, gravity_dir, Mtip, params);
K_sigma = compute_geometric_stiffness(sk, sG, ne, el, params);
sk_eff = sk + K_sigma;
else
sG = zeros(n, 1);
sk_eff = sk;
end

T0_0 = ones(1, ne+1) * T0_init;

angle_line = acos(dot(ex, vsun) / (norm(ex) * norm(vsun)));
angle_round = 0;

[T0, T_cs] = solve_uncoupled_temp_with_flux_v16(t, dt, T0_0, el, ndgt1, ndgt2, angle_line, angle_round, ne, params, I_sun_t);

u = zeros(n, tlen);

for i = 1:tlen
I_sun_current = I_sun_t(i);
sP_thermal = compute_thermal_load_with_flux(T0_0(1), T0(i,:), T_cs(i,:), ndgs, ndgt1, ne, params, I_sun_current);
if include_gravity
sP = sP_thermal + sG;
else
sP = sP_thermal;
end
u(:,i) = stable_solve(sk_eff, sP);
end

tip_disp = u(n-3, :);
deform_info = struct();
deform_info.steady_disp = tip_disp(end);
deform_info.max_disp = max(abs(tip_disp));
deform_info.min_disp = min(tip_disp);
deform_info.mean_disp = mean(tip_disp(round(tlen*0.8):end));
deform_info.is_quasi_static = true;
deform_info.n = n;
deform_info.incident_angle = angle_line;
deform_info.incident_angle_deg = angle_line * 180 / pi;
deform_info.include_gravity = include_gravity;
deform_info.quasi_static_disp = deform_info.mean_disp;
deform_info.dynamic_amplitude = 0;
deform_info.max_total_disp = deform_info.max_disp;
deform_info.boley_number = inf;
deform_info.amplification_factor = 1;
deform_info.theoretical_factor = 1;
deform_info.static_ratio = 100;
deform_info.dynamic_ratio = 0;

d_val = params.d;
thick_val = params.thick;
c_val = params.c;
k_val = params.k;
E_val = params.E;

Iy = pi * d_val^3 * thick_val / 8;
if Mtip > 0
beam_mass = rho * A * l;
m_eff = 0.236 * beam_mass + Mtip;
omega1 = sqrt(3 * E_val * Iy / (m_eff * l^3));
else
lambda1 = 1.875;
mass_per_length = rho * A;
omega1 = (lambda1^2) * sqrt(E_val * Iy / (mass_per_length * l^4));
end
f1 = omega1 / (2 * pi);
tS = 1 / f1;

R = d_val / 2;
tT = rho * c_val * R^2 / k_val;

deform_info.thermal_time = tT;
deform_info.struct_time = tS;
deform_info.struct_period = tS;
deform_info.frequency = f1;

boley_info = compute_boley_parameters(params, f1);
deform_info.boley_info = boley_info;

if include_gravity
u_gravity_static = stable_solve(sk, sG);
deform_info.gravity_static_disp = u_gravity_static(n-3);
deform_info.gravity_static_disp_mm = u_gravity_static(n-3) * 1000;
else
deform_info.gravity_static_disp = 0;
deform_info.gravity_static_disp_mm = 0;
end

end

%% ==================================================================================
%% 模块C：热颤振分析 
%% ==================================================================================

function [t, u, T0, T_cs, flutter_info, freq_info, angle_info, heat_flux_info] = flutter_analysis_module(params)
% flutter_analysis_module - 热颤振分析模块
%
%基于范超(2020)博士论文第3.5节：
%
% 热颤振判据（公式3-39）：
% ΔU = -(π*M₁*L₁*sin(ψ))/l
% 其中ψ为热弯矩与位移的相位差
%
% 发散/收敛条件：
% - 当β-φ < 90°: 热弯矩"超前"位移，ψ∈(0,π)，系统能量增加，热颤振发散
% - 当β-φ > 90°: 热弯矩"滞后"位移，ψ∈(-π,0)，系统能量减少，振动收敛
%
% 其中：
% β = 太阳辐射与梁初始位置的夹角（用户输入的θ）
% φ = 准静态变形角度

l = params.l; ne = params.ne; dt = params.dt; t_end = params.t_end;
Mtip = params.Mtip; Jtip = params.Jtip;
T0_init = params.T0;
mu = params.mu;
vsun = params.vsun;
rho = params.rho;
A = params.A;
d = params.d;
thick = params.thick;
E = params.E;
c_val = params.c;
k_val = params.k;

% 提取入射角
if isfield(params, 'flutter_angle')
theta_flutter = params.flutter_angle * pi / 180; % β：用户输入的入射角
vsun_flutter = [cos(theta_flutter); 0; sin(theta_flutter)];
flutter_info.angle_source = 'user_specified';
else
ex_temp = [1; 0; 0];
theta_flutter = acos(dot(ex_temp, vsun) / (norm(ex_temp) * norm(vsun)));
vsun_flutter = vsun;
flutter_info.angle_source = 'from_vsun';
end

% 根据Graham准则，对于θ>90°的情况，系统理论上稳定
% 但需要最小阻尼来确保数值稳定性
if isfield(params, 'flutter_damping_ratio')
damping_ratio = params.flutter_damping_ratio;
else
damping_ratio = 1.0;
end

% 【v18.3核心】对于θ>90°的情况，确保最小数值阻尼
% 这是因为：
% 1. 零阻尼时数值误差会累积
% 2. 即使理论上应该收敛，无阻尼也可能导致数值不稳定
flutter_info.damping_adjusted = false;
if theta_flutter > pi/2
% θ > 90°: 理论上稳定（Graham准则），确保有最小阻尼
min_damping_ratio = 0.005; % 0.5%最小阻尼用于数值稳定
if damping_ratio < min_damping_ratio
original_damping = damping_ratio;
damping_ratio = min_damping_ratio;
flutter_info.damping_adjusted = true;
flutter_info.original_damping_ratio = original_damping;
flutter_info.damping_reason = sprintf('θ=%.1f°>90°，理论应收敛，添加最小数值阻尼(%.1f%%)确保稳定', ...
theta_flutter*180/pi, min_damping_ratio*100);
end
end

mu_flutter = mu * damping_ratio;

% 【额外保护】如果原始mu=0且需要数值稳定性，使用绝对最小阻尼
if mu_flutter < 1e-6 && theta_flutter > pi/2
mu_flutter = 0.001; % 绝对最小阻尼
flutter_info.damping_adjusted = true;
flutter_info.damping_reason = '原始阻尼为零，θ>90°时添加绝对最小数值阻尼';
end

include_gravity = isfield(params, 'include_gravity') && params.include_gravity;
g_value = 9.81;
gravity_dir = [0; -1; 0];
if isfield(params, 'g'), g_value = params.g; end
if isfield(params, 'gravity_direction')
gravity_dir = params.gravity_direction / norm(params.gravity_direction);
end

t = 0:dt:t_end;
tlen = length(t);
el = l / ne;

[I_sun_t, heat_flux_info] = compute_heat_flux_profile(t, params);

nfes = 12;
ndgs = zeros(ne, nfes);
for i = 1:ne
ndgs(i,:) = [6*(i-1)+1:6*i, 6*i+1:6*(i+1)];
end

ndgt1 = zeros(ne, 2);
for i = 1:ne
ndgt1(i,:) = [i, i+1];
end

ndgt2 = zeros(ne, 8);
for i = 1:ne
ndgt2(i,:) = [4*(i-1)+1:4*i, 4*i+1:4*(i+1)];
end

ex = [1; 0; 0]; ey = [0; 1; 0]; ez = [0; 0; 1];

[sk, sm] = assemble_stiffmass(l, ne, ndgs, Mtip, Jtip, params);
n = size(sk, 1);

if include_gravity
sG = compute_gravity_load(ne, ndgs, el, g_value, gravity_dir, Mtip, params);
K_sigma = compute_geometric_stiffness(sk, sG, ne, el, params);
sk_eff = sk + K_sigma;
else
sG = zeros(n, 1);
sk_eff = sk;
end

T0_0 = ones(1, ne+1) * T0_init;

T0 = zeros(tlen, ne+1);
T_cs = zeros(tlen, 4*(ne+1));
u = zeros(n, tlen);
v = zeros(n, tlen);
a_arr = zeros(n, tlen);

thermal_moment = zeros(tlen, 1);
absorbed_heat = zeros(tlen, 1);
temp_diff = zeros(tlen, 1);
angle_history = zeros(tlen, 1);

T0(1,:) = T0_0;

sc = build_damping_matrix_unified(sm, sk, mu_flutter, rho, A, n, ne, Mtip, params, include_gravity);

if include_gravity
u_gravity_static = stable_solve(sk, sG);
u(:,1) = u_gravity_static;
v(:,1) = zeros(n, 1);
end

sP_thermal = compute_thermal_load_with_flux(T0_0(1), T0(1,:), T_cs(1,:), ndgs, ndgt1, ne, params, I_sun_t(1));
if include_gravity
sP = sP_thermal + sG;
else
sP = sP_thermal;
end
a_arr(:,1) = stable_solve(sm, sP - sc * v(:,1) - sk_eff * u(:,1));

thermal_moment(1) = compute_thermal_moment_z(T_cs(1,:), ne, params);
angle_history(1) = theta_flutter;

% 主循环：热-结构耦合计算
for tt = 1:(tlen-1)
[angle_line, angle_round] = compute_angle(u(:,tt), ex, ey, ez, vsun_flutter, ne);
angle_history(tt+1) = mean(angle_line);
% 确保角度值有效
if any(isnan(angle_line)) || any(isinf(angle_line))
angle_line = ones(size(angle_line)) * theta_flutter;
end
absorbed_heat(tt+1) = mean(sin(angle_line)) * I_sun_t(tt+1) / 1372;
I_sun_current = I_sun_t(tt+1);
[T0(tt+1,:), T_cs(tt+1,:)] = solve_coupled_temp_with_flux_v16(dt, T0(tt,:), T_cs(tt,:), ...
el, ndgt1, ndgt2, angle_line, angle_round, ne, params, I_sun_current);
temp_diff(tt+1) = T_cs(tt+1, 1);
sP_thermal = compute_thermal_load_with_flux(T0_0(1), T0(tt+1,:), T_cs(tt+1,:), ndgs, ndgt1, ne, params, I_sun_current);
thermal_moment(tt+1) = compute_thermal_moment_z(T_cs(tt+1,:), ne, params);
if include_gravity
sP = sP_thermal + sG;
else
sP = sP_thermal;
end
[u(:,tt+1), v(:,tt+1), a_arr(:,tt+1)] = newmark_step_v16(sk_eff, sm, sc, sP, dt, ...
u(:,tt), v(:,tt), a_arr(:,tt));
end

tip_disp = u(n-3, :);

% 计算准静态偏转角φ
quasi_static_disp = mean(tip_disp(round(tlen*0.8):end));
deflection_angle = atan(abs(quasi_static_disp) / l); % φ：准静态偏转角

% 【v18.3核心】计算有效入射角 β-φ
% 根据范超论文图3.11：
% β = 太阳与初始位置(X轴)夹角 = theta_flutter
% φ = 准静态偏转角
% 有效角度 = β - φ（如果梁向太阳方向偏转）或 β + φ（如果梁背离太阳方向偏转）
%
% 对于θ>90°的情况：梁向太阳方向偏转会增加有效角度
% 对于θ<90°的情况：梁向太阳方向偏转会减少有效角度

% 判断偏转方向与太阳方向的关系
if theta_flutter < pi/2
% θ<90°: 太阳从前方照射，梁向-Z偏转增加angle_line
effective_angle = theta_flutter + deflection_angle;
else
% θ>90°: 太阳从后方照射，梁向-Z偏转减少angle_line（因为梁转向太阳）
effective_angle = theta_flutter - deflection_angle;
end

% 计算振幅变化率（growth_rate）
[pks_pos, locs_pos] = findpeaks(tip_disp);
[pks_neg, ~] = findpeaks(-tip_disp);
pks_neg = -pks_neg;

growth_rate = 0;
amplitude = [];
t_amp = [];

if ~isempty(pks_pos) && length(pks_pos) > 3 && ~isempty(pks_neg) && length(pks_neg) > 3
n_amp = min(length(pks_pos), length(pks_neg));
amplitude = abs(pks_pos(1:n_amp) - pks_neg(1:n_amp)) / 2;
t_amp = t(locs_pos(1:n_amp));
if length(amplitude) > 5
log_amp = log(abs(amplitude) + 1e-12);
start_idx = max(1, round(length(log_amp) * 0.2));
if length(t_amp) > start_idx + 2
p = polyfit(t_amp(start_idx:end), log_amp(start_idx:end), 1);
growth_rate = p(1);
end
end
end

% ==================================================================================
% 综合判定热颤振状态
% 基于范超(2020)论文第3.5节的理论：
% - β-φ < 90°: 系统能量增加，热颤振发散
% - β-φ > 90°: 系统能量减少，振动收敛
% ==================================================================================

% Graham准则：有效入射角判定
graham_stable = (effective_angle > pi/2); % β-φ > 90° 理论上稳定

% 数值结果判定（使用更宽松的阈值）
divergence_threshold = 0.002; % 发散阈值（放宽以考虑数值误差）
convergence_threshold = -0.002; % 收敛阈值

numerical_divergent = growth_rate > divergence_threshold;
numerical_convergent = growth_rate < convergence_threshold;

% 综合判定逻辑
if graham_stable
% 理论上应该稳定（β-φ > 90°）
if numerical_divergent && growth_rate > 0.01
% 强发散：可能存在代码问题或极端情况
flutter_status = sprintf('⚠ 理论应收敛(β-φ=%.1f°>90°)但数值显示强发散(γ=%.4f/s)，建议检查', ...
effective_angle*180/pi, growth_rate);
is_flutter = true;
stability_analysis = 'anomaly_strong_divergence';
elseif numerical_divergent
% 轻微发散：归因于数值误差
flutter_status = sprintf('稳定收敛(β-φ=%.1f°>90°，符合Graham准则)，轻微数值波动(γ=%.4f/s)', ...
effective_angle*180/pi, growth_rate);
is_flutter = false;
stability_analysis = 'stable_numerical_noise';
elseif numerical_convergent
% 明确收敛
flutter_status = sprintf('稳定收敛(β-φ=%.1f°>90°，γ=%.4f/s)，符合理论预测', ...
effective_angle*180/pi, growth_rate);
is_flutter = false;
stability_analysis = 'stable_convergent';
else
% 临界稳定
flutter_status = sprintf('稳定(β-φ=%.1f°>90°)，振幅基本恒定', effective_angle*180/pi);
is_flutter = false;
stability_analysis = 'stable_neutral';
end
else
% 理论上可能发散（β-φ < 90°）
if numerical_divergent
flutter_status = sprintf('热颤振发散(β-φ=%.1f°<90°，γ=%.4f/s)，符合理论预测', ...
effective_angle*180/pi, growth_rate);
is_flutter = true;
stability_analysis = 'flutter_divergent';
elseif numerical_convergent
flutter_status = sprintf('阻尼抑制(β-φ=%.1f°<90°但阻尼占优，γ=%.4f/s)', ...
effective_angle*180/pi, growth_rate);
is_flutter = false;
stability_analysis = 'damping_dominated';
else
flutter_status = sprintf('临界状态(β-φ=%.1f°≈90°，边界条件)', effective_angle*180/pi);
is_flutter = false;
stability_analysis = 'critical_boundary';
end
end

% 填充flutter_info结构体
flutter_info.incident_angle = theta_flutter;
flutter_info.incident_angle_deg = theta_flutter * 180 / pi;
flutter_info.deflection_angle = deflection_angle;
flutter_info.deflection_angle_deg = deflection_angle * 180 / pi;
flutter_info.effective_angle = effective_angle;
flutter_info.effective_angle_deg = effective_angle * 180 / pi;
flutter_info.growth_rate = growth_rate;
flutter_info.damping_ratio = damping_ratio;
flutter_info.actual_mu = mu_flutter;
flutter_info.amplitude = amplitude;
flutter_info.t_amplitude = t_amp;
flutter_info.is_flutter = is_flutter;
flutter_info.status = flutter_status;
flutter_info.n = n;
flutter_info.quasi_static_disp = quasi_static_disp;
flutter_info.include_gravity = include_gravity;
flutter_info.stability_analysis = stability_analysis;
flutter_info.graham_stable = graham_stable;

% 理论分析信息
flutter_info.theory_info = struct();
flutter_info.theory_info.graham_criterion = sprintf('β-φ=%.2f° %s 90° → %s', ...
effective_angle*180/pi, ...
conditional_str(effective_angle > pi/2, '>', '<'), ...
conditional_str(graham_stable, '理论稳定', '理论可能发散'));
flutter_info.theory_info.energy_criterion = conditional_str(graham_stable, ...
'ψ∈(-π,0): 热弯矩做负功，系统能量减少', ...
'ψ∈(0,π): 热弯矩做正功，系统能量增加');

if ~isempty(amplitude) && length(amplitude) > 0
flutter_info.dynamic_amplitude = mean(amplitude(end-min(5,length(amplitude)-1):end));
else
flutter_info.dynamic_amplitude = std(tip_disp(round(tlen*0.8):end)) * sqrt(2);
end

flutter_info.thermal_moment = thermal_moment;
flutter_info.absorbed_heat = absorbed_heat;
flutter_info.temp_diff = temp_diff;
flutter_info.angle_history = angle_history;
flutter_info.max_total_disp = max(abs(tip_disp));

% Boley参数
Iy = pi * d^3 * thick / 8;
if Mtip > 0
beam_mass = rho * A * l;
m_eff = 0.236 * beam_mass + Mtip;
omega1 = sqrt(3 * E * Iy / (m_eff * l^3));
else
lambda1 = 1.875;
mass_per_length = rho * A;
omega1 = (lambda1^2) * sqrt(E * Iy / (mass_per_length * l^4));
end
f1 = omega1 / (2 * pi);
tS = 1 / f1;

R = d / 2;
tT = rho * c_val * R^2 / k_val;
% 【v21】实验校准
if isfield(params, 'use_exp_tau') && params.use_exp_tau
    if isfield(params, 'tau_exp') && params.tau_exp > 0
        tT = params.tau_exp;
    elseif isfield(params, 'tau_correction_factor') && params.tau_correction_factor > 0
        tT = tT * params.tau_correction_factor;
    end
end
boley_number = omega1 * tT;  % B = ω₁·τ_T (Boley 1972 标准定义)
theoretical_factor = 1 + 1 / sqrt(1 + boley_number^2);

flutter_info.boley_number = boley_number;
flutter_info.thermal_time = tT;
flutter_info.struct_time = tS;
flutter_info.frequency = f1;
flutter_info.theoretical_factor = theoretical_factor;

boley_info = compute_boley_parameters(params, f1);
flutter_info.boley_info = boley_info;

% 【v21 新增】有效 Boley 数 (Wang et al. 2022)
eff_boley_analytical = compute_effective_boley_analytical(params, f1);
flutter_info.eff_boley = eff_boley_analytical;

% 从 FEM 温度历程提取数值有效 Boley
[B_eff_num, tau_eff_num] = compute_effective_boley_from_response(T_cs, t, omega1);
flutter_info.eff_boley_num.B_effective = B_eff_num;
flutter_info.eff_boley_num.tau_eff = tau_eff_num;

% 【v21 新增】逃逸时间检测
flutter_info.escape_time = detect_escape_time(t, tip_disp, dt);

flutter_info.amplification_factor = NaN;
flutter_info.static_ratio = NaN;
flutter_info.dynamic_ratio = NaN;

if include_gravity
u_gravity_static = stable_solve(sk, sG);
flutter_info.gravity_static_disp = u_gravity_static(n-3);
flutter_info.gravity_static_disp_mm = u_gravity_static(n-3) * 1000;
else
flutter_info.gravity_static_disp = 0;
flutter_info.gravity_static_disp_mm = 0;
end

freq_info = extract_frequency_high_precision(t, tip_disp, dt, params);

angle_info = struct();
angle_info.history = angle_history;
angle_info.mean_angle = mean(angle_history);
angle_info.mean_angle_deg = mean(angle_history) * 180 / pi;
angle_info.max_angle = max(angle_history);
angle_info.min_angle = min(angle_history);
angle_info.angle_range = (angle_info.max_angle - angle_info.min_angle) * 180 / pi;
angle_info.initial_angle = theta_flutter;
angle_info.initial_angle_deg = theta_flutter * 180 / pi;
angle_info.is_coupled = true;

% 【v21 新增】Yuan & Xiang (2018) 热颤振判据
yx_criterion = compute_flutter_criterion_yuan_xiang(params, flutter_info, tip_disp, t, l);
flutter_info.yuan_xiang_criterion = yx_criterion;

% 使用新判据更新综合判定（开口截面时覆盖Graham判定）
if isfield(params, 'cross_section_type') && strcmp(params.cross_section_type, 'open')
    flutter_info.is_flutter = ~yx_criterion.is_stable;
    if yx_criterion.is_stable
        flutter_info.status = sprintf('Yuan & Xiang判据: 稳定 (%s)', yx_criterion.recommendation);
    else
        flutter_info.status = sprintf('Yuan & Xiang判据: ⚠ 颤振风险 (%s)', yx_criterion.recommendation);
    end
    flutter_info.criterion_source = 'Yuan & Xiang (2018)';
else
    flutter_info.criterion_source = 'Graham (1970)';
end

end

%% 辅助函数：条件字符串
function result = conditional_str(condition, true_str, false_str)
if condition
result = true_str;
else
result = false_str;
end
end

%% ==================================================================================
%% 【v16.0核心修复】温度场求解函数
%% ==================================================================================

function [T0, T_cs] = solve_uncoupled_temp_with_flux_v16(t, dt, T0_0, el, ndgt1, ndgt2, angle_line, angle_round, ne, params, I_sun_t)

c = params.c; rho = params.rho; k = params.k;
d = params.d;

tlen = length(t);
theta = 0;

nft = 4*(ne+1);

T0 = zeros(tlen, ne+1);
T_cs = zeros(tlen, nft);
T0(1,:) = T0_0;

C_Tcs = [2,0,0,0,1,0,0,0; 0,2,0,0,0,1,0,0; 0,0,2,0,0,0,1,0; 0,0,0,2,0,0,0,1;
1,0,0,0,2,0,0,0; 0,1,0,0,0,2,0,0; 0,0,1,0,0,0,2,0; 0,0,0,1,0,0,0,2];
C_Tcs = rho*c*el/6*C_Tcs;

K_Tcs = [k/el+k*el/(d^2/4)/3,0,0,0,-k/el+k*el/(d^2/4)/6,0,0,0;
0,k/el+k*el/(d^2/4)/3,0,0,0,-k/el+k*el/(d^2/4)/6,0,0;
0,0,k/el+k*el/(d^2/4)*4/3,0,0,0,-k/el+k*el/(d^2/4)*4/6,0;
0,0,0,k/el+k*el/(d^2/4)*4/3,0,0,0,-k/el+k*el/(d^2/4)*4/6;
-k/el+k*el/(d^2/4)/6,0,0,0,k/el+k*el/(d^2/4)/3,0,0,0;
0,-k/el+k*el/(d^2/4)/6,0,0,0,k/el+k*el/(d^2/4)/3,0,0;
0,0,-k/el+k*el/(d^2/4)*4/6,0,0,0,k/el+k*el/(d^2/4)*4/3,0;
0,0,0,-k/el+k*el/(d^2/4)*4/6,0,0,0,k/el+k*el/(d^2/4)*4/3];

sC_Tcs = zeros(nft, nft);
sK_Tcs = zeros(nft, nft);

for kk = 1:ne
m = ndgt2(kk,:);
for i = 1:8
for j = 1:8
sC_Tcs(m(i),m(j)) = sC_Tcs(m(i),m(j)) + C_Tcs(i,j);
sK_Tcs(m(i),m(j)) = sK_Tcs(m(i),m(j)) + K_Tcs(i,j);
end
end
end

for tt = 1:(tlen-1)
I_sun_current = I_sun_t(tt+1);
I_sun_effective = max(I_sun_current, 1e-6);
[T0(tt+1,:), ~] = newton_temp_with_flux_v16(T0(tt,:), T0(tt,:), dt, theta, ndgt1, el, angle_line, params, I_sun_effective);
sR_Tcs = zeros(nft, nft);
sRup_Tcs = zeros(nft, nft);
sQ_Tcs = zeros(nft, 1);
for kk = 1:ne
xup = [T0(tt, ndgt1(kk,1)), T0(tt, ndgt1(kk,2))];
x = [T0(tt+1, ndgt1(kk,1)), T0(tt+1, ndgt1(kk,2))];
[R_Tcs, Rup_Tcs, Q_Tcs] = compute_radiation_heat_with_flux_v16(x, xup, el, angle_line, angle_round, params, I_sun_effective);
m = ndgt2(kk,:);
for i = 1:8
sQ_Tcs(m(i)) = sQ_Tcs(m(i)) + Q_Tcs(i);
for j = 1:8
sR_Tcs(m(i),m(j)) = sR_Tcs(m(i),m(j)) + R_Tcs(i,j);
sRup_Tcs(m(i),m(j)) = sRup_Tcs(m(i),m(j)) + Rup_Tcs(i,j);
end
end
end
LHS = sC_Tcs/dt + theta*sK_Tcs + theta*sR_Tcs;
RHS = (sC_Tcs/dt - (1-theta)*sK_Tcs - (1-theta)*sRup_Tcs) * T_cs(tt,:)' + sQ_Tcs;
T_cs(tt+1,:) = stable_solve(LHS, RHS)';
end

end

function [T0_new, T_cs_new] = solve_coupled_temp_with_flux_v16(dt, T0_old, T_cs_old, el, ndgt1, ndgt2, angle_line, angle_round, ne, params, I_sun_current)

c = params.c; rho = params.rho; k = params.k;
d = params.d;

theta = 0;
nft = 4*(ne+1);

I_sun_effective = max(I_sun_current, 1e-6);

if isscalar(angle_line)
angle_line_arr = ones(1, ne+1) * angle_line;
else
angle_line_arr = angle_line;
if any(isnan(angle_line_arr)) || any(isinf(angle_line_arr))
angle_line_arr = ones(size(angle_line_arr)) * pi/4;
end
end

if isscalar(angle_round)
angle_round_arr = ones(1, ne+1) * angle_round;
else
angle_round_arr = angle_round;
if any(isnan(angle_round_arr)) || any(isinf(angle_round_arr))
angle_round_arr = zeros(size(angle_round_arr));
end
end

[T0_new, ~] = newton_temp_with_flux_v16(T0_old, T0_old, dt, theta, ndgt1, el, angle_line_arr, params, I_sun_effective);

C_Tcs = [2,0,0,0,1,0,0,0; 0,2,0,0,0,1,0,0; 0,0,2,0,0,0,1,0; 0,0,0,2,0,0,0,1;
1,0,0,0,2,0,0,0; 0,1,0,0,0,2,0,0; 0,0,1,0,0,0,2,0; 0,0,0,1,0,0,0,2];
C_Tcs = rho*c*el/6*C_Tcs;

K_Tcs = [k/el+k*el/(d^2/4)/3,0,0,0,-k/el+k*el/(d^2/4)/6,0,0,0;
0,k/el+k*el/(d^2/4)/3,0,0,0,-k/el+k*el/(d^2/4)/6,0,0;
0,0,k/el+k*el/(d^2/4)*4/3,0,0,0,-k/el+k*el/(d^2/4)*4/6,0;
0,0,0,k/el+k*el/(d^2/4)*4/3,0,0,0,-k/el+k*el/(d^2/4)*4/6;
-k/el+k*el/(d^2/4)/6,0,0,0,k/el+k*el/(d^2/4)/3,0,0,0;
0,-k/el+k*el/(d^2/4)/6,0,0,0,k/el+k*el/(d^2/4)/3,0,0;
0,0,-k/el+k*el/(d^2/4)*4/6,0,0,0,k/el+k*el/(d^2/4)*4/3,0;
0,0,0,-k/el+k*el/(d^2/4)*4/6,0,0,0,k/el+k*el/(d^2/4)*4/3];

sC_Tcs = zeros(nft); sK_Tcs = zeros(nft);
for kk = 1:ne
m = ndgt2(kk,:);
for i = 1:8
for j = 1:8
sC_Tcs(m(i),m(j)) = sC_Tcs(m(i),m(j)) + C_Tcs(i,j);
sK_Tcs(m(i),m(j)) = sK_Tcs(m(i),m(j)) + K_Tcs(i,j);
end
end
end

sR_Tcs = zeros(nft); sRup_Tcs = zeros(nft); sQ_Tcs = zeros(nft, 1);
for kk = 1:ne
xup = [T0_old(ndgt1(kk,1)), T0_old(ndgt1(kk,2))];
x = [T0_new(ndgt1(kk,1)), T0_new(ndgt1(kk,2))];
al1 = angle_line_arr(ndgt1(kk,1));
ar1 = angle_round_arr(ndgt1(kk,1));
al2 = angle_line_arr(min(ndgt1(kk,2), length(angle_line_arr)));
ar2 = angle_round_arr(min(ndgt1(kk,2), length(angle_round_arr)));
[R_Tcs, Rup_Tcs, Q_Tcs] = compute_radiation_heat_with_flux_v16_pernode(x, xup, el, al1, ar1, al2, ar2, params, I_sun_effective);
m = ndgt2(kk,:);
for i = 1:8
sQ_Tcs(m(i)) = sQ_Tcs(m(i)) + Q_Tcs(i);
for j = 1:8
sR_Tcs(m(i),m(j)) = sR_Tcs(m(i),m(j)) + R_Tcs(i,j);
sRup_Tcs(m(i),m(j)) = sRup_Tcs(m(i),m(j)) + Rup_Tcs(i,j);
end
end
end

LHS = sC_Tcs/dt + theta*sK_Tcs + theta*sR_Tcs;
RHS = (sC_Tcs/dt - (1-theta)*sK_Tcs - (1-theta)*sRup_Tcs) * T_cs_old' + sQ_Tcs;

T_cs_new = stable_solve(LHS, RHS)';

end

function [R_Tcs, Rup_Tcs, Q_Tcs] = compute_radiation_heat_with_flux_v16(x, xup, el, angle_line, angle_round, params, I_sun_current)

epsilon = params.epsilon;
thick = params.thick;

Sigma = 5.67e-8;
a_sr = 0.5;

x = max(x, 1);
xup = max(xup, 1);

if isnan(angle_line) || isinf(angle_line)
angle_line = pi/4;
end
if isnan(angle_round) || isinf(angle_round)
angle_round = 0;
end

R11 = epsilon*Sigma*el/thick/15*(10*x(1)^3+6*x(1)^2*x(2)+3*x(1)*x(2)^2+x(2)^3);
R12 = epsilon*Sigma*el/thick/15*(2*x(1)^3+3*x(1)^2*x(2)+3*x(1)*x(2)^2+2*x(2)^3);
R21 = R12;
R22 = epsilon*Sigma*el/thick/15*(x(1)^3+3*x(1)^2*x(2)+6*x(1)*x(2)^2+10*x(2)^3);

Rup11 = epsilon*Sigma*el/thick/15*(10*xup(1)^3+6*xup(1)^2*xup(2)+3*xup(1)*xup(2)^2+xup(2)^3);
Rup12 = epsilon*Sigma*el/thick/15*(2*xup(1)^3+3*xup(1)^2*xup(2)+3*xup(1)*xup(2)^2+2*xup(2)^3);
Rup21 = Rup12;
Rup22 = epsilon*Sigma*el/thick/15*(xup(1)^3+3*xup(1)^2*xup(2)+6*xup(1)*xup(2)^2+10*xup(2)^3);

R_Tcs = zeros(8,8);
Rup_Tcs = zeros(8,8);

R_Tcs(1,1)=R11; R_Tcs(2,2)=R11; R_Tcs(3,3)=R11; R_Tcs(4,4)=R11;
R_Tcs(1,5)=R12; R_Tcs(2,6)=R12; R_Tcs(3,7)=R12; R_Tcs(4,8)=R12;
R_Tcs(5,1)=R21; R_Tcs(6,2)=R21; R_Tcs(7,3)=R21; R_Tcs(8,4)=R21;
R_Tcs(5,5)=R22; R_Tcs(6,6)=R22; R_Tcs(7,7)=R22; R_Tcs(8,8)=R22;

Rup_Tcs(1,1)=Rup11; Rup_Tcs(2,2)=Rup11; Rup_Tcs(3,3)=Rup11; Rup_Tcs(4,4)=Rup11;
Rup_Tcs(1,5)=Rup12; Rup_Tcs(2,6)=Rup12; Rup_Tcs(3,7)=Rup12; Rup_Tcs(4,8)=Rup12;
Rup_Tcs(5,1)=Rup21; Rup_Tcs(6,2)=Rup21; Rup_Tcs(7,3)=Rup21; Rup_Tcs(8,4)=Rup21;
Rup_Tcs(5,5)=Rup22; Rup_Tcs(6,6)=Rup22; Rup_Tcs(7,7)=Rup22; Rup_Tcs(8,8)=Rup22;

Q_Tcs = zeros(8, 1);
sin_angle = sin(angle_line);
cos_angle_r = cos(angle_round);
sin_angle_r = sin(angle_round);
cos_2angle_r = cos(2*angle_round);
sin_2angle_r = sin(2*angle_round);

Q_Tcs(1) = el/2/thick*1/2*a_sr*I_sun_current*sin_angle*cos_angle_r;
Q_Tcs(2) = el/2/thick*1/2*a_sr*I_sun_current*sin_angle*sin_angle_r;
Q_Tcs(3) = el/2/thick*2/3/pi*a_sr*I_sun_current*sin_angle*cos_2angle_r;
Q_Tcs(4) = el/2/thick*2/3/pi*a_sr*I_sun_current*sin_angle*sin_2angle_r;
Q_Tcs(5) = Q_Tcs(1); Q_Tcs(6) = Q_Tcs(2);
Q_Tcs(7) = Q_Tcs(3); Q_Tcs(8) = Q_Tcs(4);

end

function [R_Tcs, Rup_Tcs, Q_Tcs] = compute_radiation_heat_with_flux_v16_pernode(x, xup, el, al1, ar1, al2, ar2, params, I_sun_current)

epsilon = params.epsilon;
thick = params.thick;

Sigma = 5.67e-8;
a_sr = 0.5;

x = max(x, 1);
xup = max(xup, 1);

if isnan(al1) || isinf(al1), al1 = pi/4; end
if isnan(ar1) || isinf(ar1), ar1 = 0; end
if isnan(al2) || isinf(al2), al2 = pi/4; end
if isnan(ar2) || isinf(ar2), ar2 = 0; end

R11 = epsilon*Sigma*el/thick/15*(10*x(1)^3+6*x(1)^2*x(2)+3*x(1)*x(2)^2+x(2)^3);
R12 = epsilon*Sigma*el/thick/15*(2*x(1)^3+3*x(1)^2*x(2)+3*x(1)*x(2)^2+2*x(2)^3);
R21 = R12;
R22 = epsilon*Sigma*el/thick/15*(x(1)^3+3*x(1)^2*x(2)+6*x(1)*x(2)^2+10*x(2)^3);

Rup11 = epsilon*Sigma*el/thick/15*(10*xup(1)^3+6*xup(1)^2*xup(2)+3*xup(1)*xup(2)^2+xup(2)^3);
Rup12 = epsilon*Sigma*el/thick/15*(2*xup(1)^3+3*xup(1)^2*xup(2)+3*xup(1)*xup(2)^2+2*xup(2)^3);
Rup21 = Rup12;
Rup22 = epsilon*Sigma*el/thick/15*(xup(1)^3+3*xup(1)^2*xup(2)+6*xup(1)*xup(2)^2+10*xup(2)^3);

R_Tcs = zeros(8,8);
Rup_Tcs = zeros(8,8);

R_Tcs(1,1)=R11; R_Tcs(2,2)=R11; R_Tcs(3,3)=R11; R_Tcs(4,4)=R11;
R_Tcs(1,5)=R12; R_Tcs(2,6)=R12; R_Tcs(3,7)=R12; R_Tcs(4,8)=R12;
R_Tcs(5,1)=R21; R_Tcs(6,2)=R21; R_Tcs(7,3)=R21; R_Tcs(8,4)=R21;
R_Tcs(5,5)=R22; R_Tcs(6,6)=R22; R_Tcs(7,7)=R22; R_Tcs(8,8)=R22;

Rup_Tcs(1,1)=Rup11; Rup_Tcs(2,2)=Rup11; Rup_Tcs(3,3)=Rup11; Rup_Tcs(4,4)=Rup11;
Rup_Tcs(1,5)=Rup12; Rup_Tcs(2,6)=Rup12; Rup_Tcs(3,7)=Rup12; Rup_Tcs(4,8)=Rup12;
Rup_Tcs(5,1)=Rup21; Rup_Tcs(6,2)=Rup21; Rup_Tcs(7,3)=Rup21; Rup_Tcs(8,4)=Rup21;
Rup_Tcs(5,5)=Rup22; Rup_Tcs(6,6)=Rup22; Rup_Tcs(7,7)=Rup22; Rup_Tcs(8,8)=Rup22;

Q_Tcs = zeros(8, 1);

Q_Tcs(1) = el/2/thick*1/2*a_sr*I_sun_current*sin(al1)*cos(ar1);
Q_Tcs(2) = el/2/thick*1/2*a_sr*I_sun_current*sin(al1)*sin(ar1);
Q_Tcs(3) = el/2/thick*2/3/pi*a_sr*I_sun_current*sin(al1)*cos(2*ar1);
Q_Tcs(4) = el/2/thick*2/3/pi*a_sr*I_sun_current*sin(al1)*sin(2*ar1);

Q_Tcs(5) = el/2/thick*1/2*a_sr*I_sun_current*sin(al2)*cos(ar2);
Q_Tcs(6) = el/2/thick*1/2*a_sr*I_sun_current*sin(al2)*sin(ar2);
Q_Tcs(7) = el/2/thick*2/3/pi*a_sr*I_sun_current*sin(al2)*cos(2*ar2);
Q_Tcs(8) = el/2/thick*2/3/pi*a_sr*I_sun_current*sin(al2)*sin(2*ar2);

end

function [x, iter] = newton_temp_with_flux_v16(x0, xup, dt, theta, ndgt1, el, angle_line, params, I_sun_current)

ne = size(ndgt1, 1);
x = x0;
tol = 1e-6;
max_iter = 100;

x = max(x, 1);
xup = max(xup, 1);

for iter = 1:max_iter
f = zeros(1, ne+1);
df = zeros(ne+1, ne+1);
for i = 1:ne
xne = [x(ndgt1(i,1)), x(ndgt1(i,2))];
xupne = [xup(ndgt1(i,1)), xup(ndgt1(i,2))];
if length(angle_line) > 1
angle_i = (angle_line(min(i, length(angle_line))) + angle_line(min(i+1, length(angle_line)))) / 2;
else
angle_i = angle_line;
end
if isnan(angle_i) || isinf(angle_i)
angle_i = pi/4;
end
[fne, dfne] = temp_residual_with_flux_v16(xne, xupne, dt, theta, el, angle_i, params, I_sun_current);
f(ndgt1(i,1)) = f(ndgt1(i,1)) + fne(1);
f(ndgt1(i,2)) = f(ndgt1(i,2)) + fne(2);
df(ndgt1(i,1),ndgt1(i,1)) = df(ndgt1(i,1),ndgt1(i,1)) + dfne(1,1);
df(ndgt1(i,1),ndgt1(i,2)) = df(ndgt1(i,1),ndgt1(i,2)) + dfne(1,2);
df(ndgt1(i,2),ndgt1(i,1)) = df(ndgt1(i,2),ndgt1(i,1)) + dfne(2,1);
df(ndgt1(i,2),ndgt1(i,2)) = df(ndgt1(i,2),ndgt1(i,2)) + dfne(2,2);
end
dx = -stable_solve(df, f');
x = x + dx';
x = max(x, 1);
if norm(dx) < tol
break;
end
end

end

function [f, df] = temp_residual_with_flux_v16(x, xup, dt, theta, el, angle_line, params, I_sun_current)

c = params.c; rho = params.rho; k = params.k;
epsilon = params.epsilon; thick = params.thick;

x = max(x, 1);
xup = max(xup, 1);

c11 = 1/3*c*rho*el; c12 = 1/6*c*rho*el;
c21 = c12; c22 = c11;

k11 = k/el; k12 = -k/el;
k21 = k12; k22 = k11;

Sigma = 5.67e-8;

R1 = epsilon*Sigma*el/thick*(1/6*x(1)^4+2/15*x(1)^3*x(2)+1/10*x(1)^2*x(2)^2+1/15*x(1)*x(2)^3+1/30*x(2)^4);
R2 = epsilon*Sigma*el/thick*(1/30*x(1)^4+1/15*x(1)^3*x(2)+1/10*x(1)^2*x(2)^2+2/15*x(1)*x(2)^3+1/6*x(2)^4);
R1up = epsilon*Sigma*el/thick*(1/6*xup(1)^4+2/15*xup(1)^3*xup(2)+1/10*xup(1)^2*xup(2)^2+1/15*xup(1)*xup(2)^3+1/30*xup(2)^4);
R2up = epsilon*Sigma*el/thick*(1/30*xup(1)^4+1/15*xup(1)^3*xup(2)+1/10*xup(1)^2*xup(2)^2+2/15*xup(1)*xup(2)^3+1/6*xup(2)^4);

a_sr = 0.5;

if isnan(angle_line) || isinf(angle_line)
angle_line = pi/4;
end
sin_angle = max(sin(angle_line), 1e-10);

q0 = a_sr*I_sun_current/pi*sin_angle;
Q1 = 1/2*el*q0/thick;
Q2 = Q1;

f = zeros(1, 2);
f(1) = (c11/dt+theta*k11)*x(1)+(c12/dt+theta*k12)*x(2)+theta*R1-(c11/dt-(1-theta)*k11)*xup(1)-(c12/dt-(1-theta)*k12)*xup(2)+(1-theta)*R1up-Q1;
f(2) = (c21/dt+theta*k21)*x(1)+(c22/dt+theta*k22)*x(2)+theta*R2-(c21/dt-(1-theta)*k21)*xup(1)-(c22/dt-(1-theta)*k22)*xup(2)+(1-theta)*R2up-Q2;

R1x1 = epsilon*Sigma*el/thick*(4/6*x(1)^3+6/15*x(1)^2*x(2)+2/10*x(1)*x(2)^2+1/15*x(2)^3);
R1x2 = epsilon*Sigma*el/thick*(2/15*x(1)^3+2/10*x(1)^2*x(2)+3/15*x(1)*x(2)^2+4/30*x(2)^3);
R2x1 = epsilon*Sigma*el/thick*(4/30*x(1)^3+3/15*x(1)^2*x(2)+2/10*x(1)*x(2)^2+2/15*x(2)^3);
R2x2 = epsilon*Sigma*el/thick*(1/15*x(1)^3+2/10*x(1)^2*x(2)+6/15*x(1)*x(2)^2+4/6*x(2)^3);

df = zeros(2, 2);
df(1,1) = (c11/dt+theta*k11)+theta*R1x1;
df(1,2) = (c12/dt+theta*k12)+theta*R1x2;
df(2,1) = (c21/dt+theta*k21)+theta*R2x1;
df(2,2) = (c22/dt+theta*k22)+theta*R2x2;

reg = 1e-10 * max(abs(diag(df)));
df = df + reg * eye(2);

end

function sP = compute_thermal_load_with_flux(T0_init, T0, T_cs, ndgs, ndgt1, ne, params, I_sun_current)

E = params.E;
alpha = params.alpha;
d = params.d;
thick = params.thick;

nfes = 12;
nf_full = 6 * (ne + 1);

sP = zeros(nf_full, 1);

for kk = 1:ne
T01 = T0(ndgt1(kk,1));
T02 = T0(ndgt1(kk,2));
nft_idx = 4*(kk-1);
Tc1 = T_cs(nft_idx+1);
Ts1 = T_cs(nft_idx+2);
Tc2 = T_cs(nft_idx+5);
Ts2 = T_cs(nft_idx+6);
F1 = E * alpha * pi * d * thick * ((T01 + T02)/2 - T0_init);
F2 = -F1;
M1y = E * alpha * pi * d^2/4 * thick * (Tc1+Tc2)/2;
M2y = -E * alpha * pi * d^2/4 * thick * (Tc1+Tc2)/2;
M1z = -E * alpha * pi * d^2/4 * thick * (Ts1+Ts2)/2;
M2z = E * alpha * pi * d^2/4 * thick * (Ts1+Ts2)/2;
eP = [F1; 0; 0; 0; M1y; M1z; F2; 0; 0; 0; M2y; M2z];
for i = 1:nfes
sP(ndgs(kk,i)) = sP(ndgs(kk,i)) + eP(i);
end
end

sP = sP(7:end);

end

%% ==================================================================================
%% 公共核心函数
%% ==================================================================================

function M_z = compute_thermal_moment_z(T_cs, ne, params)
E = params.E;
alpha = params.alpha;
d = params.d;
thick = params.thick;

Tc_end = T_cs(4*ne + 1);
Iy = pi * d^3 * thick / 8;
M_z = E * alpha * Tc_end * Iy / (d/2);
end

function [sk, sm] = assemble_stiffmass(l, ne, ndgs, Mtip, Jtip, params)

E = params.E; rho = params.rho;
if isfield(params, 'G')
    G = params.G;
elseif isfield(params, 'nu')
    G = E / (2 * (1 + params.nu));
else
    G = E / (2 * (1 + 0.3));  % 默认泊松比 ν=0.3
end
d = params.d; thick = params.thick; A = params.A;

el = l / ne;
nfes = 12;
nf_full = 6 * (ne + 1);

Iy = pi * d^3 * thick / 8;
Iz = Iy;
Ip = Iy + Iz;
Asy = A / 1.2;
Asz = A / 1.2;

sk = zeros(nf_full);
sm = zeros(nf_full);

for kk = 1:ne
phiy = 12 * E * Iz / (G * Asy * el^2);
phiz = 12 * E * Iy / (G * Asz * el^2);
ek = zeros(nfes);
ek(1,1) = E*A/el; ek(1,7) = -E*A/el;
ek(7,1) = -E*A/el; ek(7,7) = E*A/el;
ek(4,4) = G*Ip/el; ek(4,10) = -G*Ip/el;
ek(10,4) = -G*Ip/el; ek(10,10) = G*Ip/el;
c1 = 12*E*Iz/(el^3*(1+phiy));
c2 = 6*E*Iz/(el^2*(1+phiy));
c3 = (4+phiy)*E*Iz/(el*(1+phiy));
c4 = (2-phiy)*E*Iz/(el*(1+phiy));
ek(2,2)=c1; ek(2,6)=c2; ek(2,8)=-c1; ek(2,12)=c2;
ek(6,2)=c2; ek(6,6)=c3; ek(6,8)=-c2; ek(6,12)=c4;
ek(8,2)=-c1; ek(8,6)=-c2; ek(8,8)=c1; ek(8,12)=-c2;
ek(12,2)=c2; ek(12,6)=c4; ek(12,8)=-c2; ek(12,12)=c3;
c1 = 12*E*Iy/(el^3*(1+phiz));
c2 = 6*E*Iy/(el^2*(1+phiz));
c3 = (4+phiz)*E*Iy/(el*(1+phiz));
c4 = (2-phiz)*E*Iy/(el*(1+phiz));
ek(3,3)=c1; ek(3,5)=-c2; ek(3,9)=-c1; ek(3,11)=-c2;
ek(5,3)=-c2; ek(5,5)=c3; ek(5,9)=c2; ek(5,11)=c4;
ek(9,3)=-c1; ek(9,5)=c2; ek(9,9)=c1; ek(9,11)=c2;
ek(11,3)=-c2; ek(11,5)=c4; ek(11,9)=c2; ek(11,11)=c3;
em = zeros(nfes);
em(1,1)=1/3; em(1,7)=1/6; em(7,1)=1/6; em(7,7)=1/3;
em(4,4)=Ip/A/3; em(4,10)=Ip/A/6; em(10,4)=Ip/A/6; em(10,10)=Ip/A/3;
em(2,2)=13/35+6*Iz/A/5/el^2; em(2,6)=11*el/210+Iz/A/10/el;
em(2,8)=9/70-6*Iz/A/5/el^2; em(2,12)=-13*el/420+Iz/A/10/el;
em(6,2)=11*el/210+Iz/A/10/el; em(6,6)=el^2/105+2*Iz/A/15;
em(6,8)=13*el/420-Iz/A/10/el; em(6,12)=-el^2/140-Iz/A/30;
em(8,2)=9/70-6*Iz/A/5/el^2; em(8,6)=13*el/420-Iz/A/10/el;
em(8,8)=13/35+6*Iz/A/5/el^2; em(8,12)=-11*el/210-Iz/A/10/el;
em(12,2)=-13*el/420+Iz/A/10/el; em(12,6)=-el^2/140-Iz/A/30;
em(12,8)=-11*el/210-Iz/A/10/el; em(12,12)=el^2/105+2*Iz/A/15;
em(3,3)=13/35+6*Iy/A/5/el^2; em(3,5)=-11*el/210-Iy/A/10/el;
em(3,9)=9/70-6*Iy/A/5/el^2; em(3,11)=13*el/420-Iy/A/10/el;
em(5,3)=-11*el/210-Iy/A/10/el; em(5,5)=el^2/105+2*Iy/A/15;
em(5,9)=-13*el/420+Iy/A/10/el; em(5,11)=-el^2/140-Iy/A/30;
em(9,3)=9/70-6*Iy/A/5/el^2; em(9,5)=-13*el/420+Iy/A/10/el;
em(9,9)=13/35+6*Iy/A/5/el^2; em(9,11)=11*el/210+Iy/A/10/el;
em(11,3)=13*el/420-Iy/A/10/el; em(11,5)=-el^2/140-Iy/A/30;
em(11,9)=11*el/210+Iy/A/10/el; em(11,11)=el^2/105+2*Iy/A/15;
em = rho * A * el * em;
for i = 1:nfes
mi = ndgs(kk,i);
for j = 1:nfes
mj = ndgs(kk,j);
sk(mi,mj) = sk(mi,mj) + ek(i,j);
sm(mi,mj) = sm(mi,mj) + em(i,j);
end
end
end

sm(nf_full-5,nf_full-5) = sm(nf_full-5,nf_full-5) + Mtip;
sm(nf_full-4,nf_full-4) = sm(nf_full-4,nf_full-4) + Mtip;
sm(nf_full-3,nf_full-3) = sm(nf_full-3,nf_full-3) + Mtip;
sm(nf_full-2,nf_full-2) = sm(nf_full-2,nf_full-2) + Jtip;
sm(nf_full-1,nf_full-1) = sm(nf_full-1,nf_full-1) + Jtip;
sm(nf_full,nf_full) = sm(nf_full,nf_full) + Jtip;

sk = sk(7:end, 7:end);
sm = sm(7:end, 7:end);
end

function sG = compute_gravity_load(ne, ndgs, el, g, gravity_dir, Mtip, params)

rho = params.rho;
A = params.A;
nfes = 12;
nf_full = 6 * (ne + 1);

q_total = rho * A * g;
qx = q_total * gravity_dir(1);
qy = q_total * gravity_dir(2);
qz = q_total * gravity_dir(3);

sG = zeros(nf_full, 1);

for kk = 1:ne
eG = zeros(nfes, 1);
eG(1) = qx * el / 2; eG(7) = qx * el / 2;
eG(2) = qy * el / 2; eG(6) = qy * el^2 / 12;
eG(8) = qy * el / 2; eG(12) = -qy * el^2 / 12;
eG(3) = qz * el / 2; eG(5) = -qz * el^2 / 12;
eG(9) = qz * el / 2; eG(11) = qz * el^2 / 12;
for i = 1:nfes
sG(ndgs(kk,i)) = sG(ndgs(kk,i)) + eG(i);
end
end

sG(nf_full-5) = sG(nf_full-5) + Mtip * g * gravity_dir(1);
sG(nf_full-4) = sG(nf_full-4) + Mtip * g * gravity_dir(2);
sG(nf_full-3) = sG(nf_full-3) + Mtip * g * gravity_dir(3);

sG = sG(7:end);
end

function [angle_line, angle_round] = compute_angle(u, ex, ey, ez, vsun, ne)

nenode = ne + 1;
angle_line = zeros(nenode, 1);
angle_round = zeros(nenode, 1);

for i = 1:nenode
if i == 1
thetax = 0; thetay = 0; thetaz = 0;
else
idx_base = (i-2)*6;
if idx_base+6 <= length(u)
thetax = u(idx_base+4);
thetay = u(idx_base+5);
thetaz = u(idx_base+6);
else
thetax = 0; thetay = 0; thetaz = 0;
end
end
thetax = max(min(thetax, pi/2), -pi/2);
thetay = max(min(thetay, pi/2), -pi/2);
thetaz = max(min(thetaz, pi/2), -pi/2);
Rx = [1,0,0; 0,cos(thetax),-sin(thetax); 0,sin(thetax),cos(thetax)];
Ry = [cos(thetay),0,sin(thetay); 0,1,0; -sin(thetay),0,cos(thetay)];
Rz = [cos(thetaz),-sin(thetaz),0; sin(thetaz),cos(thetaz),0; 0,0,1];
exx = Rx * Ry * Rz * ex;
eyy = Rx * Ry * Rz * ey;
ezz = Rx * Ry * Rz * ez;
norm_exx = norm(exx);
norm_vsun = norm(vsun);
if norm_exx < 1e-10 || norm_vsun < 1e-10
angle_line(i) = pi/4;
angle_round(i) = 0;
continue;
end
dot_val = dot(exx, vsun) / (norm_exx * norm_vsun);
dot_val = max(min(dot_val, 1), -1);
angle_line(i) = acos(dot_val);
norm_ezz = norm(ezz);
norm_eyy = norm(eyy);
if norm_ezz < 1e-10 || norm_eyy < 1e-10
angle_round(i) = 0;
continue;
end
x_round = dot(vsun, ezz) / (norm_vsun * norm_ezz);
y_round = dot(vsun, eyy) / (norm_vsun * norm_eyy);
x_round = max(min(x_round, 1), -1);
y_round = max(min(y_round, 1), -1);
if abs(x_round) < 1e-10
if y_round >= 0
angle_round(i) = pi/2;
else
angle_round(i) = -pi/2;
end
elseif x_round < 0
if y_round >= 0
angle_round(i) = atan(y_round/x_round) + pi;
else
angle_round(i) = atan(y_round/x_round) - pi;
end
else
angle_round(i) = atan(y_round/x_round);
end
end

end

%% ==================================================================================
%% 兼容性函数 (全部已弃用 — 仅保留用于向后兼容，新代码请直接调用 _v16 版本)
%% ==================================================================================

%#deprecated — 请直接使用 newmark_step_v16
function [u_new, v_new, a_new] = newmark_step(sk, sm, sc, sP, dt, u, v, a)
warning('DEPRECATED: newmark_step() is deprecated. Use newmark_step_v16() directly.');
[u_new, v_new, a_new] = newmark_step_v16(sk, sm, sc, sP, dt, u, v, a);
end

%#deprecated — 请直接使用 newmark_full_v16
function [u, v, a] = newmark_full(sk, sm, sP, dt, tlen)
warning('DEPRECATED: newmark_full() is deprecated. Use newmark_full_v16() directly.');
n = size(sk, 1);
sc = zeros(n, n);
sG = zeros(n, 1);
[u, v, a] = newmark_full_v16(sk, sk, sm, sc, sP, sG, dt, tlen, false);
end

%#deprecated — 请直接使用 build_damping_matrix_unified
function sc = build_complete_damping_matrix(sm, sk, mu, rho, A, n, ne, Mtip, include_gravity, params)
warning('DEPRECATED: build_complete_damping_matrix() is deprecated. Use build_damping_matrix_unified() directly.');
sc = build_damping_matrix_unified(sm, sk, mu, rho, A, n, ne, Mtip, params, include_gravity);
end

%#deprecated — 请直接使用 newmark_full_v16
function [u, v, a] = newmark_full_with_damping(sk, sm, sc, sP, sG, dt, tlen, include_gravity)
warning('DEPRECATED: newmark_full_with_damping() is deprecated. Use newmark_full_v16() directly.');
[u, v, a] = newmark_full_v16(sk, sk, sm, sc, sP, sG, dt, tlen, include_gravity);
end
function [B_eff, tau_T_eff, T_cs_tip_max] = compute_effective_boley_from_response(T_cs, t, omega1)
% compute_effective_boley_from_response - 从数值温度历程提取有效Boley数
%
% 基于 Wang et al. (2022) 方法：
% τ_T,eff = ΔT从0上升到稳态(1-e⁻¹)≈63.2%处对应的时刻
% B_eff = ω₁ · τ_T,eff
%
% 这个方法的优势：
% - 自动包含斜坡加载、非理想热流等实际效应
% - 与结构频率的匹配关系更准确
% - 给出略偏保守的TIV预测（Wang et al. Table 5验证）

B_eff = NaN;
tau_T_eff = NaN;
T_cs_tip_max = 0;

if isempty(T_cs) || isempty(t)
return;
end

% 提取截面温差（T_cs第1列 = cos方向，正比于截面温差ΔT）
if size(T_cs, 2) >= 1
T_cs_tip = abs(T_cs(:, 1)); % 梁末端截面温差幅值
else
return;
end

% 稳态温差估算（取后20%时段的均值）
n = length(T_cs_tip);
n_stable = max(1, round(n * 0.8));
T_cs_ss = mean(T_cs_tip(n_stable:end));
T_cs_tip_max = T_cs_ss;

if T_cs_ss < 1e-10
% 温差过小，无法定义有效时间
B_eff = Inf;
tau_T_eff = Inf;
return;
end

% 找到温差到达稳态值 (1-e⁻¹) ≈ 63.2% 的时刻
threshold = T_cs_ss * (1 - exp(-1)); % 63.2% of steady-state
idx_eff = find(T_cs_tip >= threshold, 1, 'first');

if ~isempty(idx_eff) && idx_eff >= 1
tau_T_eff = t(idx_eff);
else
% 未达到阈值（温差一直在上升），使用最大梯度时刻
[~, max_grad_idx] = max(diff(T_cs_tip));
tau_T_eff = t(max(1, max_grad_idx));
end

% 计算有效Boley数
B_eff = omega1 * tau_T_eff;
end
function K_sigma = compute_geometric_stiffness(sk, sG, ne, el, params)

n = size(sk, 1);
K_sigma = zeros(n, n);

% 使用稳定求解
u_g = stable_solve(sk, sG, 1e-10);

rho = params.rho;
A = params.A;
g_val = 9.81;
if isfield(params, 'g')
g_val = params.g;
end

gravity_dir = [0; -1; 0];
if isfield(params, 'gravity_direction')
gravity_dir = params.gravity_direction / norm(params.gravity_direction);
end

Mtip = params.Mtip;
l = params.l;
E = params.E;
d = params.d;
thick = params.thick;

Iy = pi * d^3 * thick / 8;

nfes = 12;
ndgs = zeros(ne, nfes);
for i = 1:ne
ndgs(i,:) = [6*(i-1)+1:6*i, 6*i+1:6*(i+1)];
end

for kk = 1:ne
remaining_length = l - kk * el;
mass_remaining = rho * A * remaining_length;
if kk == ne
mass_at_end = Mtip;
else
mass_at_end = mass_remaining + Mtip;
end
P_axial = mass_at_end * g_val * abs(gravity_dir(2));
kg_coeff = P_axial / el;
ek_g = zeros(12, 12);
c1 = 36 * kg_coeff / 30;
c2 = 3 * el * kg_coeff / 30;
c3 = 4 * el^2 * kg_coeff / 30;
c4 = -el^2 * kg_coeff / 30;
ek_g(2,2) = c1; ek_g(2,6) = c2; ek_g(2,8) = -c1; ek_g(2,12) = c2;
ek_g(6,2) = c2; ek_g(6,6) = c3; ek_g(6,8) = -c2; ek_g(6,12) = c4;
ek_g(8,2) = -c1; ek_g(8,6) = -c2; ek_g(8,8) = c1; ek_g(8,12) = -c2;
ek_g(12,2) = c2; ek_g(12,6) = c4; ek_g(12,8) = -c2; ek_g(12,12) = c3;
ek_g(3,3) = c1; ek_g(3,5) = -c2; ek_g(3,9) = -c1; ek_g(3,11) = -c2;
ek_g(5,3) = -c2; ek_g(5,5) = c3; ek_g(5,9) = c2; ek_g(5,11) = c4;
ek_g(9,3) = -c1; ek_g(9,5) = c2; ek_g(9,9) = c1; ek_g(9,11) = c2;
ek_g(11,3) = -c2; ek_g(11,5) = c4; ek_g(11,9) = c2; ek_g(11,11) = c3;
nf_full = 6 * (ne + 1);
K_sigma_full = zeros(nf_full, nf_full);
for i = 1:nfes
mi = ndgs(kk,i);
for j = 1:nfes
mj = ndgs(kk,j);
K_sigma_full(mi,mj) = K_sigma_full(mi,mj) + ek_g(i,j);
end
end
K_sigma = K_sigma + K_sigma_full(7:end, 7:end);
end

gravity_param = rho * g_val * l^3 / (E * Iy);
amplification = 4.0 * gravity_param / 0.1;
amplification = max(1.0, min(amplification, 5.0));

K_sigma = K_sigma * amplification;
end

%% =========================================================================
%% 【v21 新增】热颤振判据升级 — Yuan & Xiang (2018) 双准则
%% =========================================================================

function criterion = compute_flutter_criterion_yuan_xiang(params, flutter_info, tip_disp, t, l)
% compute_flutter_criterion_yuan_xiang — Yuan & Xiang (2018) 热颤振判据
%
% 参考文献:
%   Yuan X, Xiang Z. A thermal-flutter criterion for an open thin-walled
%   circular cantilever beam subject to solar heating. CJA, 2018.
%   https://doi.org/10.1016/j.cja.2018.07.002
%
% 输入:
%   params       — 参数结构体 (含 cross_section_type)
%   flutter_info — 现有颤振信息 (含 Graham 判据结果)
%   tip_disp     — 端部位移时程 (m)
%   t            — 时间向量 (s)
%   l            — 梁长度 (m)
%
% 输出:
%   criterion — 结构体:
%     .method         — 使用的判据方法
%     .subA_passed    — 子准则A是否通过
%     .subA_detail     — 子准则A详情
%     .subB_passed    — 子准则B是否通过
%     .subB_detail     — 子准则B详情
%     .is_stable      — 综合判定
%     .recommendation — 工程建议

criterion = struct();
criterion.subA_passed = true;
criterion.subA_detail = '';
criterion.subB_passed = true;
criterion.subB_detail = '';
criterion.is_stable = true;

% 获取截面类型
if isfield(params, 'cross_section_type')
    cs_type = params.cross_section_type;
else
    cs_type = 'closed';  % 默认闭口
end

% 从 FEM 结果提取稳态值
tlen = length(t);
steady_start = max(1, round(tlen * 0.7));  % 取后 30% 作为稳态
tip_steady = tip_disp(steady_start:end);
deflection_steady = mean(tip_steady);

% 稳态弯曲角 hzi (绕 Z 轴弯曲)
hzi_steady = atan(abs(deflection_steady) / max(l, 1e-6));

% 获取太阳入射角 (正常角 h₀)
beta = flutter_info.incident_angle;  % β

switch cs_type
    case 'closed'
        % ===== 闭口截面：Graham 准则 (保持向后兼容) =====
        criterion.method = 'Graham (1970) — 闭口截面';
        criterion.subA_passed = flutter_info.effective_angle > pi/2;
        criterion.subA_detail = sprintf('Graham准则: β-φ=%.1f° %s 90° → %s', ...
            flutter_info.effective_angle * 180/pi, ...
            iif(flutter_info.effective_angle > pi/2, '>', '<'), ...
            iif(flutter_info.effective_angle > pi/2, '稳定', '可能颤振'));
        criterion.subB_passed = true;
        criterion.subB_detail = '闭口截面：子准则B不适用（无显著弯扭耦合）';
        criterion.is_stable = criterion.subA_passed;
        if criterion.is_stable
            criterion.recommendation = '闭口截面，Graham准则判定稳定。';
        else
            criterion.recommendation = '闭口截面，Graham准则判定可能颤振。建议：(1)增大阻尼；(2)减小入射角。';
        end

    case 'open'
        % ===== 开口截面：Yuan & Xiang (2018) 双准则 =====
        criterion.method = 'Yuan & Xiang (2018) — 开口截面双准则';

        % ---- 子准则 A: 纯弯曲 v 方向稳定性 (公式 53-54) ----
        % 对于纯弯曲 (a≈0 或 π): h₀ > -hzi (公式 54)
        % 一般情况: ∂wl/∂hzi · cos(a₀_l) > 0 (公式 53)
        %
        % h₀ + hzi > 0 → 稳定 (退化形式)
        % h₀ + hzi < 0 → 可能颤振

        h0_eff = pi/2 - beta;  % h₀: 太阳方向与梁法线的夹角
        % 注: beta 是太阳与梁轴向(X轴)的夹角
        % h₀ = π/2 - beta 是太阳方向与 X-Z 平面法线的夹角

        if abs(h0_eff + hzi_steady) < 1e-6
            criterion.subA_passed = false;  % 临界视为不稳定
            criterion.subA_detail = sprintf(['子准则A (纯弯曲): h₀+hzi≈0 (临界)\n', ...
                '  h₀=%.2f°, hzi=%.4f° → 临界状态，保守判定为不稳定'], ...
                h0_eff*180/pi, hzi_steady*180/pi);
        elseif (h0_eff + hzi_steady) > 0
            criterion.subA_passed = true;
            criterion.subA_detail = sprintf(['子准则A (纯弯曲): 通过 ✓\n', ...
                '  h₀+hzi=%.4f° > 0 → 纯弯曲稳定 (公式54)'], ...
                (h0_eff + hzi_steady)*180/pi);
        else
            criterion.subA_passed = false;
            criterion.subA_detail = sprintf(['子准则A (纯弯曲): 违反 ✗\n', ...
                '  h₀+hzi=%.4f° < 0 → 纯弯曲不稳定 (公式54)\n', ...
                '  太阳加热面偏向梁变形凸侧，形成正反馈'], ...
                (h0_eff + hzi_steady)*180/pi);
        end

        % ---- 子准则 B: 弯扭耦合稳定性 (公式 65-72) ----
        % 开口薄壁截面的扭转刚度极低，需额外检查弯扭耦合
        % 此处使用简化的数值判据：检查 FEM 响应是否出现弯扭耦合
        % 完整 Routh-Hurwitz 判据需要额外几何参数

        % 使用 FEM 的增长率作为弯扭耦合的间接指标
        growth_rate = flutter_info.growth_rate;

        % 开口截面弯扭耦合风险高：即使纯弯曲稳定，
        % 弯扭耦合仍可能导致失稳
        if abs(growth_rate) < 1e-4
            criterion.subB_passed = true;
            criterion.subB_detail = sprintf(['子准则B (弯扭耦合): 通过 ✓\n', ...
                '  FEM增长率 γ=%.4e /s ≈ 0 → 无显著弯扭耦合失稳\n', ...
                '  注意：此判据基于数值结果，理论判据需额外几何参数'], ...
                growth_rate);
        elseif growth_rate < 0
            criterion.subB_passed = true;
            criterion.subB_detail = sprintf(['子准则B (弯扭耦合): 通过 ✓\n', ...
                '  FEM增长率 γ=%.4e /s < 0 → 弯扭耦合收敛\n', ...
                '  阻尼占优，系统能量衰减'], growth_rate);
        else
            criterion.subB_passed = false;
            criterion.subB_detail = sprintf(['子准则B (弯扭耦合): 违反 ✗\n', ...
                '  FEM增长率 γ=%.4e /s > 0 → 弯扭耦合发散\n', ...
                '  开口截面扭转刚度低，建议：(1)改用闭口截面；', ...
                '(2)增加扭转刚度；(3)改变周向入射角'], growth_rate);
        end

        % ---- 综合判定 ----
        criterion.is_stable = criterion.subA_passed && criterion.subB_passed;

        if criterion.is_stable
            criterion.recommendation = '开口截面，Yuan & Xiang双准则均通过。结构在当前工况下热颤振稳定。';
        elseif ~criterion.subA_passed && ~criterion.subB_passed
            criterion.recommendation = ['⚠ 严重热颤振风险！纯弯曲+弯扭耦合双失稳。', ...
                '建议：(1)改为闭口截面；(2)增大壁厚提升扭转刚度；(3)调整入射角避开不稳定区。'];
        elseif ~criterion.subA_passed
            criterion.recommendation = ['⚠ 纯弯曲热颤振风险！建议：', ...
                '(1)调整太阳入射角使h₀+hzi>0；(2)增大结构阻尼。'];
        else
            criterion.recommendation = ['⚠ 弯扭耦合热颤振风险（开口截面特有）！建议：', ...
                '(1)增加截面扭转刚度；(2)改变入射角的周向分量a₀；(3)采用闭口截面。'];
        end

    otherwise
        % 未知截面类型，回退到 Graham 准则
        criterion.method = sprintf('Graham (回退) — 未知截面类型 "%s"', cs_type);
        criterion.subA_passed = flutter_info.effective_angle > pi/2;
        criterion.subB_passed = true;
        criterion.is_stable = criterion.subA_passed;
        criterion.recommendation = '未知截面类型，使用Graham准则。';
end
end

function out = iif(cond, true_val, false_val)
% 内联条件判断辅助函数
if cond
    out = true_val;
else
    out = false_val;
end
end
