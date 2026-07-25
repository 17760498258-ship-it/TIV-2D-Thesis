%% element_mindlin_q4.m — Q4 Mindlin–Reissner 板单元 (M1 实现)
%  五自由度/节点: [u, v, w, θx, θy], 共 20 DOF
%  理论依据:
%    Hughes T.J.R. "The Finite Element Method" (1987/2000) — Mindlin plate
%    Zienkiewicz & Taylor "The Finite Element Method" Vol.2 (2005) — Ch.12
%    Bathe K.J. "Finite Element Procedures" (1996) — selective reduced integration
%
%  膜项 K_m: 平面应力 Q4, 2×2 Gauss
%  弯曲项 K_b: 板弯曲 Q4, 2×2 Gauss
%  剪切项 K_s: 剪切 Q4, 1×1 Gauss (选择性减缩积分, 防止剪切锁死)
%  质量矩阵: 一致质量矩阵 (translational ρh + rotational ρh³/12)

function [Ke, Me, audit] = element_mindlin_q4(xy, h, E, nu, rho, kappa_s)
% element_mindlin_q4 — Q4 Mindlin 板单元刚度与质量矩阵
%
% 输入:
%   xy      — 4×2 节点坐标 [x1 y1; x2 y2; x3 y3; x4 y4] (CCW)
%   h       — 板厚 (m)
%   E, nu   — 弹性模量 (Pa), 泊松比
%   rho     — 密度 (kg/m³)
%   kappa_s — 剪切修正系数 (默认 5/6)
%
% 输出:
%   Ke    — 单元刚度矩阵 (20×20)
%   Me    — 单元一致质量矩阵 (20×20)
%   audit — 单元诊断信息结构体

if nargin < 6, kappa_s = 5/6; end

%% ── 材料矩阵 ────────────────────────────────────────────────────────
G = E / (2 * (1 + nu));
Q_mat = E / (1 - nu^2) * [1, nu,           0;
                           nu, 1,           0;
                           0,  0, (1-nu)/2];
A_mat = Q_mat * h;           % 拉伸刚度 (3×3, N/m)
D_mat = Q_mat * h^3 / 12;    % 弯曲刚度 (3×3, N·m)
As_mat = kappa_s * G * h * eye(2);  % 剪切刚度 (2×2, N/m)

%% ── Gauss 积分点 ─────────────────────────────────────────────────────
% 膜与弯曲: 2×2 Gauss
gp2 = [-1/sqrt(3), 1/sqrt(3)];
wp2 = [1, 1];
% 剪切: 1×1 Gauss (中心)
gp1 = 0;
wp1 = 4;  % NL-0.3: 1×1 Gauss in 2D has total weight 4 (2×2)

%% ── 初始化 ───────────────────────────────────────────────────────────
Ke = zeros(20, 20);
Me = zeros(20, 20);

