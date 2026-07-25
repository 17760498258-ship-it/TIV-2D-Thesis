%% consistent_gravity_load_element.m — 单元一致重力载荷 (M4)
function Fg_e = consistent_gravity_load_element(xy, h, rho, g_normal)
if nargin < 4, g_normal = 9.81; end
gp = [-1/sqrt(3), 1/sqrt(3)]; wp = [1,1];
Fg_e = zeros(20,1); q_g = rho * h * g_normal;
for i = 1:2; for j = 1:2
    xi=gp(i); eta=gp(j); w=wp(i)*wp(j);
    [N_s,dN_dxi,dN_deta]=q4_shape_local(xi,eta);
    J=[dN_dxi'*xy(:,1) dN_dxi'*xy(:,2); dN_deta'*xy(:,1) dN_deta'*xy(:,2)];
    detJ=det(J); dV=w*detJ;
    for k=1:4; Fg_e(5*(k-1)+3)=Fg_e(5*(k-1)+3)+q_g*N_s(k)*dV; end
end; end
end
function [N, dN_dxi, dN_deta] = q4_shape_local(xi, eta)
N=0.25*[(1-xi)*(1-eta);(1+xi)*(1-eta);(1+xi)*(1+eta);(1-xi)*(1+eta)];
dN_dxi=0.25*[-(1-eta);(1-eta);(1+eta);-(1+eta)];
dN_deta=0.25*[-(1-xi);-(1+xi);(1+xi);(1-xi)];
end
