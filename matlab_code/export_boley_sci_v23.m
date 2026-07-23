function export_boley_sci_v23(result, outDir)
% export_boley_sci_v23 — Export SCI-style Boley figures (v23)
% Uses figure + tiledlayout, independent of GUI axes.
% Outputs PDF (vector) + TIFF (600 dpi).

if nargin < 2, outDir = pwd; end
if ~exist(outDir, 'dir'), mkdir(outDir); end

tau_r = result.tau_r; tau_th = result.tau_classical;
B_cla = result.B_classical; B_RSS = result.B_RSS;
DAF_cla = result.DAF_classical; DAF_RSS = result.DAF_RSS;
tau_RSS = result.tau_RSS;

% SCI style settings
fs_axis = 9; fs_title = 10; lw = 1.2; ms = 5;

%% Figure (a): Boley Number
fig_a = figure('Visible','off','Position',[100,100,560,420],'Color','w');
tiledlayout(1,1,'Padding','compact');
nexttile; hold on;
semilogx(tau_r, repmat(B_cla,size(tau_r)), 'k--', 'LineWidth', lw);
semilogx(tau_r, B_RSS, 'r-o', 'LineWidth', lw, 'MarkerSize', ms, 'MarkerFaceColor', 'r');
yline(1, 'k:', 'LineWidth', 0.8); yline(10, 'k:', 'LineWidth', 0.8);
xlabel('\tau_r (s)', 'FontSize', fs_axis); ylabel('Boley Number B', 'FontSize', fs_axis);
set(gca, 'XScale', 'log', 'YScale', 'log', 'FontName', 'Times New Roman', 'FontSize', fs_axis, 'LineWidth', 0.8);
legend({'Classical B', 'RSS B'}, 'Location', 'northwest', 'Box', 'off', 'FontSize', 8);
title('(a) Boley Number vs Rise Time', 'FontSize', fs_title, 'FontWeight', 'bold');
text(0.02, 0.95, sprintf('B_{classical}=%.2f', B_cla), 'Units', 'normalized', 'FontSize', 7, 'Color', [0.4 0.4 0.4]);
grid on; box on; hold off;
exportgraphics(fig_a, fullfile(outDir, 'Boley_a_B_number.pdf'), 'ContentType', 'vector');
exportgraphics(fig_a, fullfile(outDir, 'Boley_a_B_number.tif'), 'Resolution', 600);
close(fig_a);

%% Figure (b): DAF
fig_b = figure('Visible','off','Position',[100,100,560,420],'Color','w');
tiledlayout(1,1,'Padding','compact');
nexttile; hold on;
semilogx(tau_r, repmat(DAF_cla,size(tau_r)), 'b--', 'LineWidth', lw);
semilogx(tau_r, DAF_RSS, 'r-s', 'LineWidth', lw, 'MarkerSize', ms, 'MarkerFaceColor', 'r');
yline(1.0, 'k:', 'LineWidth', 0.8);
xlabel('\tau_r (s)', 'FontSize', fs_axis); ylabel('DAF', 'FontSize', fs_axis);
set(gca, 'XScale', 'log', 'FontName', 'Times New Roman', 'FontSize', fs_axis, 'LineWidth', 0.8);
ylim([0.995, 1.125]);
legend({'Classical DAF', 'RSS DAF'}, 'Location', 'northeast', 'Box', 'off', 'FontSize', 8);
title('(b) Dynamic Amplification Factor vs Rise Time', 'FontSize', fs_title, 'FontWeight', 'bold');
grid on; box on; hold off;
exportgraphics(fig_b, fullfile(outDir, 'Boley_b_DAF.pdf'), 'ContentType', 'vector');
exportgraphics(fig_b, fullfile(outDir, 'Boley_b_DAF.tif'), 'Resolution', 600);
close(fig_b);

%% Figure (c): Thermal Characteristic Time
fig_c = figure('Visible','off','Position',[100,100,560,420],'Color','w');
tiledlayout(1,1,'Padding','compact');
nexttile; hold on;
semilogx(tau_r, repmat(tau_th,size(tau_r)), 'k--', 'LineWidth', lw);
semilogx(tau_r, tau_RSS, 'r-o', 'LineWidth', lw, 'MarkerSize', ms, 'MarkerFaceColor', 'r');
semilogx(tau_r, tau_r, 'Color', [0.6 0.6 0.6], 'LineStyle', ':', 'LineWidth', 0.8);
xlabel('\tau_r (s)', 'FontSize', fs_axis); ylabel('\tau (s)', 'FontSize', fs_axis);
set(gca, 'XScale', 'log', 'YScale', 'log', 'FontName', 'Times New Roman', 'FontSize', fs_axis, 'LineWidth', 0.8);
legend({'\tau_{th} (classical)', '\tau_{RSS}', '\tau_r = \tau_r'}, 'Location', 'northwest', 'Box', 'off', 'FontSize', 8);
title('(c) Thermal Characteristic Time vs Rise Time', 'FontSize', fs_title, 'FontWeight', 'bold');
grid on; box on; hold off;
exportgraphics(fig_c, fullfile(outDir, 'Boley_c_tau.pdf'), 'ContentType', 'vector');
exportgraphics(fig_c, fullfile(outDir, 'Boley_c_tau.tif'), 'Resolution', 600);
close(fig_c);

fprintf('[v23 Export] 3 Boley SCI figures exported to: %s\n', outDir);
end
