%% generate_all_improved_figures.m — 改进后二维代码结果图生成
%  基于 plate_solver_2D_improved v2.0 生成全部8张标准结果图
%  文献依据: Boley(1956), Pandey(2017), Hamza-Cherif(2012), Bicer(2022)

clear; clc;
addpath(genpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src')));
addpath(genpath(fullfile(fileparts(mfilename('fullpath')), '..', 'matlab_code')));
addpath(fileparts(mfilename('fullpath')));  % 当前目录 (含 improved solver)

outDir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(outDir, 'dir'), mkdir(outDir); end

diary(fullfile(fileparts(mfilename('fullpath')), 'run_log_improved.txt'));
fprintf('=== 改进后二维代码结果生成日志 ===\n');
fprintf('日期: %s\n\n', datestr(now));

%% ═══════════════════════════════════════════════════════════════════
%%  测试案例 1: 类聚合物厚板 (可产生可观的热梯度和动态响应)
%%  参考 Hamza-Cherif (2012): 40m 太阳电池板的热致变形
%%  用低导热材料 + 较厚板模拟可观的热弯矩
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n=== Case 1: 类聚合物厚板 (显著热效应) ===\n');

pp1 = plate_params(...
    'Lx', 1.0, 'Ly', 0.6, 'h', 0.006, ...          % 几何: 1m×0.6m×6mm
    'nx', 14, 'ny', 8, 'BC', 'cantilever', ...       % 网格+BC
    'E', 3e9, 'rho', 1400, 'nu', 0.35, ...           % 类聚合物力学属性
    'alpha', 50e-6, 'k', 1.2, 'c', 1100, ...         % 热属性 (低导热)
    'epsilon', 0.85, 'zeta', 0.03, ...                % 高发射率, 中等阻尼
    'T0', 293, 'I_max', 1400, 'heat_mode', 'step', ...
    'dt', 0.05, 't_end', 30);

t_vec1 = 0:pp1.solver.dt:pp1.solver.t_end;
[I_sun1, sun_info1] = plate_heat_flux(t_vec1, pp1, 60);
result1 = plate_solver_2D_improved(pp1, I_sun1, t_vec1);

%% ═══════════════════════════════════════════════════════════════════
%%  测试案例 2: 铝合金薄板 (实际航天材料)
%%  参考 Pandey (2017): Al₂O₃/SUS304 FGM 板的热致振动
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n=== Case 2: 铝合金薄板 (实际航天应用) ===\n');

pp2 = plate_params(...
    'Lx', 0.5, 'Ly', 0.3, 'h', 0.003, ...            % 几何: 0.5m×0.3m×3mm
    'nx', 10, 'ny', 6, 'BC', 'cantilever', ...        % 网格+BC
    'E', 70e9, 'rho', 2700, 'nu', 0.33, ...           % Al 7075
    'alpha', 23.6e-6, 'k', 150, 'c', 900, ...         % 中等导热 (复合材料面板)
    'epsilon', 0.15, 'zeta', 0.02, ...                % 低发射率 (抛光面)
    'T0', 293, 'I_max', 1400, 'heat_mode', 'step', ...
    'dt', 0.02, 't_end', 15);

t_vec2 = 0:pp2.solver.dt:pp2.solver.t_end;
[I_sun2, sun_info2] = plate_heat_flux(t_vec2, pp2, 60);
result2 = plate_solver_2D_improved(pp2, I_sun2, t_vec2);

%% ═══════════════════════════════════════════════════════════════════
%%  测试案例 3: 斜坡热流 (模拟半影区渐变)
%%  参考 Bicer et al. (2022): 斜坡热流下的TIV
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n=== Case 3: 斜坡热流 (半影区模拟) ===\n');

pp3 = plate_params(...
    'Lx', 0.5, 'Ly', 0.3, 'h', 0.004, ...            % 几何: 0.5m×0.3m×4mm
    'nx', 10, 'ny', 6, 'BC', 'cantilever', ...        % 网格+BC
    'E', 10e9, 'rho', 1800, 'nu', 0.33, ...           % 类GFRP
    'alpha', 30e-6, 'k', 0.8, 'c', 1000, ...          % 低导热
    'epsilon', 0.7, 'zeta', 0.04, ...                 % 中等发射率
    'T0', 293, 'I_max', 1400, 'heat_mode', 'ramp (linear)', ...
    'dt', 0.05, 't_end', 30);

pp3.thermal.tau_r = 10;  % 斜坡上升时间10s (模拟半影)
t_vec3 = 0:pp3.solver.dt:pp3.solver.t_end;
[I_sun3, sun_info3] = plate_heat_flux(t_vec3, pp3, 60);
result3 = plate_solver_2D_improved(pp3, I_sun3, t_vec3);

%% ═══════════════════════════════════════════════════════════════════
%%  使用 Case 1 (效果最显著的案例) 生成全部结果图
%% ═══════════════════════════════════════════════════════════════════
R = result1;  % 使用类聚合物厚板结果
g = R.pp.geom;
nX = g.nx + 1;  nY = g.ny + 1;
X2 = R.X_mat;   Y2 = R.Y_mat;

% 观测节点
ixC = round(g.nx/2)+1; iyC = round(g.ny/2)+1; nidC = (iyC-1)*(g.nx+1)+ixC;
ixK = g.nx+1; iyK = g.ny+1; nidK = (iyK-1)*(g.nx+1)+ixK;
ixM = g.nx+1; iyM = round(g.ny/2)+1; nidM = (iyM-1)*(g.nx+1)+ixM;

fprintf('\n\n════════════════════════════════════════\n');
fprintf('  生成全部结果图 (使用 Case 1 数据)\n');
fprintf('════════════════════════════════════════\n');

%% ── Fig 1: 二维板结构网格图 ────────────────────────────────────────
fprintf('Fig 1: 二维板结构网格图...\n');
fig1 = figure('Visible', 'off', 'Position', [50 50 900 600], 'Color', 'w');

% 绘制网格
hold on;
elemConn = R.pp.mesh.elemConn;
nodeCoords = R.pp.mesh.nodeCoords;
nElem = size(elemConn, 1);
for ie = 1:nElem
    nodes = elemConn(ie, :);
    xy = nodeCoords(nodes, :);
    patch(xy(:,1), xy(:,2), 'w', 'FaceColor', [0.85 0.92 1], ...
        'EdgeColor', [0.2 0.2 0.6], 'LineWidth', 0.8);
end
% 标记固定端
bc_nodes = find(nodeCoords(:,2) < 1e-6);
plot(nodeCoords(bc_nodes,1), nodeCoords(bc_nodes,2), 'rs', ...
    'MarkerSize', 8, 'MarkerFaceColor', 'r');
% 标记观测点
plot(nodeCoords(nidC,1), nodeCoords(nidC,2), 'go', 'MarkerSize', 10, 'MarkerFaceColor', 'g');
plot(nodeCoords(nidK,1), nodeCoords(nidK,2), 'mo', 'MarkerSize', 10, 'MarkerFaceColor', 'm');
plot(nodeCoords(nidM,1), nodeCoords(nidM,2), 'co', 'MarkerSize', 10, 'MarkerFaceColor', 'c');

text(nodeCoords(nidC,1)+0.02, nodeCoords(nidC,2)+0.02, 'Center', 'FontSize', 11);
text(nodeCoords(nidK,1)+0.02, nodeCoords(nidK,2)+0.02, 'Corner', 'FontSize', 11);
text(nodeCoords(nidM,1)+0.02, nodeCoords(nidM,2)+0.02, 'MidEdge', 'FontSize', 11);

hold off;
axis equal;  grid on;
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('2D Plate Mesh: %.2f×%.2f m, h=%.1f mm, %d×%d Elements\nBC: %s, DOF=%d', ...
    g.Lx, g.Ly, g.h*1000, g.nx, g.ny, R.pp.bc.type, g.nDOF), ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend({'Elements', 'Fixed Edge (y=0)', 'Center', 'Corner', 'MidEdge'}, ...
    'Location', 'northeast', 'FontSize', 10);
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig1, fullfile(outDir, 'Fig01_2D_Mesh.png'), 'Resolution', 600);
close(fig1);

