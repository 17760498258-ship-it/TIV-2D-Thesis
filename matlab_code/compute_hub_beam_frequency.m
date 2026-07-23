function hb=compute_hub_beam_frequency(params,f1)
% [v22.1] delegates to compute_hub_beam_frequency_v22. NO silent fallback.
try
  modal=solve_structural_modes(params);
  hb=compute_hub_beam_frequency_v22(params,modal);
  % Ensure backward-compatible fields
  if ~isfield(hb,'has_hub_coupling'), hb.has_hub_coupling=hb.has_coupling; end
  if ~isfield(hb,'omega_hub'), hb.omega_hub=hb.f1_hub*2*pi; end
catch ME
  warning('[v22 Hub] FAILED: %s. DO NOT silently return freq_ratio=1.',ME.message);
  hb=initialize_hub_beam_result_v22();
  hb.valid=false; hb.used_fallback=true;
  hb.warnings{end+1}=sprintf('Hub solver failed: %s',ME.message);
  hb.model_level='failed';
end
end
