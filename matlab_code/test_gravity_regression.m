%% test_gravity_regression.m — Gravity module regression baseline
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
fprintf('=== Gravity Module Regression Baseline ===\n\n');

p = local_default_params();
modal = solve_structural_modes(p);
f_orbit = modal.frequencies(1);

fprintf('Orbit reference: f_orbit = %.6f Hz\n', f_orbit);

%% Key values
g = 9.81; Mtip = p.Mtip; beam_mass = p.rho * p.A * p.l;
P_tip_weight = Mtip * g;
W_beam = beam_mass * g;
P_eff_legacy = Mtip*g + beam_mass/2*g;
E_val = p.E; Iy = pi * p.d^3 * p.thick / 8;
P_cr = pi^2 * E_val * Iy / (4 * p.l^2);
f_vert_tension_legacy = sqrt(1 + P_eff_legacy/max(P_cr,1e-15)) * f_orbit;
Cf_go_legacy = f_orbit / f_vert_tension_legacy;

fprintf('\n=== Regression Values ===\n');
fprintf('f_orbit          = %.6f Hz  (target: ~0.055747)\n', f_orbit);
fprintf('P_tip_weight     = %.4f N  (Mtip*g = %d*%.2f)\n', P_tip_weight, Mtip, g);
fprintf('W_beam           = %.4f N  (m_beam*g = %.4f*%.2f)\n', W_beam, beam_mass, g);
fprintf('P_eff_legacy     = %.4f N  (Mtip*g + 0.5*m_beam*g)\n', P_eff_legacy);
fprintf('P_cr(Euler)      = %.4f N  (pi^2*E*Iy/(4*L^2))\n', P_cr);
fprintf('P_eff/P_cr       = %.4f\n', P_eff_legacy/P_cr);
fprintf('f_vert_tension   = %.6f Hz (beam-column)\n', f_vert_tension_legacy);
fprintf('Cf_go legacy     = %.4f  (f_orbit/f_ground)\n', Cf_go_legacy);
fprintf('Cf_og legacy     = %.4f  (f_ground/f_orbit)\n', 1/Cf_go_legacy);
fprintf('Cf*Cf_og         = %.6f  (target: 1.0)\n', Cf_go_legacy * (1/Cf_go_legacy));

%% Fan reference (independent)
fprintf('\nFan ref (independent, L=2.05m): f_gr=0.422 Hz, f_orb=0.188 Hz\n');
fprintf('  Cf_go = %.4f, Cf_og = %.4f\n', 0.188/0.422, 0.422/0.188);

%% Run compute_gravity_correction_v24
fprintf('\n--- compute_gravity_correction_v24 output ---\n');
result = compute_gravity_correction_v24(p, modal);
for i = 1:length(result.configs)
    fprintf('  %-20s valid=%d stab=%-15s Cf_go=%s\n', ...
        result.configs{i}, result.valid(i), result.stability_status{i}, ...
        iif_g(isfinite(result.Cf_go(i)), sprintf('%.4f',result.Cf_go(i)), 'N/A'));
end
fprintf('  status: %s\n', result.status);

%% Cross-module check: gravity f_orbit vs Boley f1
fprintf('\n--- Cross-module consistency ---\n');
r_boley = compute_boley_screening_v22(p, struct('n_dense',50));
fprintf('  Gravity f_orbit: %.6f Hz\n', f_orbit);
fprintf('  Boley f1:        %.6f Hz\n', r_boley.modal.f1_hz);
fprintf('  Material f1:     %.6f Hz\n', compute_theoretical_f1(p));
if abs(f_orbit - r_boley.modal.f1_hz) < 1e-6
    fprintf('  ✓ Cross-module consistent\n');
else
    fprintf('  ✗ MISMATCH!\n');
end

fprintf('\n=== Baseline established ===\n');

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
p.use_temp_dependent=false; p.use_exp_tau=false; p.tau_exp=23.5;
p.cross_section_type='closed';
end
function s=iif_g(c,t,f), if c; s=t; else; s=f; end; end
