function plot_boley_sci_v24(result, save_dir)
% plot_boley_sci_v24 — SCI-quality Boley figures (v24)
% Creates 3 standalone figures + optional alpha figure.
% All styling: Times New Roman, white bg, vector PDF + 600dpi TIFF.

if nargin < 2, save_dir = []; end

%% ── Common style ───────────────────────────────────────────────────────
fs_label = 10;   % axis label font size
fs_title = 11;   % title font size
fs_tick  = 9;    % tick label font size
lw_curve = 1.8;  % curve line width
lw_ref   = 1.2;  % reference line width
ms_mark  = 8;    % marker size

% Region backgrounds for Boley plot
B_transition_low  = 1;
B_transition_high = 10;

%% ── Figure (a): Boley Number vs Rise Time ──────────────────────────────
fig_a = figure('Name', 'boley_B_vs_risetime', 'Visible', 'off');
fig_a.Position = [100, 100, 800, 600];
fig_a.Color = 'w';

% Region shading
x_lim = [min(result.tau_r_dense)*0.8, max(result.tau_r_dense)*1.2];
hold on;
% Dynamic region: B < 1
patch([x_lim(1), x_lim(2), x_lim(2), x_lim(1)], ...
      [1e-3, 1e-3, 1, 1], [0.85 0.95 1], ...
      'FaceAlpha', 0.25, 'EdgeColor', 'none', 'HandleVisibility', 'off');
% Transition region: 1 < B < 10
patch([x_lim(1), x_lim(2), x_lim(2), x_lim(1)], ...
      [1, 1, 10, 10], [0.95 1 0.85], ...
      'FaceAlpha', 0.25, 'EdgeColor', 'none', 'HandleVisibility', 'off');
% Quasi-static: B > 10
patch([x_lim(1), x_lim(2), x_lim(2), x_lim(1)], ...
      [10, 10, 1e3, 1e3], [1 0.95 0.85], ...
      'FaceAlpha', 0.25, 'EdgeColor', 'none', 'HandleVisibility', 'off');

% Classical B (horizontal dashed)
semilogx(result.tau_r_dense, repmat(result.B_classical, size(result.tau_r_dense)), ...
    'k--', 'LineWidth', lw_ref, 'DisplayName', sprintf('B_{classical}=%.2f', result.B_classical));
% B_eff dense curve
semilogx(result.tau_r_dense, result.B_eff_dense, ...
    'r-', 'LineWidth', lw_curve, 'DisplayName', 'B_{eff} (RSS)');
% B_eff marker points
semilogx(result.tau_r_mark, result.B_eff_mark, ...
    'ro', 'MarkerSize', ms_mark, 'MarkerFaceColor', 'r', ...
    'DisplayName', 'Marker points');
% Reference lines
yline(1, 'k:', 'B=1', 'LineWidth', lw_ref*0.8, 'HandleVisibility', 'off');
yline(10, 'k:', 'B=10', 'LineWidth', lw_ref*0.8, 'HandleVisibility', 'off');
% Critical point
if ~isnan(result.tau_r_crit)
    xline(result.tau_r_crit, 'm--', sprintf('%.0f s', result.tau_r_crit), ...
        'LineWidth', lw_ref, 'HandleVisibility', 'off');
end

set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('\tau_r (s)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('Boley Number  B = \omega_1\cdot\tau', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(a) Boley Number vs Heat Flux Rise Time', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'southeast', 'Box', 'off', 'FontSize', fs_tick, 'FontName', 'Times New Roman');
text(0.02, 0.98, sprintf('SCREENING ONLY | tau_{th}=%.1f s', result.tau_th), ...
    'Units', 'normalized', 'FontSize', 7, 'FontName', 'Times New Roman', ...
    'Color', [0.5 0.5 0.5], 'VerticalAlignment', 'top');
grid on; set(gca, 'GridAlpha', 0.15, 'MinorGridAlpha', 0.05);
set(gca, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);
hold off;

%% ── Figure (b): DAF vs Rise Time ───────────────────────────────────────
fig_b = figure('Name', 'boley_DAF_vs_risetime', 'Visible', 'off');
fig_b.Position = [100, 100, 800, 600];
fig_b.Color = 'w';

hold on;
% Classical DAF (dashed)
semilogx(result.tau_r_dense, repmat(result.DAF_classical, size(result.tau_r_dense)), ...
    'b--', 'LineWidth', lw_ref, 'DisplayName', sprintf('DAF_{classical}=%.4f', result.DAF_classical));
% DAF_eff dense curve
semilogx(result.tau_r_dense, result.DAF_eff_dense, ...
    'r-', 'LineWidth', lw_curve, 'DisplayName', 'DAF_{eff} (RSS engineering estimate)');
% DAF_eff marker points
semilogx(result.tau_r_mark, result.DAF_eff_mark, ...
    'rs', 'MarkerSize', ms_mark, 'MarkerFaceColor', 'r', ...
    'DisplayName', 'Marker points');

% Auto y-limit: start from 1.0, add 5% margin
y_min = 0.999;
y_max = max(result.DAF_eff_dense(1), result.DAF_classical);
y_max = y_max * 1.08;
ylim([y_min, y_max]);
xlim(x_lim);

