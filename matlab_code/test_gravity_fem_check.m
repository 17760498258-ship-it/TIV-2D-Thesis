%% Quick prestressed FEM check
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_default_params();
modal = solve_structural_modes(p);
result = compute_gravity_correction_v24(p, modal);

fprintf('=== Prestressed FEM Verification ===\n');
fprintf('Orbit f1: %.6f Hz\n\n', result.f_orbit_Hz);

for i = 1:length(result.configs)
    if result.has_prestressed_fem(i)
        fprintf('%s:\n', result.configs{i});
        fprintf('  Legacy f_gr = %.6f Hz\n', result.f_ground(i));
        fprintf('  FEM    f_gr = %.6f Hz\n', result.f_ground_fem(i));
        fprintf('  Error  = %.2f%%\n', result.legacy_fem_error_pct(i));
    end
end

fprintf('\n--- GUI ---\n');
try
    ThermalResponseAnalysisSystem_v22();
    pause(2);
    close(findall(0, 'Type', 'figure'));
    fprintf('GUI_OK\n');
catch ME
    fprintf('GUI_ERROR: %s\n', ME.message);
end

function p = local_default_params()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.analysis_type='therm_vib';
p.vsun=[1;0;sqrt(3)]; p.vsun=p.vsun/norm(p.vsun);
p.include_gravity=false; p.g=9.81;
p.gravity_test_mode='orbit'; p.gravity_direction=[0;-1;0];
p.heat_flux_mode='sinusoidal'; p.heat_flux_max=1372;
p.heat_flux_rise_time=100; p.heat_flux_start_time=0;
p.heat_flux_cyclic=false; p.orbit_period=5400; p.shadow_ratio=0.35;
p.orbit_preset='manual'; p.penumbra_s=10; p.material_name='User';
p.cross_section_type='closed';
end
