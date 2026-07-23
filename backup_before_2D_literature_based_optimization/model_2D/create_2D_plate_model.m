function pp = plate_params(varargin)
% plate_params — 二维板结构参数 + 材料参数统一模块
%
% 用法:
%   pp = plate_params()                    % 默认铝板
%   pp = plate_params('Lx', 2.0, 'Ly', 1.0) % 覆盖参数
%   pp = plate_params('BC', 'simply_supported')
%
% 支持的边界条件 (BC):
%   'cantilever'       — 悬臂板 (y=0 固定, 其余自由)
%   'simply_supported' — 四边简支
%   'clamped'          — 四边固支
%   'cfcf'             — 对边固支 (x=0,x=Lx 固支, y=0,y=Ly 自由)
%
% 输出结构体 pp:
%   .geom    — 几何参数 (Lx, Ly, h, nx, ny, dx, dy, nNodes, nDOF)
%   .matl    — 材料参数 (E, rho, nu, alpha, k, c, epsilon, zeta, G)
%   .mesh    — 网格 (X, Y 矩阵, nodeCoords, elemConn)
%   .bc      — 边界条件 (type, fixedDOF, freeDOF)
%   .thermal — 热学参数 (同 matl 子集 + sigma_SB, T0, T_space)
%   .solver  — 求解参数 (dt, t_end)

%% ── 输入解析 ────────────────────────────────────────────────────────
p = inputParser;
p.addParameter('Lx', 1.0, @(x) x>0);
p.addParameter('Ly', 0.5, @(x) x>0);
p.addParameter('h',  0.002, @(x) x>0);     % 板厚 (m)
p.addParameter('nx', 10, @(x) x>=2);
p.addParameter('ny', 5,  @(x) x>=2);
p.addParameter('BC', 'cantilever', @ischar);

% 材料 (默认铝)
p.addParameter('E',      70e9,   @(x) x>0);   % Pa
p.addParameter('rho',    2700,   @(x) x>0);   % kg/m³
p.addParameter('nu',     0.33,   @(x) x>=0 && x<0.5);
p.addParameter('alpha',  23.6e-6,@(x) x>0);   % /K
p.addParameter('k',      237,    @(x) x>0);   % W/(m·K)
p.addParameter('c',      900,    @(x) x>0);   % J/(kg·K)
p.addParameter('epsilon',0.1,    @(x) x>0 && x<=1);
p.addParameter('zeta',   0.02,   @(x) x>=0);  % 阻尼比

% 求解
p.addParameter('dt',    0.05, @(x) x>0);
p.addParameter('t_end', 50,   @(x) x>0);
p.addParameter('T0',    293,  @(x) x>0);     % K, 初始温度
p.addParameter('I_max', 1372, @(x) x>=0);    % W/m²
p.addParameter('heat_mode', 'step', @ischar);

p.parse(varargin{:});
args = p.Results;

%% ── 几何 ────────────────────────────────────────────────────────────
pp.geom.Lx = args.Lx;
pp.geom.Ly = args.Ly;
pp.geom.h  = args.h;
pp.geom.nx = args.nx;
pp.geom.ny = args.ny;
pp.geom.dx = args.Lx / args.nx;
pp.geom.dy = args.Ly / args.ny;
pp.geom.D_plate = args.E * args.h^3 / (12 * (1 - args.nu^2));

%% ── 材料 ────────────────────────────────────────────────────────────
pp.matl.E       = args.E;
pp.matl.rho     = args.rho;
pp.matl.nu      = args.nu;
pp.matl.alpha   = args.alpha;
pp.matl.k       = args.k;
pp.matl.c       = args.c;
pp.matl.epsilon = args.epsilon;
pp.matl.zeta    = args.zeta;
pp.matl.G       = args.E / (2 * (1 + args.nu));

%% ── 热学参数 ────────────────────────────────────────────────────────
pp.thermal.T0      = args.T0;
pp.thermal.T_space = 4;         % K
pp.thermal.sigma_SB = 5.67e-8;  % W/(m²·K⁴)
pp.thermal.a_sr    = 0.5;       % 太阳吸收率
pp.thermal.I_max   = args.I_max;
pp.thermal.heat_mode = args.heat_mode;

%% ── 求解参数 ────────────────────────────────────────────────────────
pp.solver.dt    = args.dt;
pp.solver.t_end = args.t_end;

%% ── 网格生成 ────────────────────────────────────────────────────────
nx = args.nx; ny = args.ny;
nNodesX = nx + 1; nNodesY = ny + 1;
nNodes = nNodesX * nNodesY;
nDOF = 3 * nNodes;

pp.geom.nNodes = nNodes;
pp.geom.nDOF   = nDOF;

% 节点坐标
nodeCoords = zeros(nNodes, 2);
for iy = 1:nNodesY
    for ix = 1:nNodesX
        nid = (iy-1)*nNodesX + ix;
        nodeCoords(nid, :) = [(ix-1)*pp.geom.dx, (iy-1)*pp.geom.dy];
    end
