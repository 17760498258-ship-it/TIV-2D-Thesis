%% assemble_thermal_load_global.m — 全局一致热载荷组装 (M3)
function F_T_global = assemble_thermal_load_global(mesh, pp, T_top, T_bot, t_idx)
nNodes = mesh.nNodes; nElem = mesh.nElem;
F_T_global = zeros(5*nNodes, 1);
h = pp.geom.h; E = pp.matl.E; nu = pp.matl.nu; alpha = pp.matl.alpha;
for eid = 1:nElem
    nodes = mesh.elemConn(eid, :); xy = mesh.nodeCoords(nodes, :);
    T_elem = [T_top(nodes, t_idx), T_bot(nodes, t_idx)];
    Fe = get_thermal_load_element(xy, h, E, nu, alpha, T_elem);
    edof = zeros(1, 20);
    for k = 1:4; nd = nodes(k);
        for d = 1:5; edof(5*(k-1)+d) = 5*(nd-1) + d; end
    end
    F_T_global(edof) = F_T_global(edof) + Fe;
end
end

function Fe = get_thermal_load_element(xy, h, E, nu, alpha, T_elem)
[N_T, M_T] = computeThermalStress2D(T_elem(:,1), T_elem(:,2), h, E, nu, alpha);
N_T_avg = mean(N_T, 2); M_T_avg = mean(M_T, 2);
gp = [-1/sqrt(3) 1/sqrt(3)]; wp = [1 1]; Fe = zeros(20, 1);
for i = 1:2; for j = 1:2
    xi=gp(i); eta=gp(j); w=wp(i)*wp(j);
    [N_s,dN_dxi,dN_deta]=q4_shape(xi,eta);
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
    Fe = Fe + dV*(B_m'*N_T_avg + B_b'*M_T_avg);
end; end
end

function [N, dN_dxi, dN_deta] = q4_shape(xi, eta)
N=0.25*[(1-xi)*(1-eta);(1+xi)*(1-eta);(1+xi)*(1+eta);(1-xi)*(1+eta)];
dN_dxi=0.25*[-(1-eta);(1-eta);(1+eta);-(1+eta)];
dN_deta=0.25*[-(1-xi);-(1+xi);(1+xi);(1-xi)];
end
