%% assemble_surface_radiation_q4.m — Q4 consistent surface radiation (P0-1.1)
%  Replaces uniform node-area radiation (dx*dy per node) which creates
%  artificial corner/edge temperature artifacts.
%
%  R_rad_e = integral N' * eps*sigma*(T_gp^4 - T_space^4) dA  (2x2 Gauss)
%  J_rad_e = integral N' * 4*eps*sigma*T_gp^3 * N dA
%  T_gp = N * T_e (Gauss point temperature via shape function interpolation)
%
%  Theory: Lewis et al. "Fundamentals of FEM for Heat & Fluid Flow" (2004)

function [R_rad, J_rad, P_rad, audit] = assemble_surface_radiation_q4(mesh, T_surface, emissivity, sigmaSB, T_space)
% assemble_surface_radiation_q4 — Consistent Q4 surface radiation assembly
%
%  mesh        — from build_rectangular_plate_mesh
%  T_surface   — surface temperature vector (nNodes×1, K)
%  emissivity  — surface emissivity (scalar or nNodes×1)
%  sigmaSB     — Stefan-Boltzmann constant (5.67e-8 W/(m²·K⁴))
%  T_space     — space background temperature (K)
%
%  R_rad — radiation residual vector (nNodes×1, W)
%  J_rad — radiation Jacobian matrix (nNodes×nNodes, W/K), sparse
%  P_rad — total radiated power (scalar, W)

nNodes = mesh.nNodes;
R_rad = zeros(nNodes, 1);
J_rad = sparse(nNodes, nNodes);
P_rad = 0;
totalArea = 0;
audit = struct();

gp = [-1/sqrt(3), 1/sqrt(3)];
wp = [1, 1];

for eid = 1:mesh.nElem
    nodes = mesh.elemConn(eid, :);
    xy = mesh.nodeCoords(nodes, :);
    T_e = T_surface(nodes);

    if isscalar(emissivity)
        eps_e = emissivity;
    else
        eps_e = mean(emissivity(nodes));
    end

    for ig = 1:2; for jg = 1:2
        xi = gp(ig); eta = gp(jg); w = wp(ig)*wp(jg);
        [N, dN_dxi, dN_deta] = q4_rad_shape(xi, eta);
        Jmat = [dN_dxi'*xy(:,1) dN_dxi'*xy(:,2); dN_deta'*xy(:,1) dN_deta'*xy(:,2)];
        detJ = det(Jmat);
        dA = w * detJ;

        T_gp = N' * T_e;
        T_gp_safe = max(T_gp, 1);

        % Radiation residual: N' * eps*sigma*(T^4 - T_space^4)
        q_rad_gp = eps_e * sigmaSB * (T_gp_safe^4 - T_space^4);
        R_rad(nodes) = R_rad(nodes) + N * q_rad_gp * dA;

        % Radiation Jacobian: N' * 4*eps*sigma*T^3 * N
        dq_dT_gp = 4 * eps_e * sigmaSB * T_gp_safe^3;
        J_rad(nodes, nodes) = J_rad(nodes, nodes) + (N * N') * dq_dT_gp * dA;

        % Total radiated power
        P_rad = P_rad + q_rad_gp * dA;
        totalArea = totalArea + dA;
    end; end
end

% P0 audit
expectedArea = mesh.dx * mesh.dy * mesh.nElem;
audit.integratedArea    = totalArea;
audit.expectedArea      = expectedArea;
audit.relativeAreaError = abs(totalArea - expectedArea) / expectedArea;
audit.minGaussTemperature = min(T_surface);
audit.maxGaussTemperature = max(T_surface);
end

function [N, dN_dxi, dN_deta] = q4_rad_shape(xi, eta)
N = 0.25 * [(1-xi)*(1-eta); (1+xi)*(1-eta); (1+xi)*(1+eta); (1-xi)*(1+eta)];
dN_dxi  = 0.25 * [-(1-eta);  (1-eta);  (1+eta); -(1+eta)];
dN_deta = 0.25 * [-(1-xi);  -(1+xi);   (1+xi);   (1-xi)];
end
