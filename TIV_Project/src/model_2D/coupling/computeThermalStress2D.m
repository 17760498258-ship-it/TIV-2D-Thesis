%% computeThermalStress2D.m — 一致热膜力与热弯矩 (M3 重写)
%  各向同性板平面应力热应变: ε_T = α·ΔT·[1; 1; 0]
%  T(z) = T_mid + z·T_gradient (从双表面温度恢复)
%  N_T = h·Q·α·[1;1;0]·T_mid
%  M_T = h³/12·Q·α·[1;1;0]·T_gradient
%
%  理论: Jones "Mechanics of Composite Materials" (1999) Ch.4
%         Reddy "Mechanics of Laminated Composite Plates" (1997) Ch.2

function [N_T, M_T] = computeThermalStress2D(T_top, T_bot, h, E, nu, alpha)
Q_mat = E/(1-nu^2) * [1, nu, 0; nu, 1, 0; 0, 0, (1-nu)/2];
eps_T_ref = alpha * [1; 1; 0];

T_mid      = (T_top + T_bot) / 2;
T_gradient = (T_top - T_bot) / h;

nPts = length(T_mid);
N_T = zeros(3, nPts);
M_T = zeros(3, nPts);

for i = 1:nPts
    N_T(:, i) = h * Q_mat * eps_T_ref * T_mid(i);
    M_T(:, i) = (h^3/12) * Q_mat * eps_T_ref * T_gradient(i);
end
end

%% ── 单元一致热载荷向量 ───────────────────────────────────────────────
function F_T_e = consistent_thermal_load_element(xy, h, E, nu, alpha, T_elem)
% consistent_thermal_load_element — Mindlin 单元一致热载荷 (20×1)
%  F_T,e = ∫ [B_m'·N_T + B_b'·M_T] dΩ, 2×2 Gauss
%
%  T_elem — 4×2: [T_top_i, T_bot_i] for i=1..4

T_top_e = T_elem(:,1); T_bot_e = T_elem(:,2);
[N_T_all, M_T_all] = computeThermalStress2D(T_top_e, T_bot_e, h, E, nu, alpha);
N_T_avg = mean(N_T_all, 2);
M_T_avg = mean(M_T_all, 2);

gp = [-1/sqrt(3), 1/sqrt(3)]; wp = [1, 1];
F_T_e = zeros(20, 1);

for i = 1:2; for j = 1:2
    xi=gp(i); eta=gp(j); w=wp(i)*wp(j);
    [N_s, dN_dxi, dN_deta] = q4_shape(xi, eta);
    J=[dN_dxi'*xy(:,1) dN_dxi'*xy(:,2); dN_deta'*xy(:,1) dN_deta'*xy(:,2)];
    detJ=det(J); invJ=[J(2,2) -J(1,2); -J(2,1) J(1,1)]/detJ;
    dN_dx=invJ(1,1)*dN_dxi+invJ(1,2)*dN_deta;
    dN_dy=invJ(2,1)*dN_dxi+invJ(2,2)*dN_deta; dV=w*detJ;

    B_m=zeros(3,20); B_b=zeros(3,20);
    for k=1:4; ik=5*(k-1);
        B_m(1,ik+1)=dN_dx(k); B_m(2,ik+2)=dN_dy(k);
        B_m(3,ik+1)=dN_dy(k); B_m(3,ik+2)=dN_dx(k);
        B_b(1,ik+4)=dN_dx(k); B_b(2,ik+5)=dN_dy(k);
        B_b(3,ik+4)=dN_dy(k); B_b(3,ik+5)=dN_dx(k);
    end
    F_T_e = F_T_e + dV*(B_m'*N_T_avg + B_b'*M_T_avg);
end; end
end

%% ── 单元一致重力载荷 ─────────────────────────────────────────────────
function Fg_e = consistent_gravity_load_element(xy, h, rho, g_normal)
if nargin < 5, g_normal = 9.81; end
gp = [-1/sqrt(3), 1/sqrt(3)]; wp = [1,1];
Fg_e = zeros(20,1); q_g = rho*h*g_normal;
for i=1:2; for j=1:2; xi=gp(i); eta=gp(j); w=wp(i)*wp(j);
    [N_s, dN_dxi, dN_deta]=q4_shape(xi,eta);
    J=[dN_dxi'*xy(:,1) dN_dxi'*xy(:,2); dN_deta'*xy(:,1) dN_deta'*xy(:,2)];
    detJ=det(J); dV=w*detJ;
    for k=1:4; Fg_e(5*(k-1)+3)=Fg_e(5*(k-1)+3)+q_g*N_s(k)*dV; end
end; end
end

function [N, dN_dxi, dN_deta] = q4_shape(xi, eta)
N=0.25*[(1-xi)*(1-eta);(1+xi)*(1-eta);(1+xi)*(1+eta);(1-xi)*(1+eta)];
dN_dxi=0.25*[-(1-eta);(1-eta);(1+eta);-(1+eta)];
dN_deta=0.25*[-(1-xi);-(1+xi);(1+xi);(1-xi)];
end
