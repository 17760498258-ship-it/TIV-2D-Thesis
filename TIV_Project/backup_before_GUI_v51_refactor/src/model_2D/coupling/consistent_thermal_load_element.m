%% consistent_thermal_load_element.m — GP-interpolated thermal load (P0-3 fix)
%  Replaces element-averaged temperature with Gauss-point interpolation.
%  At each GP: T_gp = N*T_e → dT = T_gp - T_ref → N_T_gp, M_T_gp
%  Then: F_T_e = integral (B_m'*N_T_gp + B_b'*M_T_gp) dA
%
%  Uniform temperature: identical to old method.
%  Non-uniform (moving shadow, local patch): preserves spatial gradients.

function F_T_e = consistent_thermal_load_element(xy, h, E, nu, alpha, T_elem, T_ref)
if nargin < 7, T_ref = 293; end
T_top_e = T_elem(:,1); T_bot_e = T_elem(:,2);

% Plane-stress constitutive
Q_mat = E/(1-nu^2) * [1, nu, 0; nu, 1, 0; 0, 0, (1-nu)/2];
eps_T_ref = alpha * [1; 1; 0];

gp = [-1/sqrt(3), 1/sqrt(3)]; wp = [1, 1];
F_T_e = zeros(20, 1);

for i = 1:2; for j = 1:2
    xi=gp(i); eta=gp(j); w=wp(i)*wp(j);
    [N_s, dN_dxi, dN_deta] = q4_shape_ctle(xi, eta);
    J=[dN_dxi'*xy(:,1) dN_dxi'*xy(:,2); dN_deta'*xy(:,1) dN_deta'*xy(:,2)];
    detJ=det(J); invJ=[J(2,2) -J(1,2); -J(2,1) J(1,1)]/detJ;
    dN_dx=invJ(1,1)*dN_dxi+invJ(1,2)*dN_deta;
    dN_dy=invJ(2,1)*dN_dxi+invJ(2,2)*dN_deta; dV=w*detJ;

    % P0-3: GP temperature interpolation (replaces element-average)
    T_top_gp = N_s' * T_top_e;
    T_bot_gp = N_s' * T_bot_e;
    dT_mid_gp  = 0.5*(T_top_gp + T_bot_gp) - T_ref;
    dT_grad_gp = (T_top_gp - T_bot_gp) / h;

    % Thermal resultants at this GP
    N_T_gp = h * Q_mat * eps_T_ref * dT_mid_gp;
    M_T_gp = (h^3/12) * Q_mat * eps_T_ref * dT_grad_gp;

    % B matrices
    B_m=zeros(3,20); B_b=zeros(3,20);
    for k=1:4; ik=5*(k-1);
        B_m(1,ik+1)=dN_dx(k); B_m(2,ik+2)=dN_dy(k);
        B_m(3,ik+1)=dN_dy(k); B_m(3,ik+2)=dN_dx(k);
        B_b(1,ik+4)=dN_dx(k); B_b(2,ik+5)=dN_dy(k);
        B_b(3,ik+4)=dN_dy(k); B_b(3,ik+5)=dN_dx(k);
    end
    F_T_e = F_T_e + dV*(B_m'*N_T_gp + B_b'*M_T_gp);
end; end
end
function [N, dN_dxi, dN_deta] = q4_shape_ctle(xi, eta)
N=0.25*[(1-xi)*(1-eta);(1+xi)*(1-eta);(1+xi)*(1+eta);(1-xi)*(1+eta)];
dN_dxi=0.25*[-(1-eta);(1-eta);(1+eta);-(1+eta)];
dN_deta=0.25*[-(1-xi);-(1+xi);(1+xi);(1-xi)];
end