%% ── Fig 2: 热流输入随时间变化曲线 ──────────────────────────────────
fprintf('Fig 2: 热流输入时间历程...\n');
fig2 = figure('Visible', 'off', 'Position', [50 50 1000 400], 'Color', 'w');

subplot(1,2,1);
plot(R.t, R.I_sun, 'r-', 'LineWidth', 2);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Effective Heat Flux (W/m^2)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Solar Heat Flux Input (Step)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

subplot(1,2,2);
yyaxis left;
plot(R.t, R.I_sun, 'r-', 'LineWidth', 1.5);
ylabel('Heat Flux (W/m^2)', 'FontSize', 13);
yyaxis right;
plot(R.t, max(R.T_diff, [], 1), 'b-', 'LineWidth', 1.5);
ylabel('Max ΔT_{through} (K)', 'FontSize', 13);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Heat Flux vs Through-Thickness ΔT', 'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend({'I_{eff}', 'ΔT_{max}'}, 'Location', 'best', 'FontSize', 11);
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

exportgraphics(fig2, fullfile(outDir, 'Fig02_Heat_Flux_Time_History.png'), 'Resolution', 600);
close(fig2);

%% ── Fig 3: 温度场云图 (末端时刻) ────────────────────────────────────
fprintf('Fig 3: 二维温度场云图...\n');
fig3 = figure('Visible', 'off', 'Position', [50 50 1200 450], 'Color', 'w');

