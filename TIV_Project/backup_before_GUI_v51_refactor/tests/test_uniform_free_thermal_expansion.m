%% test_uniform_free_thermal_expansion.m — 均匀升温自由膨胀 (M3)
%  验证: 均匀升温→纯面内膨胀, 无虚假横向挠度

function results = test_uniform_free_thermal_expansion()
fprintf('\n══════════════════════════════════════════════\n');
fprintf('  test_uniform_free_thermal_expansion\n');
fprintf('══════════════════════════════════════════════\n');

Lx=1; Ly=1; h=0.01; nx=8; ny=8;
E=70e9; nu=0.33; rho=2700; alpha=23.6e-6;

mesh = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);
material = struct('E',E,'nu',nu,'rho',rho,'h',h);
sys = assemble_plate_system(mesh, material, 'MINDLIN');

% 悬臂板 (x=0 边固定), 允许其余方向自由膨胀
bc = define_plate_boundary(mesh.nodeCoords, Lx, Ly, 'cantilever', 5);
freeDOF = bc.freeDOF;

dT = 100;  % 均匀升温 100K
T_top = ones(mesh.nNodes, 1) * (293 + dT);
T_bot = ones(mesh.nNodes, 1) * (293 + dT);

% 组装热载荷
F_T = assemble_thermal_load_global(mesh, ...
    struct('geom',struct('h',h),'matl',struct('E',E,'nu',nu,'alpha',alpha)), ...
    T_top, T_bot, 1);

% 求解热弹性静力响应
Kff = sys.K(freeDOF, freeDOF);
Uf  = stable_linear_solve(Kff, F_T(freeDOF));
U = zeros(sys.nDOF, 1);
U(freeDOF) = Uf;

% 提取横向挠度
w_nodes = U(3:5:end);
max_abs_w = max(abs(w_nodes));

% 特征热膨胀位移: α·ΔT·Lx
char_expansion = alpha * dT * Lx;
fprintf('  Characteristic thermal expansion: %.4e m\n', char_expansion);
fprintf('  Max spurious transverse deflection: %.4e m\n', max_abs_w);

ratio = max_abs_w / max(char_expansion, eps);

results = struct();
results.max_w = max_abs_w;
results.char_expansion = char_expansion;
results.ratio = ratio;

if ratio < 1e-6
    fprintf('\n  ✅ PASS: ratio=%.2e < 1e-6 (no spurious bending)\n', ratio);
    results.passed = true;
else
    fprintf('\n  ❌ FAIL: ratio=%.2e ≥ 1e-6\n', ratio);
    results.passed = false;
end
end
