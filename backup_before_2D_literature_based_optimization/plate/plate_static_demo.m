%% plate_static_demo.m — 二维板结构静态/动态演示
%  采用梁网格法 (grillage) 对板进行建模
%  每根梁宽度 = 单元间距, 惯性矩 I = b·t³/12
%  验证: Timoshenko 解析解对比
%
%  梁网格法:
%    x 方向梁: 弯曲在 x-z 平面
%    y 方向梁: 弯曲在 y-z 平面
%    交叉节点共享 z 向位移和两个转角
%
%  参考文献:
%    Timoshenko & Woinowsky-Krieger, Theory of Plates and Shells, 1959
%    Hrennikoff A. Solution of problems of elasticity by the framework method. 1941

clear; clc; close all;

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
addpath(fullfile(scriptDir, '..'));  % matlab_code
addpath(scriptDir);                   % plate/

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   二维板梁网格法 — 均布载荷悬臂板静态/动态演示       ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% ── 1. 板参数 ────────────────────────────────────────────────────────
Lx = 1.0;      % m, 板长 (x方向, 悬臂方向)
Ly = 1.0;      % m, 板宽 (y方向)
t  = 0.002;    % m, 板厚
E  = 70e9;     % Pa, 铝
rho = 2700;    % kg/m³
nu = 0.33;

D_plate = E * t^3 / (12 * (1 - nu^2));
q0 = 1.0;      % Pa

fprintf('板参数: %.2f x %.2f m, t=%.3f mm, 铝 (E=%.0f GPa)\n', Lx, Ly, t*1000, E/1e9);
fprintf('弯曲刚度 D = %.4f N·m\n\n', D_plate);

%% ── 2. Timoshenko 解析解 ───────────────────────────────────────────
alpha_corner = 0.1316;
alpha_mid    = 0.1304;
w_analytical_corner = alpha_corner * q0 * Lx^4 / D_plate;
w_analytical_mid    = alpha_mid    * q0 * Lx^4 / D_plate;

fprintf('Timoshenko 解析解:\n');
fprintf('  自由角点: %.4f mm\n', w_analytical_corner*1000);
fprintf('  自由边中点: %.4f mm\n\n', w_analytical_mid*1000);

%% ── 3. 梁网格法 FEM ──────────────────────────────────────────────────
fprintf('梁网格 FEM 收敛性分析:\n');
fprintf('%-6s %-14s %-14s %-8s\n', 'grid', 'w_corner(mm)', 'w_mid(mm)', 'err%%');
fprintf('%s\n', repmat('-', 1, 48));

grid_sizes = [3, 5, 8, 10, 15, 20];
results = struct();

for ig = 1:length(grid_sizes)
    ng = grid_sizes(ig);
    [w_corner, w_mid, nodeCoords, w_all] = solve_grillage_plate(Lx, Ly, t, E, nu, rho, q0, ng, ng);

    err = abs(w_corner - w_analytical_corner) / w_analytical_corner * 100;
    fprintf('%-6d %-14.4f %-14.4f %-8.2f\n', ng, w_corner*1000, w_mid*1000, err);

    results(ig).ng = ng;
    results(ig).w_corner = w_corner;
    results(ig).w_mid = w_mid;
    results(ig).err = err;
    results(ig).nodeCoords = nodeCoords;
    results(ig).w_all = w_all;
end

%% ── 4. 最密网格结果 ──────────────────────────────────────────────────
r = results(end);
ng = r.ng;
fprintf('\n── 最密网格 (%dx%d) 详细结果 ──\n', ng, ng);
fprintf('  自由角点挠度: %.4f mm  (解析: %.4f mm, 误差: %.2f%%)\n', ...
    r.w_corner*1000, w_analytical_corner*1000, r.err);
fprintf('  节点数: %d, DOF: %d\n\n', size(r.nodeCoords,1), 3*size(r.nodeCoords,1));

%% ── 5. 可视化 ─────────────────────────────────────────────────────────
nc = r.nodeCoords;
w_plot = r.w_all;

