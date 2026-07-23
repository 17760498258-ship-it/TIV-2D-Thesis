function plot_material_sci_v24(result, save_dir)
% plot_material_sci_v24 — SCI-quality material property figures (v24)
% Temperature-dependent curves for verified materials only.
% Extrapolated ranges shown as dashed. Estimated/invalid materials excluded.

if nargin < 2, save_dir = []; end

fs_label = 10; fs_title = 11; fs_tick = 9;
lw_curve = 1.8; lw_dash = 1.2;

% Only plot verified isotropic metals
pub_idx = find(result.mat_pub & result.mat_iso);
if isempty(pub_idx)
    fprintf('[plot_material_sci_v24] No verified materials to plot.\n');
    return;
end
n_pub = length(pub_idx);
display_names = result.mat_defs(pub_idx, 2);
colors = lines(n_pub);

T_grid = result.T_grid;

%% ── Figure 1: Temperature-Dependent Properties (2×2) ────────────────────
fig1 = figure('Name', 'material_properties_T_dependent', 'Visible', 'off');
fig1.Position = [100, 100, 1000, 800];
fig1.Color = 'w';

subplot(2,2,1);  % (a) E(T)
hold on;
for j = 1:n_pub
    i = pub_idx(j);
    % Solid for valid range, dashed for extrapolated
    T_valid = T_grid(~result.extrapolated(i, :));
    E_valid = result.E_T(i, ~result.extrapolated(i, :));
    T_extrap = T_grid(result.extrapolated(i, :));
    E_extrap = result.E_T(i, result.extrapolated(i, :));
    if ~isempty(T_valid) && length(T_valid) > 1
        plot(T_valid, E_valid/1e9, '-', 'Color', colors(j,:), 'LineWidth', lw_curve, ...
            'DisplayName', display_names{j});
    end
    if ~isempty(T_extrap) && length(T_extrap) > 1
        plot(T_extrap, E_extrap/1e9, '--', 'Color', colors(j,:), 'LineWidth', lw_dash, ...
            'HandleVisibility', 'off');
    end
    % Valid range shading
    vr = result.mat_valid_range(i, :);
    xline(vr(1), ':', 'Color', colors(j,:)*0.6, 'LineWidth', 0.5, 'HandleVisibility', 'off');
    xline(vr(2), ':', 'Color', colors(j,:)*0.6, 'LineWidth', 0.5, 'HandleVisibility', 'off');
