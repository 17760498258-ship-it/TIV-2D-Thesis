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
    [om2, order] = sort(real(diag(D)));
    V = V(:, order);
    positive = isfinite(om2) & om2 > 0;
    om2 = om2(positive);   % 排除零/负特征值
    V = V(:, positive);    % 保持特征向量与已排序特征值严格对应

    if ~isempty(om2)
        om2 = om2(1:min(n_modes, length(om2)));
        V = V(:,1:length(om2));
        modal.frequencies = sqrt(om2) / (2 * pi);
        modal.omegas = sqrt(om2);
        modal.modes = V;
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
    warning('solve_plate_modes:EigsFailure','%s',ME.message);
end
end
