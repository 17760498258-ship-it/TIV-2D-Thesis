addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_bp();
r = compute_boley_screening_v22(p, struct('n_dense',50));
fprintf('audit_passed=%d fem_avail=%d B_cla=%.4f\n', r.audit.passed, r.fem.available, r.B_classical);

fig = uifigure('Visible','off');
ax = uiaxes(fig);
ui = struct('axB',uiaxes(fig),'axDAF',uiaxes(fig),'axTau',uiaxes(fig),...
    'axErr',ax,'table',uitable(fig),'summary',uitextarea(fig));
render_boley_screening_v22(r, ui);
txt_objs = findall(ax, 'Type', 'text');
fprintf('Figure (d) text objects: %d\n', numel(txt_objs));
for i = 1:min(8, numel(txt_objs))
    fprintf('  [%d] %s\n', i, txt_objs(i).String);
end
close(fig);

fprintf('\n--- GUI ---\n');
try
    ThermalResponseAnalysisSystem_v22(); pause(2);
    close(findall(0,'Type','figure')); fprintf('GUI_OK\n');
catch ME, fprintf('GUI_ERR: %s\n', ME.message); end

function p = local_bp()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.cross_section_type='closed';
end
