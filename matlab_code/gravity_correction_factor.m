function gcf=gravity_correction_factor(params,test_mode)
% [v22] delegates to gravity_correction_factor_v22_fixed
% STRICT: No force-calibration. Uses prestressed_fem by default.
try
  modal=solve_structural_modes(params);
  gcf=gravity_correction_factor_v22_fixed(params,modal,test_mode);
  % Backward-compatible aliases
  gcf.f_correction_ratio=gcf.Cf; gcf.freq_correction=gcf.Cf;
  gcf.f_orbit_est=gcf.f_orbit; gcf.f_ground_est=gcf.f_ground;
  gcf.mode_description=gcf.description;
  % REMOVED: disp_correction = Cf^2 (no physical basis)
catch ME
  warning('[v22 Gravity] %s. Returning Cf=1 with error flag.',ME.message);
  gcf=struct(); gcf.Cf=1; gcf.f_orbit=0; gcf.f_ground=0; gcf.valid=false;
  gcf.used_fallback=true; gcf.warning=ME.message;
  gcf.f_correction_ratio=1; gcf.freq_correction=1;
  gcf.f_orbit_est=0; gcf.f_ground_est=0; gcf.f_orbit_est=0; gcf.f_ground_est=0;
  gcf.mode_description=sprintf('FAILED: %s',ME.message);
end
end
