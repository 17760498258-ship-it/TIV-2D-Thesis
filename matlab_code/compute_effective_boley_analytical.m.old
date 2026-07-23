function eff_boley = compute_effective_boley_analytical(params, f1)
% compute_effective_boley_analytical — 解析有效Boley数 (无需FEM)
%
% 参考文献:
%   Wang J, et al. Predicting the on-orbit thermally induced vibration
%   through the integrated numerical and experimental approach.
%   Acta Astronautica, 2022. https://doi.org/10.1016/j.actaastro.2021.12.042
%
% 公式:
%   τ_th  = 经典热特征时间 (传导+辐射)
%   τ_r   = 热流上升时间 (从 params.heat_flux_rise_time)
%   τ_eff = √(τ_th² + τ_r²)          ← RSS 组合
%   B_cla = ω₁ · τ_th                ← 经典 Boley
%   B_eff = ω₁ · τ_eff               ← 有效 Boley
%   DAF_cla = 1 + 1/√(1 + B_cla²)    ← 经典放大因子
%   DAF_eff = 1 + 1/√(1 + B_eff²)    ← 有效放大因子
%
% 关键发现 (Wang 2022 Table 5):
%   - 有效Boley始终大于经典Boley → 更保守的TIV预测
%   - 有效DAF更接近实测值
%   - τ_r越大, B_eff与B_cla差异越显著

eff_boley = struct();

% 提取参数
rho   = params.rho;
c_val = params.c;
k_val = params.k;
d     = params.d;
thick = params.thick;
eps   = params.epsilon;
T0    = params.T0;
R     = d / 2;
sigma_SB = 5.67e-8;
omega1 = 2 * pi * f1;

% 【v21 新增】温度相关材料属性
mat_name = 'User';
use_temp_dep = false;
T_eval = 293;
if isfield(params, 'material_name')
    mat_name = params.material_name;
end
if isfield(params, 'use_temp_dependent') && params.use_temp_dependent
    use_temp_dep = true;
    T_eval = max(T0, 100);  % 使用当前温度评估属性
end
if use_temp_dep
    mt = material_database(mat_name, T_eval);
    rho   = mt.rho;
    c_val = mt.c;
    k_val = mt.k;
    eps   = mt.epsilon;
end

% 经典 tau_th (传导项)
tau_cond = rho * c_val * R^2 / k_val;

% 辐射修正 (使用稳态温度)
a_sr = 0.5;
I_sun = params.heat_flux_max;
if isfield(params, 'vsun')
    ex = [1; 0; 0];
    vsun = params.vsun / norm(params.vsun);
    sin_theta = max(sin(acos(min(max(dot(ex, vsun), -1), 1))), 0.01);
else
    sin_theta = 0.866;
end
T_solar = a_sr * I_sun * sin_theta / (pi * eps * sigma_SB);
T_ss = (T_solar + max(T0, 2.7)^4)^0.25;
rad_coeff = 4 * sigma_SB * eps * T_ss^3 / (rho * c_val * thick);

if rad_coeff < 1/(tau_cond) * 0.1
    tau_th = tau_cond;
else
    tau_th = 1 / (1/tau_cond + rad_coeff);
end

% 保存理论值
tau_th_theory = tau_th;

% 【v21 新增】实验热特征时间校准 (Fan et al. 2020)
% 当启用实验校准时，使用实验 τ_exp 替代理论 τ_th
if isfield(params, 'use_exp_tau') && params.use_exp_tau
    if isfield(params, 'tau_exp') && params.tau_exp > 0
        tau_th = params.tau_exp;
    elseif isfield(params, 'tau_correction_factor') && params.tau_correction_factor > 0
        tau_th = tau_th_theory * params.tau_correction_factor;
    end
end

% 热流上升时间
if isfield(params, 'heat_flux_rise_time')
    tau_r = params.heat_flux_rise_time;
else
    tau_r = 100;  % 默认 100s
end

% RSS 有效热特征时间
tau_eff = sqrt(tau_th^2 + tau_r^2);

% Boley 数
B_classical = omega1 * tau_th;
B_effective = omega1 * tau_eff;

% DAF
DAF_classical = 1 + 1 / sqrt(1 + B_classical^2);
DAF_effective = 1 + 1 / sqrt(1 + B_effective^2);

% 响应类型 (基于有效Boley)
if B_effective > 10
    resp_type = '准静态主导';
elseif B_effective > 1
    resp_type = '过渡区域';
else
    resp_type = '强动态效应';
end

% 组装输出
eff_boley.tau_th          = tau_th;
eff_boley.tau_th_theory   = tau_th_theory;
eff_boley.tau_r           = tau_r;
eff_boley.tau_eff         = tau_eff;
eff_boley.B_classical     = B_classical;
eff_boley.B_effective     = B_effective;
eff_boley.DAF_classical   = DAF_classical;
eff_boley.DAF_effective   = DAF_effective;
eff_boley.f1              = f1;
eff_boley.omega1          = omega1;
eff_boley.T_ss            = T_ss;
eff_boley.response_type   = resp_type;
eff_boley.ratio_Beff_Bcla = B_effective / max(B_classical, 1e-6);

% 实验校准信息
if isfield(params, 'use_exp_tau') && params.use_exp_tau
    eff_boley.is_calibrated = true;
    eff_boley.calib_factor  = tau_th / max(tau_th_theory, 1e-6);
else
    eff_boley.is_calibrated = false;
    eff_boley.calib_factor  = 1.0;
end

% 温度相关材料信息
eff_boley.material_name    = mat_name;
eff_boley.use_temp_dep     = use_temp_dep;
eff_boley.T_eval           = T_eval;
end
