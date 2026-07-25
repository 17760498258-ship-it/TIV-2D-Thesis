%% select_observation_nodes_2d.m — Proper observation node selection (P0-7)
%  Replaces hardcoded ceil(nNodes/2) and corner-node defaults.
%  Each BC type has appropriate observation points.

function obs = select_observation_nodes_2d(mesh, bcType, Lx, Ly)
nodeCoords = mesh.nodeCoords;
nNodes = mesh.nNodes;

obs = struct();
obs.centerNode    = find_center_node(nodeCoords, Lx, Ly);
obs.maxFieldNode  = 1;  % Will be updated after solution

switch upper(bcType)
    case 'CFFF'
        obs.freeCornerNode = find_corner_node(nodeCoords, Lx, Ly, 'free');
        obs.freeEdgeMidNode = find_edge_mid_node(nodeCoords, Lx, Ly, 'free');
        obs.primaryObs = obs.freeCornerNode;
        obs.primaryLabel = 'Free corner';
    case 'SSSS_MOVABLE'
        obs.primaryObs = obs.centerNode;
        obs.primaryLabel = 'Center';
        obs.maxFieldNode = obs.centerNode;
    case 'SSSS_IMMOVABLE'
        obs.primaryObs = obs.centerNode;
        obs.primaryLabel = 'Center';
    case 'CCCC_MOVABLE_INPLANE'
        obs.primaryObs = obs.centerNode;
        obs.primaryLabel = 'Center';
    case 'CFCF'
        obs.freeEdgeMidNode = find_edge_mid_node(nodeCoords, Lx, Ly, 'free_y');
        obs.primaryObs = obs.freeEdgeMidNode;
        obs.primaryLabel = 'Free edge midpoint';
    otherwise
        obs.primaryObs = obs.centerNode;
        obs.primaryLabel = 'Center';
end

obs.coords = nodeCoords(obs.primaryObs, :);
fprintf('  [select_obs] BC=%s, primary=%s at (%.3f,%.3f) node %d\n', ...
    bcType, obs.primaryLabel, obs.coords(1), obs.coords(2), obs.primaryObs);
end

function nid = find_center_node(nodeCoords, Lx, Ly)
dist = (nodeCoords(:,1) - Lx/2).^2 + (nodeCoords(:,2) - Ly/2).^2;
[~, nid] = min(dist);
end

function nid = find_corner_node(nodeCoords, Lx, Ly, mode)
if strcmp(mode, 'free')
    dist = (nodeCoords(:,1) - Lx).^2 + (nodeCoords(:,2) - Ly).^2;
else
    dist = nodeCoords(:,1).^2 + nodeCoords(:,2).^2;  % origin (clamped corner)
end
[~, nid] = min(dist);
end

function nid = find_edge_mid_node(nodeCoords, Lx, Ly, mode)
if strcmp(mode, 'free')
    dist = (nodeCoords(:,1) - Lx).^2 + (nodeCoords(:,2) - Ly/2).^2;
elseif strcmp(mode, 'free_y')
    dist = (nodeCoords(:,2) - Ly/2).^2 + nodeCoords(:,1).^2;
    [~, idx] = sort(dist);
    nid = idx(ceil(end/2));
    return;
else
    dist = (nodeCoords(:,1) - Lx/2).^2 + nodeCoords(:,2).^2;
end
[~, nid] = min(dist);
end
