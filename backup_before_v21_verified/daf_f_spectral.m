function f_val = daf_f_spectral(x, model_type, xi_damp)
% daf_f_spectral — 频域衰减因子 f(α) 统一计算模块
%
% 输入:
%   x          — ω₁·τ_r (无量纲频率-上升时间乘积)
%   model_type — 热流模型: 'step' | 'linear' | 'sinusoidal' | 'exponential'
%   xi_damp    — 阻尼比 (可选, 默认 1e-4)
%
% 输出:
%   f_val — 频谱衰减因子, f = |I_model(jω₁) / I_step(jω₁)|
%           物理约束: f ∈ [0, 1] (非共振带), 共振带上限由 ξ 约束
%
% 公式来源:
%   Step:   f = 1 (基准)
%   Linear: f = |sinc(x/2)| = |sin(x/2) / (x/2)|
%   Sine:   f = sqrt(1+r²-2r·sin(x)) / |1-r²|, r = 2x/π
%           共振带 |r-1|<0.05 采用限幅锁定, 消除浮点相消虚假尖峰
%   Exp:    f = 1 / sqrt(1 + (x/4)²)  (零阶近似)
%
% 验证:
%   已通过三区间 FEM 验证 (displayThreeZoneValidation)
%   对默认参数 (f₁≈0.0567Hz, τ_r=8s), 各模型 f 值与手稿 Table 10 一致
%
% 版本: v24 → standalone (从 ThermalResponseAnalysisSystem_v20 提取)
%       统一替代 daf_f_spectral_v24 和 daf_f_spectral_improved

if nargin < 3 || isempty(xi_damp) || xi_damp <= 0
    xi_damp = 1e-4;
end

switch model_type
    case 'step'
        f_val = 1.0;
        return;

    case {'linear', 'ramp'}
        if x < 1e-8
            f_val = 1.0;
        else
            f_val = abs(sin(x / 2.0) / (x / 2.0));
        end

    case 'sinusoidal'
        if x < 1e-8
            f_val = 1.0;
            return;
        end
        r = 2.0 * x / pi;
        delta_r = r - 1.0;
        if abs(delta_r) < 0.05
            % 特征频率匹配点邻域 |r-1|<0.05（约 x∈[1.49,1.65]）
            % 直接锁定极限值，彻底消除浮点相消误差导致的虚假尖峰
            % 理论极限 = sqrt(1+π²/4)/2 ≈ 0.931326
            f_val = sqrt(1.0 + pi^2/4.0) / 2.0;
        else
            numerator   = sqrt(max(0.0, 1.0 + r^2 - 2.0*r*sin(x)));
            denominator = abs(1.0 - r^2);
            f_val = numerator / denominator;
        end

    case 'exponential'
        if x < 1e-8
            f_val = 1.0;
        else
            f_val = 1.0 / sqrt(1.0 + (x / 4.0)^2);
        end

    otherwise
        warning('daf_f_spectral: 未知模型类型 "%s"，返回 f=1。', model_type);
        f_val = 1.0;
        return;
end

% 数值保护与物理上界约束
if isnan(f_val) || ~isfinite(f_val) || f_val < 0
    f_val = 1.0;
    return;
end

in_resonance_band = false;
if strcmp(model_type, 'sinusoidal')
    r_check = 2.0 * x / pi;
    in_resonance_band = (abs(r_check - 1.0) < 0.2);
end

if in_resonance_band
    f_ceil = 1.0 / (2.0 * max(xi_damp, 1e-6));
    f_val  = min(f_val, f_ceil);
else
    f_val  = min(f_val, 1.0);
end
end
