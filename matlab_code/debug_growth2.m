addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = debug_esc_params2();
modal = solve_structural_modes(p);
opts = struct('run_sweeps',false,'run_stability',false,'run_numerics',false,...
    'A_crit',NaN,'threshold_source','undefined');
r = compute_escape_analysis_v24(p, modal, opts);
fprintf('gamma=%.2e\n', r.gamma);
fprintf('regime=%s\n', r.regime);
fprintf('fit_valid=%d\n', r.fit_valid);
fprintf('cyc.n_cycles=%d\n', r.cyc.n_cycles);
fprintf('t_end=%.0f\n', r.t_end);
if isfield(r,'diag')
    for i=1:numel(r.diag)
        fprintf('diag: %s\n', r.diag{i});
    end
end
if isfield(r,'warning')
    for i=1:numel(r.warning)
        fprintf('warn: %s\n', r.warning{i});
    end
end
function p = debug_esc_params2()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.heat_flux_start_time=0;
p.heat_flux_cyclic=false; p.cross_section_type='closed';
end
