%% compute_laminate_abd.m — 层合板 ABD 矩阵计算
%  提取自: laminate_CLT_v22.m
%  经典层合理论 (CLT): 计算 A, B, D 矩阵

function abd = compute_laminate_abd(layers, options)
% compute_laminate_abd — 计算层合板 ABD 矩阵
%
% 输入:
%   layers — 铺层信息 cell array, 每层 {E1, E2, G12, nu12, alpha1, alpha2, t_k, theta_k}
%            或结构体数组 layers(k).E1, .E2, .G12, .nu12, .alpha1, .alpha2, .t, .theta
%   options — 选项 (可选)
%     .FGM        — 是否 FGM (默认 false)
%     .n_integration — FGM 厚度积分点数 (默认 5)
%
% 输出 abd 结构体:
%   .A    — 拉伸刚度矩阵 (3×3, N/m)
%   .B    — 耦合刚度矩阵 (3×3, N)
%   .D    — 弯曲刚度矩阵 (3×3, N·m)
%   .NT   — 热内力 (3×1, N/m)
%   .MT   — 热弯矩 (3×1, N)
%   .h    — 总厚度 (m)
%   .z_k  — 各层界面坐标 (m)
%   .E_eff_x, .E_eff_y  — 等效工程常数
%   .alpha_eff — 等效 CTE (/K)

if nargin < 2, options = struct(); end
if ~isfield(options, 'FGM'),            options.FGM = false; end
if ~isfield(options, 'n_integration'),  options.n_integration = 5; end

n_layers = length(layers);

%% ── 确定各层界面坐标 ────────────────────────────────────────────────
if iscell(layers)
    t_k = cellfun(@(l) l{7}, layers);
else
    t_k = [layers.t];
end
h_total = sum(t_k);
z_mid = h_total / 2;
z_k = zeros(1, n_layers + 1);
z_k(1) = -h_total / 2;
for k = 1:n_layers
    z_k(k + 1) = z_k(k) + t_k(k);
end

%% ── 初始化 ──────────────────────────────────────────────────────────
A = zeros(3, 3);
B = zeros(3, 3);
D = zeros(3, 3);
NT = zeros(3, 1);
MT = zeros(3, 1);

%% ── 逐层积分 ────────────────────────────────────────────────────────
for k = 1:n_layers
    if iscell(layers)
        l = layers{k};
        E1 = l{1}; E2 = l{2}; G12 = l{3}; nu12 = l{4};
        alpha1 = l{5}; alpha2 = l{6}; theta_k = l{8};
    else
        lk = layers(k);
        E1 = lk.E1; E2 = lk.E2; G12 = lk.G12; nu12 = lk.nu12;
        alpha1 = lk.alpha1; alpha2 = lk.alpha2; theta_k = lk.theta;
    end

    lamina = transform_lamina_properties(E1, E2, G12, nu12, alpha1, alpha2, theta_k);
    Qbar = lamina.Qbar;
    alpha_xy = lamina.alpha_xy;

    if options.FGM
        % FGM: 在层内进行厚度方向数值积分
        z_bot = z_k(k); z_top = z_k(k + 1);
        dz = (z_top - z_bot) / options.n_integration;
        for iz = 1:options.n_integration
            z = z_bot + (iz - 0.5) * dz;
            % TODO: FGM 属性梯度插值
            A = A + Qbar * dz;
            B = B + Qbar * z * dz;
            D = D + Qbar * z^2 * dz;
            % 热效应 (ΔT = 1K 参考)
            N_th = Qbar * alpha_xy * dz;
            NT = NT + N_th;
            MT = MT + N_th * z;
        end
    else
        z_bot = z_k(k); z_top = z_k(k + 1);
        A = A + Qbar * (z_top - z_bot);
        B = B + Qbar * (z_top^2 - z_bot^2) / 2;
        D = D + Qbar * (z_top^3 - z_bot^3) / 3;
        N_th = Qbar * alpha_xy * (z_top - z_bot);
        NT = NT + N_th;
        MT = MT + N_th * (z_top + z_bot) / 2;
    end
end

%% ── 等效工程常数 ────────────────────────────────────────────────────
a = inv(A);   % A 的逆 (柔度)
E_eff_x  = 1 / (h_total * a(1, 1));
E_eff_y  = 1 / (h_total * a(2, 2));
G_eff_xy = 1 / (h_total * a(3, 3));
nu_eff_xy = -a(1, 2) / a(1, 1);

%% ── 等效 CTE ─────────────────────────────────────────────────────────
alpha_eff = a * NT / h_total;
alpha_eff_x = alpha_eff(1);
alpha_eff_y = alpha_eff(2);

%% ── 打包输出 ────────────────────────────────────────────────────────
abd = struct();
abd.A = A;   abd.B = B;   abd.D = D;
abd.NT = NT; abd.MT = MT;
abd.h = h_total;
abd.z_k = z_k;
abd.z_mid = z_mid;
abd.E_eff_x = E_eff_x;   abd.E_eff_y = E_eff_y;
abd.G_eff_xy = G_eff_xy;
abd.nu_eff_xy = nu_eff_xy;
abd.alpha_eff_x = alpha_eff_x;
abd.alpha_eff_y = alpha_eff_y;
abd.alpha_eff_1d = (alpha_eff_x + alpha_eff_y) / 2;  % 简化 1D 等效

fprintf('  [compute_laminate_abd] %d layers, h=%.3f mm, E_eff_x=%.1f GPa\n', ...
    n_layers, h_total*1000, E_eff_x/1e9);
end
