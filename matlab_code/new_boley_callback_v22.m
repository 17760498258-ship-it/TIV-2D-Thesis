function boleyAnalysisCallback(~, ~)
% [v22] Unified Boley analysis — 3 definitions, 6 figures, error analysis, region coloring
params = getAnalysisParameters();
modal = solve_structural_modes(params);

% Run a short thermal sim for FEM extraction
try
    ps = params; ps.t_end = min(params.t_end, 300); ps.dt = max(params.dt, 1.0);
    thermal = solve_thermal_transient_v21(ps, modal, struct('dt',ps.dt,'t_end',ps.t_end));
catch
    thermal = [];
end

% Run dynamic sim for FEM DAF
try
    dyn_result = run_tiv_case_v22(params);
    dynamic = dyn_result.dynamic;
catch
    dynamic = [];
end

% Scan tau_r
tau_r_list = [1, 5, 10, 50, 100, 500];
n_tau = length(tau_r_list);

B_cla_arr = zeros(1,n_tau); B_RSS_arr = zeros(1,n_tau); B_FEM_arr = nan(1,n_tau);
DAF_cla_arr = zeros(1,n_tau); DAF_RSS_arr = zeros(1,n_tau); DAF_FEM_arr = nan(1,n_tau);
tau_th_arr = zeros(1,n_tau); tau_RSS_arr = zeros(1,n_tau); tau_FEM_arr = nan(1,n_tau);
err_B_arr = nan(1,n_tau); err_DAF_arr = nan(1,n_tau);
region_strs = cell(1,n_tau);

for i = 1:n_tau
    ps_i = params; ps_i.heat_flux_rise_time = tau_r_list(i);
    ba = compute_boley_analysis_v22(ps_i, modal, thermal, dynamic);

    B_cla_arr(i) = ba.classical.B; B_RSS_arr(i) = ba.rss.B;
    DAF_cla_arr(i) = ba.classical.DAF; DAF_RSS_arr(i) = ba.rss.DAF;
    tau_th_arr(i) = ba.classical.tau_th; tau_RSS_arr(i) = ba.rss.tau_RSS;
    if ba.fem.valid
        B_FEM_arr(i) = ba.fem.B; DAF_FEM_arr(i) = ba.fem.DAF;
        tau_FEM_arr(i) = ba.fem.tau_FEM;
    end
    err_B_arr(i) = ba.error.err_B_pct; err_DAF_arr(i) = ba.error.err_DAF_pct;
    region_strs{i} = ba.summary.region;
end

