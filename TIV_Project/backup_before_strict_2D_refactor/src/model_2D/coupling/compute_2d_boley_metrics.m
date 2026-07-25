%% compute_2d_boley_metrics.m — 二维 Boley 参数与 DAF 诊断
%  提取自: plate_solver_2D_robust.m Block 3 + performThermalAnalysis2D_Enhanced
%  参考文献: Boley (1956), "Thermally induced vibrations of beams"

function boley = compute_2d_boley_metrics(tau_th, f1, tau_r, options)
% compute_2d_boley_metrics — 计算 Boley 数、DAF、响应分类
%
% 输入:
%   tau_th  — 热特征时间 (s), τ_th = ρ·c·(h/2)²/k
%   f1      — 结构基频 (Hz)
%   tau_r   — 热流上升时间 (s)
%   options — 选项 (可选)
%     .tau_cond — 导热特征时间 (默认 = tau_th)
%     .xi_damp  — 阻尼比 (默认 0.02)
%
% 输出 boley 结构体:
%   .B_classical    — 经典 Boley 数 B = ω₁·τ_th
%   .B_effective    — 有效 Boley 数 (含 τ_r)
%   .DAF_theoretical — 理论 DAF
%   .DAF_actual     — 实际 DAF (需外部填入)
%   .regime         — 响应分类: 'dynamic' | 'transitional' | 'quasi-static'
%   .tau_eff        — 有效热时间 τ_eff = √(τ_th² + τ_r²)

if nargin < 4, options = struct(); end
if ~isfield(options, 'tau_cond'), options.tau_cond = tau_th; end
if ~isfield(options, 'xi_damp'),  options.xi_damp  = 0.02; end

omega1 = 2 * pi * f1;

%% ── 经典 Boley 数 ───────────────────────────────────────────────────
boley.B_classical = omega1 * tau_th;

%% ── 有效 Boley 数 (Wang 2022, RSS 组合) ─────────────────────────────
tau_eff = sqrt(tau_th^2 + tau_r^2);
boley.B_effective = omega1 * tau_eff;
boley.tau_eff = tau_eff;

%% ── 理论 DAF (Boley 1956 公式) ──────────────────────────────────────
%  DAF = 1 + 1/√(1 + B²)
if ~isnan(boley.B_effective) && boley.B_effective > 0
    boley.DAF_theoretical = 1 + 1 / sqrt(1 + boley.B_effective^2);
else
    boley.DAF_theoretical = 2.0;   % B→0 极限
end
boley.DAF_actual = NaN;   % 需从 FEM 结果填入

%% ── 响应分类 ────────────────────────────────────────────────────────
if boley.B_effective < 1
    boley.regime = 'dynamic';
    boley.description = 'TIV 显著 (B < 1) — 动态响应远大于准静态';
elseif boley.B_effective < 10
    boley.regime = 'transitional';
    boley.description = '中等 TIV (1 ≤ B < 10) — 动态/准静态混合';
else
    boley.regime = 'quasi-static';
    boley.description = '准静态为主 (B ≥ 10) — 动态效应可忽略';
end

%% ── 阻尼修正 DAF ────────────────────────────────────────────────────
xi = options.xi_damp;
boley.DAF_damped = boley.DAF_theoretical / (1 + 2 * xi * boley.B_effective);

fprintf('  [compute_2d_boley_metrics] B_classical=%.2f, B_eff=%.2f, DAF_th=%.3f, regime: %s\n', ...
    boley.B_classical, boley.B_effective, boley.DAF_theoretical, boley.regime);
end

%% ── 辅助函数: Boley 扫描 ────────────────────────────────────────────

function scan = boley_parameter_scan(tau_th, f1, tau_r_list)
% boley_parameter_scan — τ_r 参数扫描, 生成 DAF-α 曲线
%
% 输入:
%   tau_th      — 热特征时间 (s)
%   f1          — 基频 (Hz)
%   tau_r_list  — τ_r 参数列表 (s)
%
% 输出 scan 结构体:
%   .alpha       — α = τ_r / τ_th
%   .B_eff       — 有效 Boley 数
%   .DAF_theory  — 理论 DAF

scan.alpha = tau_r_list / tau_th;
scan.B_eff = zeros(size(tau_r_list));
scan.DAF_theory = zeros(size(tau_r_list));

for i = 1:length(tau_r_list)
    b = compute_2d_boley_metrics(tau_th, f1, tau_r_list(i));
    scan.B_eff(i) = b.B_effective;
    scan.DAF_theory(i) = b.DAF_theoretical;
end
end