subplot(1,2,1);
surf(X2, Y2, reshape(R.T_field(:,end), nX, nY)', ...
    'FaceColor', 'interp', 'EdgeColor', 'none');
colormap(gca, 'hot');
cb1 = colorbar;  cb1.Label.String = 'T_{avg} (K)';  cb1.Label.FontSize = 14;
view(135, 25);
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
zlabel('T (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Average Temperature T(x,y) at t=%.0f s', R.t(end)), ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman');

subplot(1,2,2);
surf(X2, Y2, reshape(R.T_diff(:,end), nX, nY)', ...
    'FaceColor', 'interp', 'EdgeColor', 'none');
colormap(gca, 'jet');
cb2 = colorbar;  cb2.Label.String = 'ΔT_{through} (K)';  cb2.Label.FontSize = 14;
view(135, 25);
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
zlabel('ΔT (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Through-Thickness ΔT at t=%.0f s', R.t(end)), ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman');

exportgraphics(fig3, fullfile(outDir, 'Fig03_Temperature_Field.png'), 'Resolution', 600);
close(fig3);

%% ── Fig 4: 关键点温度随时间变化曲线 ─────────────────────────────────
fprintf('Fig 4: 关键点温度响应...\n');
fig4 = figure('Visible', 'off', 'Position', [50 50 1000 400], 'Color', 'w');

