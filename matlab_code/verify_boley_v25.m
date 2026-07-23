addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_boley_params();

%% Regression tests
fprintf('=== Boley v25 Regression ===\n');
r = evaluate_boley_v25(p);
fprintf('f1 = %.6f Hz (target: 0.055747)\n', r.modal.f1_hz);
fprintf('tau_cond = %.4f s (target: 25.2637)\n', r.classical.tau_cond_s);
fprintf('B_classical = %.4f (target: 8.8492)\n', r.classical.B);
fprintf('DAF_classical = %.6f (target: 1.1123)\n', r.classical.DAF_step);
fprintf('tau_r = %.1f s\n', r.rss_engineering.tau_r_s);
fprintf('tau_RSS_eng = %.4f s (target: 103.14)\n', r.rss_engineering.tau_s);
fprintf('B_RSS_eng = %.4f (target: 36.13)\n', r.rss_engineering.B);
fprintf('DAF_RSS_eng = %.6f (target: 1.0277)\n', r.rss_engineering.DAF_screening);
fprintf('Region = %s (%s)\n', r.rss_engineering.region, r.rss_engineering.region_code);

%% B=10 boundary test
fprintf('\n--- B=10 Boundary ---\n');
p2 = p; p2.heat_flux_rise_time = 13.2968;
r2 = evaluate_boley_v25(p2);
fprintf('tau_r=%.4f → B_RSS=%.4f → region=%s\n', 13.2968, r2.rss_engineering.B, r2.rss_engineering.region);

p3 = p; p3.heat_flux_rise_time = 100;
r3 = evaluate_boley_v25(p3);
fprintf('tau_r=100 → B_RSS=%.4f → region=%s\n', r3.rss_engineering.B, r3.rss_engineering.region);

%% Step limit
fprintf('\n--- Step Limit ---\n');
p_step = p; p_step.heat_flux_rise_time = 0; p_step.heat_flux_mode = 'constant';
r_step = evaluate_boley_v25(p_step);
fprintf('tau_r=0 → tau_RSS=%.4f = tau_cond → B_RSS=%.4f = B_classical\n', r_step.rss_engineering.tau_s, r_step.rss_engineering.B);

%% Radiation OFF: T_rad has no effect
fprintf('\n--- Radiation OFF check ---\n');
r_off1 = evaluate_boley_v25(p, struct('include_radiation',false,'T_rad_ref',293));
r_off2 = evaluate_boley_v25(p, struct('include_radiation',false,'T_rad_ref',500));
fprintf('T_rad=293 vs 500 with radiation OFF: B_RSS=%.4f vs %.4f (must be equal)\n', r_off1.rss_engineering.B, r_off2.rss_engineering.B);

%% Cross-module consistency
fprintf('\n--- Cross-module ---\n');
r_boley_page = compute_boley_screening_v22(p, struct('n_dense',50));
fprintf('Boley page f1=%.6f, v25 f1=%.6f (must match)\n', r_boley_page.modal.f1_hz, r.modal.f1_hz);
fprintf('Boley page B_cla=%.4f, v25 B_cla=%.4f (must match)\n', r_boley_page.B_classical, r.classical.B);

%% GUI
fprintf('\n--- GUI ---\n');
try, ThermalResponseAnalysisSystem_v22(); pause(2); close(findall(0,'Type','figure')); fprintf('GUI_OK\n');
catch ME, fprintf('GUI_ERR: %s\n', ME.message); end

function p = local_boley_params()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.heat_flux_start_time=0;
p.heat_flux_cyclic=false; p.cross_section_type='closed';
end
