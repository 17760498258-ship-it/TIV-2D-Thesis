%% assemble_plate_system.m — Mindlin Q4 板有限元系统组装 (M1 重写)
%  5 DOF/node: [u, v, w, θx, θy], 20 DOF/elem
%  替代旧 ACM 板单元 (12 DOF C1)

function system = assemble_plate_system(mesh, material, theory)
% assemble_plate_system — 组装 Mindlin 板全局 K, M
%
% 输入:
%   mesh     — build_rectangular_plate_mesh 输出
%   material — 材料结构体: .E, .nu, .rho, .h
%   theory   — 'MINDLIN' (默认)
%
% 输出 system:
%   .K        — 全局刚度矩阵 (nDOF × nDOF), sparse
%   .M        — 全局质量矩阵 (nDOF × nDOF), sparse
%   .nDOF     — 总 DOF 数 (5*nNodes)
%   .nNodes   — 节点数
%   .elemAudit — 单元诊断汇总

if nargin < 3, theory = 'MINDLIN'; end

nDOF_per_node = 5;  % u, v, w, θx, θy
nNodes   = mesh.nNodes;
nDOF     = nDOF_per_node * nNodes;
nElem    = mesh.nElem;
elemConn = mesh.elemConn;
nodeCoords = mesh.nodeCoords;

h   = material.h;
E   = material.E;
nu  = material.nu;
rho = material.rho;

K = sparse(nDOF, nDOF);
M = sparse(nDOF, nDOF);

%% ── 单元循环 ────────────────────────────────────────────────────────
jacMin = inf;
symErrMax = 0;
allPSD = true;

for eid = 1:nElem
    nodes = elemConn(eid, :);  % [n1, n2, n3, n4]
    xy = nodeCoords(nodes, :); % 4×2

    [Ke, Me, eAudit] = element_mindlin_q4(xy, h, E, nu, rho);

    jacMin = min(jacMin, eAudit.jacobianMin);
    symErrMax = max(symErrMax, eAudit.symmetryError);
    allPSD = allPSD && eAudit.positiveSemidefinite;

    % 全局 DOF 索引 (5 DOF/node)
    edof = zeros(1, 20);
    for k = 1:4
        nd = nodes(k);
        base = nDOF_per_node * (nd - 1);
        offset = nDOF_per_node * (k - 1);
        for d = 1:nDOF_per_node
            edof(offset + d) = base + d;
        end
    end

    K(edof, edof) = K(edof, edof) + Ke;
    M(edof, edof) = M(edof, edof) + Me;
end

%% ── 打包输出 ─────────────────────────────────────────────────────────
system = struct();
system.K      = K;
system.M      = M;
system.nDOF   = nDOF;
system.nNodes = nNodes;
system.nDOF_per_node = nDOF_per_node;
system.theory = theory;

system.elemAudit = struct();
system.elemAudit.jacobianMin            = jacMin;
system.elemAudit.symmetryErrorMax       = symErrMax;
system.elemAudit.allPositiveSemidefinite = allPSD;

%% ── 诊断 ─────────────────────────────────────────────────────────────
K_sym_err = norm(K - K', 'fro') / max(norm(K, 'fro'), eps);
M_sym_err = norm(M - M', 'fro') / max(norm(M, 'fro'), eps);

system.audit = struct();
system.audit.K_symmetryError = K_sym_err;
system.audit.M_symmetryError = M_sym_err;
system.audit.nDOF_total = nDOF;
system.audit.nElem = nElem;

fprintf('  [assemble_plate_system] %s | %d elem, %d DOF | K_sym=%.2e, M_sym=%.2e\n', ...
    theory, nElem, nDOF, K_sym_err, M_sym_err);
end
