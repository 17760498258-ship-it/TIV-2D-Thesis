addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
try rmpath(genpath(fullfile(pwd,'legacy_disabled'))); catch, end
p = local_bp();

%% Compute
r = compute_boley_screening_v22(p, struct('n_dense',50));
fprintf('tau_cond=%.4f B=%.4f DAF=%.6f\n', r.tau_cond, r.B_classical, r.DAF_classical);

%% Render test with grid layout
fig = uifigure('Visible','off');
g = uigridlayout(fig, [2,2]);
ax1 = uiaxes(g); ax2 = uiaxes(g); ax3 = uiaxes(g); ax4 = uiaxes(g);
tbl = uitable(fig); txt = uitextarea(fig);
ui = struct('axB',ax1,'axDAF',ax2,'axTau',ax3,'axErr',ax4,'table',tbl,'summary',txt);
render_boley_screening_v22(r, ui);
fprintf('Render grid: OK\n');
fprintf('FontSize: ax=%.0f, title=%.0f Bold, label=%.0f\n', ...
    ax1.FontSize, ax1.Title.FontSize, ax1.XLabel.FontSize);
fprintf('FontName: %s, LineWidth=%.1f, Box=%d\n', ax1.FontName, ax1.LineWidth, strcmp(ax1.Box,'on'));
for idx = 1:4
    ax_cell = {ax1,ax2,ax3,ax4};
    ax = ax_cell{idx};
    fprintf('ax%d: children=%d XScale=%s YScale=%s\n', idx, numel(allchild(ax)), ax.XScale, ax.YScale);
end
close(fig);

%% GUI
fprintf('\n--- GUI ---\n');
try
    ThermalResponseAnalysisSystem_v22(); pause(2);
    f_all = findall(0,'Type','figure'); close(f_all(1));
    fprintf('GUI_OK\n');
catch ME, fprintf('GUI_ERR: %s\n', ME.message); end

function p = local_bp()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.cross_section_type='closed';
end