% 重构网格
npx = ng + 1;
npy = ng + 1;
X = reshape(nc(:,1), npx, npy)';
Y = reshape(nc(:,2), npx, npy)';
W = reshape(w_plot, npx, npy)' * 1000;

figure('Position', [50, 50, 1400, 500], 'Color', 'w');

subplot(1, 2, 1);
surf(X, Y, W, 'FaceColor', 'interp', 'EdgeColor', [0.3 0.3 0.3], 'EdgeAlpha', 0.3);
colormap(jet(256));
cb = colorbar; cb.Label.String = 'Deflection (mm)';
cb.Label.FontSize = 12; cb.Label.FontName = 'Times New Roman';
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
zlabel('Deflection w (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Grillage Plate: q_0=%.0f Pa, %dx%d grid', q0, ng, ng), ...
    'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
view(135, 25);
set(gca, 'FontSize', 12, 'FontName', 'Times New Roman');
hold on;
plot3(Lx, Ly, w_analytical_corner*1000, 'ro', 'MarkerSize', 12, ...
    'MarkerFaceColor', 'r');
text(Lx, Ly, w_analytical_corner*1000+0.2, ...
    sprintf('Analytical\n%.2f mm', w_analytical_corner*1000), ...
    'FontSize', 10, 'FontName', 'Times New Roman', 'Color', 'r');