set(gca, 'XScale', 'log');
xlabel('\tau_r (s)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('DAF = 1 + 1/\surd(1+B^2)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(b) Dynamic Amplification Factor vs Rise Time', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'northeast', 'Box', 'off', 'FontSize', fs_tick, 'FontName', 'Times New Roman');
text(0.02, 0.98, 'FEM NOT CONNECTED — RSS engineering screening only', ...
    'Units', 'normalized', 'FontSize', 7, 'FontName', 'Times New Roman', ...
    'Color', [0.5 0.5 0.5], 'VerticalAlignment', 'top');
grid on; set(gca, 'GridAlpha', 0.15);
set(gca, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);
hold off;

%% ── Figure (c): Thermal Characteristic Time vs Rise Time ───────────────
fig_c = figure('Name', 'boley_tau_vs_risetime', 'Visible', 'off');
fig_c.Position = [100, 100, 800, 600];
fig_c.Color = 'w';

hold on;
% tau_th (horizontal)
semilogx(result.tau_r_dense, repmat(result.tau_th, size(result.tau_r_dense)), ...
    'k--', 'LineWidth', lw_ref, 'DisplayName', sprintf('\\tau_{th}=%.1f s', result.tau_th));
% tau = tau_r (identity)
semilogx(result.tau_r_dense, result.tau_r_dense, ...
    'Color', [0.6 0.6 0.6], 'LineStyle', ':', 'LineWidth', lw_ref*0.7, ...
    'DisplayName', '\tau = \tau_r');
% tau_eff dense
semilogx(result.tau_r_dense, result.tau_eff_dense, ...
    'r-', 'LineWidth', lw_curve, 'DisplayName', '\tau_{eff} (RSS)');
% tau_eff markers
semilogx(result.tau_r_mark, result.tau_eff_mark, ...
    'ro', 'MarkerSize', ms_mark, 'MarkerFaceColor', 'r', ...
    'DisplayName', 'Marker points');

set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('\tau_r (s)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('\tau (s)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(c) Effective Thermal Characteristic Time vs Rise Time', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'northwest', 'Box', 'off', 'FontSize', fs_tick, 'FontName', 'Times New Roman');
text(0.02, 0.98, sprintf('\\tau_{eff} \\approx \\tau_{th} when \\tau_r \\ll \\tau_{th};  \\tau_{eff} \\approx \\tau_r when \\tau_r \\gg \\tau_{th}'), ...
    'Units', 'normalized', 'FontSize', 7, 'FontName', 'Times New Roman', ...
    'Color', [0.5 0.5 0.5], 'VerticalAlignment', 'top');
grid on; set(gca, 'GridAlpha', 0.15);
set(gca, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);
hold off;

%% ── Figure (d): DAF vs alpha (optional) ────────────────────────────────
fig_d = figure('Name', 'boley_DAF_vs_alpha', 'Visible', 'off');
fig_d.Position = [100, 100, 800, 600];
fig_d.Color = 'w';

hold on;
semilogx(result.alpha_dense, result.DAF_eff_dense, ...
    'r-', 'LineWidth', lw_curve, 'DisplayName', 'DAF_{eff} vs \\alpha');
semilogx(result.alpha_mark, result.DAF_eff_mark, ...
    'rs', 'MarkerSize', ms_mark, 'MarkerFaceColor', 'r', ...
    'DisplayName', 'Marker points');
xline(0.1, 'k:', '\alpha=0.1', 'LineWidth', lw_ref*0.6, 'HandleVisibility', 'off');
xline(1, 'k:', '\alpha=1', 'LineWidth', lw_ref*0.6, 'HandleVisibility', 'off');
xline(10, 'k:', '\alpha=10', 'LineWidth', lw_ref*0.6, 'HandleVisibility', 'off');

set(gca, 'XScale', 'log');
xlabel('\alpha = \tau_r / \tau_{th}', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('DAF', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(d) DAF vs Dimensionless Rise Time \alpha', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'northeast', 'Box', 'off', 'FontSize', fs_tick, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15);
set(gca, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);
hold off;

%% ── Export ─────────────────────────────────────────────────────────────
if ~isempty(save_dir)
    fig_dir = fullfile(save_dir, 'figures');
    if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

    figs = {fig_a, 'boley_B_vs_risetime';
            fig_b, 'boley_DAF_vs_risetime';
            fig_c, 'boley_tau_vs_risetime';
            fig_d, 'boley_DAF_vs_alpha'};

    for k = 1:size(figs, 1)
        fh = figs{k, 1};
        fn = figs{k, 2};
        fp = fullfile(fig_dir, fn);

        % PNG 600 dpi
        print(fh, [fp '.png'], '-dpng', '-r600');
        % TIFF 600 dpi
        print(fh, [fp '.tif'], '-dtiff', '-r600');
        % PDF vector
        print(fh, [fp '.pdf'], '-dpdf', '-vector');

        fprintf('[plot_boley_sci_v24] Exported: %s.{png,tif,pdf}\n', fp);
    end
end

fprintf('[plot_boley_sci_v24] Done. 4 figures created.\n');
end
