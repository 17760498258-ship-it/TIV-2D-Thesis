%% solve_prebuckling_state.m — Thermal static equilibrium for prestress (NL-2)
%  Solves: f_int(u, T) = 0  for given temperature field.
%  For linear VK: K_lin * u = F_T (thermal load).
%  For nonlinear VK: Newton iteration for equilibrium.

function [U_pre, converged] = solve_prebuckling_state(mesh, material, thermalState, bc, options)
if nargin < 5, options = struct(); end
if ~isfield(options,'nonlinear'), options.nonlinear = false; end
if ~isfield(options,'maxIter'), options.maxIter = 20; end
if ~isfield(options,'tol'), options.tol = 1e-8; end

nDOF = 5 * mesh.nNodes;
h = material.h; E = material.E; nu = material.nu; alpha = material.alpha;
T_ref = 293;
if isfield(thermalState,'T_ref'), T_ref = thermalState.T_ref; end

%% Linear thermal load assembly
F_T = zeros(nDOF, 1);
for eid = 1:mesh.nElem
    nodes = mesh.elemConn(eid, :);
    xy = mesh.nodeCoords(nodes, :);
    T_elem = [thermalState.T_top(nodes), thermalState.T_bot(nodes)];
    Fe = consistent_thermal_load_element(xy, h, E, nu, alpha, T_elem, T_ref);
    edof = zeros(1,20);
    for k = 1:4; nd = nodes(k);
        for d = 1:5; edof(5*(k-1)+d) = 5*(nd-1)+d; end
    end
    F_T(edof) = F_T(edof) + Fe;
end

%% Solve linear system
K_lin = assemble_plate_system(mesh, material, 'MINDLIN');
U_pre = zeros(nDOF, 1);
U_pre(bc.freeDOF) = stable_linear_solve(K_lin.K(bc.freeDOF, bc.freeDOF), F_T(bc.freeDOF));

converged = true;

if options.nonlinear
    % Newton iteration for VK equilibrium
    for iter = 1:options.maxIter
        F_int = zeros(nDOF, 1);
        K_t = K_lin.K;
        for eid = 1:mesh.nElem
            nodes = mesh.elemConn(eid, :);
            xy = mesh.nodeCoords(nodes, :);
            d_e = zeros(20,1);
            for k = 1:4; nd = nodes(k);
                for d = 1:5; d_e(5*(k-1)+d) = U_pre(5*(nd-1)+d); end
            end
            T_elem = [thermalState.T_top(nodes), thermalState.T_bot(nodes)];
            therm_e = struct('T_top',T_elem(:,1),'T_bot',T_elem(:,2),'T_ref',T_ref);
            mat_e = struct('E',E,'nu',nu,'rho',material.rho,'h',h,'alpha',alpha);
            [f_e, Kt_e, ~] = element_mindlin_vk_q4(xy, d_e, therm_e, mat_e);
            edof = zeros(1,20);
            for k = 1:4; nd = nodes(k);
                for d = 1:5; edof(5*(k-1)+d) = 5*(nd-1)+d; end
            end
            F_int(edof) = F_int(edof) + f_e;
            K_t(edof, edof) = K_t(edof, edof) + Kt_e - K_lin.K(edof, edof);  % add nonlinear part
        end
        resid = F_int(bc.freeDOF) - F_T(bc.freeDOF);
        resid_norm = norm(resid) / max(norm(F_T(bc.freeDOF)), eps);
        if resid_norm < options.tol
            converged = true; break;
        end
        dU = stable_linear_solve(K_t(bc.freeDOF, bc.freeDOF), -resid);
        U_pre(bc.freeDOF) = U_pre(bc.freeDOF) + dU;
    end
    if resid_norm >= options.tol, converged = false; end
end

fprintf('  [solve_prebuckling_state] converged=%d, max|U|=%.3e m\n', converged, max(abs(U_pre)));
end
