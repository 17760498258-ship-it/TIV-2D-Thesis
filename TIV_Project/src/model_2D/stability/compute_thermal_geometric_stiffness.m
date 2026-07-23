%% compute_thermal_geometric_stiffness.m — Global geometric stiffness from thermal prestress (NL-2)
%  Assembles K_geo from membrane forces N_x, N_y, N_xy computed via VK element.
%  K_geo is built from the prebuckling state: temperature → thermal strain →
%  static equilibrium → membrane forces → geometric stiffness.
%
%  Theory: Crisfield (1991) Vol.1 Ch.4, Zienkiewicz & Taylor (2005) Vol.2 Ch.19

function [K_geo, state] = compute_thermal_geometric_stiffness(mesh, U_pre, thermalState, material, bc, options)
% compute_thermal_geometric_stiffness — Global geometric stiffness from prebuckling state
%
%  mesh         — from build_rectangular_plate_mesh
%  U_pre        — prebuckling displacement (nDOF×1) from thermal static equilibrium
%  thermalState — struct: .T_top(nNodes×1), .T_bot(nNodes×1), .T_ref
%  material     — .E, .nu, .h, .alpha
%  bc           — boundary conditions
%  options      — .elementType ('VK' or 'LINEAR')
%
%  K_geo — sparse geometric stiffness matrix (nDOF×nDOF)
%  state — .Nx, .Ny, .Nxy (nNodes×1 membrane force resultants)

if nargin < 6, options = struct(); end
if ~isfield(options,'elementType'), options.elementType = 'VK'; end

nDOF = 5 * mesh.nNodes;
K_geo = sparse(nDOF, nDOF);

% Recover membrane forces at each node by averaging element GP values
state = struct();
state.Nx  = zeros(mesh.nNodes, 1);
state.Ny  = zeros(mesh.nNodes, 1);
state.Nxy = zeros(mesh.nNodes, 1);
state.nodeCount = zeros(mesh.nNodes, 1);

h   = material.h;
E   = material.E;
nu  = material.nu;
alpha = material.alpha;
T_ref = 293;
if isfield(thermalState,'T_ref'), T_ref = thermalState.T_ref; end

% 2x2 Gauss for membrane force recovery
gp = [-1/sqrt(3), 1/sqrt(3)]; wp = [1, 1];

for eid = 1:mesh.nElem
    nodes = mesh.elemConn(eid, :);
    xy = mesh.nodeCoords(nodes, :);
    d_e = zeros(20,1);
    for k = 1:4
        nd = nodes(k);
        for d = 1:5
            d_e(5*(k-1)+d) = U_pre(5*(nd-1)+d);
        end
    end

    % Get membrane forces from VK element at each Gauss point
    for ig = 1:2; for jg = 1:2
        xi=gp(ig); eta=gp(jg); w=wp(ig)*wp(jg);
        [N_s, dN_dxi, dN_deta] = q4_shape_geo(xi, eta);
        J=[dN_dxi'*xy(:,1) dN_dxi'*xy(:,2); dN_deta'*xy(:,1) dN_deta'*xy(:,2)];
        detJ=det(J); dV=w*detJ;
        invJ=[J(2,2) -J(1,2); -J(2,1) J(1,1)]/detJ;
        dN_dx=invJ(1,1)*dN_dxi+invJ(1,2)*dN_deta;
        dN_dy=invJ(2,1)*dN_dxi+invJ(2,2)*dN_deta;

        % Compute displacement gradients
        u_x=0; u_y=0; v_x=0; v_y=0; w_x=0; w_y=0;
        for k=1:4; ik=5*(k-1);
            u_x=u_x+dN_dx(k)*d_e(ik+1); u_y=u_y+dN_dy(k)*d_e(ik+1);
            v_x=v_x+dN_dx(k)*d_e(ik+2); v_y=v_y+dN_dy(k)*d_e(ik+2);
            w_x=w_x+dN_dx(k)*d_e(ik+3); w_y=w_y+dN_dy(k)*d_e(ik+3);
        end

        % Thermal strain at this GP (average of 4 nodes)
        dT_top_nodes = thermalState.T_top(nodes) - T_ref;
        dT_bot_nodes = thermalState.T_bot(nodes) - T_ref;
        dT_mid_gp = N_s' * (0.5*(dT_top_nodes + dT_bot_nodes));
        eps_T_gp = alpha * dT_mid_gp * [1; 1; 0];

        % von Karman membrane strain
        eps_m = [u_x + 0.5*w_x^2; v_y + 0.5*w_y^2; u_y + v_x + w_x*w_y];
        eps_mech = eps_m - eps_T_gp;

        % Membrane forces via plane-stress constitutive
        Q0 = E/(1-nu^2) * [1, nu, 0; nu, 1, 0; 0, 0, (1-nu)/2];
        N_vec = h * Q0 * eps_mech;

        % Assemble geometric stiffness: K_geo(w_i, w_j) += N·grad(N_i)·grad(N_j)
        for k = 1:4; ik = 5*(k-1) + 3;  % w DOF
            for l = 1:4; jl = 5*(l-1) + 3;
                K_geo(5*(nodes(k)-1)+3, 5*(nodes(l)-1)+3) = ...
                    K_geo(5*(nodes(k)-1)+3, 5*(nodes(l)-1)+3) + ...
                    dV * (N_vec(1)*dN_dx(k)*dN_dx(l) + ...
                          N_vec(2)*dN_dy(k)*dN_dy(l) + ...
                          N_vec(3)*(dN_dx(k)*dN_dy(l) + dN_dy(k)*dN_dx(l)));
            end
        end

        % Accumulate nodal membrane forces (for state output)
        for k = 1:4
            nd = nodes(k);
            state.Nx(nd)  = state.Nx(nd)  + N_s(k)*N_vec(1);
            state.Ny(nd)  = state.Ny(nd)  + N_s(k)*N_vec(2);
            state.Nxy(nd) = state.Nxy(nd) + N_s(k)*N_vec(3);
            state.nodeCount(nd) = state.nodeCount(nd) + 1;
        end
    end; end
end

% Average nodal membrane forces
state.Nx  = state.Nx  ./ max(state.nodeCount, 1);
state.Ny  = state.Ny  ./ max(state.nodeCount, 1);
state.Nxy = state.Nxy ./ max(state.nodeCount, 1);

K_sym_err = norm(K_geo - K_geo', 'fro') / max(norm(K_geo,'fro'), eps);
fprintf('  [compute_thermal_geometric_stiffness] K_geo sym=%.2e, nDOF=%d\n', K_sym_err, nDOF);
end

function [N, dN_dxi, dN_deta] = q4_shape_geo(xi, eta)
N=0.25*[(1-xi)*(1-eta);(1+xi)*(1-eta);(1+xi)*(1+eta);(1-xi)*(1+eta)];
dN_dxi=0.25*[-(1-eta);(1-eta);(1+eta);-(1+eta)];
dN_deta=0.25*[-(1-xi);-(1+xi);(1+xi);(1-xi)];
end
