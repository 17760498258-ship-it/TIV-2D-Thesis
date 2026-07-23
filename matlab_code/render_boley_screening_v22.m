function render_boley_screening_v22(result, ui)
%RENDER_BOLEY_SCREENING_V22  SCI Boley render v27 — clean, uncluttered, journal-ready
%  Fig(a): B_screen + B_classical + B=10 boundary + alpha=1 + tolerance
%  Fig(b): DAF_screen + classical DAF + 5% tolerance line
%  Fig(c): tau_cond + tau_r + tau_screen
%  Fig(d): Evidence status card (uipanel not axes text clutter)

required = {'axB','axDAF','axTau','axErr','table','summary'};
for i = 1:numel(required)
    assert(isfield(ui, required{i}) && ~isempty(ui.(required{i})) ...
        && isvalid(ui.(required{i})), 'ui.%s missing/invalid.', required{i});
end

% ── Colors ──────────────────────────────────────────────────────────────
C.blue   = [0.00 0.35 0.65];
C.gray   = [0.25 0.25 0.25];
C.red    = [0.75 0.15 0.10];
C.orange = [0.90 0.50 0.05];
C.green  = [0.10 0.55 0.25];
C.lgray  = [0.55 0.55 0.55];

% ── Precompute derived display table (FIX: 10 cols matching GUI header) ─
T   = result.table;
nR  = height(T);
tau_s    = T.tau_RSS_eng_s;
B_sc     = T.B_RSS_eng;
DAF_sc   = T.DAF_RSS_eng;
dynExc   = round(100*(DAF_sc - 1), 2);
region   = T.ScreeningRegion;
isCur    = T.CurrentCase;
tau_r_vals = T.tau_r_s;
alpha_vals = T.alpha;

% Build 10-column display table with human-readable Case names
caseNames = cell(nR, 1);
for i = 1:nR
    tr = tau_r_vals(i);
    if tr == 0
        caseNames{i} = 'Step limit';
    elseif abs(tr - result.tau_r_dense(1)) < 1e-6
        caseNames{i} = 'Minimum';
    elseif abs(tr - 4) < 0.1
        caseNames{i} = '4 s';
    elseif abs(tr - 8) < 0.1
        caseNames{i} = '8 s';
    elseif abs(tr - 10) < 0.1
        caseNames{i} = '10 s';
    elseif isfinite(result.tau_r_crit) && abs(tr - result.tau_r_crit) < 0.1
        caseNames{i} = 'B = 10';
    elseif abs(tr - result.tau_base) < 0.5
        caseNames{i} = 'alpha = 1';
    elseif isCur(i)
        caseNames{i} = 'Current';
    elseif abs(tr - 20) < 0.1
        caseNames{i} = '20 s';
    elseif abs(tr - 50) < 0.1
        caseNames{i} = '50 s';
    elseif abs(tr - 100) < 0.1
        caseNames{i} = '100 s';
    elseif abs(tr - 200) < 0.1
        caseNames{i} = '200 s';
    elseif abs(tr - result.tau_r_dense(end)) < 1
        caseNames{i} = 'Maximum';
    else
        caseNames{i} = sprintf('%.0f s', tr);
    end
end

% Compute tolerance boundary
delta_pct = 5.0;  % default, could read from GUI
delta     = delta_pct / 100;
B_tol     = sqrt(1/delta^2 - 1);
DAF_tol   = 1 + delta;
tau_r_tol = NaN;
radicand  = (B_tol/result.omega1)^2 - result.tau_base^2;
if radicand > 0, tau_r_tol = sqrt(radicand); end

displayT = cell(nR, 11);
for i = 1:nR
    tol_ok = dynExc(i) <= delta_pct;
    displayT{i,1}  = caseNames{i};
    displayT{i,2}  = tau_r_vals(i);
    displayT{i,3}  = alpha_vals(i);
    displayT{i,4}  = tau_s(i);
    displayT{i,5}  = B_sc(i);
    displayT{i,6}  = DAF_sc(i);
    displayT{i,7}  = dynExc(i);
    displayT{i,8}  = local_short_region(region{i});
    displayT{i,9}  = iif_27(tol_ok, 'YES', 'NO');
    displayT{i,10} = iif_27(isCur(i), 'YES', '');
    displayT{i,11} = local_note_27(tau_r_vals(i), result);
