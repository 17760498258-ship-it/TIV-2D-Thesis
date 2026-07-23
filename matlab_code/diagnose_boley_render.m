addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
rmpath(genpath(fullfile('D:\CC——matlab\TIV_manuscript_Code\matlab_code','legacy_disabled')));

p = local_bp();
fprintf('=== Boley Render Diagnosis ===\n');

%% Compute
r = compute_boley_screening_v22(p, struct('n_dense', 100));
fprintf('Result valid. B_classical=%.4f, B_RSS=%.2f, n_markers=%d\n', ...
    r.B_classical, r.current.B_RSS_eng, length(r.tau_r_mark));

%% Create test figure and render
fig = uifigure('Visible', 'off', 'Position', [100, 100, 1200, 900]);

ax1 = uiaxes(fig, 'Position', [30, 480, 540, 370]);
ax2 = uiaxes(fig, 'Position', [600, 480, 540, 370]);
ax3 = uiaxes(fig, 'Position', [30, 55, 540, 370]);
ax4 = uiaxes(fig, 'Position', [600, 55, 540, 370]);
tbl = uitable(fig, 'Position', [30, 5, 1140, 45]);
txt = uitextarea(fig, 'Position', [30, 440, 1140, 38]);

ui = struct('axB', ax1, 'axDAF', ax2, 'axTau', ax3, 'axErr', ax4, ...
    'table', tbl, 'summary', txt);

fprintf('\n--- Calling render ---\n');
try
    render_boley_screening_v22(r, ui);
    fprintf('Render OK\n');
catch ME
    fprintf('RENDER ERROR: %s\n', ME.message);
    fprintf('Stack: %s line %d\n', ME.stack(1).name, ME.stack(1).line);
end

%% Check each axis
axes_list = {ax1, ax2, ax3, ax4};
axis_names = {'(a) Boley', '(b) DAF', '(c) Tau', '(d) Audit'};
for i = 1:4
    ax = axes_list{i};
    ch = allchild(ax);
    fprintf('\n%s: %d children, Visible=%d', axis_names{i}, numel(ch), strcmp(ax.Visible,'on'));
    if ~isempty(ax.Title.String)
        fprintf('\n  Title: %s', ax.Title.String);
    end
    % Check for text objects
    txts = findall(ax, 'Type', 'text');
    fprintf('\n  Text objects: %d', numel(txts));
    for j = 1:min(3, numel(txts))
        if ischar(txts(j).String) || isstring(txts(j).String)
            fprintf('\n    [%d] %s', j, char(txts(j).String));
        end
    end
    % Check for line objects
    lines = findall(ax, 'Type', 'line');
    fprintf('\n  Line objects: %d', numel(lines));
    % X/Y limits
    try
        fprintf('\n  XLim=[%.2g, %.2g] YLim=[%.2g, %.2g]', ax.XLim(1), ax.XLim(2), ax.YLim(1), ax.YLim(2));
    catch
        fprintf('\n  XLim/YLim: not set');
    end
end

close(fig);
fprintf('\n\n=== Diagnosis complete ===\n');

function p = local_bp()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.cross_section_type='closed';
end
