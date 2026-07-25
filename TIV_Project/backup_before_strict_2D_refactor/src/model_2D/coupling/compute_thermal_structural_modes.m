%% compute_thermal_structural_modes.m — 热-结构耦合模态分析
%  提取自: performThermalAnalysis2D_Enhanced + computeDAFAlpha2D

function ts_modes = compute_thermal_structural_modes(K, M, freeDOF, T_avg, pp, options)
% compute_thermal_structural_modes — 热-结构耦合模态分析
%
% 计算含热应力效应的结构模态。热应力通过几何刚度矩阵 K_σ(T) 影响固有频率。
%
% 输入:
%   K, M    — 全局刚度/质量矩阵 (nDOF × nDOF)
%   freeDOF — 自由 DOF 列表
%   T_avg   — 平均温度场 (nNodes × 1, K)
%   pp      — plate_params 输出
%   options — 选项 (可选)
%     .include_thermal_stress — 是否包含热应力 (默认 false, 待实现)
%     .n_modes                — 计算模态数 (默认 4)
%
% 输出 ts_modes 结构体:
%   .frequencies    — 固有频率 (Hz)
%   .f1             — 基频 (Hz)
%   .f_shift_ratio  — 热应力引起的频率变化比例 f(T)/f(T₀)
%   .modes          — 模态振型 (nFree × n_modes)
%   .success        — 计算是否成功

if nargin < 6, options = struct(); end
if ~isfield(options, 'include_thermal_stress'), options.include_thermal_stress = false; end
if ~isfield(options, 'n_modes'),                options.n_modes = 4; end

ts_modes = struct();
ts_modes.success = false;

Kff = K(freeDOF, freeDOF);
Mff = M(freeDOF, freeDOF);

%% ── 热应力几何刚度 (待实现) ─────────────────────────────────────────
if options.include_thermal_stress
    % TODO: K_sigma = compute_thermal_geometric_stiffness(K, T_avg, pp);
    % 当前: 忽略热应力对模态的影响
    warning('compute_thermal_structural_modes: 热应力几何刚度尚未实现, 使用冷态模态');
    K_total = Kff;
else
    K_total = Kff;
end

%% ── 特征值求解 ──────────────────────────────────────────────────────
try
    [V, D] = eigs(K_total, Mff, min(options.n_modes + 2, length(freeDOF)), 'smallestabs');
    om2 = sort(diag(D));
    om2 = om2(om2 > 0);
    om2 = om2(1:min(options.n_modes, length(om2)));

    ts_modes.frequencies = sqrt(om2) / (2 * pi);
    ts_modes.f1 = ts_modes.frequencies(1);
    ts_modes.modes = V(:, 1:length(om2));
    ts_modes.f_shift_ratio = 1.0;   % 无热应力时为 1
    ts_modes.success = true;

    fprintf('  [compute_thermal_structural_modes] f1=%.4f Hz', ts_modes.f1);
    if length(ts_modes.frequencies) > 1
        fprintf(', f2=%.4f Hz', ts_modes.frequencies(2));
    end
    fprintf('\n');
catch ME
    warning('compute_thermal_structural_modes: eigs 失败: %s', ME.message);
    ts_modes.frequencies = [];
    ts_modes.f1 = NaN;
end
end
