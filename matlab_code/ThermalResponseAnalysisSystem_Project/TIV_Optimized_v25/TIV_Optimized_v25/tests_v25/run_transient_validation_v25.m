function R=run_transient_validation_v25()
%RUN_TRANSIENT_VALIDATION_V25 MATLAB-only validation of the time solver.
p=tiv_default_params_v25();R=struct();
[t,u,T0,Tcs,extra]=performThermalAnalysis_Enhanced_v25(p); %#ok<ASGLU>
assert(all(isfinite(u(:)))&&all(isfinite(T0(:)))&&all(isfinite(Tcs(:))),'Transient solver produced NaN/Inf.');
assert(isfield(extra,'displacement_info')&&isfield(extra.displacement_info,'tip_quasi_static'),'Missing quasi-static history.');
R.base=struct('t',t,'u',u,'T0',T0,'T_cs',Tcs,'extra',extra);
R.separation=compute_separation_comparison_v25(p);
R.growth=compute_growth_event_analysis_v25(p,solve_structural_modes_v25(p),struct('run_sweeps',false,'run_stability',true,'A_crit',NaN));
R.pass=true;fprintf('[TIV v25] Transient validation PASS.\n');
end
