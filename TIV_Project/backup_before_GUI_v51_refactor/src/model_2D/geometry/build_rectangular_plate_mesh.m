%% build_rectangular_plate_mesh.m — 矩形板网格生成 (Q4 四边形单元)
%  提取自: plate_params.m (v2.0)
%  生成节点坐标、单元连接、DOF 映射、X/Y 矩阵

function mesh = build_rectangular_plate_mesh(Lx, Ly, nx, ny, nDOF_per_node)
% build_rectangular_plate_mesh — 生成矩形板的结构化网格
%
% 输入:
%   Lx, Ly        — 板长宽 (m)
%   nx, ny        — x/y 方向单元数
%   nDOF_per_node — 每节点 DOF 数 (板弯曲=3: w,θx,θy)
%
% 输出 mesh 结构体:
%   .nodeCoords  — 节点坐标 (nNodes × 2)
%   .elemConn    — 单元连接 (nElem × 4), Q4 四边形
%   .dofMap      — DOF 映射 (nNodes × nDOF_per_node)
%   .X, .Y       — 坐标矩阵 (nNodesY × nNodesX), 用于 surf/contour
%   .nNodes      — 节点总数
%   .nDOF        — 总自由度数
%   .nElem       — 单元总数

if nargin < 5, nDOF_per_node = 3; end

nNodesX = nx + 1;
nNodesY = ny + 1;
nNodes = nNodesX * nNodesY;
nDOF = nDOF_per_node * nNodes;
nElem = nx * ny;
dx = Lx / nx;
dy = Ly / ny;

%% ── 节点坐标 ────────────────────────────────────────────────────────
nodeCoords = zeros(nNodes, 2);
for iy = 1:nNodesY
    for ix = 1:nNodesX
        nid = (iy - 1) * nNodesX + ix;
        nodeCoords(nid, :) = [(ix - 1) * dx, (iy - 1) * dy];
    end
end

%% ── X, Y 矩阵 (用于 surf/contour) ────────────────────────────────────
X_mat = reshape(nodeCoords(:, 1), nNodesX, nNodesY)';
Y_mat = reshape(nodeCoords(:, 2), nNodesX, nNodesY)';

%% ── 单元连接 (Q4 四边形, 节点编号逆时针) ────────────────────────────
%  n4 ←── n3
%  │       │
%  n1 ──→ n2
elemConn = zeros(nElem, 4);
for iey = 1:ny
    for iex = 1:nx
        eid = (iey - 1) * nx + iex;
        n1 = (iey - 1) * nNodesX + iex;
        n2 = n1 + 1;
        n3 = n1 + nNodesX + 1;
        n4 = n1 + nNodesX;
        elemConn(eid, :) = [n1, n2, n3, n4];
    end
end

%% ── DOF 映射 ─────────────────────────────────────────────────────────
dofMap = zeros(nNodes, nDOF_per_node);
for i = 1:nNodes
    for d = 1:nDOF_per_node
        dofMap(i, d) = nDOF_per_node * (i - 1) + d;
    end
end

%% ── 打包输出 ─────────────────────────────────────────────────────────
mesh = struct();
mesh.nodeCoords = nodeCoords;
mesh.elemConn   = elemConn;
mesh.dofMap     = dofMap;
mesh.X_mat      = X_mat;
mesh.Y_mat      = Y_mat;
mesh.nNodes     = nNodes;
mesh.nDOF       = nDOF;
mesh.nElem      = nElem;
mesh.dx         = dx;
mesh.dy         = dy;
mesh.nNodesX    = nNodesX;
mesh.nNodesY    = nNodesY;

fprintf('  [build_rectangular_plate_mesh] %d×%d 网格: %d nodes, %d elem, %d DOF\n', ...
    nx, ny, nNodes, nElem, nDOF);
end
