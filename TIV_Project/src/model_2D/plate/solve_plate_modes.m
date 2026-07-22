%% solve_plate_modes.m — 板模态求解器
%  提取自: plate_solver_2D_robust.m Block 3
%  求解板自由振动特征值问题: K·φ = ω²·M·φ

function modal = solve_plate_modes(K, M, freeDOF, n_modes)
% solve_plate_modes — 板自由振动模态分析
%
% 输入:
%   K        — 全局刚度矩阵 (nDOF × nDOF)
%   M        — 全局质量矩阵 (nDOF × nDOF)
%   freeDOF  — 自由 DOF 索引列表
%   n_modes  — 需求模态数 (默认 4)
%
% 输出 modal 结构体:
%   .frequencies — 固有频率 (Hz), 升序
%   .omegas      — 圆频率 (rad/s)
%   .modes       — 模态振型 (nFree × n_modes)
%   .f1          — 基频 (Hz)
%   .success     — 计算是否成功

if nargin < 4, n_modes = 4; end

Kff = K(freeDOF, freeDOF);
Mff = M(freeDOF, freeDOF);

modal = struct();
modal.success = false;
modal.frequencies = [];
modal.omegas = [];
modal.modes = [];
modal.f1 = NaN;

try
    [V, D] = eigs(Kff, Mff, min(n_modes + 2, length(freeDOF)), 'smallestabs');
    om2 = sort(diag(D));
    om2 = om2(om2 > 0);   % 排除零/负特征值

    if ~isempty(om2)
        om2 = om2(1:min(n_modes, length(om2)));
        modal.frequencies = sqrt(om2) / (2 * pi);
        modal.omegas = sqrt(om2);
        modal.modes = V(:, 1:length(om2));
        modal.f1 = modal.frequencies(1);
        modal.success = true;

        fprintf('  [solve_plate_modes] ');
        for i = 1:length(modal.frequencies)
            fprintf('f%d=%.3f Hz ', i, modal.frequencies(i));
        end
        fprintf('\n');
    else
        warning('solve_plate_modes: 未找到正特征值');
    end
catch ME
    warning('solve_plate_modes: eigs 失败: %s', ME.message);
end
end

%% ── 辅助函数: 理论基频参考 ──────────────────────────────────────────

function f1_theory = plate_frequency_theory(Lx, Ly, h, E, rho, nu, bc_type)
% plate_frequency_theory — 矩形板理论基频 (Kirchhoff 薄板)
%
% 输入:
%   Lx, Ly  — 板长宽 (m)
%   h       — 板厚 (m)
%   E, rho, nu — 材料属性
%   bc_type — 边界类型
%
% 输出:
%   f1_theory — 理论基频 (Hz)
%
% 公式: ω₁ = λ² · √(D/(ρ·h)) / a²
%       其中 D = E·h³/(12(1−ν²)), λ 取决于 BC 和长宽比
%
% 参考: Leissa (1973), "The free vibration of rectangular plates"

D = E * h^3 / (12 * (1 - nu^2));   % 弯曲刚度

switch lower(bc_type)
    case 'cantilever'
        % 悬臂板近似 (y=0 固支)
        lambda_sq = 3.47 / (1 + 0.5 * (Ly / Lx)^2);
        f1_theory = lambda_sq * sqrt(D / (rho * h)) / (2 * pi * Ly^2);
    case 'simply_supported'
        % 四边简支 (精确解)
        f1_theory = (pi / 2) * (1/Lx^2 + 1/Ly^2) * sqrt(D / (rho * h));
    case 'clamped'
        % 四边固支近似
        lambda_sq = 36 / (1 + 0.7 * (Ly / Lx)^2);
        f1_theory = lambda_sq * sqrt(D / (rho * h)) / (2 * pi * Lx^2);
    otherwise
        f1_theory = NaN;
        warning('plate_frequency_theory: 不支持的 BC 类型 "%s"', bc_type);
end
end
