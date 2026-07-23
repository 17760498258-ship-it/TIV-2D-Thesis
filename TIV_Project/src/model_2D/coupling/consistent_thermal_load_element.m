%% consistent_thermal_load_element.m — Element thermal load vector (standalone, NL-0.2 fix)
function F_T_e = consistent_thermal_load_element(xy, h, E, nu, alpha, T_elem, T_ref)
if nargin < 7, T_ref = 293; end
T_top_e = T_elem(:,1); T_bot_e = T_elem(:,2);
[N_T_all, M_T_all] = computeThermalStress2D(T_top_e, T_bot_e, T_ref, h, E, nu, alpha);
N_T_avg = mean(N_T_all, 2); M_T_avg = mean(M_T_all, 2);
gp = [-1/sqrt(3), 1/sqrt(3)]; wp = [1, 1];
F_T_e = zeros(20, 1);
for i = 1:2; for j = 1:2
    xi=gp(i); eta=gp(j); w=wp(i)*wp(j);
    [~, dN_dxi, dN_deta] = q4_shape_ctle(xi, eta);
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
function [N, dN_dxi, dN_deta] = q4_shape_ctle(xi, eta)
N=0.25*[(1-xi)*(1-eta);(1+xi)*(1-eta);(1+xi)*(1+eta);(1-xi)*(1+eta)];
dN_dxi=0.25*[-(1-eta);(1-eta);(1+eta);-(1+eta)];
dN_deta=0.25*[-(1-xi);-(1+xi);(1+xi);(1-xi)];
end
