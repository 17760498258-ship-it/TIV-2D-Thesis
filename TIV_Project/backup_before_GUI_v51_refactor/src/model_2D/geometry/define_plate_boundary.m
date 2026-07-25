%% define_plate_boundary.m — Plate boundary conditions for 5-DOF Mindlin (NL-0.2)
%  DOF order: 1=u, 2=v, 3=w, 4=theta_x, 5=theta_y
%
%  Boundary types:
%    SSSS_MOVABLE     — w=0 on all edges, theta_n=0 on edges, in-plane free
%    SSSS_IMMOVABLE   — w=0, u=v=0 on all edges (prevents in-plane motion)
%    CCCC_MOVABLE_INPLANE — u=v=w=theta_x=theta_y=0 on all edges
%    CCCC_IMMOVABLE   — same as MOVABLE_INPLANE for clamped (all 5 DOF fixed)
%    CFFF             — x=0 edge: u=v=w=theta_x=theta_y=0
%    CFCF             — x=0,Lx edges: all 5 DOF fixed

function bc = define_plate_boundary(nodeCoords, Lx, Ly, bcType, nDOF_per_node, tol)
if nargin < 5, nDOF_per_node = 5; end
if nargin < 6, tol = max(Lx, Ly) * 1e-6; end

bc = struct();
bc.type = upper(bcType);
nNodes = size(nodeCoords, 1);
nDOF = nDOF_per_node * nNodes;
fixedDOF = [];

% DOF indices for 5-DOF Mindlin
U_DOF = 1; V_DOF = 2; W_DOF = 3; TX_DOF = 4; TY_DOF = 5;

switch upper(bcType)
    case {'CFFF', 'CANTILEVER'}
        % x=0 edge: all 5 DOF fixed
        for i = 1:nNodes
            if nodeCoords(i, 1) < tol
                base = nDOF_per_node * (i - 1);
                fixedDOF = [fixedDOF, base+U_DOF, base+V_DOF, base+W_DOF, base+TX_DOF, base+TY_DOF]; %#ok<AGROW>
            end
        end
        bc.description = 'CFFF: x=0 fully clamped, all other edges free';

    case {'SSSS_MOVABLE'}
        % Simply-supported, in-plane freely movable
        % Edges: w=0, normal rotation=0
        % x=0,Lx: w=0, theta_y=0; y=0,Ly: w=0, theta_x=0
        % Pin single node (origin) u=v=0 to remove in-plane rigid body modes
        for i = 1:nNodes
            x = nodeCoords(i, 1); y = nodeCoords(i, 2);
            base = nDOF_per_node * (i - 1);
            if x < tol || x > Lx - tol
                fixedDOF = [fixedDOF, base+W_DOF, base+TY_DOF]; %#ok<AGROW>
            end
            if y < tol || y > Ly - tol
                fixedDOF = [fixedDOF, base+W_DOF, base+TX_DOF]; %#ok<AGROW>
            end
        end
        % Pin two nodes to remove all 3 in-plane rigid-body modes
        % Node at (0,0): u=0, v=0
        [~, nid0] = min(nodeCoords(:,1).^2 + nodeCoords(:,2).^2);
        base0 = nDOF_per_node * (nid0 - 1);
        fixedDOF = [fixedDOF, base0+U_DOF, base0+V_DOF]; %#ok<AGROW>
        % Node at (Lx,0): v=0 (prevents in-plane rotation about z)
        [~, nidX] = min((nodeCoords(:,1)-Lx).^2 + nodeCoords(:,2).^2);
        baseX = nDOF_per_node * (nidX - 1);
        fixedDOF = [fixedDOF, baseX+V_DOF]; %#ok<AGROW>
        bc.description = 'SSSS_MOVABLE: w=0,theta_n=0 on edges; in-plane free (origin u=v, (Lx,0) v)';

    case {'SSSS_IMMOVABLE'}
        % Simply-supported, in-plane immovable
        % All edges: u=v=w=0, normal rotation=0
        for i = 1:nNodes
            x = nodeCoords(i, 1); y = nodeCoords(i, 2);
            base = nDOF_per_node * (i - 1);
            if x < tol || x > Lx - tol
                fixedDOF = [fixedDOF, base+U_DOF, base+V_DOF, base+W_DOF, base+TY_DOF]; %#ok<AGROW>
            end
            if y < tol || y > Ly - tol
                fixedDOF = [fixedDOF, base+U_DOF, base+V_DOF, base+W_DOF, base+TX_DOF]; %#ok<AGROW>
            end
        end
        bc.description = 'SSSS_IMMOVABLE: u=v=w=0,theta_n=0 on all edges';

    case {'CCCC_MOVABLE_INPLANE', 'CLAMPED'}
        % All edges: all 5 DOF fixed
        for i = 1:nNodes
            x = nodeCoords(i, 1); y = nodeCoords(i, 2);
            if x < tol || x > Lx - tol || y < tol || y > Ly - tol
                base = nDOF_per_node * (i - 1);
                fixedDOF = [fixedDOF, base+U_DOF, base+V_DOF, base+W_DOF, base+TX_DOF, base+TY_DOF]; %#ok<AGROW>
            end
        end
        bc.description = 'CCCC: u=v=w=theta_x=theta_y=0 on all edges';

    case {'CCCC_IMMOVABLE'}
        % Same as CCCC_MOVABLE_INPLANE for clamped
        for i = 1:nNodes
            x = nodeCoords(i, 1); y = nodeCoords(i, 2);
            if x < tol || x > Lx - tol || y < tol || y > Ly - tol
                base = nDOF_per_node * (i - 1);
                fixedDOF = [fixedDOF, base+U_DOF, base+V_DOF, base+W_DOF, base+TX_DOF, base+TY_DOF]; %#ok<AGROW>
            end
        end
        bc.description = 'CCCC_IMMOVABLE: all DOF fixed on all edges';

    case {'CFCF'}
        % x=0, x=Lx: all 5 DOF fixed; y=0, y=Ly: free
        for i = 1:nNodes
            x = nodeCoords(i, 1);
            if x < tol || x > Lx - tol
                base = nDOF_per_node * (i - 1);
                fixedDOF = [fixedDOF, base+U_DOF, base+V_DOF, base+W_DOF, base+TX_DOF, base+TY_DOF]; %#ok<AGROW>
            end
        end
        bc.description = 'CFCF: x=0,Lx fully clamped; y=0,Ly free';

    otherwise
        error('define_plate_boundary: unknown BC type "%s"', bcType);
end

bc.fixedDOF = unique(fixedDOF);
bc.freeDOF  = setdiff(1:nDOF, bc.fixedDOF);

% Verify no rigid-body modes remain (basic check: nFree <= nDOF-6 for 2D plate)
nFree = length(bc.freeDOF);
if nFree > nDOF - 3
    warning('define_plate_boundary: possible unconstrained rigid-body modes. nFree=%d, nDOF=%d', nFree, nDOF);
end

fprintf('  [define_plate_boundary] BC: %s, %d DOF (fixed:%d, free:%d)\n', ...
    bc.type, nDOF, length(bc.fixedDOF), nFree);
end

%% ── Helper ────────────────────────────────────────────────────────────
function nid = find_closest_node(nodeCoords, x, y)
dist = (nodeCoords(:, 1) - x).^2 + (nodeCoords(:, 2) - y).^2;
[~, nid] = min(dist);
end
