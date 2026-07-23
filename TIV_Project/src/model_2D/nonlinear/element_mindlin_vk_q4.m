%% element_mindlin_vk_q4.m — von Karman Mindlin Q4 plate element (NL-1)
%  Total Lagrangian, moderate rotation (von Karman) assumptions.
%  DOF/node: [u, v, w, theta_x, theta_y], 20 DOF/element.
%
%  SIGN CONVENTION:
%    z positive upward (out of plate plane, right-hand rule with x,y)
%    theta_x = rotation about x-axis (positive: +y edge moves +z)
%    theta_y = rotation about y-axis (positive: +x edge moves +z)
%    kappa_x = +d(theta_x)/dx, kappa_y = +d(theta_y)/dy
%    N_x positive = tension, M_x positive = compression on +z face
%    Thermal moment: +dT_gradient*(+z) → +M_T causes +z deflection (expansion at top)
%
%  Membrane strain (von Karman):
%    eps_x  = du/dx + 0.5*(dw/dx)^2
%    eps_y  = dv/dy + 0.5*(dw/dy)^2
%    gamma_xy = du/dy + dv/dx + (dw/dx)*(dw/dy)
%
%  Bending curvature: same as linear Mindlin
%  Transverse shear: same as linear Mindlin
%
%  Constitutive (plane stress):
%    N = A*(eps_0 - eps_T0) + B*(kappa - kappa_T)
%    M = B*(eps_0 - eps_T0) + D*(kappa - kappa_T)
%    Q = As*gamma_s
%    (B=0 for symmetric isotropic plate)
%
%  Theory: Reddy J.N. "An Introduction to Nonlinear FEM" (2004) Ch.7
%          Crisfield M.A. "Non-linear FEA of Solids & Structures" Vol.1 (1991)

function [f_int_e, K_t_e, state_e] = element_mindlin_vk_q4(xy, d_e, thermal_e, material, options)
% element_mindlin_vk_q4 — von Karman Mindlin Q4 element
%
%  xy       — 4×2 node coordinates
%  d_e      — 20×1 element displacement vector [u1,v1,w1,tx1,ty1, u2,v2,w2,tx2,ty2, ...]
%  thermal_e — struct: .T_top(4×1), .T_bot(4×1), .T_ref
%  material  — struct: .E, .nu, .rho, .h, .kappa_s (default 5/6)
%  options   — struct: .integration ('FULL'=2×2 all, 'SRI'=selective reduced)
%
%  f_int_e   — 20×1 internal force vector
%  K_t_e     — 20×20 tangent stiffness matrix (= K_material + K_geometric)
%  state_e   — diagnostic struct

if nargin < 5, options = struct(); end
if ~isfield(options,'integration'), options.integration = 'SRI'; end

h   = material.h;
E   = material.E;
nu  = material.nu;
kappa_s = 5/6;
if isfield(material,'kappa_s'), kappa_s = material.kappa_s; end

% Material matrices
G = E/(2*(1+nu));
Q0 = E/(1-nu^2) * [1, nu, 0; nu, 1, 0; 0, 0, (1-nu)/2];
A_mat = Q0 * h;
D_mat = Q0 * h^3/12;
As_mat = kappa_s * G * h * eye(2);

% Thermal strain at element nodes (averaged)
if ~isempty(thermal_e) && isfield(thermal_e,'T_top')
    T_ref = 293;
    if isfield(thermal_e,'T_ref'), T_ref = thermal_e.T_ref; end
    alpha = material.alpha;
    dT_top = thermal_e.T_top - T_ref;
    dT_bot = thermal_e.T_bot - T_ref;
    dT_mid = 0.5*(dT_top + dT_bot);
    dT_grad = (dT_top - dT_bot)/h;
    eps_T0_avg = alpha * mean(dT_mid) * [1; 1; 0];
    kappa_T_avg = alpha * mean(dT_grad) * [1; 1; 0];
else
    eps_T0_avg = zeros(3,1);
    kappa_T_avg = zeros(3,1);
end

