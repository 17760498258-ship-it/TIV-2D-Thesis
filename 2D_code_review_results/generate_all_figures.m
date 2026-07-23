%% generate_all_figures.m — 二维代码勘察结果图片生成脚本
%  自动生成全部结果图并保存至 figures/ 目录

clear; clc;
addpath(genpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src')));
addpath(genpath(fullfile(fileparts(mfilename('fullpath')), '..', 'matlab_code')));

outDir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(outDir, 'dir'), mkdir(outDir); end

%% ── 模型构建 ──────────────────────────────────────────────────────────
fprintf('=== Building 2D Plate Model ===\n');
pp = plate_params('Lx', 0.5, 'Ly', 0.3, 'h', 0.001, ...
    'nx', 12, 'ny', 6, 'BC', 'cantilever', ...
    't_end', 10, 'dt', 0.02, 'I_max', 1372, 'heat_mode', 'step');

t_vec = 0:pp.solver.dt:pp.solver.t_end;
[I_sun, sun_info] = plate_heat_flux(t_vec, pp, 60);

fprintf('=== Solving 2D TIV ===\n');
result = plate_solver_2D(pp, I_sun, t_vec);

g  = pp.geom;
nX = g.nx + 1; nY = g.ny + 1;
[X2, Y2] = meshgrid(linspace(0, g.Lx, nX), linspace(0, g.Ly, nY));

% 观测点
ixC = round(g.nx/2) + 1; iyC = round(g.ny/2) + 1; nidC = (iyC-1)*(g.nx+1) + ixC;
ixK = g.nx + 1; iyK = g.ny + 1; nidK = (iyK-1)*(g.nx+1) + ixK;

fprintf('\n=== Key Results ===\n');
fprintf('qs_corner = %.4f mm\n', result.qs_corner);
fprintf('dyn_amp   = %.4f mm\n', result.dyn_amp);
fprintf('max_total = %.4f mm\n', result.max_total);
fprintf('f_main    = %.4f Hz\n', result.f_main);
fprintf('f1_FEM    = %.4f Hz\n', result.f1_FEM);
fprintf('T_max     = %.1f K\n', result.T_max);
fprintf('elapsed   = %.2f s\n', result.elapsed);

%% ── Fig 1: Heat Flux + Temperature ────────────────────────────────────
fprintf('\nGenerating Fig 1...\n');
fig1 = figure('Visible', 'off', 'Position', [50 50 1200 400], 'Color', 'w');
subplot(1,2,1);
plot(result.t, result.I_sun, 'r-', 'LineWidth', 2);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Heat Flux (W/m^2)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Solar Heat Flux Input', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

subplot(1,2,2);
plot(result.t, result.T_field(nidC,:), 'b-', 'LineWidth', 2, 'DisplayName', 'Center');
hold on;
plot(result.t, result.T_field(nidK,:), 'r--', 'LineWidth', 2, 'DisplayName', 'Corner');
hold off;
legend('Location', 'best', 'FontSize', 12);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Temperature (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Temperature History', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig1, fullfile(outDir, 'Fig1_heat_flux_temperature.png'), 'Resolution', 600);
close(fig1);

%% ── Fig 2: Displacement Time History ──────────────────────────────────
fprintf('Generating Fig 2...\n');
fig2 = figure('Visible', 'off', 'Position', [50 50 1200 400], 'Color', 'w');
subplot(1,2,1);
hold on;
plot(result.t, result.W_field(nidK,:)*1000, 'b-', 'LineWidth', 2, 'DisplayName', 'Corner');
plot(result.t, result.W_field(nidC,:)*1000, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Center');
hold off;
legend('Location', 'best', 'FontSize', 12);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Displacement Time History', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

subplot(1,2,2);
hold on;
wK = result.W_field(nidK,:) * 1000;
nS = length(result.t);
ss = max(1, round(nS*0.4)):nS;
qsV = mean(wK(ss));
plot(result.t, wK, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Total');
yline(qsV, 'r--', 'LineWidth', 1.5, 'DisplayName', sprintf('qs=%.2f mm', qsV));
plot(result.t, wK - qsV, 'g-', 'LineWidth', 1, 'DisplayName', 'Dynamic');
hold off;
legend('Location', 'best', 'FontSize', 12);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Total / Quasi-static / Dynamic', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig2, fullfile(outDir, 'Fig2_displacement_history.png'), 'Resolution', 600);
close(fig2);

%% ── Fig 3: Fields Contour ─────────────────────────────────────────────
fprintf('Generating Fig 3...\n');
fig3 = figure('Visible', 'off', 'Position', [50 50 1200 450], 'Color', 'w');
subplot(1,2,1);
surf(X2, Y2, reshape(result.W_field(:,end)*1000, nX, nY)', ...
    'FaceColor', 'interp', 'EdgeColor', 'none');
colormap(gca, 'jet');
cb = colorbar; cb.Label.String = 'w (mm)'; cb.Label.FontSize = 14;
view(135, 25);
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
zlabel('w (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Displacement w(x,y) at t=%.0f s', result.t(end)), ...
    'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman');

subplot(1,2,2);
surf(X2, Y2, reshape(result.T_field(:,end), nX, nY)', ...
    'FaceColor', 'interp', 'EdgeColor', 'none');
colormap(gca, 'hot');
cb = colorbar; cb.Label.String = 'T (K)'; cb.Label.FontSize = 14;
view(135, 25);
xlabel('x (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('y (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
zlabel('T (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Temperature T(x,y) at t=%.0f s', result.t(end)), ...
    'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman');

exportgraphics(fig3, fullfile(outDir, 'Fig3_fields_contour.png'), 'Resolution', 600);
close(fig3);

%% ── Fig 4: FFT Spectrum ───────────────────────────────────────────────
fprintf('Generating Fig 4...\n');
fig4 = figure('Visible', 'off', 'Position', [50 50 800 400], 'Color', 'w');
fs = result.f_fft(result.f_fft <= min(10, max(result.f_fft)*0.8));
Ps = result.P1(1:length(fs));
area(fs, Ps, 'FaceColor', [0.7 0.85 1], 'EdgeColor', 'b');
hold on;
[~, pk] = max(Ps);
plot(fs(pk), Ps(pk), 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
text(fs(pk)*1.2, Ps(pk)*1.1, sprintf('f=%.4f Hz', result.f_main), 'FontSize', 13);
hold off;
xlabel('Frequency (Hz)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Amplitude', 'FontSize', 14, 'FontName', 'Times New Roman');
title('FFT Spectrum (Corner Point)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig4, fullfile(outDir, 'Fig4_FFT_spectrum.png'), 'Resolution', 600);
close(fig4);

%% ── Fig 5: Temperature Statistics ─────────────────────────────────────
fprintf('Generating Fig 5...\n');
fig5 = figure('Visible', 'off', 'Position', [50 50 800 500], 'Color', 'w');
plot(result.t, result.T_field(nidC,:), 'b-', 'LineWidth', 2, 'DisplayName', 'Center');
hold on;
plot(result.t, max(result.T_field, [], 1), 'r--', 'LineWidth', 2, 'DisplayName', 'Max');
plot(result.t, mean(result.T_field, 1), 'k-.', 'LineWidth', 1.5, 'DisplayName', 'Mean');
plot(result.t, min(result.T_field, [], 1), 'g:', 'LineWidth', 1.5, 'DisplayName', 'Min');
hold off;
legend('Location', 'best', 'FontSize', 12);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Temperature (K)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Temperature Field Statistics', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig5, fullfile(outDir, 'Fig5_temperature_statistics.png'), 'Resolution', 600);
close(fig5);

%% ── Fig 6: Max Displacement Envelope ──────────────────────────────────
fprintf('Generating Fig 6...\n');
fig6 = figure('Visible', 'off', 'Position', [50 50 800 400], 'Color', 'w');
plot(result.t, result.w_max, 'k-', 'LineWidth', 2);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Max |w| (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Maximum Displacement Envelope', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig6, fullfile(outDir, 'Fig6_max_displacement_envelope.png'), 'Resolution', 600);
close(fig6);

%% ── Fig 7: Displacement Evolution ─────────────────────────────────────
fprintf('Generating Fig 7...\n');
fig7 = figure('Visible', 'off', 'Position', [50 50 1200 400], 'Color', 'w');
nSteps = length(result.t);
snapshots = [1, round(nSteps/3), nSteps];
snapLabels = {'Initial', 'Mid', 'Final'};
for is = 1:3
    subplot(1,3,is);
    ti = snapshots(is);
    surf(X2, Y2, reshape(result.W_field(:,ti)*1000, nX, nY)', ...
        'FaceColor', 'interp', 'EdgeColor', 'none');
    colormap(gca, 'jet');
    colorbar;
    view(135, 25);
    xlabel('x (m)'); ylabel('y (m)'); zlabel('w (mm)');
    title(sprintf('%s: t=%.1f s', snapLabels{is}, result.t(ti)));
    set(gca, 'FontSize', 11);
end
sgtitle('Displacement Field Evolution', 'FontSize', 16, 'FontWeight', 'bold');

exportgraphics(fig7, fullfile(outDir, 'Fig7_displacement_evolution.png'), 'Resolution', 600);
close(fig7);

%% ── Fig 8: Mesh Convergence ───────────────────────────────────────────
fprintf('Generating Fig 8 (mesh convergence)...\n');
meshDensity = [2 3 4 5 6 8 10];
qsVals = zeros(size(meshDensity));
f1Vals = zeros(size(meshDensity));

for im = 1:length(meshDensity)
    ng = meshDensity(im);
    pp2 = plate_params('Lx', 0.5, 'Ly', 0.3, 'h', 0.001, ...
        'nx', ng*2, 'ny', ng, 'BC', 'cantilever', ...
        't_end', 3, 'dt', 0.05, 'I_max', 1372, 'heat_mode', 'step');
    tv2 = 0:pp2.solver.dt:pp2.solver.t_end;
    [Is2, ~] = plate_heat_flux(tv2, pp2, 60);
    r2 = plate_solver_2D(pp2, Is2, tv2);
    qsVals(im) = r2.qs_corner;
    f1Vals(im) = r2.f1_FEM;
    fprintf('  mesh %dx%d: qs=%.4f mm, f1=%.4f Hz\n', ng*2, ng, qsVals(im), f1Vals(im));
end

fig8 = figure('Visible', 'off', 'Position', [50 50 1000 400], 'Color', 'w');
nElem = meshDensity * 2 .* meshDensity;
subplot(1,2,1);
plot(nElem, qsVals, 'b-o', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
xlabel('Number of Elements (nx * ny)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('qs (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Mesh Convergence: Steady Deflection', 'FontSize', 14, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
grid on;
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

subplot(1,2,2);
plot(nElem, f1Vals, 'r-s', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'r');
xlabel('Number of Elements (nx * ny)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('f1 (Hz)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Mesh Convergence: Fundamental Frequency', 'FontSize', 14, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
grid on;
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig8, fullfile(outDir, 'Fig8_mesh_convergence.png'), 'Resolution', 600);
close(fig8);

%% ── Fig 9: Multi-Model Heat Flux Comparison ───────────────────────────
fprintf('Generating Fig 9 (multi-model comparison)...\n');
fig9 = figure('Visible', 'off', 'Position', [50 50 1200 400], 'Color', 'w');
models = {'step', 'ramp (linear)', 'sinusoidal', 'exponential'};
nms = {'Step', 'Linear Ramp', 'Sinusoidal', 'Exponential'};
cols = {[0 0 0], [0 0.45 0.74], [0.85 0.33 0.1], [0 0.62 0.45]};
lns = {'-', '--', '-.', ':'};

tLong = 0:0.05:15;
subplot(1,2,1);
hold on;
for im = 1:4
    pf = struct('heat_flux_mode', models{im}, 'heat_flux_max', 1372, ...
        'heat_flux_rise_time', iif(im==1, 0.01, 3), ...
        'heat_flux_start_time', 0, 'heat_flux_cyclic', false);
    [It, ~] = compute_heat_flux_profile(tLong, pf);
    plot(tLong, It, 'Color', cols{im}, 'LineStyle', lns{im}, 'LineWidth', 2, 'DisplayName', nms{im});
end
hold off;
legend('Location', 'best', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Heat Flux (W/m^2)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Heat Flux Models', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

subplot(1,2,2);
hold on;
for im = 1:4
    pp3 = plate_params('Lx', 0.5, 'Ly', 0.3, 'h', 0.001, ...
        'nx', 8, 'ny', 4, 'BC', 'cantilever', ...
        't_end', 8, 'dt', 0.05, 'I_max', 1372, 'heat_mode', models{im});
    pp3.thermal.tau_r = iif(im==1, 0.01, 3);
    tv3 = 0:pp3.solver.dt:pp3.solver.t_end;
    [Is3, ~] = plate_heat_flux(tv3, pp3, 60);
    r3 = plate_solver_2D(pp3, Is3, tv3);
    nxr = pp3.geom.nx; nyr = pp3.geom.ny;
    nidCorner = (nyr)*(nxr+1) + nxr + 1;
    w3 = r3.W_field(nidCorner, :) * 1000;
    plot(tv3, w3, 'Color', cols{im}, 'LineStyle', lns{im}, 'LineWidth', 2, 'DisplayName', nms{im});
end
hold off;
legend('Location', 'best', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Response to Different Heat Flux Models', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

exportgraphics(fig9, fullfile(outDir, 'Fig9_multimodel_comparison.png'), 'Resolution', 600);
close(fig9);

%% ── Fig 10: BC Comparison ─────────────────────────────────────────────
fprintf('Generating Fig 10 (BC comparison)...\n');
fig10 = figure('Visible', 'off', 'Position', [50 50 1200 400], 'Color', 'w');
bcs = {'cantilever', 'simply_supported', 'clamped'};
bcNames = {'Cantilever', 'Simply Supported', 'Clamped'};
bcCols = {[0 0.45 0.74], [0.85 0.33 0.1], [0 0.62 0.45]};

subplot(1,2,1);
hold on;
fqs = zeros(1, 3);
for ib = 1:3
    pp4 = plate_params('Lx', 0.5, 'Ly', 0.3, 'h', 0.001, ...
        'nx', 8, 'ny', 4, 'BC', bcs{ib}, ...
        't_end', 8, 'dt', 0.05, 'I_max', 1372, 'heat_mode', 'step');
    tv4 = 0:pp4.solver.dt:pp4.solver.t_end;
    [Is4, ~] = plate_heat_flux(tv4, pp4, 60);
    r4 = plate_solver_2D(pp4, Is4, tv4);
    nxr = pp4.geom.nx; nyr = pp4.geom.ny;
    nidK4 = (nyr)*(nxr+1) + nxr + 1;
    plot(tv4, r4.W_field(nidK4,:)*1000, 'Color', bcCols{ib}, ...
        'LineWidth', 2, 'DisplayName', bcNames{ib});
    fqs(ib) = r4.f1_FEM;
end
hold off;
legend('Location', 'best', 'FontSize', 12);
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Boundary Condition Effect on Response', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');

subplot(1,2,2);
bar(categorical(bcNames), fqs);
ylabel('Fundamental Frequency (Hz)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('BC Effect on Natural Frequency', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on');
for ib = 1:3
    text(ib, fqs(ib) + 0.5, sprintf('%.2f', fqs(ib)), ...
        'HorizontalAlignment', 'center', 'FontSize', 12);
end

exportgraphics(fig10, fullfile(outDir, 'Fig10_BC_comparison.png'), 'Resolution', 600);
close(fig10);

%% ── 完成 ──────────────────────────────────────────────────────────────
fprintf('\n=== All figures generated successfully ===\n');
fprintf('Output directory: %s\n', outDir);

%% ── 辅助函数 ──────────────────────────────────────────────────────────
function s = iif(cond, t, f)
    if cond, s = t; else, s = f; end
end
