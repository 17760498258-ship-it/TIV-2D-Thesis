%% test_mindlin_modes_ssss.m — SSSS 方板 Mindlin 模态频率验证
%  M1: 参考解 ω_mn = π²√(D/(ρh))·[(m/Lx)²+(n/Ly)²] (Kirchhoff 薄板)
%  前四阶频率误差 < 2% (a/h 足够大时)

function results = test_mindlin_modes_ssss()
fprintf('\n══════════════════════════════════════════════\n');
fprintf('  test_mindlin_modes_ssss — Kirchhoff 理论参考\n');
fprintf('══════════════════════════════════════════════\n');

%% ── 参数: 方板, a/h=100 ─────────────────────────────────────────────
Lx = 1.0;  Ly = 1.0;  h = 0.01;
E = 70e9;  nu = 0.33;  rho = 2700;

D = E * h^3 / (12 * (1 - nu^2));

% 理论频率 (Kirchhoff 薄板 SSSS): ω_mn = π²√(D/(ρh))·(m²/Lx² + n²/Ly²)
freq_factor = pi^2 * sqrt(D / (rho * h));
f_theory = zeros(1, 4);
f_theory(1) = freq_factor * (1/Lx^2 + 1/Ly^2) / (2*pi);    % (1,1)
f_theory(2) = freq_factor * (4/Lx^2 + 1/Ly^2) / (2*pi);    % (2,1)
f_theory(3) = freq_factor * (1/Lx^2 + 4/Ly^2) / (2*pi);    % (1,2)
f_theory(4) = freq_factor * (4/Lx^2 + 4/Ly^2) / (2*pi);    % (2,2)

fprintf('  Reference frequencies (Kirchhoff): %.3f, %.3f, %.3f, %.3f Hz\n', ...
    f_theory(1), f_theory(2), f_theory(3), f_theory(4));

%% ── FEM 模态计算 ─────────────────────────────────────────────────────
nx = 24;  ny = 24;
m = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);
material = struct('E', E, 'nu', nu, 'rho', rho, 'h', h);
sys = assemble_plate_system(m, material, 'MINDLIN');

% SSSS BC
bc = apply_plate_bc_ssss(m.nodeCoords, Lx, Ly, 5);
Kff = sys.K(bc.freeDOF, bc.freeDOF);
Mff = sys.M(bc.freeDOF, bc.freeDOF);

% 特征值求解
nModes = 6;
[V, D] = eigs(Kff, Mff, nModes, 'smallestabs');
[omega2, idx] = sort(diag(D));
omega2 = omega2(omega2 > 0);
f_fem = sqrt(omega2(1:min(4,length(omega2)))) / (2*pi);

%% ── 比较 ─────────────────────────────────────────────────────────────
fprintf('\n  Mode | f_theory (Hz) | f_FEM (Hz)   | Error\n');
fprintf('  -----|---------------|--------------|-------\n');

errors = zeros(1, 4);
for i = 1:min(4, length(f_fem))
    errors(i) = abs(f_fem(i) - f_theory(i)) / f_theory(i) * 100;
    fprintf('   %2d   | %13.3f | %12.3f | %.3f%%\n', ...
        i, f_theory(i), f_fem(i), errors(i));
end

%% ── 判定 ─────────────────────────────────────────────────────────────
max_error = max(errors(1:min(4,length(f_fem))));
results = struct();
results.f_theory = f_theory;
results.f_fem = f_fem;
results.errors = errors;

if max_error < 2.0
    fprintf('\n  ✅ PASS: 最大频率误差 %.3f%% < 2%%\n', max_error);
    results.passed = true;
else
    fprintf('\n  ❌ FAIL: 最大频率误差 %.3f%% ≥ 2%%\n', max_error);
    results.passed = false;
end
end

%% ══════════════════════════════════════════════════════════════════════
function bc = apply_plate_bc_ssss(nodeCoords, Lx, Ly, nDOF_per_node)
tol = max(Lx, Ly) * 1e-6;
nNodes = size(nodeCoords, 1);
fixedDOF = [];
for i = 1:nNodes
    x = nodeCoords(i, 1); y = nodeCoords(i, 2);
    base = nDOF_per_node * (i - 1);
    if x < tol
        fixedDOF = [fixedDOF, base+1, base+2, base+3, base+5]; % u,v,w,θy
    end
    if x > Lx - tol
        fixedDOF = [fixedDOF, base+2, base+3, base+5]; % v,w,θy
    end
    if y < tol && x >= tol
        fixedDOF = [fixedDOF, base+1, base+3, base+4]; % u,w,θx
    end
    if y > Ly - tol && x >= tol
        fixedDOF = [fixedDOF, base+1, base+3, base+4]; % u,w,θx
    end
end
nid_c = find(nodeCoords(:,1) < tol & nodeCoords(:,2) < tol, 1);
if ~isempty(nid_c)
    fixedDOF = [fixedDOF, 5*(nid_c-1)+4]; % θx at (0,0)
end
bc = struct();
bc.fixedDOF = unique(fixedDOF);
bc.freeDOF  = setdiff(1:nDOF_per_node*nNodes, bc.fixedDOF);
end
