function eb = compute_effective_boley_analytical(params, f1)
%COMPUTE_EFFECTIVE_BOLEY_ANALYTICAL Backward-compatible Boley field adapter.
%
% The audited modal solver is authoritative. The optional legacy f1 input
% is retained only for compatibility and is reported when it disagrees; it
% is never used as a silent fallback.

if nargin < 2
    f1 = NaN;
end
modal = solve_structural_modes(params);
b = evaluate_boley(params, modal);

eb = struct();
eb.tau_th = b.tau_th_classical;
eb.tau_th_theory = b.tau_th_classical;
eb.tau_th_combined = b.tau_th_combined;
eb.tau_r = b.tau_r;
eb.tau_eff = b.tau_eff_analytical;
eb.B_classical = b.B_classical;
eb.B_reference = b.B_reference;
eb.B_effective = b.B_effective_analytical;
eb.DAF_classical = b.DAF_theory_classical;
eb.DAF_reference = b.DAF_theory_reference;
eb.DAF_effective = b.DAF_theory_analytical;
eb.f1 = b.f1;
eb.omega1 = b.omega1;
eb.T_ss = b.T_ss;
eb.response_type = b.response_type;
eb.ratio_Beff_Bcla = b.B_effective_analytical/max(b.B_classical,realmin);
eb.is_calibrated = b.is_calibrated;
eb.calib_factor = b.calib_factor;
eb.material_name = b.material_name;
eb.use_temp_dep = b.use_temp_dep;
eb.T_eval = b.T_eval;
eb.tau_source = b.tau_source;
eb.units = b.units;
eb.valid = all(isfinite([eb.tau_th,eb.tau_r,eb.tau_eff, ...
    eb.B_classical,eb.B_effective,eb.DAF_classical,eb.DAF_effective]));
eb.legacy_f1_supplied_Hz = f1;
if isfinite(f1) && f1 > 0
    eb.legacy_f1_relative_difference = abs(f1-eb.f1)/eb.f1;
else
    eb.legacy_f1_relative_difference = NaN;
end
eb.note = ['Frequency is resolved by solve_structural_modes, including tip ' ...
    'mass and tip rotational inertia. RSS effective time remains an engineering screening approximation.'];
end