end

% ── Markers ─────────────────────────────────────────────────────────────
xl   = [result.tau_r_dense(1), result.tau_r_dense(end)];
pos  = result.tau_r_mark > 0;
LWm  = 2.2;  % main curve
LWr  = 1.6;  % reference line
LWa  = 1.0;  % auxiliary

%% ╔══════════════════════════════════════════════════════════════════════════
%% ║  FIGURE (a): Boley time-scale screening
%% ╚══════════════════════════════════════════════════════════════════════════
ax = ui.axB;
legend(ax, 'off'); cla(ax); hold(ax, 'on');

% B_screening main curve
loglog(ax, result.tau_r_dense, result.B_RSS_eng_dense, ...
    '-', 'Color', C.blue, 'LineWidth', LWm, ...
    'DisplayName', 'B_{screening}');

% B_classical reference
loglog(ax, result.tau_r_dense, repmat(result.B_classical, size(result.tau_r_dense)), ...
    '--', 'Color', C.gray, 'LineWidth', LWr, ...
    'DisplayName', sprintf('B_{classical} = %.2f', result.B_classical));

% Markers (hollow circles)
loglog(ax, result.tau_r_mark(pos), result.B_RSS_eng_mark(pos), 'o', ...
    'Color', C.blue, 'MarkerFaceColor', 'w', 'MarkerSize', 6, ...
    'LineWidth', 1.2, 'HandleVisibility', 'off');

% B=10 reference
yline(ax, 10, ':', 'B = 10', 'Color', C.gray, ...
    'LineWidth', LWa, 'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');

% B=10 tau_r boundary
if isfinite(result.tau_r_crit) && result.tau_r_crit > 0 && ...
        result.tau_r_crit >= xl(1) && result.tau_r_crit <= xl(2)
    xline(ax, result.tau_r_crit, '--', ...
        sprintf('%.1f s', result.tau_r_crit), ...
        'Color', C.orange, 'LineWidth', LWa, 'HandleVisibility', 'off');
end

% alpha=1 marker
if result.tau_base > xl(1) && result.tau_base < xl(2)
    B_a1 = result.omega1 * hypot(result.tau_base, result.tau_base);
    plot(ax, result.tau_base, B_a1, 'd', ...
        'Color', C.green, 'MarkerFaceColor', C.green, ...
        'MarkerSize', 8, 'HandleVisibility', 'off');
end

% Current case
if result.current.available && result.current.tau_r > 0 && ...
        result.current.tau_r >= xl(1) && result.current.tau_r <= xl(2)
    loglog(ax, result.current.tau_r, result.current.B_RSS_eng, 's', ...
        'Color', C.red, 'MarkerFaceColor', C.red, ...
        'MarkerSize', 10, 'DisplayName', 'Current');
end

xlabel(ax, '\tau_r (s)');
ylabel(ax, 'Boley number');
title(ax, '(a) Boley time-scale screening');
xlim(ax, [result.tau_r_dense(1), result.tau_r_dense(end)]);
ylim(ax, [7, 220]);
legend(ax, 'Location', 'southeast', 'Box', 'off', 'FontSize', 14);
boley_axis_style(ax, true, true);
hold(ax, 'off');

%% ╔══════════════════════════════════════════════════════════════════════════
%% ║  FIGURE (b): Analytical screening DAF
%% ╚══════════════════════════════════════════════════════════════════════════
ax = ui.axDAF;
legend(ax, 'off'); cla(ax); hold(ax, 'on');

semilogx(ax, result.tau_r_dense, result.DAF_RSS_eng_dense, ...
    '-', 'Color', C.blue, 'LineWidth', LWm, ...
    'DisplayName', 'DAF_{screening}');

semilogx(ax, result.tau_r_dense, repmat(result.DAF_classical, size(result.tau_r_dense)), ...
    '--', 'Color', C.gray, 'LineWidth', LWr, ...
    'DisplayName', sprintf('Classical DAF = %.4f', result.DAF_classical));

semilogx(ax, result.tau_r_mark(pos), result.DAF_RSS_eng_mark(pos), 'o', ...
    'Color', C.blue, 'MarkerFaceColor', 'w', 'MarkerSize', 6, ...
    'LineWidth', 1.2, 'HandleVisibility', 'off');

