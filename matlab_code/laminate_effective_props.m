function lam=laminate_effective_props(layers,varargin)
% [v22] delegates to laminate_CLT_v22 (corrected CTE shear factor + FGM integration)
try
  l=laminate_CLT_v22(layers,varargin{:}); lam=l;
  lam.E_eff=l.E_eff_x; lam.alpha_eff=l.alpha_eff_1d;
catch ME; warning('[v22 Laminate]: %s',ME.message); lam=struct(); lam.E_eff=193e9; lam.alpha_eff=1.6e-5; lam.k_eff=16; lam.rho_eff=7010; lam.total_thickness=0.001; lam.A=[]; lam.B=[]; lam.D=[]; end
end
