function bucklingResult = evaluateThermalBuckling2D(pp, T_field, f_modes_ref)
% evaluateThermalBuckling2D — 二维板热屈曲/后屈曲风险初步评价
%  文献依据: Pandey & Pradyumna (2017), 丁勇&薛明德 (2006)
%  第一阶段: 工程判据 — 基于热应力与临界屈曲应力的比较
%
% 输入:
%   pp          — plate_params
%   T_field     — 温度场 (nNodes × nSteps, K)
%   f_modes_ref — 参考模态频率 (无热应力时), Hz
%
% 输出:
%   bucklingResult.DeltaT_max      — 最大温升 (K)
%   bucklingResult.DeltaT_cr_est   — 估计临界屈曲温差 (K)
%   bucklingResult.thermalStressRatio — 热应力/临界应力比
%   bucklingResult.riskLevel       — 'Low'|'Moderate'|'High'|'Critical'
%   bucklingResult.isSafe          — 是否安全 (逻辑值)
%   bucklingResult.freqShiftEst    — 估计频率偏移 (%)
%   bucklingResult.warningMessage  — 警告信息

g = pp.geom; m = pp.matl; th = pp.thermal;
Lx = g.Lx; Ly = g.Ly; h = g.h;
E = m.E; nu = m.nu; alpha_T = m.alpha;
T0 = th.T0;

% 最大温升
DeltaT_max = max(T_field(:)) - T0;

% 估计临界屈曲温差 (矩形悬臂板简化)
% 基于 Euler 屈曲公式: σ_cr = k·π²E/[12(1-ν²)]·(h/a)²
% 热应力: σ_th = E·α·ΔT/(1-ν)
% 临界: σ_th = σ_cr → ΔT_cr = k·π²h²/[12(1+ν)α·a²]

k_buckle = 1.0;  % 悬臂板屈曲系数 (保守)
a_char = min(Lx, Ly);
DeltaT_cr_est = k_buckle * pi^2 * h^2 / (12 * (1 + nu) * alpha_T * a_char^2);

% 热应力与临界应力比
thermalStressRatio = DeltaT_max / max(DeltaT_cr_est, 1e-6);

% 风险等级
if thermalStressRatio < 0.3
    riskLevel = 'Low';
    isSafe = true;
elseif thermalStressRatio < 0.7
    riskLevel = 'Moderate';
    isSafe = true;
elseif thermalStressRatio < 1.0
    riskLevel = 'High';
    isSafe = false;
else
    riskLevel = 'Critical';
    isSafe = false;
end

% 估计频率偏移 (热应力导致刚度变化)
% 近似: f/f0 ≈ sqrt(1 - σ_th/σ_cr)
if thermalStressRatio < 1.0
    freqShiftEst = (1 - sqrt(1 - thermalStressRatio)) * 100;
else
    freqShiftEst = NaN;  % 屈曲后频率无定义
end

% 警告信息
if ~isSafe
    wm = sprintf(['WARNING: Thermal buckling risk is %s!\n'...
        '  DeltaT_max=%.2f K > DeltaT_cr_est=%.2f K\n'...
        '  Thermal stress ratio=%.2f\n'...
        '  Recommend: reduce DeltaT or increase plate thickness'],...
        riskLevel, DeltaT_max, DeltaT_cr_est, thermalStressRatio);
else
    wm = sprintf('Thermal buckling risk: %s (DeltaT_max=%.2fK, DeltaT_cr=%.2fK, ratio=%.2f)',...
        riskLevel, DeltaT_max, DeltaT_cr_est, thermalStressRatio);
end

bucklingResult = struct();
bucklingResult.DeltaT_max = DeltaT_max;
bucklingResult.DeltaT_cr_est = DeltaT_cr_est;
bucklingResult.thermalStressRatio = thermalStressRatio;
bucklingResult.riskLevel = riskLevel;
bucklingResult.isSafe = isSafe;
bucklingResult.freqShiftEst = freqShiftEst;
bucklingResult.warningMessage = wm;
bucklingResult.description = sprintf([...
    'Thermal buckling evaluation (simplified engineering criterion)\n'...
    '  DeltaT_max=%.2f K | DeltaT_cr=%.2f K | ratio=%.4f | %s\n'...
    '  Freq shift est: %.2f%% | Note: simplified, not nonlinear post-buckling'],...
    DeltaT_max, DeltaT_cr_est, thermalStressRatio, riskLevel, freqShiftEst);
end
