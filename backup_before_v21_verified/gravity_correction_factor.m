function gcf = gravity_correction_factor(params, test_mode)
% [v21] delegates to gravity_correction_factor_v21(). Backward compatible wrapper.
try
    modal = solve_structural_modes(params);
    opt.mode = 'calibration';
    opt.test_mode = test_mode;
    g = gravity_correction_factor_v21(params, modal, opt);
    % Convert Cf -> old field names
    gcf.test_mode = g.test_mode;
    gcf.freq_correction = g.Cf;
    gcf.disp_correction = g.Cf^2;
    gcf.f_ground_est = g.f_ground;
    gcf.f_orbit_est = g.f_orbit;
    gcf.f_correction_ratio = g.Cf;
    gcf.mode_description = g.description;
catch
    gcf = gravity_correction_factor_fallback(params, test_mode);
end
end
function g=gravity_correction_factor_fallback(p,mode)
g=struct();g.test_mode=mode;l=p.l;d=p.d;t=p.thick;E=p.E;r=p.rho;Mtip=p.Mtip;A=pi*d*t;Iy=pi*d^3*t/8;bm=r*A*l;me=0.236*bm+Mtip;o1=sqrt(3*E*Iy/(me*l^3));f1=o1/(2*pi);gv=9.81;P=bm*gv;Pc=pi^2*E*Iy/(4*l^2);fr=sqrt(1+P/max(Pc,1e-6));switch mode;case 'horizontal';g.f_correction_ratio=2.24;g.f_ground_est=f1/2.24;g.f_orbit_est=f1;g.mode_description='horizontal-Fan2020';case 'vertical';g.f_correction_ratio=fr;g.f_ground_est=f1/fr;g.f_orbit_est=f1;g.mode_description='vertical';case 'suspended';g.f_correction_ratio=0.98;g.f_ground_est=f1/0.98;g.f_orbit_est=f1;g.mode_description='suspended-Wang2022';otherwise;g.f_correction_ratio=1;g.f_ground_est=f1;g.f_orbit_est=f1;g.mode_description='orbit';end;g.freq_correction=g.f_correction_ratio;g.disp_correction=g.f_correction_ratio^2;end