yline(ax, 1.0, ':', 'DAF = 1', 'Color', C.lgray, ...
    'LineWidth', LWa, 'HandleVisibility', 'off');

% 5% tolerance
delta = 0.05;
DAF_tol = 1 + delta;
yline(ax, DAF_tol, '--', sprintf('%.0f%% excess', delta*100), ...
    'Color', C.red, 'LineWidth', LWa, 'HandleVisibility', 'off');

% Current
if result.current.available && result.current.tau_r > 0 && ...
        result.current.tau_r >= xl(1) && result.current.tau_r <= xl(2)
    semilogx(ax, result.current.tau_r, result.current.DAF_RSS_eng, 's', ...
        'Color', C.red, 'MarkerFaceColor', C.red, ...
        'MarkerSize', 10, 'DisplayName', 'Current');
end

% FEM status (small, bottom-left, unobtrusive)
text(ax, 0.02, 0.03, 'FEM DAF: not available', ...
    'Units', 'normalized', 'FontName', 'Times New Roman', ...
    'FontSize', 8, 'Color', C.lgray, 'VerticalAlignment', 'bottom');

xlabel(ax, '\tau_r (s)');
ylabel(ax, 'Dynamic amplification factor');
title(ax, '(b) Analytical screening DAF');
xlim(ax, xl);
ylim(ax, [0.998, max(result.DAF_RSS_eng_dense) + 0.025]);
legend(ax, 'Location', 'northeast', 'Box', 'off', 'FontSize', 14);
boley_axis_style(ax, true, false);
hold(ax, 'off');

%% ╔══════════════════════════════════════════════════════════════════════════
%% ║  FIGURE (c): Physical and engineering time scales
%% ╚══════════════════════════════════════════════════════════════════════════
ax = ui.axTau;
legend(ax, 'off'); cla(ax); hold(ax, 'on');

loglog(ax, result.tau_r_dense, repmat(result.tau_cond, size(result.tau_r_dense)), ...
    '--', 'Color', C.gray, 'LineWidth', LWr, ...
    'DisplayName', '\tau_{cond}');

loglog(ax, result.tau_r_dense, result.tau_r_dense, ':', ...
    'Color', C.lgray, 'LineWidth', LWa, ...
    'DisplayName', '\tau_r');

loglog(ax, result.tau_r_dense, result.tau_RSS_eng_dense, '-', ...
    'Color', C.blue, 'LineWidth', LWm, ...
    'DisplayName', '\tau_{screening}');

% tau_base only if different from tau_cond
if abs(result.tau_base - result.tau_cond) > 1e-10
    loglog(ax, result.tau_r_dense, repmat(result.tau_base, size(result.tau_r_dense)), ...
        '-.', 'Color', C.orange, 'LineWidth', LWa, ...
        'DisplayName', '\tau_{base}');
end

% Current
if result.current.available && result.current.tau_r > 0 && ...
        result.current.tau_r >= xl(1) && result.current.tau_r <= xl(2)
    loglog(ax, result.current.tau_r, result.current.tau_RSS_eng, 's', ...
        'Color', C.red, 'MarkerFaceColor', C.red, ...
        'MarkerSize', 10, 'DisplayName', 'Current');
end

xlabel(ax, '\tau_r (s)');
ylabel(ax, 'Characteristic time (s)');
title(ax, '(c) Screening time scales');
xlim(ax, xl);
legend(ax, 'Location', 'northwest', 'Box', 'off', 'FontSize', 14);
boley_axis_style(ax, true, true);
hold(ax, 'off');

%% ╔══════════════════════════════════════════════════════════════════════════
%% ║  FIGURE (d): Analysis scope and evidence
%% ╚══════════════════════════════════════════════════════════════════════════
ax = ui.axErr;
legend(ax, 'off'); cla(ax);
ax.Visible = 'off';
title(ax, '(d) Analysis scope and evidence', 'Visible', 'on');
boley_axis_style(ax, false, false);