%% ── 2×2 积分: 膜 + 弯曲 ─────────────────────────────────────────────
for i = 1:2
    for j = 1:2
        xi  = gp2(i);
        eta = gp2(j);
        w   = wp2(i) * wp2(j);

        % 形函数与导数
        [N, dN_dxi, dN_deta] = q4_shape_functions(xi, eta);
        [J, dN_dx, dN_dy, detJ] = compute_jacobian(xy, dN_dxi, dN_deta);

        if detJ <= 0
            error('element_mindlin_q4:NegativeJacobian', ...
                'det(J)=%.4e ≤ 0 at (ξ,η)=(%.2f,%.2f). Check element geometry.', ...
                detJ, xi, eta);
        end

        % 膜 B 矩阵: [∂/∂x 0 0 0 0; 0 ∂/∂y 0 0 0; ∂/∂y ∂/∂x 0 0 0] (3×20)
        B_m = zeros(3, 20);
        for k = 1:4
            ik = 5 * (k - 1);
            B_m(1, ik+1) = dN_dx(k);              % ε_x = ∂u/∂x
            B_m(2, ik+2) = dN_dy(k);              % ε_y = ∂v/∂y
            B_m(3, ik+1) = dN_dy(k);              % γ_xy = ∂u/∂y + ∂v/∂x
            B_m(3, ik+2) = dN_dx(k);
        end

        % 弯曲 B 矩阵: [0 0 0 ∂/∂x 0; 0 0 0 0 ∂/∂y; 0 0 0 ∂/∂y ∂/∂x] (3×20)
        B_b = zeros(3, 20);
        for k = 1:4
            ik = 5 * (k - 1);
            B_b(1, ik+4) = dN_dx(k);              % κ_x = ∂θx/∂x
            B_b(2, ik+5) = dN_dy(k);              % κ_y = ∂θy/∂y
            B_b(3, ik+4) = dN_dy(k);              % κ_xy = ∂θx/∂y + ∂θy/∂x
            B_b(3, ik+5) = dN_dx(k);
        end

        % 膜贡献
        Ke = Ke + w * detJ * (B_m' * A_mat * B_m);

        % 弯曲贡献
        Ke = Ke + w * detJ * (B_b' * D_mat * B_b);

        % 质量矩阵 (平动 + 转动)
        for k = 1:4
            ik = 5 * (k - 1);
            % 平动: u, v, w
            Me(ik+1, ik+1) = Me(ik+1, ik+1) + w * detJ * N(k) * N(k) * rho * h;
            Me(ik+2, ik+2) = Me(ik+2, ik+2) + w * detJ * N(k) * N(k) * rho * h;
            Me(ik+3, ik+3) = Me(ik+3, ik+3) + w * detJ * N(k) * N(k) * rho * h;
            % 转动: θx, θy
            Me(ik+4, ik+4) = Me(ik+4, ik+4) + w * detJ * N(k) * N(k) * rho * h^3 / 12;
            Me(ik+5, ik+5) = Me(ik+5, ik+5) + w * detJ * N(k) * N(k) * rho * h^3 / 12;
            % 交叉项 (mass coupling through N_i*N_j)
            for l = 1:4
                jl = 5 * (l - 1);
                if k ~= l
                    mm = w * detJ * N(k) * N(l);
                    Me(ik+1, jl+1) = Me(ik+1, jl+1) + mm * rho * h;
                    Me(ik+2, jl+2) = Me(ik+2, jl+2) + mm * rho * h;
                    Me(ik+3, jl+3) = Me(ik+3, jl+3) + mm * rho * h;
                    Me(ik+4, jl+4) = Me(ik+4, jl+4) + mm * rho * h^3 / 12;
                    Me(ik+5, jl+5) = Me(ik+5, jl+5) + mm * rho * h^3 / 12;
                end
            end
        end
    end
end

%% ── 1×1 积分: 剪切 (选择性减缩积分) ─────────────────────────────────
xi = gp1; eta = gp1;
[N_s, dN_s_dxi, dN_s_deta] = q4_shape_functions(xi, eta);
[J_s, dN_s_dx, dN_s_dy, detJ_s] = compute_jacobian(xy, dN_s_dxi, dN_s_deta);

% 剪切 B 矩阵: [0 0 ∂/∂x N 0; 0 0 ∂/∂y 0 N] (2×20)
B_s = zeros(2, 20);
for k = 1:4
    ik = 5 * (k - 1);
    B_s(1, ik+3) = dN_s_dx(k);   % γ_xz = ∂w/∂x + θx
    B_s(1, ik+4) = N_s(k);
    B_s(2, ik+3) = dN_s_dy(k);   % γ_yz = ∂w/∂y + θy
    B_s(2, ik+5) = N_s(k);
end

Ke = Ke + wp1 * detJ_s * (B_s' * As_mat * B_s);

%% ── 单元诊断 ─────────────────────────────────────────────────────────
audit = struct();
audit.jacobianMin    = detJ_s;  % 中心点 Jacobian
audit.symmetryError  = norm(Ke - Ke', 'fro') / max(norm(Ke, 'fro'), eps);
audit.positiveSemidefinite = all(eig(Ke + Ke') >= -1e-10 * max(abs(diag(Ke))));
audit.integrationScheme = 'Membrane:2×2, Bending:2×2, Shear:1×1 (SRI)';
audit.nDOF = 20;
audit.shearCorrectionFactor = kappa_s;
end

%% ══════════════════════════════════════════════════════════════════════
%% Q4 双线性形函数 (单元局部坐标 ξ,η ∈ [-1,1])
%% ══════════════════════════════════════════════════════════════════════

function [N, dN_dxi, dN_deta] = q4_shape_functions(xi, eta)
N = 0.25 * [(1-xi)*(1-eta);
            (1+xi)*(1-eta);
            (1+xi)*(1+eta);
            (1-xi)*(1+eta)];

dN_dxi  = 0.25 * [-(1-eta);  (1-eta);  (1+eta); -(1+eta)];
dN_deta = 0.25 * [-(1-xi);  -(1+xi);   (1+xi);   (1-xi)];
end

%% ══════════════════════════════════════════════════════════════════════
%% Jacobian 计算: (ξ,η) → (x,y)
%% ══════════════════════════════════════════════════════════════════════

function [J, dN_dx, dN_dy, detJ] = compute_jacobian(xy, dN_dxi, dN_deta)
J = [dN_dxi' * xy(:,1), dN_dxi' * xy(:,2);
     dN_deta' * xy(:,1), dN_deta' * xy(:,2)];

detJ = det(J);

if detJ <= 0
    % 不在此报错, 返回让调用方处理
end

invJ = [J(2,2), -J(1,2); -J(2,1), J(1,1)] / detJ;

dN_dx = invJ(1,1) * dN_dxi + invJ(1,2) * dN_deta;
dN_dy = invJ(2,1) * dN_dxi + invJ(2,2) * dN_deta;
end
