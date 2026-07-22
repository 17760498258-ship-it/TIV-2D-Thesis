%% define_plate_boundary.m — 板边界条件定义模块
%  提取自: plate_params.m (v2.0)
%  支持: cantilever, simply_supported, clamped, cfcf

function bc = define_plate_boundary(nodeCoords, Lx, Ly, bcType, nDOF_per_node, tol)
% define_plate_boundary — 定义板边界条件
%
% 输入:
%   nodeCoords     — 节点坐标 (nNodes × 2)
%   Lx, Ly         — 板长宽 (m)
%   bcType         — 边界类型: 'cantilever' | 'simply_supported' | 'clamped' | 'cfcf'
%   nDOF_per_node  — 每节点 DOF 数 (默认 3: w,θx,θy)
%   tol            — 容差 (默认 Ly*0.01)
%
% 输出 bc 结构体:
%   .type     — 边界类型
%   .fixedDOF — 固定 DOF 列表
%   .freeDOF  — 自由 DOF 列表

if nargin < 5, nDOF_per_node = 3; end
if nargin < 6, tol = Ly * 0.01; end

bc = struct();
bc.type = lower(bcType);
nNodes = size(nodeCoords, 1);
nDOF = nDOF_per_node * nNodes;
fixedDOF = [];

switch bc.type
    case 'cantilever'
        % y=0 边全固定 (w=θx=θy=0)
        for i = 1:nNodes
            if nodeCoords(i, 2) < tol
                for d = 1:nDOF_per_node
                    fixedDOF = [fixedDOF, nDOF_per_node * (i - 1) + d]; %#ok<AGROW>
                end
            end
        end

    case 'simply_supported'
        % 四边简支: 仅约束 w
        for i = 1:nNodes
            x = nodeCoords(i, 1); y = nodeCoords(i, 2);
            if y < tol || y > Ly - tol || x < tol || x > Lx - tol
                fixedDOF = [fixedDOF, nDOF_per_node * (i - 1) + 1]; %#ok<AGROW>
            end
        end

    case 'clamped'
        % 四边固支: 全约束
        for i = 1:nNodes
            x = nodeCoords(i, 1); y = nodeCoords(i, 2);
            if y < tol || y > Ly - tol || x < tol || x > Lx - tol
                for d = 1:nDOF_per_node
                    fixedDOF = [fixedDOF, nDOF_per_node * (i - 1) + d]; %#ok<AGROW>
                end
            end
        end

    case 'cfcf'
        % 对边固支 (x=0, x=Lx 固支)
        for i = 1:nNodes
            x = nodeCoords(i, 1);
            if x < tol || x > Lx - tol
                for d = 1:nDOF_per_node
                    fixedDOF = [fixedDOF, nDOF_per_node * (i - 1) + d]; %#ok<AGROW>
                end
            end
        end

    otherwise
        error('define_plate_boundary: 未知边界条件 "%s"。支持: cantilever, simply_supported, clamped, cfcf', bcType);
end

bc.fixedDOF = unique(fixedDOF);
bc.freeDOF  = setdiff(1:nDOF, bc.fixedDOF);

fprintf('  [define_plate_boundary] BC: %s, DOF: %d (固定:%d, 自由:%d)\n', ...
    bc.type, nDOF, length(bc.fixedDOF), length(bc.freeDOF));
end

%% ── 辅助函数 ────────────────────────────────────────────────────────

function nid = find_closest_node(nodeCoords, x, y)
% 找最近节点 (用于自动定义观测点)
dist = (nodeCoords(:, 1) - x).^2 + (nodeCoords(:, 2) - y).^2;
[~, nid] = min(dist);
end
