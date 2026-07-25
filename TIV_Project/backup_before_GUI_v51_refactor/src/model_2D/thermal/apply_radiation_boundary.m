%% apply_radiation_boundary.m — 表面辐射边界条件模块
%  提取自: plate_solver_2D_robust.m
%  计算顶面/底面辐射散热项

function Q_rad = apply_radiation_boundary(T_surface, epsilon, T_space)
% apply_radiation_boundary — 计算表面辐射热流
%
% 输入:
%   T_surface — 表面温度 (K), 标量或向量
%   epsilon   — 表面发射率 (0 < ε ≤ 1)
%   T_space   — 空间背景温度 (K), 默认 4
%
% 输出:
%   Q_rad — 辐射热流 (W/m²), 正值为散热
%           公式: Q_rad = ε · σ · (T⁴ − T_space⁴)
%           σ = 5.67×10⁻⁸ W/(m²·K⁴)

if nargin < 3, T_space = 4; end

sigma_SB = 5.67e-8;   % Stefan-Boltzmann 常数 (W/(m²·K⁴))

% 防止负温度导致复数
T_safe = max(T_surface, 1);

Q_rad = epsilon * sigma_SB * (T_safe.^4 - T_space^4);
end

%% ── 辅助函数: 双面辐射 ──────────────────────────────────────────────

function [Q_rad_top, Q_rad_bot] = apply_dual_radiation(T_top, T_bot, epsilon_top, epsilon_bot, T_space)
% apply_dual_radiation — 同时计算顶面/底面辐射
%
% 输入:
%   T_top, T_bot   — 顶面/底面温度 (K)
%   epsilon_top     — 顶面发射率
%   epsilon_bot     — 底面发射率 (默认 = epsilon_top)
%   T_space         — 空间温度 (K), 默认 4
%
% 输出:
%   Q_rad_top — 顶面辐射热流 (W/m²)
%   Q_rad_bot — 底面辐射热流 (W/m²)

if nargin < 4, epsilon_bot = epsilon_top; end
if nargin < 5, T_space = 4; end

Q_rad_top = apply_radiation_boundary(T_top, epsilon_top, T_space);
Q_rad_bot = apply_radiation_boundary(T_bot, epsilon_bot, T_space);
end