% --- Figure (a): Boley numbers ---
cla(ax_boley_bar); hold(ax_boley_bar, 'on');
% Region background coloring
yl = [0, max([B_RSS_arr, B_FEM_arr(isfinite(B_FEM_arr)), B_cla_arr])*1.2];
fill(ax_boley_bar, [0 n_tau+1 n_tau+1 0], [0 0 1 1], [0.85 0.95 0.85], 'EdgeColor','none');
fill(ax_boley_bar, [0 n_tau+1 n_tau+1 0], [1 1 10 10], [1 1 0.85], 'EdgeColor','none');
fill(ax_boley_bar, [0 n_tau+1 n_tau+1 0], [10 10 yl(2) yl(2)], [0.95 0.85 0.85], 'EdgeColor','none');
b1 = bar(ax_boley_bar, 1:n_tau, [B_cla_arr; B_RSS_arr]', 'grouped');
b1(1).FaceColor = [0.3 0.3 0.8]; b1(2).FaceColor = [0.8 0.3 0.3];
if any(isfinite(B_FEM_arr))
    plot(ax_boley_bar, 1:n_tau, B_FEM_arr, 'go-', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'g');
end
yline(ax_boley_bar, 1, 'k--', 'B=1', 'LineWidth', 1.2);
yline(ax_boley_bar, 10, 'k:', 'B=10', 'LineWidth', 1);
set(ax_boley_bar, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
xlabel(ax_boley_bar, '\tau_r (s)'); ylabel(ax_boley_bar, 'Boley Number B');
L = {'Classical B (Boley 1956)', 'RSS Engineering Estimate'};
if any(isfinite(B_FEM_arr)), L{end+1} = 'FEM 63.2% Extraction'; end
legend(ax_boley_bar, L, 'Location', 'northwest', 'Box', 'off');
title(ax_boley_bar, '(a) Boley Number: Classical / RSS / FEM');
text(ax_boley_bar, 0.5, 0.5, 'Dynamic', 'Units','normalized','FontSize',8,'Color',[0.2 0.5 0.2]);
text(ax_boley_bar, 0.5, 0.85, 'Transition', 'Units','normalized','FontSize',8,'Color',[0.7 0.5 0.1]);
text(ax_boley_bar, 0.5, 0.95, 'Quasi-static', 'Units','normalized','FontSize',8,'Color',[0.6 0.3 0.3]);
grid(ax_boley_bar, 'on'); hold(ax_boley_bar, 'off');

% --- Figure (b): DAF ---
cla(ax_boley_daf); hold(ax_boley_daf, 'on');
plot(ax_boley_daf, 1:n_tau, DAF_cla_arr, 'bo-', 'LineWidth', 1.8, 'MarkerSize', 8);
plot(ax_boley_daf, 1:n_tau, DAF_RSS_arr, 'rs--', 'LineWidth', 1.8, 'MarkerSize', 8);
if any(isfinite(DAF_FEM_arr))
    plot(ax_boley_daf, 1:n_tau, DAF_FEM_arr, 'g^-', 'LineWidth', 1.8, 'MarkerSize', 8, 'MarkerFaceColor', 'g');
end
yline(ax_boley_daf, 1.0, 'k:', 'Alpha', 0.4);
yline(ax_boley_daf, 2.0, 'k--', 'Alpha', 0.3);
set(ax_boley_daf, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
xlabel(ax_boley_daf, '\tau_r (s)'); ylabel(ax_boley_daf, 'DAF');
L2 = {'DAF Classical', 'DAF RSS'};
if any(isfinite(DAF_FEM_arr)), L2{end+1} = 'DAF FEM (displacement)'; end
legend(ax_boley_daf, L2, 'Location', 'northeast', 'Box', 'off');
title(ax_boley_daf, '(b) Dynamic Amplification Factor');
grid(ax_boley_daf, 'on'); hold(ax_boley_daf, 'off');

% --- Figure (c): Thermal characteristic times ---
cla(ax_boley_tau); hold(ax_boley_tau, 'on');
plot(ax_boley_tau, 1:n_tau, tau_th_arr, 'b-', 'LineWidth', 1.5);
plot(ax_boley_tau, 1:n_tau, tau_RSS_arr, 'r--', 'LineWidth', 1.8);
if any(isfinite(tau_FEM_arr))
    plot(ax_boley_tau, 1:n_tau, tau_FEM_arr, 'g^-', 'LineWidth', 1.8, 'MarkerSize', 8, 'MarkerFaceColor', 'g');
end
set(ax_boley_tau, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
xlabel(ax_boley_tau, '\tau_r (s)'); ylabel(ax_boley_tau, '\tau (s)');
L3 = {sprintf('tau_{th}=%.1fs', tau_th_arr(1)), 'tau_{RSS}', 'tau_{FEM}'};
legend(ax_boley_tau, L3, 'Location', 'northwest', 'Box', 'off');
title(ax_boley_tau, '(c) Thermal Characteristic Time');
grid(ax_boley_tau, 'on'); hold(ax_boley_tau, 'off');

% --- Figure (d): Boley Error ---
dbg = findobj(boleyTab, 'Tag', 'ax_boley_err');
if isempty(dbg)
    ax_boley_err = uiaxes(boleyTab, 'Position', [600, 50, 530, 200], 'Tag', 'ax_boley_err');
    setJournalStyle(ax_boley_err);
end
cla(ax_boley_err); hold(ax_boley_err, 'on');
bar(ax_boley_err, 1:n_tau, err_B_arr, 'FaceColor', [0.8 0.4 0.2]);
yline(ax_boley_err, 10, 'r--', '10%', 'LineWidth', 1);
set(ax_boley_err, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
xlabel(ax_boley_err, '\tau_r (s)'); ylabel(ax_boley_err, '|B_{RSS} - B_{FEM}| / B_{FEM} (%)');
title(ax_boley_err, '(d) Boley: RSS vs FEM Error');
grid(ax_boley_err, 'on'); hold(ax_boley_err, 'off');

% --- Figure (e): DAF Error ---
dbg2 = findobj(boleyTab, 'Tag', 'ax_boley_daferr');
if isempty(dbg2)
    ax_boley_daferr = uiaxes(boleyTab, 'Position', [600, 260, 530, 180], 'Tag', 'ax_boley_daferr');
    setJournalStyle(ax_boley_daferr);
end
cla(ax_boley_daferr); hold(ax_boley_daferr, 'on');
bar(ax_boley_daferr, 1:n_tau, err_DAF_arr, 'FaceColor', [0.3 0.6 0.3]);
yline(ax_boley_daferr, 5, 'r--', '5%', 'LineWidth', 1);
set(ax_boley_daferr, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
xlabel(ax_boley_daferr, '\tau_r (s)'); ylabel(ax_boley_daferr, '|DAF_{RSS} - DAF_{FEM}| / DAF_{FEM} (%)');
title(ax_boley_daferr, '(e) DAF: RSS vs FEM Error');
grid(ax_boley_daferr, 'on'); hold(ax_boley_daferr, 'off');

% --- Figure (f): Engineering Applicability ---
dbg3 = findobj(boleyTab, 'Tag', 'ax_boley_applic');
if isempty(dbg3)
    ax_boley_applic = uiaxes(boleyTab, 'Position', [30, 50, 540, 200], 'Tag', 'ax_boley_applic');
    setJournalStyle(ax_boley_applic);
end
cla(ax_boley_applic); hold(ax_boley_applic, 'on');
% Simple: show B evolution with tau_r
yyaxis(ax_boley_applic, 'left');
plot(ax_boley_applic, 1:n_tau, B_RSS_arr, 'b-o', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
ylabel(ax_boley_applic, 'B_{RSS}');
yyaxis(ax_boley_applic, 'right');
plot(ax_boley_applic, 1:n_tau, tau_r_list, 'r-s', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'r');
ylabel(ax_boley_applic, '\tau_r (s)');
set(ax_boley_applic, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
xlabel(ax_boley_applic, '\tau_r (s)');
title(ax_boley_applic, '(f) Engineering Applicability');
legend(ax_boley_applic, {'B_{RSS}', '\tau_r'}, 'Location', 'best', 'Box', 'off');
grid(ax_boley_applic, 'on'); hold(ax_boley_applic, 'off');

% --- Summary text ---
has_fem = any(isfinite(B_FEM_arr));
boleyInfoText = uitextarea(boleyTab, 'Position', [590, 450, 520, 200], 'Editable', 'off', 'FontSize', 9);
boleyInfoText.Value = {
    '===== Boley Analysis Summary (v22) ====='; '';
    sprintf('Classical: tau_th = %.1f s, B = %.2f', tau_th_arr(1), B_cla_arr(1));
    sprintf('RSS Estimate: tau_RSS = %.1f s, B = %.2f', tau_RSS_arr(1), B_RSS_arr(1));
    iif_str22(has_fem, sprintf('FEM Extracted: tau_FEM = %.1f s, B = %.2f', tau_FEM_arr(1), B_FEM_arr(1)), ...
        'FEM: Run thermal simulation for FEM extraction');
    ''; sprintf('Region: %s', region_strs{1});
    sprintf('RSS accuracy: %s', iif_str22(~isnan(err_B_arr(1)), sprintf('%.1f%% error', err_B_arr(1)), 'N/A'));
};

% --- Table ---
T = cell(n_tau, 9);
for i = 1:n_tau
    T{i,1} = sprintf('%d', tau_r_list(i));
    T{i,2} = sprintf('%.2f', B_cla_arr(i));
    T{i,3} = sprintf('%.2f', B_RSS_arr(i));
    T{i,4} = iif_str22(isfinite(B_FEM_arr(i)), sprintf('%.2f', B_FEM_arr(i)), 'N/A');
    T{i,5} = sprintf('%.4f', DAF_RSS_arr(i));
    T{i,6} = iif_str22(isfinite(DAF_FEM_arr(i)), sprintf('%.4f', DAF_FEM_arr(i)), 'N/A');
    T{i,7} = iif_str22(~isnan(err_B_arr(i)), sprintf('%.1f%%', err_B_arr(i)), 'N/A');
    T{i,8} = region_strs{i};
    T{i,9} = iif_str22(i==1, tau_th_arr(1), tau_RSS_arr(i));
end
boleyResultTable.Data = T;

% --- CSV export ---
try
    csvFile = fullfile(pwd, 'Boley_analysis_results.csv');
    T_csv = cell2table(T, 'VariableNames', {'tau_r_s','B_Classical','B_RSS','B_FEM','DAF_RSS','DAF_FEM','Error_B_pct','Region','tau_s'});
    writetable(T_csv, csvFile);
    fprintf('[v22 Boley] Exported: %s\n', csvFile);
catch
end

tabGroup.SelectedTab = boleyTab;
statusText.Value = {sprintf('[Boley v22] Classical B=%.1f | RSS B=%.1f | FEM B=%s | Region: %s', ...
    B_cla_arr(1), B_RSS_arr(1), iif_str22(isfinite(B_FEM_arr(1)), sprintf('%.1f',B_FEM_arr(1)),'N/A'), region_strs{1})};
end

function s = iif_str22(cond, t, f)
if cond; s = t; else; s = f; end
end
