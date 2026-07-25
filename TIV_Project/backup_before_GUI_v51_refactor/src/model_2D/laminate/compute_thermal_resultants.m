%% compute_thermal_resultants.m — 层合板热内力/热弯矩计算
%  提取自: laminate_CLT_v22.m
%  计算由温度场 ΔT 引起的等效热内力和热弯矩

function [NT, MT] = compute_thermal_resultants(abd, delta_T)
% compute_thermal_resultants — 层合板热内力/热弯矩
%
% 输入:
%   abd     — compute_laminate_abd 输出
%   delta_T — 温度变化 (K), 标量或向量 (nNodes × 1)
%             正值为升温
%
% 输出:
%   NT — 热内力 [Nx; Ny; Nxy] (N/m), 3×1 或 3×nNodes
%   MT — 热弯矩 [Mx; My; Mxy] (N),  3×1 或 3×nNodes
%
% 公式:
%   NT = ABD.NT · ΔT (单位温升下的热内力 × ΔT)
%   MT = ABD.MT · ΔT

if isscalar(delta_T)
    NT = abd.NT * delta_T;
    MT = abd.MT * delta_T;
else
    % 逐节点计算
    nNodes = length(delta_T);
    NT = zeros(3, nNodes);
    MT = zeros(3, nNodes);
    for i = 1:nNodes
        NT(:, i) = abd.NT * delta_T(i);
        MT(:, i) = abd.MT * delta_T(i);
    end
end
end

%% ── 辅助函数: 热应变分解 ────────────────────────────────────────────

function [eps_th_0, kappa_th] = thermal_strain_components(abd, delta_T)
% thermal_strain_components — 热应变分解为中面应变 + 曲率
%
%  热本构: [NT; MT] = [A B; B D] · [ε⁰_th; κ_th]
%  求解:    [ε⁰_th; κ_th] = [A B; B D] \ [NT; MT]

[NT, MT] = compute_thermal_resultants(abd, delta_T);

ABD_mat = [abd.A, abd.B; abd.B, abd.D];
NM_vec = [NT; MT];

eps_kappa = ABD_mat \ NM_vec;

eps_th_0 = eps_kappa(1:3);      % 中面热应变
kappa_th = eps_kappa(4:6);      % 热曲率
end