% Gauss points
gp2 = [-1/sqrt(3), 1/sqrt(3)]; wp2 = [1, 1];
gp1 = 0; wp1 = 4;  % 2D 1-point weight = 4

f_int_e = zeros(20,1);
K_t_e = zeros(20,20);

% State tracking
state_e = struct();
state_e.gp_Nx = []; state_e.gp_Ny = []; state_e.gp_Nxy = [];
state_e.gp_Mx = []; state_e.gp_My = []; state_e.gp_Mxy = [];
state_e.strain_energy = 0;
state_e.n_gauss_pts = 0;

%% Membrane + bending: 2x2 Gauss
for i = 1:2; for j = 1:2
    xi=gp2(i); eta=gp2(j); w=wp2(i)*wp2(j);
    [N_s, dN_dxi, dN_deta] = q4_shape_vk(xi, eta);
    J=[dN_dxi'*xy(:,1) dN_dxi'*xy(:,2); dN_deta'*xy(:,1) dN_deta'*xy(:,2)];
    detJ=det(J); dV=w*detJ;
    if detJ <= 0, error('element_mindlin_vk_q4: detJ=%.4e <= 0',detJ); end
    invJ=[J(2,2) -J(1,2); -J(2,1) J(1,1)]/detJ;
    dN_dx=invJ(1,1)*dN_dxi+invJ(1,2)*dN_deta;
    dN_dy=invJ(2,1)*dN_dxi+invJ(2,2)*dN_deta;

    % Displacement gradients at Gauss point
    u_x=0; u_y=0; v_x=0; v_y=0; w_x=0; w_y=0; tx=0; ty=0; tx_x=0; tx_y=0; ty_x=0; ty_y=0;
    for k=1:4; ik=5*(k-1);
        u_x=u_x+dN_dx(k)*d_e(ik+1); u_y=u_y+dN_dy(k)*d_e(ik+1);
        v_x=v_x+dN_dx(k)*d_e(ik+2); v_y=v_y+dN_dy(k)*d_e(ik+2);
        w_x=w_x+dN_dx(k)*d_e(ik+3); w_y=w_y+dN_dy(k)*d_e(ik+3);
        tx=tx+N_s(k)*d_e(ik+4); ty=ty+N_s(k)*d_e(ik+5);
        tx_x=tx_x+dN_dx(k)*d_e(ik+4); tx_y=tx_y+dN_dy(k)*d_e(ik+4);
        ty_x=ty_x+dN_dx(k)*d_e(ik+5); ty_y=ty_y+dN_dy(k)*d_e(ik+5);
    end

    % Total membrane strain (von Karman)
    eps_m = [u_x + 0.5*w_x^2;
             v_y + 0.5*w_y^2;
             u_y + v_x + w_x*w_y];
    kappa = [tx_x; ty_y; tx_y + ty_x];  % Bending curvature

    % Mechanical strain (total - thermal)
    eps_mech = eps_m - eps_T0_avg;
    kappa_mech = kappa - kappa_T_avg;

    % Stress resultants
    N_vec = A_mat * eps_mech;
    M_vec = D_mat * kappa_mech;

    % B matrices
    B_m = zeros(3,20); B_b = zeros(3,20); B_g = zeros(3,20);
    for k=1:4; ik=5*(k-1);
        B_m(1,ik+1)=dN_dx(k); B_m(2,ik+2)=dN_dy(k);
        B_m(3,ik+1)=dN_dy(k); B_m(3,ik+2)=dN_dx(k);
        B_b(1,ik+4)=dN_dx(k); B_b(2,ik+5)=dN_dy(k);
        B_b(3,ik+4)=dN_dy(k); B_b(3,ik+5)=dN_dx(k);
        B_g(1,ik+3)=dN_dx(k)*w_x;  % d(0.5*w_x^2)/d(d) = w_x*d(w_x)/d(d)
        B_g(2,ik+3)=dN_dy(k)*w_y;
        B_g(3,ik+3)=dN_dx(k)*w_y + dN_dy(k)*w_x;
    end

    % Internal force: f_int += [B_m+B_g]'*N + B_b'*M
    f_int_e = f_int_e + dV * ((B_m+B_g)'*N_vec + B_b'*M_vec);

    % Material tangent: K_mat += [B_m+B_g]'*A*[B_m+B_g] + B_b'*D*B_b
    B_mg = B_m + B_g;
    K_t_e = K_t_e + dV * (B_mg'*A_mat*B_mg + B_b'*D_mat*B_b);

    % Geometric tangent from membrane forces (initial stress)
    for k=1:4; ik=5*(k-1);
        K_t_e(ik+3,ik+3) = K_t_e(ik+3,ik+3) + dV * (N_vec(1)*dN_dx(k)^2 + N_vec(2)*dN_dy(k)^2 + 2*N_vec(3)*dN_dx(k)*dN_dy(k));
        for l=1:4; jl=5*(l-1);
            K_t_e(ik+3,jl+3) = K_t_e(ik+3,jl+3) + dV * (N_vec(1)*dN_dx(k)*dN_dx(l) + N_vec(2)*dN_dy(k)*dN_dy(l) + N_vec(3)*(dN_dx(k)*dN_dy(l)+dN_dy(k)*dN_dx(l)));
        end
    end

    % Store state
    state_e.gp_Nx(end+1) = N_vec(1); state_e.gp_Ny(end+1) = N_vec(2);
    state_e.gp_Nxy(end+1) = N_vec(3);
    state_e.gp_Mx(end+1) = M_vec(1); state_e.gp_My(end+1) = M_vec(2);
    state_e.gp_Mxy(end+1) = M_vec(3);
    state_e.strain_energy = state_e.strain_energy + 0.5*dV*(eps_mech'*N_vec + kappa_mech'*M_vec);