subplot(1, 2, 2);
ng_vals = [results.ng];
err_vals = [results.err];
loglog(ng_vals, err_vals, 'b-o', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
xlabel('Grid density (n_x = n_y)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Error (%)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Grillage Convergence', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
grid on;
set(gca, 'FontSize', 12, 'FontName', 'Times New Roman');
hold on;
% 理论收敛率: O(1/n²) for grillage
ref = err_vals(1) * (ng_vals(1)./ng_vals).^2;
loglog(ng_vals, ref, 'r--', 'LineWidth', 1.5);
legend('FEM (grillage)', 'O(1/n^2)', 'Location', 'northeast', ...
    'FontSize', 11, 'FontName', 'Times New Roman');

%% ── 6. 固有频率 (特征值) ──────────────────────────────────────────────
fprintf('── 板固有频率 ──\n');
[K, M, nc_freq, dofMap] = assemble_grillage_K_M(Lx, Ly, t, E, nu, rho, ng, ng);
nNodes = (ng+1)^2;

% 固定 y=0 边的所有 DOF
fixedDOF = [];
tol = 1e-8;
for i = 1:nNodes
    if nc_freq(i,2) < tol
        fixedDOF = [fixedDOF, 3*(i-1)+1, 3*(i-1)+2, 3*(i-1)+3];
    end
end
freeDOF = setdiff(1:3*nNodes, fixedDOF);

Kff = K(freeDOF, freeDOF);
Mff = M(freeDOF, freeDOF);
[~, D_eig] = eigs(Kff, Mff, 4, 'smallestabs');
omega2 = sort(diag(D_eig));
omega2 = omega2(omega2 > 0);
f_modes = sqrt(omega2)/(2*pi);

% 解析: ω₁ = 3.472·√(D/ρt)/a²
f1_anal = 3.472 * sqrt(D_plate/(rho*t)) / (2*pi*Lx^2);
fprintf('  解析 (Leissa 1973): f₁ = %.4f Hz\n', f1_anal);
for i = 1:min(4, length(f_modes))
    fprintf('  f%d = %.4f Hz  (%.1f%% of analytical)\n', i, f_modes(i), ...
        f_modes(i)/f1_anal*100);
end

%% ── 保存 ──────────────────────────────────────────────────────────────
outputDir = fullfile(scriptDir, '..', '..', 'validation_output');
if ~exist(outputDir, 'dir'), mkdir(outputDir); end

pngPath = fullfile(outputDir, 'plate_grillage_demo.png');
tifPath = fullfile(outputDir, 'plate_grillage_demo.tif');
exportgraphics(gcf, pngPath, 'Resolution', 300);
exportgraphics(gcf, tifPath, 'Resolution', 600);
fprintf('\n图表已保存:\n  PNG: %s\n  TIF: %s\n', pngPath, tifPath);

fprintf('\n╔══════════════════════════════════════════════════════════╗\n');
fprintf('║  ✓ 二维板梁网格演示完成                                ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n');

%% ========================================================================
%% 梁网格板求解器
%% ========================================================================

function [w_corner, w_mid, nodeCoords, w_all] = solve_grillage_plate(Lx, Ly, t, E, nu, rho, q0, nx, ny)
% 用梁网格法求解板挠度
% nx, ny: x/y 方向单元数

dx = Lx / nx;
dy = Ly / ny;

nNodesX = nx + 1;
nNodesY = ny + 1;
nNodes = nNodesX * nNodesY;

% 节点坐标
nodeCoords = zeros(nNodes, 2);
for iy = 1:nNodesY
    for ix = 1:nNodesX
        nid = (iy-1)*nNodesX + ix;
        nodeCoords(nid, :) = [(ix-1)*dx, (iy-1)*dy];
    end
end

% 3 DOF/节点: z, θx, θy
nDOF = 3 * nNodes;

% 每根梁的截面属性
I_plate_per_width = t^3 / 12;  % 单位宽度的惯性矩
G = E / (2 * (1 + nu));

K = sparse(nDOF, nDOF);
M = sparse(nDOF, nDOF);

% x 方向梁 (沿 x 轴, 弯曲在 x-z 平面)
for iy = 1:nNodesY
    for ix = 1:nx
        n1 = (iy-1)*nNodesX + ix;
        n2 = n1 + 1;

        Ix = dy * I_plate_per_width;  % b = dy
        A_beam = dy * t;

        [Ke, Me] = beam_element_2D(dx, Ix, A_beam, E, G, rho, 'xz');

        dof1 = [3*(n1-1)+1, 3*(n1-1)+2, 3*(n1-1)+3];  % z, θx, θy
        dof2 = [3*(n2-1)+1, 3*(n2-1)+2, 3*(n2-1)+3];
        eldof = [dof1, dof2];

        K(eldof, eldof) = K(eldof, eldof) + Ke;
        M(eldof, eldof) = M(eldof, eldof) + Me;
    end
end

% y 方向梁 (沿 y 轴, 弯曲在 y-z 平面)
for ix = 1:nNodesX
    for iy = 1:ny
        n1 = (iy-1)*nNodesX + ix;
        n2 = n1 + nNodesX;

        Iy = dx * I_plate_per_width;
        A_beam = dx * t;

        [Ke, Me] = beam_element_2D(dy, Iy, A_beam, E, G, rho, 'yz');

        dof1 = [3*(n1-1)+1, 3*(n1-1)+2, 3*(n1-1)+3];
        dof2 = [3*(n2-1)+1, 3*(n2-1)+2, 3*(n2-1)+3];
        eldof = [dof1, dof2];

        K(eldof, eldof) = K(eldof, eldof) + Ke;
        M(eldof, eldof) = M(eldof, eldof) + Me;
    end
end

% 边界条件: y=0 (根部) 固定
fixedDOF = [];
for i = 1:nNodes
    if abs(nodeCoords(i,2)) < 1e-8
        fixedDOF = [fixedDOF, 3*(i-1)+1, 3*(i-1)+2, 3*(i-1)+3];
    end
end
freeDOF = setdiff(1:nDOF, fixedDOF);

% 载荷: 均布压力分配到节点
F = zeros(nDOF, 1);
for i = 1:nNodes
    if abs(nodeCoords(i,2)) > 1e-8  % 非固定节点
        % 每个节点承担 dx·dy 面积上的压力
        F(3*(i-1)+1) = q0 * dx * dy;
    end
end

% 求解
u = zeros(nDOF, 1);
u(freeDOF) = K(freeDOF, freeDOF) \ F(freeDOF);

% 提取结果
w_all = u(1:3:end);

% 角点 (x=Lx, y=Ly)
corner_id = find(abs(nodeCoords(:,1)-Lx) < 1e-6 & abs(nodeCoords(:,2)-Ly) < 1e-6, 1);
w_corner = w_all(corner_id);

% 自由边中点 (x=Lx, y=Ly/2)
[~, mid_id] = min(abs(nodeCoords(:,1)-Lx) + abs(nodeCoords(:,2)-Ly/2));
w_mid = w_all(mid_id);
end

%% ========================================================================
%% 2D 梁单元 (弯曲在一个平面)
%% ========================================================================

function [Ke, Me] = beam_element_2D(L, I, A, E, G, rho, plane)
% 2D 梁单元 (Euler-Bernoulli, 无轴向/扭转)
% DOF: [w1, θ1, w2, θ2] (4 DOF)
% plane = 'xz' 或 'yz'

% 完整 4×4 刚度矩阵 (弯曲)
Ke_full = (E*I/L^3) * [12,   6*L,  -12,   6*L;
                        6*L,  4*L^2, -6*L,  2*L^2;
                       -12,  -6*L,   12,  -6*L;
                        6*L,  2*L^2, -6*L,  4*L^2];

% 完整 4×4 一致质量矩阵
Me_full = (rho*A*L/420) * [156,   22*L,   54,   -13*L;
                            22*L,  4*L^2,  13*L, -3*L^2;
                            54,    13*L,   156,  -22*L;
                           -13*L, -3*L^2, -22*L,  4*L^2];

% 映射到 3 DOF/节点: [z, θx, θy]
% xz 平面弯曲: w=z, θ=θy (绕 y 轴)
% yz 平面弯曲: w=z, θ=θx (绕 x 轴)

Ke = zeros(6, 6);
Me = zeros(6, 6);

idx_4dof = [1, 2, 3, 4];  % 4-DOF 索引

switch plane
    case 'xz'
        % 映射: DOF[z, θy] → local[1,2] and [3,4]
        idx_6dof = [1, 3, 4, 6];  % z1, θy1, z2, θy2
    case 'yz'
        % 映射: DOF[z, θx] → local[1,2] and [3,4]
        idx_6dof = [1, 2, 4, 5];  % z1, θx1, z2, θx2
end

for i = 1:4
    for j = 1:4
        Ke(idx_6dof(i), idx_6dof(j)) = Ke_full(i, j);
        Me(idx_6dof(i), idx_6dof(j)) = Me_full(i, j);
    end
end
end

%% ========================================================================
%% 梁网格 K, M 组装 (用于特征值)
%% ========================================================================

function [K, M, nodeCoords, dofMap] = assemble_grillage_K_M(Lx, Ly, t, E, nu, rho, nx, ny)
dx = Lx / nx; dy = Ly / ny;
nNodesX = nx + 1; nNodesY = ny + 1;
nNodes = nNodesX * nNodesY;
nDOF = 3 * nNodes;

nodeCoords = zeros(nNodes, 2);
for iy = 1:nNodesY
    for ix = 1:nNodesX
        nid = (iy-1)*nNodesX + ix;
        nodeCoords(nid, :) = [(ix-1)*dx, (iy-1)*dy];
    end
end

dofMap = zeros(nNodes, 3);
for i = 1:nNodes
    dofMap(i,:) = [3*(i-1)+1, 3*(i-1)+2, 3*(i-1)+3];
end

I_pw = t^3 / 12;
G = E / (2*(1+nu));

K = sparse(nDOF, nDOF);
M = sparse(nDOF, nDOF);

for iy = 1:nNodesY
    for ix = 1:nx
        n1 = (iy-1)*nNodesX + ix; n2 = n1 + 1;
        [Ke, Me] = beam_element_2D(dx, dy*I_pw, dy*t, E, G, rho, 'xz');
        d1 = dofMap(n1,:); d2 = dofMap(n2,:); ed = [d1, d2];
        K(ed,ed) = K(ed,ed) + Ke; M(ed,ed) = M(ed,ed) + Me;
    end
end
for ix = 1:nNodesX
    for iy = 1:ny
        n1 = (iy-1)*nNodesX + ix; n2 = n1 + nNodesX;
        [Ke, Me] = beam_element_2D(dy, dx*I_pw, dx*t, E, G, rho, 'yz');
        d1 = dofMap(n1,:); d2 = dofMap(n2,:); ed = [d1, d2];
        K(ed,ed) = K(ed,ed) + Ke; M(ed,ed) = M(ed,ed) + Me;
    end
end
end
