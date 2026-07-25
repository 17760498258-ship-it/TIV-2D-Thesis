%% test_mindlin_static_ssss.m — SSSS 方板 Mindlin 静力验证 (Navier 级数参考)
%  M1: 验证中心挠度误差 < 2%

function results = test_mindlin_static_ssss()
fprintf('\n══════════════════════════════════════════════\n');
fprintf('  test_mindlin_static_ssss — Navier 级数参考\n');
fprintf('══════════════════════════════════════════════\n');

%% ── 参数: 方板, 均布载荷 ────────────────────────────────────────────
Lx = 1.0;  Ly = 1.0;  h = 0.01;  % a/h = 100 (薄板)
E = 70e9;  nu = 0.33;  rho = 2700;
q0 = 1000;  % 均布载荷 (Pa, N/m² = 压力向下)

%% ── Navier 级数参考解 (Kirchhoff 薄板) ───────────────────────────────
%  w(x,y) = (16*q0/π⁶*D) * Σ_m Σ_n sin(mπx/Lx)sin(nπy/Ly) / [mn((m/Lx)²+(n/Ly)²)²]
%  中心挠度: w_max = α * q0*Lx⁴/D, α ≈ 0.00406235 (SSSS 方板)
D_plate = E * h^3 / (12 * (1 - nu^2));
w_center_navier = 0.00406235 * q0 * Lx^4 / D_plate;
fprintf('  Navier reference w_center = %.6f mm\n', w_center_navier * 1000);

%% ── 网格收敛研究 ─────────────────────────────────────────────────────
mesh_sizes = [4, 8, 12, 16, 24];
n_cases = length(mesh_sizes);
w_fem = zeros(1, n_cases);
dofs = zeros(1, n_cases);
errors = zeros(1, n_cases);

for im = 1:n_cases
    nx = mesh_sizes(im);  ny = nx;

    % 生成网格
    m = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);
    material = struct('E', E, 'nu', nu, 'rho', rho, 'h', h);
    sys = assemble_plate_system(m, material, 'MINDLIN');

    % SSSS 边界条件
    bc = apply_plate_bc_ssss(m.nodeCoords, Lx, Ly, sys.nDOF_per_node);
    freeDOF = bc.freeDOF;
    fixedDOF = bc.fixedDOF;

    % 施加均布载荷到 w 自由度
    F = zeros(sys.nDOF, 1);
    for i = 1:m.nNodes
        dof_w = 5 * (i - 1) + 3;
        F(dof_w) = -q0 * m.dx * m.dy;  % 一致节点力 (简化: 集总)
    end

    % 求解
    Kff = sys.K(freeDOF, freeDOF);
    Ff  = F(freeDOF);
    Uf  = stable_linear_solve(Kff, Ff);

    % 提取中心点 w
    nid_center = round((ny/2) * (nx + 1) + nx/2 + 1);
    dof_w_center = 5 * (nid_center - 1) + 3;
    idx_free = find(freeDOF == dof_w_center);
    if ~isempty(idx_free)
        w_fem(im) = abs(Uf(idx_free));  % m
    else
        w_fem(im) = NaN;
    end

    dofs(im) = length(freeDOF);
    errors(im) = abs(w_fem(im) - w_center_navier) / w_center_navier * 100;

    fprintf('  %2d×%2d: w=%.6f mm, DOF=%d, err=%.3f%%\n', ...
        nx, ny, w_fem(im)*1000, dofs(im), errors(im));
end

%% ── 最终结果 ─────────────────────────────────────────────────────────
results = struct();
results.mesh_sizes = mesh_sizes;
results.w_fem = w_fem;
results.w_navier = w_center_navier;
results.errors = errors;
results.dofs = dofs;

final_error = errors(end);
if final_error < 2.0
    fprintf('\n  ✅ PASS: 最终误差 %.3f%% < 2%% (24×24 网格)\n', final_error);
    results.passed = true;
else
    fprintf('\n  ❌ FAIL: 最终误差 %.3f%% ≥ 2%%\n', final_error);
    results.passed = false;
end
end

%% ══════════════════════════════════════════════════════════════════════
function bc = apply_plate_bc_ssss(nodeCoords, Lx, Ly, nDOF_per_node)
% Hard simply-supported convention (Mindlin 5-DOF plate):
%   x=0:    u=0, v=0, w=0, θy=0  (法向+切向全约束 — 消除面内刚体模态)
%   x=Lx:   v=0, w=0, θy=0       (法向约束)
%   y=0:    u=0, w=0, θx=0       (法向约束)
%   y=Ly:   u=0, w=0, θx=0       (法向约束)
%   面内刚体模态消除: x=0 边全约束 u=v=0 (x方向边约束y向位移, y方向边约束x向位移)
tol = max(Lx, Ly) * 1e-6;
nNodes = size(nodeCoords, 1);
fixedDOF = [];

for i = 1:nNodes
    x = nodeCoords(i, 1); y = nodeCoords(i, 2);
    base = nDOF_per_node * (i - 1);

    if x < tol
        % x=0 边: u=0, v=0, w=0, θy=0 (全约束面内+横向+法向转动)
        fixedDOF = [fixedDOF, base+1, base+2, base+3, base+5]; % u,v,w,θy
    end
    if x > Lx - tol
        % x=Lx 边: v=0, w=0, θy=0
        fixedDOF = [fixedDOF, base+2, base+3, base+5]; % v,w,θy
    end
    if y < tol && x >= tol
        % y=0 边 (不含 x=0 角点, 已全约束): u=0, w=0, θx=0
        fixedDOF = [fixedDOF, base+1, base+3, base+4]; % u,w,θx
    end
    if y > Ly - tol && x >= tol
        % y=Ly 边: u=0, w=0, θx=0
        fixedDOF = [fixedDOF, base+1, base+3, base+4]; % u,w,θx
    end
end

% 角点 (x=0,y=0): 补充 θx=0 (y=0 边的法向转动约束)
nid_corner = find(nodeCoords(:,1) < tol & nodeCoords(:,2) < tol, 1);
if ~isempty(nid_corner)
    base_c = nDOF_per_node * (nid_corner - 1);
    fixedDOF = [fixedDOF, base_c+4]; % θx at (0,0)
end

bc = struct();
bc.fixedDOF = unique(fixedDOF);
bc.freeDOF  = setdiff(1:nDOF_per_node*nNodes, bc.fixedDOF);
bc.type = 'SSSS_HARD_MINDLIN';
bc.constrainedDOF_desc = 'x=0: u,v,w,θy; x=Lx: v,w,θy; y=0,Ly: u,w,θx (in-plane: x=0 fixed)';
end