end; end

%% Shear: 1x1 SRI
if strcmp(options.integration,'SRI')
    xi=gp1; eta=gp1;
    [N_s, dN_dxi, dN_deta]=q4_shape_vk(xi,eta);
    J=[dN_dxi'*xy(:,1) dN_dxi'*xy(:,2); dN_deta'*xy(:,1) dN_deta'*xy(:,2)];
    detJ=det(J); dV=wp1*detJ;
    invJ=[J(2,2) -J(1,2); -J(2,1) J(1,1)]/detJ;
    dN_dx=invJ(1,1)*dN_dxi+invJ(1,2)*dN_deta;
    dN_dy=invJ(2,1)*dN_dxi+invJ(2,2)*dN_deta;

    w_x=0; w_y=0; tx=0; ty=0;
    for k=1:4; ik=5*(k-1);
        w_x=w_x+dN_dx(k)*d_e(ik+3); w_y=w_y+dN_dy(k)*d_e(ik+3);
        tx=tx+N_s(k)*d_e(ik+4); ty=ty+N_s(k)*d_e(ik+5);
    end
    gamma_s = [w_x + tx; w_y + ty];  % gamma_xz, gamma_yz
    Q_s = As_mat * gamma_s;

    B_s = zeros(2,20);
    for k=1:4; ik=5*(k-1);
        B_s(1,ik+3)=dN_dx(k); B_s(1,ik+4)=N_s(k);
        B_s(2,ik+3)=dN_dy(k); B_s(2,ik+5)=N_s(k);
    end

    f_int_e = f_int_e + dV * (B_s' * Q_s);
    K_t_e = K_t_e + dV * (B_s' * As_mat * B_s);
    state_e.strain_energy = state_e.strain_energy + 0.5*dV*(gamma_s'*Q_s);
end

state_e.n_gauss_pts = 4;
end

function [N, dN_dxi, dN_deta] = q4_shape_vk(xi, eta)
N=0.25*[(1-xi)*(1-eta);(1+xi)*(1-eta);(1+xi)*(1+eta);(1-xi)*(1+eta)];
dN_dxi=0.25*[-(1-eta);(1-eta);(1+eta);-(1+eta)];
dN_deta=0.25*[-(1-xi);-(1+xi);(1+xi);(1-xi)];
end