end
pp.mesh.nodeCoords = nodeCoords;

% X, Y 矩阵 (用于 surf/contour)
pp.mesh.X = reshape(nodeCoords(:,1), nNodesX, nNodesY)';
pp.mesh.Y = reshape(nodeCoords(:,2), nNodesX, nNodesY)';

% 单元连接 (nElem × 4) — Q4 四边形
nElem = nx * ny;
elemConn = zeros(nElem, 4);
for iey = 1:ny
    for iex = 1:nx
        eid = (iey-1)*nx + iex;
        n1 = (iey-1)*nNodesX + iex;
        n2 = n1 + 1;
        n3 = n1 + nNodesX + 1;
        n4 = n1 + nNodesX;
        elemConn(eid, :) = [n1, n2, n3, n4];
    end
end
pp.mesh.elemConn = elemConn;

% DOF 映射
dofMap = zeros(nNodes, 3);
for i = 1:nNodes
    dofMap(i,:) = [3*(i-1)+1, 3*(i-1)+2, 3*(i-1)+3];
end
pp.mesh.dofMap = dofMap;

%% ── 边界条件 ────────────────────────────────────────────────────────
pp.bc.type = lower(args.BC);
fixedDOF = [];

tol = pp.geom.dy * 0.01;

switch pp.bc.type
    case 'cantilever'
        % y=0 边全固定 (w=θx=θy=0)
        for i = 1:nNodes
            if nodeCoords(i,2) < tol
                fixedDOF = [fixedDOF, 3*(i-1)+1, 3*(i-1)+2, 3*(i-1)+3];
            end
        end

    case 'simply_supported'
        % 四边简支: w=0 at all edges
        for i = 1:nNodes
            x = nodeCoords(i,1); y = nodeCoords(i,2);
            if y < tol || y > pp.geom.Ly - tol || x < tol || x > pp.geom.Lx - tol
                fixedDOF = [fixedDOF, 3*(i-1)+1];  % 仅约束 w
            end
        end

    case 'clamped'
        % 四边固支: w=θx=θy=0 at all edges
        for i = 1:nNodes
            x = nodeCoords(i,1); y = nodeCoords(i,2);
            if y < tol || y > pp.geom.Ly - tol || x < tol || x > pp.geom.Lx - tol
                fixedDOF = [fixedDOF, 3*(i-1)+1, 3*(i-1)+2, 3*(i-1)+3];
            end
        end

    case 'cfcf'
        % 对边固支 (x=0, x=Lx 固支)
        for i = 1:nNodes
            x = nodeCoords(i,1);
            if x < tol || x > pp.geom.Lx - tol
                fixedDOF = [fixedDOF, 3*(i-1)+1, 3*(i-1)+2, 3*(i-1)+3];
            end
        end

    otherwise
        error('plate_params: 未知边界条件 "%s"。支持: cantilever, simply_supported, clamped, cfcf', pp.bc.type);
end

pp.bc.fixedDOF = unique(fixedDOF);
pp.bc.freeDOF  = setdiff(1:nDOF, pp.bc.fixedDOF);

%% ── 观测点 ──────────────────────────────────────────────────────────
% 自动定义关键观测点
pp.obs.center   = find_closest_node(nodeCoords, pp.geom.Lx/2, pp.geom.Ly/2);
pp.obs.corner   = find_closest_node(nodeCoords, pp.geom.Lx, pp.geom.Ly);
pp.obs.mid_edge = find_closest_node(nodeCoords, pp.geom.Lx, pp.geom.Ly/2);
pp.obs.root_mid = find_closest_node(nodeCoords, pp.geom.Lx/2, 0);

%% ── 参数合法性报告 ──────────────────────────────────────────────────
fprintf('  [plate_params] 板: %.2f×%.2f m, h=%.1f mm, 网格: %d×%d\n', ...
    pp.geom.Lx, pp.geom.Ly, pp.geom.h*1000, nx, ny);
fprintf('  [plate_params] 材料: E=%.0f GPa, ρ=%.0f kg/m³, α=%.1e /K\n', ...
    pp.matl.E/1e9, pp.matl.rho, pp.matl.alpha);
fprintf('  [plate_params] BC: %s, DOF: %d (固定:%d, 自由:%d)\n', ...
    pp.bc.type, nDOF, length(fixedDOF), length(pp.bc.freeDOF));
fprintf('  [plate_params] 观测点: center=%d, corner=%d, mid_edge=%d\n', ...
    pp.obs.center, pp.obs.corner, pp.obs.mid_edge);

end

%% ── 辅助 ────────────────────────────────────────────────────────────

function nid = find_closest_node(nodeCoords, x, y)
    dist = (nodeCoords(:,1)-x).^2 + (nodeCoords(:,2)-y).^2;
    [~, nid] = min(dist);
end

%% 别名 (v2.0 统一命名)
function pp = create_2D_plate_model(varargin)
    pp = plate_params(varargin{:});
end
