function eb = compute_effective_boley_analytical(params, f1)
% [v21] delegates to evaluate_boley(). Field names preserved for backward compatibility.
try
    modal = solve_structural_modes(params);
    b = evaluate_boley(params, modal);
    % Map v21 field names to old field names
    eb.tau_th = b.tau_th_classical;
    eb.tau_th_theory = b.tau_th_classical;
    eb.tau_r = b.tau_r;
    eb.tau_eff = b.tau_eff_analytical;
    eb.B_classical = b.B_classical;
    eb.B_effective = b.B_effective_analytical;
    eb.DAF_classical = b.DAF_theory_classical;
    eb.DAF_effective = b.DAF_theory_analytical;
    eb.f1 = b.f1;
    eb.omega1 = b.omega1;
    eb.T_ss = b.T_ss;
    eb.response_type = b.response_type;
    eb.ratio_Beff_Bcla = b.B_effective_analytical / max(b.B_classical, 1e-6);
    eb.is_calibrated = b.is_calibrated;
    eb.calib_factor = b.calib_factor;
    eb.material_name = b.material_name;
    eb.use_temp_dep = b.use_temp_dep;
    eb.T_eval = b.T_eval;
catch
    eb = compute_effective_boley_analytical_fallback(params, f1);
end
end
function eb=compute_effective_boley_analytical_fallback(params,f1)
eb=struct();r=params.rho;c=params.c;k=params.k;d=params.d;t=params.thick;eps=params.epsilon;T0=params.T0;R=d/2;sig=5.67e-8;o1=2*pi*f1;tc=r*c*R^2/k;a=0.5;I=params.heat_flux_max;T_s=a*I*0.866/(pi*eps*sig);T_ss=max((T_s+max(T0,2.7)^4)^0.25,T0+1);rc=4*sig*eps*T_ss^3/(r*c*t);if rc<1/tc*0.1;tt=tc;else;tt=1/(1/tc+rc);end;tr=100;if isfield(params,'heat_flux_rise_time');tr=params.heat_flux_rise_time;end;te=sqrt(tt^2+tr^2);eb.tau_th=tt;eb.tau_th_theory=tt;eb.tau_r=tr;eb.tau_eff=te;eb.B_classical=o1*tt;eb.B_effective=o1*te;eb.DAF_classical=1+1/sqrt(1+eb.B_classical^2);eb.DAF_effective=1+1/sqrt(1+eb.B_effective^2);eb.f1=f1;eb.omega1=o1;eb.T_ss=T_ss;if eb.B_effective>10;eb.response_type='quasi-static';elseif eb.B_effective>1;eb.response_type='transitional';else;eb.response_type='strong-dynamic';end;eb.ratio_Beff_Bcla=eb.B_effective/max(eb.B_classical,1e-6);eb.is_calibrated=false;eb.calib_factor=1;eb.material_name='User';eb.use_temp_dep=false;eb.T_eval=293;end
