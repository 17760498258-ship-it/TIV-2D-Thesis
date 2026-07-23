function p=tiv_default_params_v25()
%TIV_DEFAULT_PARAMS_V25 Reproducible baseline matching the GUI defaults.
p=struct();p.l=5.91;p.d=0.02184;p.thick=0.000235;p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2);p.Mtip=5;p.Jtip=200;
p.E=193e9;p.rho=7010;p.nu=0.3;p.G=p.E/(2*(1+p.nu));p.mu=0.02;
p.c=502;p.k=16.61;p.alpha=1.613e-5;p.epsilon=0.13;p.alpha_solar=0.5;
p.T0=173;p.dt=0.1;p.t_end=1000;p.use_adaptive_dt=false;p.is_coupled=true;
p.analysis_type='热致振动分析';p.vsun=[1;0;sqrt(3)];p.include_gravity=false;p.g=9.81;
p.gravity_direction=[0;-1;0];p.gravity_test_mode='orbit';p.heat_flux_mode='constant';
p.heat_flux_max=1372;p.heat_flux_rise_time=100;p.heat_flux_start_time=0;p.heat_flux_cyclic=false;
p.orbit_period=5687;p.shadow_ratio=2146/5687;p.orbit_preset='manual';p.penumbra_s=9;
p.material_name='User';p.use_temp_dependent=false;p.use_exp_tau=false;p.tau_exp=NaN;
p.cross_section_type='closed';p.use_hub_coupling=false;p.I_hub=130;p.k_sada=50;
end
