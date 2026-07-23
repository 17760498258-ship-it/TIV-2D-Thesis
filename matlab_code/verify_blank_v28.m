addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_bp();
r = compute_boley_screening_v22(p, struct('n_dense', 50));

fig = uifigure('Visible', 'off');
g = uigridlayout(fig, [2,2]);
ax1 = uiaxes(g); ax2 = uiaxes(g); ax3 = uiaxes(g); ax4 = uiaxes(g);
ui = struct('axB',ax1,'axDAF',ax2,'axTau',ax3,'axErr',ax4,'table',uitable(fig),'summary',uitextarea(fig));
render_boley_screening_v22(r, ui);

fprintf('=== Grid Check ===\n');
axes_list = {ax1, ax2, ax3, ax4};
names = {'(a)','(b)','(c)','(d)'};
all_ok = true;
for i = 1:3  % only check (a)(b)(c)
    ax = axes_list{i};
    ok = strcmp(ax.XGrid,'off') && strcmp(ax.YGrid,'off') && ...
         strcmp(ax.XMinorGrid,'off') && strcmp(ax.YMinorGrid,'off');
    fprintf('%s: XGrid=%s YGrid=%s XMinor=%s YMinor=%s Color=[%.0f %.0f %.0f] -> %s\n',...
        names{i}, ax.XGrid, ax.YGrid, ax.XMinorGrid, ax.YMinorGrid, ...
        ax.Color(1), ax.Color(2), ax.Color(3), iif28(ok,'OK','FAIL'));
    if ~ok, all_ok = false; end
end
fprintf('\nRegression: tau=%.4f B=%.4f DAF=%.6f\n', r.tau_cond, r.B_classical, r.DAF_classical);
fprintf('ALL: %s\n', iif28(all_ok,'PASS','FAIL'));
close(fig);

function p = local_bp()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.cross_section_type='closed';
end
function s = iif28(c,t,f)
if c, s = t; else, s = f; end
end
