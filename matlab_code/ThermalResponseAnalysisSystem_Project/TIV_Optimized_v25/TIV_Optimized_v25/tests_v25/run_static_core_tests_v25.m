function R=run_static_core_tests_v25()
%RUN_STATIC_CORE_TESTS_V25 Tests not requiring the long transient solver.
p=tiv_default_params_v25();R=struct();
% Modal residual and mesh reference
m=solve_structural_modes_v25(p,struct('n_modes',5));
assert(m.max_residual<1e-6,'Modal residual failed.');R.modal_f1=m.frequencies(1);R.modal_residual=m.max_residual;
% Boley step semantics and monotonic RSS
b=evaluate_boley_v25(p,m);assert(b.tau_r==0,'Step rise time must be zero.');
q=p;q.heat_flux_mode='linear';q.heat_flux_rise_time=100;bq=evaluate_boley_v25(q,m);
assert(bq.B_screening_RSS>=b.B_classical && bq.DAF_screening_RSS<=b.DAF_theory_classical,'Boley monotonicity failed.');
R.B_classical=b.B_classical;R.B_RSS_100=bq.B_screening_RSS;
% Orbit geometry
meo=orbit_presets_v25('MEO');assert(meo.umbra_s>2500&&meo.umbra_s<4000,'MEO umbra geometry out of expected range.');
assert(meo.penumbra_s>40&&meo.penumbra_s<90,'MEO single penumbra out of expected range.');R.MEO=meo;
% Heat flux: applied flux not double absorbed; albedo zero in umbra
r=orbit_presets_v25('LEO');pp=p;pp.orbit_preset='LEO';pp.heat_flux_cyclic=true;pp.use_multi_radiation=true;pp.flux_semantics='applied_boundary_flux';
t=0:0.5:r.period_s;[~,hi]=compute_heat_flux_profile_v25(t,pp);umbra=hi.solar_component==0;
assert(all(abs(hi.albedo_component(umbra))<1e-12),'Albedo must be zero in umbra.');R.radiation_ok=true;
% Gravity trend
G=compute_gravity_correction_v25(p,m);it=find(strcmp(G.cases,'vert_tension'));assert(G.f_ground(it)>G.f_orbit(it),'Tension should stiffen the vertical beam.');R.gravity=G;
% Separation exact synthetic reconstruction
fs=100;tt=(0:1/fs:100)';qs=2e-3*(1-exp(-tt/20));dyn=0.2e-3*sin(2*pi*0.2*tt);sep=compute_separation_metrics_v25(qs+dyn,qs,tt,NaN,struct('f1',0.2));
assert(sep.metric_valid,'Synthetic separation metric invalid.');R.separation=sep;
% Hub mode tracking and participation closure
hp=p;hp.use_hub_coupling=true;hp.I_hub=130;hp.k_sada=50;H=compute_hub_beam_v25(hp,m);
assert(H.valid && isfinite(H.freq_ratio),'Hub model invalid.');assert(H.participation_closure_error_pct<1e-6,'Hub participation closure failed.');R.hub=H;
% CLT symmetry
C=compute_composite_clt_v25();assert(all(C.valid),'CLT calculation failed.');assert(C.is_sym(3),'[0/90]s should be symmetric.');assert(~C.is_sym(6),'[0/90/0/90] should be nonsymmetric.');R.composite=C;
R.pass=true;fprintf('[TIV v25] Static core tests PASS.\n');
end