end
xlabel('Temperature T (K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('E (GPa)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(a) Elastic Modulus E(T)', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'Box', 'off', 'FontSize', 7, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);
text(0.02, 0.95, 'solid: source range | dashed: extrapolated', 'Units', 'normalized', ...
    'FontSize', 6, 'Color', [0.5 0.5 0.5], 'FontName', 'Times New Roman');

subplot(2,2,2);  % (b) k(T)
hold on;
for j = 1:n_pub
    i = pub_idx(j);
    T_v = T_grid(~result.extrapolated(i, :)); k_v = result.k_T(i, ~result.extrapolated(i, :));
    T_e = T_grid(result.extrapolated(i, :)); k_e = result.k_T(i, result.extrapolated(i, :));
    if length(T_v) > 1, plot(T_v, k_v, '-', 'Color', colors(j,:), 'LineWidth', lw_curve, 'DisplayName', display_names{j}); end
    if length(T_e) > 1, plot(T_e, k_e, '--', 'Color', colors(j,:), 'LineWidth', lw_dash, 'HandleVisibility', 'off'); end
end
xlabel('Temperature T (K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('k (W/m·K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(b) Thermal Conductivity k(T)', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'Box', 'off', 'FontSize', 7, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);

subplot(2,2,3);  % (c) cp(T)
hold on;
for j = 1:n_pub
    i = pub_idx(j);
    T_v = T_grid(~result.extrapolated(i, :)); c_v = result.cp_T(i, ~result.extrapolated(i, :));
    T_e = T_grid(result.extrapolated(i, :)); c_e = result.cp_T(i, result.extrapolated(i, :));
    if length(T_v) > 1, plot(T_v, c_v, '-', 'Color', colors(j,:), 'LineWidth', lw_curve, 'DisplayName', display_names{j}); end
    if length(T_e) > 1, plot(T_e, c_e, '--', 'Color', colors(j,:), 'LineWidth', lw_dash, 'HandleVisibility', 'off'); end
end
xlabel('Temperature T (K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('c_p (J/kg·K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(c) Specific Heat Capacity c_p(T)', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'Box', 'off', 'FontSize', 7, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);

subplot(2,2,4);  % (d) alpha(T)
hold on;
for j = 1:n_pub
    i = pub_idx(j);
    T_v = T_grid(~result.extrapolated(i, :)); a_v = result.alpha_T(i, ~result.extrapolated(i, :));
    T_e = T_grid(result.extrapolated(i, :)); a_e = result.alpha_T(i, result.extrapolated(i, :));
    if length(T_v) > 1, plot(T_v, a_v*1e6, '-', 'Color', colors(j,:), 'LineWidth', lw_curve, 'DisplayName', display_names{j}); end
    if length(T_e) > 1, plot(T_e, a_e*1e6, '--', 'Color', colors(j,:), 'LineWidth', lw_dash, 'HandleVisibility', 'off'); end
end
xlabel('Temperature T (K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('\alpha (10^{-6}/K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(d) CTE \alpha(T)', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'Box', 'off', 'FontSize', 7, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);

%% ── Figure 2: Derived Indicators (2×2) ──────────────────────────────────
fig2 = figure('Name', 'material_derived_indicators', 'Visible', 'off');
fig2.Position = [100, 100, 1000, 800];
fig2.Color = 'w';

subplot(2,2,1);  % (a) Thermal diffusivity
hold on;
for j = 1:n_pub
    i = pub_idx(j);
    T_v = T_grid(~result.extrapolated(i, :)); d_v = result.a_T(i, ~result.extrapolated(i, :));
    T_e = T_grid(result.extrapolated(i, :)); d_e = result.a_T(i, result.extrapolated(i, :));
    if length(T_v) > 1, plot(T_v, d_v, '-', 'Color', colors(j,:), 'LineWidth', lw_curve, 'DisplayName', display_names{j}); end
    if length(T_e) > 1, plot(T_e, d_e, '--', 'Color', colors(j,:), 'LineWidth', lw_dash, 'HandleVisibility', 'off'); end
end
set(gca, 'YScale', 'log');
xlabel('Temperature T (K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('a = k/(\rho c_p) (m^2/s)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(a) Thermal Diffusivity a(T)', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'Box', 'off', 'FontSize', 7, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);

subplot(2,2,2);  % (b) Specific modulus
hold on;
for j = 1:n_pub
    i = pub_idx(j);
    T_v = T_grid(~result.extrapolated(i, :)); s_v = result.sm_T(i, ~result.extrapolated(i, :));
    T_e = T_grid(result.extrapolated(i, :)); s_e = result.sm_T(i, result.extrapolated(i, :));
    if length(T_v) > 1, plot(T_v, s_v/1e6, '-', 'Color', colors(j,:), 'LineWidth', lw_curve, 'DisplayName', display_names{j}); end
    if length(T_e) > 1, plot(T_e, s_e/1e6, '--', 'Color', colors(j,:), 'LineWidth', lw_dash, 'HandleVisibility', 'off'); end
end
xlabel('Temperature T (K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('E/\rho (10^6 m^2/s^2)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(b) Specific Modulus E/\rho (T)', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'Box', 'off', 'FontSize', 7, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);

subplot(2,2,3);  % (c) E*alpha (thermal stress coefficient)
hold on;
for j = 1:n_pub
    i = pub_idx(j);
    ea_T = result.E_T(i, :) .* result.alpha_T(i, :);
    T_v = T_grid(~result.extrapolated(i, :)); ea_v = ea_T(~result.extrapolated(i, :));
    T_e = T_grid(result.extrapolated(i, :)); ea_e = ea_T(result.extrapolated(i, :));
    if length(T_v) > 1, plot(T_v, ea_v/1e6, '-', 'Color', colors(j,:), 'LineWidth', lw_curve, 'DisplayName', display_names{j}); end
    if length(T_e) > 1, plot(T_e, ea_e/1e6, '--', 'Color', colors(j,:), 'LineWidth', lw_dash, 'HandleVisibility', 'off'); end
end
xlabel('Temperature T (K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('E·\alpha (MPa/K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(c) Thermal Stress Coefficient E·\alpha(T)', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'Box', 'off', 'FontSize', 7, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);

subplot(2,2,4);  % (d) tau_T(T)
hold on;
for j = 1:n_pub
    i = pub_idx(j);
    R = 0.01092;  % D/2 for default geometry — use from result if available
    tau_T_curve = result.rho(i) * result.cp_T(i, :) * R^2 ./ result.k_T(i, :);
    T_v = T_grid(~result.extrapolated(i, :)); t_v = tau_T_curve(~result.extrapolated(i, :));
    T_e = T_grid(result.extrapolated(i, :)); t_e = tau_T_curve(result.extrapolated(i, :));
    if length(T_v) > 1, plot(T_v, t_v, '-', 'Color', colors(j,:), 'LineWidth', lw_curve, 'DisplayName', display_names{j}); end
    if length(T_e) > 1, plot(T_e, t_e, '--', 'Color', colors(j,:), 'LineWidth', lw_dash, 'HandleVisibility', 'off'); end
end
xlabel('Temperature T (K)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
ylabel('\tau_{cond} (s)', 'FontSize', fs_label, 'FontName', 'Times New Roman');
title('(d) Conduction Thermal Time \tau_{cond}(T)', 'FontSize', fs_title, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'Box', 'off', 'FontSize', 7, 'FontName', 'Times New Roman');
grid on; set(gca, 'GridAlpha', 0.15, 'FontName', 'Times New Roman', 'FontSize', fs_tick, 'LineWidth', 1.0);
text(0.02, 0.95, '\tau_{cond} = \rhoc_pR^2/k — screening only', 'Units', 'normalized', ...
    'FontSize', 6, 'Color', [0.5 0.5 0.5], 'FontName', 'Times New Roman');

%% ── Export ─────────────────────────────────────────────────────────────
if ~isempty(save_dir)
    fig_dir = fullfile(save_dir, 'figures');
    if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

    figs = {fig1, 'material_properties_T_dependent';
            fig2, 'material_derived_indicators'};
    for k = 1:size(figs, 1)
        fh = figs{k, 1}; fn = figs{k, 2}; fp = fullfile(fig_dir, fn);
        print(fh, [fp '.png'], '-dpng', '-r600');
        print(fh, [fp '.tif'], '-dtiff', '-r600');
        print(fh, [fp '.pdf'], '-dpdf', '-vector');
        fprintf('[plot_material_sci_v24] Exported: %s.{png,tif,pdf}\n', fp);
    end
end
fprintf('[plot_material_sci_v24] Done. %d verified materials plotted.\n', n_pub);
end
