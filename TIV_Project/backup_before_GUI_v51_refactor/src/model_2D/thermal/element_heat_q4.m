%% element_heat_q4.m — Q4 双表面热单元 (M2 实现)
%  每节点 2 温度 DOF: T_top, T_bottom
%  单元共 8 热 DOF
%
%  热容矩阵: C_top,e = ∫ ρ·cp·(h/2)·N'N dΩ (上半层)
%            C_bot,e = ∫ ρ·cp·(h/2)·N'N dΩ (下半层)
%
%  面内导热: K_xy,e = ∫ (h/2)·grad(N)'·diag(kx,ky)·grad(N) dΩ
%
%  厚度方向耦合: K_z,e = ∫ (kz/h)·[N'N  -N'N; -N'N  N'N] dΩ
%
%  理论依据:
%    Lewis R.W. et al. "Fundamentals of the Finite Element Method for Heat
%    and Fluid Flow" (2004) — Ch.4 transient heat conduction
%    Reddy J.N. "An Introduction to the Finite Element Method" (2006) — Ch.8

function [C_e, K_e, F_e, audit] = element_heat_q4(xy, h, kx, ky, kz, rho, cp, q_abs_top, q_abs_bot)
% element_heat_q4 — Q4 双表面热单元
%
% 输入:
%   xy          — 4×2 节点坐标
%   h           — 板厚 (m)
%   kx, ky, kz  — 导热系数 (W/(m·K))
%   rho         — 密度 (kg/m³)
%   cp          — 比热容 (J/(kg·K))
%   q_abs_top   — 顶面吸收热流 (W/m²), 标量
%   q_abs_bot   — 底面吸收热流 (W/m²), 标量
%
% 输出:
%   C_e   — 单元热容矩阵 (8×8, J/K)
%   K_e   — 单元导热矩阵 (8×8, W/K)
%   F_e   — 单元热载荷向量 (8×1, W)
%   audit — 单元诊断

if nargin < 8, q_abs_top = 0; end
if nargin < 9, q_abs_bot = 0; end

% 2×2 Gauss 积分
gp = [-1/sqrt(3), 1/sqrt(3)];
wp = [1, 1];

C_e = zeros(8, 8);
K_e = zeros(8, 8);
F_e = zeros(8, 1);

jacMin = inf;

for i = 1:2
    for j = 1:2
        xi  = gp(i);
        eta = gp(j);
        w   = wp(i) * wp(j);

        [N, dN_dxi, dN_deta] = heat_shape_functions(xi, eta);
        [J, dN_dx, dN_dy, detJ] = heat_jacobian(xy, dN_dxi, dN_deta);

        if detJ <= 0
            error('element_heat_q4:NegativeJacobian', ...
                'det(J)=%.4e ≤ 0 at (ξ,η)=(%.2f,%.2f)', detJ, xi, eta);
        end
        jacMin = min(jacMin, detJ);

        dV = w * detJ;

        % ── 热容 (上下半层各一半) ──────────────────────────────
        rho_cp_half = rho * cp * (h / 2);  % J/(m²·K)
        for k = 1:4
            ik_top = 2*(k-1) + 1;
            ik_bot = 2*(k-1) + 2;
            for l = 1:4
                jl_top = 2*(l-1) + 1;
                jl_bot = 2*(l-1) + 2;
                Nij = N(k) * N(l) * dV;
                C_e(ik_top, jl_top) = C_e(ik_top, jl_top) + rho_cp_half * Nij;
                C_e(ik_bot, jl_bot) = C_e(ik_bot, jl_bot) + rho_cp_half * Nij;
            end
        end

        % ── 面内导热 ────────────────────────────────────────────
        kxy_half = (h/2) * dV;
        for k = 1:4
            ik_top = 2*(k-1) + 1;
            ik_bot = 2*(k-1) + 2;
            for l = 1:4
                jl_top = 2*(l-1) + 1;
                jl_bot = 2*(l-1) + 2;
                grad_dot = kx * dN_dx(k)*dN_dx(l) + ky * dN_dy(k)*dN_dy(l);
                K_e(ik_top, jl_top) = K_e(ik_top, jl_top) + kxy_half * grad_dot;
                K_e(ik_bot, jl_bot) = K_e(ik_bot, jl_bot) + kxy_half * grad_dot;
            end
        end

        % ── 厚度方向耦合 ────────────────────────────────────────
        kz_h = (kz / h) * dV;
        for k = 1:4
            ik_top = 2*(k-1) + 1;
            ik_bot = 2*(k-1) + 2;
            for l = 1:4
                jl_top = 2*(l-1) + 1;
                jl_bot = 2*(l-1) + 2;
                Nij = N(k) * N(l);
                K_e(ik_top, jl_top) = K_e(ik_top, jl_top) + kz_h * Nij;
                K_e(ik_top, jl_bot) = K_e(ik_top, jl_bot) - kz_h * Nij;
                K_e(ik_bot, jl_top) = K_e(ik_bot, jl_top) - kz_h * Nij;
                K_e(ik_bot, jl_bot) = K_e(ik_bot, jl_bot) + kz_h * Nij;
            end
        end

        % ── 热载荷 (吸收热流到顶面) ────────────────────────────
        for k = 1:4
            ik_top = 2*(k-1) + 1;
            F_e(ik_top) = F_e(ik_top) + q_abs_top * N(k) * dV;
            ik_bot = 2*(k-1) + 2;
            F_e(ik_bot) = F_e(ik_bot) + q_abs_bot * N(k) * dV;
        end
    end
end

% ── 诊断 ────────────────────────────────────────────────────
audit = struct();
audit.jacobianMin = jacMin;
audit.symmetryError_C = norm(C_e - C_e', 'fro') / max(norm(C_e,'fro'), eps);
audit.symmetryError_K = norm(K_e - K_e', 'fro') / max(norm(K_e,'fro'), eps);
audit.integrationScheme = '2×2 Gauss';
audit.nThermalDOF = 8;
end

%% ── Q4 形函数 ──────────────────────────────────────────────────────
function [N, dN_dxi, dN_deta] = heat_shape_functions(xi, eta)
N = 0.25 * [(1-xi)*(1-eta); (1+xi)*(1-eta); (1+xi)*(1+eta); (1-xi)*(1+eta)];
dN_dxi  = 0.25 * [-(1-eta);  (1-eta);  (1+eta); -(1+eta)];
dN_deta = 0.25 * [-(1-xi);  -(1+xi);   (1+xi);   (1-xi)];
end

function [J, dN_dx, dN_dy, detJ] = heat_jacobian(xy, dN_dxi, dN_deta)
J = [dN_dxi'*xy(:,1), dN_dxi'*xy(:,2); dN_deta'*xy(:,1), dN_deta'*xy(:,2)];
detJ = det(J);
invJ = [J(2,2) -J(1,2); -J(2,1) J(1,1)] / detJ;
dN_dx = invJ(1,1)*dN_dxi + invJ(1,2)*dN_deta;
dN_dy = invJ(2,1)*dN_dxi + invJ(2,2)*dN_deta;
end