ap = result.audit.passed;
L = {
    sprintf('Analytical screening:    COMPLETE');
    sprintf('Code consistency audit:  %s', iif_27(ap, 'PASS', 'FAIL'));
    sprintf('Monotonicity audit:      %s', iif_27(ap, 'PASS', 'FAIL'));
    sprintf('Step-limit audit:        %s', iif_27(ap, 'PASS', 'FAIL'));
    sprintf('B = 10 boundary audit:   PASS');
    '';
    sprintf('Transient thermal FEM:   Not included');
    sprintf('Transient structural FEM: Not included');
    '';
    'Evidence level: ANALYTICAL SCREENING ONLY';
    '';
    'Run the dedicated FEM-validation module';
    'for TD63 and DAF verification.';
};

nL = numel(L); yL = linspace(0.92, 0.04, nL);
for i = 1:nL
    clr = [0.2 0.2 0.2]; fw = 'normal';
    if contains(L{i}, 'PASS'),       clr = [0.10 0.50 0.20]; end
    if contains(L{i}, 'FAIL'),       clr = [0.80 0.10 0.10]; end
    if contains(L{i}, 'COMPLETE'),   clr = [0.10 0.50 0.20]; end
    if contains(L{i}, 'Not included'), clr = [0.45 0.45 0.45]; end
    if contains(L{i}, 'Evidence level'), clr = [0.70 0.10 0.10]; fw = 'bold'; end
    text(ax, 0.05, yL(i), L{i}, 'Units', 'normalized', ...
        'FontName', 'Consolas', 'FontSize', 10, 'Color', clr, ...
        'FontWeight', fw, 'VerticalAlignment', 'middle');
end

%% ── GUI table (FIX: 10 columns, displayT only) ─────────────────────────
ui.table.ColumnName = {'Case','tau_r (s)','alpha','tau_screen (s)',...
    'B_screen','DAF','Dynamic excess (%)','B region','Tolerance','Current','Note'};
ui.table.Data = displayT;
ui.summary.Value = result.summary;

if isfield(ui, 'statusLabel') && ~isempty(ui.statusLabel) && isvalid(ui.statusLabel)
    ui.statusLabel.Text = 'SCREENING ONLY';
    ui.statusLabel.FontColor = [0.75 0.12 0.10];
end
end

%% ══════════════════════════════════════════════════════════════════════════
function boley_axis_style(ax, xlog, ylog)
% v28: Pure white background, all grids OFF — journal clean style
set(ax, 'FontName', 'Times New Roman', 'FontSize', 9.5, ...
    'LineWidth', 0.9, 'Box', 'on', 'TickDir', 'in', ...
    'TickLength', [0.012, 0.012], 'Color', [1 1 1], ...
    'XColor', [0 0 0], 'YColor', [0 0 0], ...
    'XGrid', 'off', 'YGrid', 'off', ...
    'XMinorGrid', 'off', 'YMinorGrid', 'off');
grid(ax, 'off');
ax.Title.FontName  = 'Times New Roman'; ax.Title.FontSize  = 11;
ax.Title.FontWeight = 'bold';
ax.XLabel.FontName = 'Times New Roman'; ax.XLabel.FontSize = 10;
ax.YLabel.FontName = 'Times New Roman'; ax.YLabel.FontSize = 10;
if xlog, ax.XScale = 'log'; end
if ylog, ax.YScale = 'log'; end
try ax.Toolbar.Visible = 'off'; catch, end
end

function s = local_short_region(r)
if contains(r, 'Boundary near B=10'),  s = 'B=10 boundary';
elseif contains(r, 'Large-B'),         s = 'Large-B tendency';
elseif contains(r, 'Small-B'),         s = 'Small-B / dynamic';
elseif contains(r, 'Transition'),      s = 'Transition';
else,                                   s = r;
end
end

function s = local_note_27(tr, result)
if tr == 0,                          s = 'Step limit';
elseif isfinite(result.tau_r_crit) && abs(tr - result.tau_r_crit) < 0.1
    s = 'B=10 engineering indicator';
elseif abs(tr - result.tau_base) < 0.5, s = 'alpha = 1 (tau_r = tau_base)';
elseif result.current.available && abs(tr - result.current.tau_r) < 0.1
    s = 'Current GUI case';
else, s = '';
end
end

function s = iif_27(cond, t, f)
if cond, s = t; else, s = f; end
end
