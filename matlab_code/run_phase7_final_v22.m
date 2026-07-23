%% Phase 7: Final v22 validation — all modules
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
diary('D:\CC——matlab\TIV_manuscript_Code\matlab_code\v22_final_test_log.txt');
fprintf('========================================\n');
fprintf('  v22 FINAL VALIDATION: %s\n', datestr(now));
fprintf('========================================\n\n');
pass = 0; fail = 0;

%% Setup baseline
pp=struct(); pp.l=5.91; pp.d=0.02184; pp.thick=0.000235; pp.ne=10;
pp.E=193e9; pp.rho=7010; pp.nu=0.3; pp.Mtip=5; pp.Jtip=200;
pp.c=502; pp.k=16.61; pp.alpha=1.613e-5; pp.epsilon=0.13;
pp.T0=173; pp.heat_flux_max=1372; pp.heat_flux_rise_time=100;
pp.heat_flux_mode='constant'; pp.heat_flux_start_time=0;
pp.vsun=[-1;0;sqrt(3)]; pp.material_name='User';
pp.use_temp_dependent=false; pp.mu=0.02; pp.t_end=50; pp.dt=1.0;

%% T1: Section properties (exact annular)
fprintf('T1: Section... ');
[pp,~]=validate_and_normalize_params_v22(pp);
section=compute_annular_section_v22(pp.d,pp.thick);
assert(abs(section.A-1.5950e-5)<1e-9); fprintf('PASS (A=%.4e m2)\n',section.A); pass=pass+1;

%% T2: Modal (frequency convergence)
fprintf('T2: Modal... ');
m=solve_structural_modes(pp);
f1=m.frequencies(1);
assert(abs(f1-0.055747)<0.001); fprintf('PASS (f1=%.6f Hz)\n',f1); pass=pass+1;

%% T3: Boley (definitions separated)
fprintf('T3: Boley... ');
b=evaluate_boley(pp,m);
assert(b.B_classical>0); assert(b.DAF_theory_classical>=1);
assert(isfield(b,'B_effective_analytical')); assert(isfield(b,'B_effective_fem'));
fprintf('PASS (B=%.2f DAF=%.4f type=%s)\n',b.B_classical,b.DAF_theory_classical,b.response_type); pass=pass+1;

%% T4: Damping (Rayleigh)
fprintf('T4: Damping... ');
d=build_rayleigh_damping(m,pp);
assert(abs(d.zeta1-0.02)<0.001); fprintf('PASS (zeta1=%.4f)\n',d.zeta1); pass=pass+1;

%% T5: Radiation (three-source separation)
fprintf('T5: Radiation... ');
pp5=pp; pp5.orbit_preset='LEO'; pp5.orbit_period=5687; pp5.shadow_ratio=2146/5687; pp5.penumbra_s=9;
flux5=build_radiation_history_v22(pp5,0:100:11374);
assert(all(flux5.Qa(flux5.in_shadow)==0));
fprintf('PASS (Qs=%.0f Qe=%.0f Qa=%.0f, albedo=0 in umbra)\n',max(flux5.Qs),max(flux5.Qe),max(flux5.Qa)); pass=pass+1;

%% T6: Separation (transient > steady)
fprintf('T6: Separation... ');
t6=(0:0.1:200)'; u_qs6=0.01*(1-exp(-t6/30)); u_dyn6=0.003*sin(2*pi*0.3*t6).*exp(-t6/60);
opts6.f1=0.3; opts6.heat_flux_start_time=0; opts6.heat_flux_rise_time=30;
s6=compute_separation_metrics(u_qs6+u_dyn6,u_qs6,t6,NaN,opts6);
assert(s6.transient.RMS_dynamic>s6.steady.RMS_dynamic);
fprintf('PASS (trans=%.4f steady=%.4f)\n',s6.transient.RMS_dynamic,s6.steady.RMS_dynamic); pass=pass+1;

%% T7: Sensitivity (three-level)
fprintf('T7: Sensitivity... ');
sens7=compute_sensitivity_v22(pp,m);
assert(isfield(sens7,'pass_through')); assert(isfield(sens7,'S_B'));
fprintf('PASS (L1=%d/14 L2 top=%s)\n',sum(sens7.pass_through),sens7.param_names{sens7.ranking_B(1)}); pass=pass+1;

%% T8: CLT (symmetric B≈0)
fprintf('T8: CLT... ');
layup={0,0.1,'CFRP';90,0.1,'CFRP';90,0.1,'CFRP';0,0.1,'CFRP'};
l8=laminate_CLT_v22(layup);
assert(l8.B_norm<1e-6 && l8.is_symmetric);
fprintf('PASS (B_norm=%.1e sym=%d)\n',l8.B_norm,l8.is_symmetric); pass=pass+1;

%% T9: Hub-Beam (M_HB positive definite)
fprintf('T9: Hub-Beam... ');
ph9=pp; ph9.use_hub_coupling=true; ph9.k_sada=1e3; ph9.I_hub=100;
h9=compute_hub_beam_frequency_v22(ph9,m);
eigs9=eig(h9.M_HB);
assert(all(eigs9>0));
fprintf('PASS (M_HB min eig=%.2e n_modes=%d)\n',min(eigs9),h9.n_modes_used); pass=pass+1;

%% T10: Stability (classification)
fprintf('T10: Stability... ');
pp10=pp; pp10.t_end=200;
r10=run_tiv_case_v22(pp10);
stab10=evaluate_stability_v22(r10.dynamic,m,pp10);
assert(isfield(stab10,'type') && isfield(stab10,'is_stable'));
fprintf('PASS (type=%s growth=%.6f)\n',stab10.type,stab10.growth_rate); pass=pass+1;

%% T11: GUI launch
fprintf('T11: GUI... ');
try
    ThermalResponseAnalysisSystem_v22();
    figs=findall(0,'Type','figure');
    assert(~isempty(figs));
    guiFig=figs(end);
    assert(contains(guiFig.Name,'v22'));
    close(guiFig);
    fprintf('PASS\n'); pass=pass+1;
catch ME
    fprintf('FAIL: %s\n',ME.message); fail=fail+1;
end

%% T12: Orbit (no hardcoded risk)
fprintf('T12: Orbit... ');
o12=orbit_presets('LEO');
assert(~isfield(o12,'tiv_severity'));
assert(isfield(o12,'data_source'));
fprintf('PASS\n'); pass=pass+1;

%% SUMMARY
fprintf('\n========================================\n');
fprintf('  v22 FINAL: %d PASS, %d FAIL\n', pass, fail);
if fail==0; fprintf('  *** v22 VERIFIED ***\n'); end
fprintf('========================================\n');
diary off;
