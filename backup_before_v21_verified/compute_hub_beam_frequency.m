function hb = compute_hub_beam_frequency(params, f1_cantilever)
% [v21] delegates to compute_hub_beam_frequency_v21(). Fixes dimensional inconsistency.
try
    modal = solve_structural_modes(params);
    h = compute_hub_beam_frequency_v21(params, modal);
    hb = h;
    % Backward-compatible field aliases
    hb.has_hub_coupling = h.has_coupling;
    hb.omega_hub = h.omega_hub;
    hb.B_ratio = h.freq_ratio;
    if isfield(hb,'stability_note'); else; hb.stability_note = h.stability_note; end
catch
    hb = compute_hub_beam_frequency_fallback(params, f1_cantilever);
end
end
function hb=compute_hub_beam_frequency_fallback(params,f1)
hb=struct();hb.has_hub_coupling=false;hb.f1_hub=f1;hb.freq_ratio=1;hb.B_ratio=1;hb.stability_note='fallback-cantilever';hb.I_hub=0;hb.k_sada=Inf;hb.omega_hub=2*pi*f1;E=params.E;r=params.rho;l=params.l;d=params.d;t=params.thick;A=pi*d*t;Iy=pi*d^3*t/8;kb=3*E*Iy/l^3;hb.k_beam_tip=kb;hb.k_total=kb;end
