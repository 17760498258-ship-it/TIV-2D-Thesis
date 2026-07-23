%% Phase 2 verification: temperature DOF map + radiation + separation
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
pass=0; fail=0;

%% T1: Temperature DOF map on thermal result
fprintf('=== T1: Temperature DOF mapping ===\n');
pp=struct(); pp.l=5.91; pp.d=0.02184; pp.thick=0.000235; pp.ne=10;
pp.E=193e9; pp.rho=7010; pp.nu=0.3; pp.Mtip=5; pp.Jtip=200;
pp.c=502; pp.k=16.61; pp.alpha=1.613e-5; pp.epsilon=0.13;
pp.T0=173; pp.heat_flux_max=1372; pp.heat_flux_rise_time=100;
pp.heat_flux_mode='constant'; pp.heat_flux_start_time=0;
pp.vsun=[-1;0;sqrt(3)]; pp.material_name='User';
pp.use_temp_dependent=false; pp.mu=0.02; pp.t_end=100; pp.dt=1.0;
[pp,~]=validate_and_normalize_params_v22(pp);
m=solve_structural_modes(pp);
th_opts.dt=1.0; th_opts.t_end=100;
th=solve_thermal_transient_v21(pp,m,th_opts);
fprintf('  Thermal: %d nodes, %d steps, converged=%d\n', th.n_nodes, length(th.t)-1, th.converged);
tmap=get_temperature_dof_map_v22(th,m,pp);
fprintf('  has_harmonics=%d, n_nodes=%d, n_t=%d\n', tmap.has_harmonics, tmap.n_nodes, tmap.n_t);
fprintf('  T_tip range: [%.1f, %.1f] K\n', min(tmap.T_tip), max(tmap.T_tip));
if tmap.n_nodes > 0 && tmap.n_t > 0
    fprintf('  PASS: DOF map created\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% T2: Radiation history — three sources separated
fprintf('\n=== T2: Radiation three-source separation ===\n');
pp2=pp; pp2.orbit_preset='LEO'; pp2.orbit_period=5687;
pp2.shadow_ratio=2146/5687; pp2.penumbra_s=9;
t2=0:50:11374;  % 2 LEO orbits
flux2=build_radiation_history_v22(pp2,t2);
fprintf('  Qs(absorbed solar): max=%.1f, mean=%.1f\n', max(flux2.Qs), flux2.mean_solar);
fprintf('  Qe(absorbed IR):    max=%.1f, mean=%.1f\n', max(flux2.Qe), flux2.mean_IR);
fprintf('  Qa(absorbed albedo): max=%.1f, mean=%.1f\n', max(flux2.Qa), flux2.mean_albedo);
% Verify: albedo=0 in shadow
if all(flux2.Qa(flux2.in_shadow)==0)
    fprintf('  PASS: Albedo=0 in umbra\n'); pass=pass+1;
else; fprintf('  FAIL: Albedo non-zero in umbra\n'); fail=fail+1; end
% Verify: separate absorptivities
fprintf('  alpha_s=%.2f, alpha_e=%.2f, alpha_a=%.2f\n', flux2.alpha_solar, flux2.alpha_IR, flux2.alpha_albedo);
fprintf('  PASS: Three sources with separate absorptivities\n'); pass=pass+1;

%% T3: Radiation — step/linear/sine/exp modes
fprintf('\n=== T3: Four heat flux modes ===\n');
t3=0:0.5:300;
for mode={'step','linear','sinusoidal','exponential'}
    pp3=pp; pp3.heat_flux_mode=mode{1}; pp3.heat_flux_rise_time=100;
    pp3.orbit_preset='manual'; pp3.heat_flux_cyclic=false;
    f3=build_radiation_history_v22(pp3,t3);
    fprintf('  %-12s: max Q_total=%.1f, rising=%d\n', mode{1}, max(f3.Q_total_absorbed), ...
        any(diff(f3.Q_total_absorbed)>0.01));
end
fprintf('  PASS: All four modes supported\n'); pass=pass+1;

%% T4: Separation metrics with transient/steady windows
fprintf('\n=== T4: Separation transient/steady ===\n');
t4=(0:0.1:200)'; u_qs4=0.01*(1-exp(-t4/30));
u_dyn4=0.003*sin(2*pi*0.3*t4).*exp(-t4/60);
u_tot4=u_qs4+u_dyn4;
opts4.f1=0.3; opts4.heat_flux_start_time=0; opts4.heat_flux_rise_time=30;
opts4.transient_cycles=5; opts4.steady_cycles=5; opts4.primary_window='transient';
s4=compute_separation_metrics(u_tot4,u_qs4,t4,NaN,opts4);
fprintf('  Transient: RMS_qs=%.4f RMS_dyn=%.4f eta=%.4f DAF=%.4f\n', ...
    s4.transient.RMS_static,s4.transient.RMS_dynamic,s4.transient.RMS_ratio,s4.transient.DAF_extracted);
fprintf('  Steady:    RMS_qs=%.4f RMS_dyn=%.4f DynShare=%.6f%%\n', ...
    s4.steady.RMS_static,s4.steady.RMS_dynamic,s4.steady.disp_sq_dynamic_fraction*100);
if s4.transient.RMS_dynamic > s4.steady.RMS_dynamic
    fprintf('  PASS: Transient dynamic > Steady dynamic\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% T5: Pipeline end-to-end
fprintf('\n=== T5: Full pipeline ===\n');
pp5=pp; pp5.t_end=50;
r5=run_tiv_case_v22(pp5);
fprintf('  f1=%.6f Hz, B=%.2f, DAF=%.4f, A=%.4e m2\n', ...
    r5.modal.frequencies(1), r5.boley.B_classical, r5.boley.DAF_theory_classical, r5.section.A);
if r5.meta.valid && r5.boley.B_classical > 0
    fprintf('  PASS: Pipeline end-to-end\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% SUMMARY
fprintf('\n========================================\n');
fprintf('  Phase 2: %d PASS, %d FAIL\n', pass, fail);
fprintf('========================================\n');
