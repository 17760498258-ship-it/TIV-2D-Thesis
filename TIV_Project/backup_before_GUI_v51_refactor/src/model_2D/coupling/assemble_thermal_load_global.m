%% assemble_thermal_load_global.m — Global consistent thermal load assembly (NL-0 fix)
% Uses standalone consistent_thermal_load_element with T_ref support
function F_T_global = assemble_thermal_load_global(mesh, pp, T_top, T_bot, t_idx, T_ref)
if nargin < 6, T_ref = 293; end
nNodes = mesh.nNodes; nElem = mesh.nElem;
F_T_global = zeros(5*nNodes, 1);
h = pp.geom.h; E = pp.matl.E; nu = pp.matl.nu; alpha = pp.matl.alpha;
for eid = 1:nElem
    nodes = mesh.elemConn(eid, :); xy = mesh.nodeCoords(nodes, :);
    T_elem = [T_top(nodes, t_idx), T_bot(nodes, t_idx)];
    Fe = consistent_thermal_load_element(xy, h, E, nu, alpha, T_elem, T_ref);
    edof = zeros(1, 20);
    for k = 1:4; nd = nodes(k);
        for d = 1:5; edof(5*(k-1)+d) = 5*(nd-1) + d; end
    end
    F_T_global(edof) = F_T_global(edof) + Fe;
end
end