subplot(1,2,1);
hold on;
plot(R.t, R.T_field(nidC,:), 'b-', 'LineWidth', 2, 'DisplayName', 'Center');
plot(R.t, R.T_field(nidK,:), 'r--', 'LineWidth', 2, 'DisplayName', 'Corner');
plot(R.t, R.T_field(nidM,:), 'g-.', 'LineWidth', 1.5, 'DisplayName', 'MidEdge');
plot(R.t, max(R.T_field,[],1), 'k:', 'LineWidth', 1.5, 'DisplayName', 'Max');
hold off;
legend('Location', 'best', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Temperature (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Key Point Temperature History', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

subplot(1,2,2);
hold on;
plot(R.t, R.T_diff(nidC,:), 'b-', 'LineWidth', 2, 'DisplayName', 'Center ΔT');
plot(R.t, R.T_diff(nidK,:), 'r--', 'LineWidth', 2, 'DisplayName', 'Corner ΔT');
hold off;
legend('Location', 'best', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Through-Thickness ΔT (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Key Point Through-Thickness ΔT', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

exportgraphics(fig4, fullfile(outDir, 'Fig04_Key_Point_Temperature_Response.png'), 'Resolution', 600);
close(fig4);

%% ── Fig 5: 位移场云图 (末端时刻) ────────────────────────────────────
fprintf('Fig 5: 二维位移场云图...\n');
fig5 = figure('Visible', 'off', 'Position', [50 50 1200 450], 'Color', 'w');

W_end = reshape(R.W_field(:,end)*1000, nX, nY)';  % mm

subplot(1,2,1);
surf(X2, Y2, W_end, 'FaceColor', 'interp', 'EdgeColor', 'none');
colormap(gca, 'jet');
cb = colorbar;  cb.Label.String = 'w (mm)';  cb.Label.FontSize = 14;
view(135, 25);
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
zlabel('Deflection w (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Displacement w(x,y) at t=%.0f s\nqs=%.2f mm | dyn=%.2f mm | max=%.2f mm', ...
    R.t(end), R.qs_corner, R.dyn_amp, R.max_total), ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman');

% 俯视图 (contour)
subplot(1,2,2);
contourf(X2, Y2, W_end, 20, 'LineColor', 'none');
colormap(gca, 'jet');
cb = colorbar;  cb.Label.String = 'w (mm)';  cb.Label.FontSize = 14;
axis equal;
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Displacement Contour at t=%.0f s', R.t(end)), ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig5, fullfile(outDir, 'Fig05_Displacement_Field.png'), 'Resolution', 600);
close(fig5);

%% ── Fig 6: 关键点位移随时间变化曲线 ─────────────────────────────────
fprintf('Fig 6: 关键点位移响应...\n');
fig6 = figure('Visible', 'off', 'Position', [50 50 1000 400], 'Color', 'w');

subplot(1,2,1);
hold on;
plot(R.t, R.w_corner, 'b-', 'LineWidth', 2, 'DisplayName', 'Corner');
plot(R.t, R.w_center, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Center');
plot(R.t, R.w_mid, 'g-.', 'LineWidth', 1.5, 'DisplayName', 'MidEdge');
plot(R.t, R.w_max, 'k-', 'LineWidth', 1, 'DisplayName', 'Max|w|');
hold off;
legend('Location', 'best', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Key Point Displacement History', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

subplot(1,2,2);
hold on;
wK = R.w_corner;
nS = length(R.t);  ss = max(1, round(nS*0.4)):nS;  qsV = mean(wK(ss));
plot(R.t, wK, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Total w(t)');
yline(qsV, 'r--', 'LineWidth', 1.5, 'DisplayName', sprintf('qs=%.2f mm', qsV));
plot(R.t, wK - qsV, 'g-', 'LineWidth', 1, 'DisplayName', 'Dynamic w_{dyn}(t)');
hold off;
legend('Location', 'best', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Total / Quasi-static / Dynamic (DAF_{act}=%.4f)', R.DAF_actual), ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

exportgraphics(fig6, fullfile(outDir, 'Fig06_Key_Point_Displacement_Response.png'), 'Resolution', 600);
close(fig6);

%% ── Fig 7: 分离后的动态振动分量 ─────────────────────────────────────
fprintf('Fig 7: 动态振动分量...\n');
fig7 = figure('Visible', 'off', 'Position', [50 50 1000 400], 'Color', 'w');

subplot(1,2,1);
dyn_corner = R.w_corner - R.qs_corner;
dyn_center = R.w_center - mean(R.w_center(ss));
plot(R.t, dyn_corner, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Corner Dyn');
hold on;
plot(R.t, dyn_center, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Center Dyn');
yline(R.dyn_amp, 'b:', 'LineWidth', 1);
yline(-R.dyn_amp, 'b:', 'LineWidth', 1);
hold off;
legend('Location', 'best', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Dynamic Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Dynamic Vibration Component | dyn_{amp}=%.2f mm', R.dyn_amp), ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

subplot(1,2,2);
plot(R.t, R.w_max, 'k-', 'LineWidth', 2);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Max|w| (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Maximum Displacement Envelope\nqs=%.2f, dyn=%.2f, max=%.2f mm', ...
    R.qs_corner, R.dyn_amp, R.max_total), ...
    'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

exportgraphics(fig7, fullfile(outDir, 'Fig07_Dynamic_Vibration_Component.png'), 'Resolution', 600);
close(fig7);

%% ── Fig 8: FFT频谱 + Boley参数诊断 ──────────────────────────────────
fprintf('Fig 8: FFT频谱 + Boley诊断...\n');
fig8 = figure('Visible', 'off', 'Position', [50 50 1200 450], 'Color', 'w');

subplot(1,2,1);
if ~isnan(R.f_main)
    fs_range = R.f_fft(R.f_fft <= min(5, max(R.f_fft)*0.8));
    Ps_range = R.P1(1:length(fs_range));
    area(fs_range, Ps_range, 'FaceColor', [0.7 0.85 1], 'EdgeColor', 'b');
    hold on;
    [~, pk] = max(Ps_range(2:end));
    plot(fs_range(pk+1), Ps_range(pk+1), 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
    text(fs_range(pk+1)*1.3, Ps_range(pk+1)*1.1, ...
        sprintf('f_{FFT}=%.3f Hz', R.f_main), 'FontSize', 12);
    hold off;
else
    text(0.5, 0.5, 'No significant FFT peak\n(quasi-static response)', ...
        'FontSize', 14, 'HorizontalAlignment', 'center');
end
xlabel('Frequency (Hz)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Amplitude', 'FontSize', 14, 'FontName', 'Times New Roman');
title('FFT Spectrum (Corner Point)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
grid on;

% Boley诊断面板
subplot(1,2,2);
axis off;
hold on;
diagnostics = {...
    '════════ Boley Parameter Diagnostics ════════'; '';
    sprintf('  Thermal time constant  τ_{th} = %.4f s', R.tau_th); '';
    sprintf('  Fundamental frequency  f₁ = %.4f Hz', R.f1_FEM); '';
    sprintf('  Boley parameter  B = τ_{th}·2πf₁ = %.4f', R.Boley_B); '';
    sprintf('  Theoretical DAF_{max} = 1+1/√(1+B²) = %.4f', R.DAF_est); '';
    sprintf('  Actual DAF = w_{max}/w_{st} = %.4f', R.DAF_actual); '';
    sprintf('  TIV Severity: %s', R.boley_level); '';
    '──────────────────────────────────────────────'; '';
    '  Reference: Boley (1956)'; ...
    '  B < 1: TIV significant'; ...
    '  B ≥ 10: Quasi-static dominant'};
for i = 1:length(diagnostics)
    text(0.05, 0.95 - (i-1)*0.045, diagnostics{i}, ...
        'FontSize', 12, 'FontName', 'Courier New', ...
        'VerticalAlignment', 'top');
end
hold off;
title('Boley Parameter Diagnosis', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');

exportgraphics(fig8, fullfile(outDir, 'Fig08_FFT_Response.png'), 'Resolution', 600);
close(fig8);

%% ═══════════════════════════════════════════════════════════════════
%%  额外: 多案例对比图 (Case 1 vs Case 2 vs Case 3)
%% ═══════════════════════════════════════════════════════════════════
fprintf('Generating multi-case comparison...\n');
fig9 = figure('Visible', 'off', 'Position', [50 50 1400 500], 'Color', 'w');

subplot(2,3,1);
plot(result1.t, result1.I_sun, 'b-', 'LineWidth', 2); hold on;
plot(result2.t, result2.I_sun, 'r-', 'LineWidth', 2);
plot(result3.t, result3.I_sun, 'g-', 'LineWidth', 2); hold off;
xlabel('Time (s)'); ylabel('Heat Flux (W/m²)');
title('Heat Flux Input'); legend({'Case1-Step','Case2-Step','Case3-Ramp'}, 'FontSize', 9);
set(gca, 'FontSize', 11); grid on;

subplot(2,3,2);
plot(result1.t, max(result1.T_diff,[],1), 'b-', 'LineWidth', 2); hold on;
plot(result2.t, max(result2.T_diff,[],1), 'r-', 'LineWidth', 2);
plot(result3.t, max(result3.T_diff,[],1), 'g-', 'LineWidth', 2); hold off;
xlabel('Time (s)'); ylabel('ΔT (K)');
title('Through-Thickness ΔT'); legend({'Case1','Case2','Case3'}, 'FontSize', 9);
set(gca, 'FontSize', 11); grid on;

subplot(2,3,3);
nidK1 = (result1.pp.geom.ny)*(result1.pp.geom.nx+1)+result1.pp.geom.nx+1;
nidK2 = (result2.pp.geom.ny)*(result2.pp.geom.nx+1)+result2.pp.geom.nx+1;
nidK3 = (result3.pp.geom.ny)*(result3.pp.geom.nx+1)+result3.pp.geom.nx+1;
plot(result1.t, result1.W_field(nidK1,:)*1000, 'b-', 'LineWidth', 2); hold on;
plot(result2.t, result2.W_field(nidK2,:)*1000, 'r-', 'LineWidth', 2);
plot(result3.t, result3.W_field(nidK3,:)*1000, 'g-', 'LineWidth', 2); hold off;
xlabel('Time (s)'); ylabel('w_{corner} (mm)');
title('Corner Displacement'); legend({'Case1','Case2','Case3'}, 'FontSize', 9);
set(gca, 'FontSize', 11); grid on;

% 参数表
subplot(2,3,[4 6]);
axis off; hold on;
params_text = {...
    '══════ Case Comparison ══════'; '';
    sprintf('Parameter          Case1(Poly)  Case2(Al)   Case3(GFRP)'); ...
    sprintf('──────────────────────────────────────────────────'); ...
    sprintf('Lx (m)             %.1f         %.1f         %.1f', pp1.geom.Lx, pp2.geom.Lx, pp3.geom.Lx); ...
    sprintf('Ly (m)             %.1f         %.1f         %.1f', pp1.geom.Ly, pp2.geom.Ly, pp3.geom.Ly); ...
    sprintf('h (mm)             %.1f         %.1f         %.1f', pp1.geom.h*1000, pp2.geom.h*1000, pp3.geom.h*1000); ...
    sprintf('k (W/m·K)          %.1f         %.0f          %.1f', pp1.matl.k, pp2.matl.k, pp3.matl.k); ...
    sprintf('α (×10⁻⁶/K)        %.0f          %.0f          %.0f', pp1.matl.alpha*1e6, pp2.matl.alpha*1e6, pp3.matl.alpha*1e6); ...
    sprintf('──────────────────────────────────────────────────'); ...
    sprintf('qs (mm)            %.2f        %.4f       %.4f', result1.qs_corner, result2.qs_corner, result3.qs_corner); ...
    sprintf('dyn (mm)           %.2f         %.4f       %.4f', result1.dyn_amp, result2.dyn_amp, result3.dyn_amp); ...
    sprintf('f₁ (Hz)            %.3f        %.4f       %.4f', result1.f1_FEM, result2.f1_FEM, result3.f1_FEM); ...
    sprintf('τ_th (s)           %.3f        %.5f      %.4f', result1.tau_th, result2.tau_th, result3.tau_th); ...
    sprintf('Boley B            %.2f        %.4f      %.4f', result1.Boley_B, result2.Boley_B, result3.Boley_B); ...
    sprintf('DAF_act            %.4f       %.4f      %.4f', result1.DAF_actual, result2.DAF_actual, result3.DAF_actual); ...
    sprintf('ΔT_max (K)         %.4f       %.5f     %.4f', result1.T_diff_max, result2.T_diff_max, result3.T_diff_max); ...
    sprintf('T_max (K)          %.2f       %.2f      %.2f', result1.T_max, result2.T_max, result3.T_max); ...
    sprintf('──────────────────────────────────────────────────'); ...
    sprintf('TIV (Case1)        %s', result1.boley_level); ...
    sprintf('TIV (Case2)        %s', result2.boley_level); ...
    sprintf('TIV (Case3)        %s', result3.boley_level)};

for i = 1:length(params_text)
    text(0.02, 0.98 - (i-1)*0.028, params_text{i}, ...
        'FontSize', 10, 'FontName', 'Courier New', 'VerticalAlignment', 'top');
end
hold off;
title('Parameter & Result Comparison', 'FontSize', 14, 'FontWeight', 'bold');

exportgraphics(fig9, fullfile(outDir, 'Fig09_Multi_Case_Comparison.png'), 'Resolution', 600);
close(fig9);

%% ═══════════════════════════════════════════════════════════════════
%%  汇总输出
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n════════════════════════════════════════\n');
fprintf('  全部图片生成完成!\n');
fprintf('  输出目录: %s\n', outDir);
fprintf('════════════════════════════════════════\n');

% 保存结果数据
save(fullfile(fileparts(mfilename('fullpath')), 'results_data.mat'), ...
    'result1', 'result2', 'result3', 'pp1', 'pp2', 'pp3');

% 导出CSV
for ic = 1:3
    eval(sprintf('R=result%d;', ic));
    T_csv = table(R.t', R.I_sun', R.w_corner', R.w_center', ...
        R.T_field(round(end/2),:)', max(R.T_diff,[],1)', ...
        'VariableNames', {'time_s','heat_flux','w_corner_mm','w_center_mm','T_mid_K','dT_max_K'});
    writetable(T_csv, fullfile(fileparts(mfilename('fullpath')), ...
        sprintf('case%d_time_series.csv', ic)));
end

diary off;
fprintf('数据已保存.\n');
