%% verify_growth_v24.m — Growth/Event fix verification
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_esc_params();
modal = solve_structural_modes(p);
opts = struct('run_sweeps',true,'run_stability',false,'run_numerics',false,...
    'A_crit',NaN,'threshold_source','undefined');
r = compute_escape_analysis_v24(p, modal, opts);

fprintf('=== Growth/Event Fix Verification ===\n');
fprintf('gamma = %.2e [%.2e, %.2e] 1/s\n', r.gamma, r.gamma_CI_low, r.gamma_CI_high);
fprintf('gamma10 = %.2f%%\n', r.gamma10_pct);
fprintf('R2 = %.4f\n', r.R2);
fprintf('regime = %s  (was limit_cycle before fix)\n', r.regime);
fprintf('event_observed = %d, censored = %d\n', r.event_observed, r.censored);
fprintf('A_crit = %.1f mm, threshold = %s\n', r.A_crit*1000, r.threshold_source);

if isfield(r.sweep, 'q_gamma0_interp')
    fprintf('q_gamma0_interp = %.0f W/m2 (was q_cr)\n', r.sweep.q_gamma0_interp);
end
if isfield(r.sweep, 'zeta_gamma0_interp')
    fprintf('zeta_gamma0_interp = %.4f (was zeta_cr)\n', r.sweep.zeta_gamma0_interp);
end

fprintf('\n--- GUI ---\n');
try
    ThermalResponseAnalysisSystem_v22();
    pause(3);
    close(findall(0, 'Type', 'figure'));
    fprintf('GUI_OK\n');
catch ME
    fprintf('GUI_ERR: %s\n', ME.message);
end

function p = local_esc_params()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.heat_flux_start_time=0;
p.heat_flux_cyclic=false; p.cross_section_type='closed';
p.vsun=[1;0;sqrt(3)]; p.vsun=p.vsun/norm(p.vsun);
p.include_gravity=false; p.g=9.81; p.gravity_test_mode='orbit';
end
