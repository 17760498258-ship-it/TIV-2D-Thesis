function gcf = gravity_correction_factor(params, test_mode)
% gravity_correction_factor — 重力修正因子 (地面→在轨映射) (v21 新增)
%
% 参考文献:
%   Fan C, et al. Experimental Investigation of Heat Flux Characteristics
%   on the Thermally Induced Vibration. IJAM, 2020.
%   — 重力使频率从 0.422→0.188 Hz (降幅55%)
%
%   Wang J, et al. Predicting the on-orbit TIV through integrated
%   numerical and experimental approach. Acta Astronautica, 2022.
%   — 悬吊法频率略高于在轨 (~2%)
%
% 输入:
%   params    — 结构参数 (需含 l,d,thick,E,rho,Mtip,include_gravity,g)
%   test_mode — 'horizontal'|'vertical'|'suspended'|'orbit'
%
% 输出:
%   gcf — 结构体:
%     .freq_correction  — f_orbit / f_ground
%     .disp_correction  — u_orbit / u_ground (近似)
%     .f_ground_est     — 估计地面频率 (Hz)
%     .f_orbit_est      — 估计在轨频率 (Hz)
%     .mode_description — 模式描述

gcf = struct();
gcf.test_mode = test_mode;

% 提取参数
l     = params.l;
d     = params.d;
thick = params.thick;
E     = params.E;
rho   = params.rho;
Mtip  = params.Mtip;
A     = pi * d * thick;
Iy    = pi * d^3 * thick / 8;

% 计算无重力在轨基频
beam_mass = rho * A * l;
if Mtip > 0
    m_eff = 0.236 * beam_mass + Mtip;
    omega1_orbit = sqrt(3 * E * Iy / (m_eff * l^3));
else
    lambda1 = 1.875;
    mass_per_length = rho * A;
    omega1_orbit = (lambda1^2) * sqrt(E * Iy / (mass_per_length * l^4));
end
f_orbit = omega1_orbit / (2 * pi);

% 重力轴向载荷
g_val = 9.81;
if isfield(params, 'g'); g_val = params.g; end
total_mass = beam_mass + Mtip;
P_g = total_mass * g_val;
P_cr = pi^2 * E * Iy / (4 * l^2);
freq_ratio_axial = sqrt(1 + P_g / max(P_cr, 1e-6));
freq_ratio_axial = max(1.0, min(freq_ratio_axial, 3.0));

switch lower(test_mode)
    case 'horizontal'
        % 水平悬臂梁：重力垂直于梁轴 → 显著增大等效刚度
        % Fan et al. (2020): f_orbit/f_ground ≈ 2.24
        gcf.mode_description = '水平悬臂 (Fan 2020) — 重力⊥梁轴';
        gcf.f_correction_ratio = 2.24;  % 实验值
        gcf.f_ground_est = f_orbit / 2.24;
        gcf.f_orbit_est  = f_orbit;
        gcf.disp_correction = (2.24)^2;  % 位移 ∝ 1/f² (近似)

    case 'vertical'
        % 垂直悬挂：重力平行于梁轴 → 仅轴向刚化
        gcf.mode_description = '垂直悬挂 — 重力∥梁轴, 仅轴向刚化';
        gcf.f_correction_ratio = freq_ratio_axial;
        gcf.f_ground_est = f_orbit / freq_ratio_axial;
        gcf.f_orbit_est  = f_orbit;
        gcf.disp_correction = freq_ratio_axial^2;

    case 'suspended'
        % 悬吊补偿 (Wang et al. 2022): 弦约束 → 频率略高
        gcf.mode_description = '悬吊补偿 (Wang 2022) — 弦约束≈2%频率增加';
        gcf.f_correction_ratio = 0.98;  % 在轨频率略低于悬吊
        gcf.f_ground_est = f_orbit / 0.98;
        gcf.f_orbit_est  = f_orbit;
        gcf.disp_correction = 1.0 / (0.98^2);

    case 'orbit'
        % 在轨微重力：无修正
        gcf.mode_description = '在轨微重力 — 无重力效应';
        gcf.f_correction_ratio = 1.0;
        gcf.f_ground_est = f_orbit;
        gcf.f_orbit_est  = f_orbit;
        gcf.disp_correction = 1.0;

    otherwise
        gcf.mode_description = sprintf('未知模式 "%s" — 使用在轨默认', test_mode);
        gcf.f_correction_ratio = 1.0;
        gcf.f_ground_est = f_orbit;
        gcf.f_orbit_est  = f_orbit;
        gcf.disp_correction = 1.0;
end

% 补充信息
gcf.f_orbit_theory   = f_orbit;
gcf.freq_ratio_axial = freq_ratio_axial;
gcf.P_gravity        = P_g;
gcf.P_critical       = P_cr;
gcf.beam_mass        = beam_mass;
gcf.total_mass       = total_mass;
end
