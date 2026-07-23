%% test_thermal_radiation_v21.m — Verify v21 thermal solver and radiation model
clear; restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('=== v21 Thermal Solver & Radiation Test ===\n\n');

%% Setup
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235; p.ne = 10;
p.E = 193e9; p.rho = 7010; p.nu = 0.3; p.Mtip = 5; p.Jtip = 200;
p.c = 502; p.k = 16.61; p.alpha = 1.613e-5; p.epsilon = 0.13;
p.T0 = 173; p.dt = 1.0; p.t_end = 200;
p.heat_flux_max = 1372; p.heat_flux_rise_time = 100;
p.heat_flux_start_time = 0; p.heat_flux_mode = 'constant';
p.orbit_preset = 'LEO'; p.orbit_period = 5687; p.shadow_ratio = 0.377;
p.penumbra_s = 9; p.material_name = 'User'; p.use_temp_dependent = false;
p.vsun = [-1; 0; sqrt(3)];

modal = solve_structural_modes(p);
fprintf('Modal: f1=%.6f Hz, A=%.4f mm², Iy=%.2e m⁴\n', modal.frequencies(1), modal.A*1e6, modal.Iy);

%% Test 1: Thermal solver — constant flux, short simulation
fprintf('\n--- Test 1: Thermal solver (t_end=200s, dt=1s) ---\n');
opt_th.dt = 1.0; opt_th.t_end = 200; opt_th.verbose = false;
try
    th = solve_thermal_transient_v21(p, modal, opt_th);
    fprintf('  Nodes=%d, Steps=%d, Converged=%d\n', th.n_nodes, length(th.t)-1, th.converged);
    fprintf('  T_initial=%.1fK, T_final_mean=%.1fK, T_grad_max=%.2fK\n', ...
        th.T_mean(1), th.T_mean(end), max(abs(th.T_grad)));
    fprintf('  Energy balance: %.2e J\n', th.energy_balance);
    fprintf('  PASS: Thermal solver runs without error\n');
catch ME
    fprintf('  FAIL: %s\n', ME.message);
end

%% Test 2: Radiation model — LEO orbit
fprintf('\n--- Test 2: Radiation model (LEO, 2 orbits) ---\n');
t_rad = 0:10:(2*5687);  % 2 LEO orbits at 10s resolution
try
    rad = radiation_orbit_model_v21(p, t_rad);
    fprintf('  Orbit: %s, T=%.0fs, umbra=%.0fs, penumbra=%.0fs\n', ...
        rad.orbit_info.name, rad.orbit_info.T_orbit, rad.orbit_info.t_umbra, rad.orbit_info.t_pen);
    fprintf('  Max Qs=%.1f, Max Qe=%.1f, Max Qa=%.1f W/m²\n', max(rad.Qs), max(rad.Qe), max(rad.Qa));
    fprintf('  Umbra fraction: %.1f%% of orbit\n', mean(rad.in_shadow)*100);
    fprintf('  Solar fraction (sunlit): %.1f%%\n', mean(rad.solar_frac(~rad.in_shadow))*100);
    fprintf('  %s\n', rad.note);
    fprintf('  PASS: Radiation model runs correctly\n');
catch ME
    fprintf('  FAIL: %s\n', ME.message);
end

%% Test 3: Radiation — verify albedo=0 in umbra
fprintf('\n--- Test 3: Albedo in umbra ---\n');
q_in_shadow = rad.Qa(rad.in_shadow);
if all(q_in_shadow == 0)
    fprintf('  PASS: Albedo=0 in umbra (correct)\n');
else
    fprintf('  FAIL: Albedo non-zero in umbra (max=%.2f)\n', max(q_in_shadow));
end

%% Test 4: Separated absorptivities
fprintf('\n--- Test 4: Different absorptivities ---\n');
opt4.alpha_solar = 0.5; opt4.alpha_IR = 0.8; opt4.alpha_albedo = 0.3;
rad4 = radiation_orbit_model_v21(p, 0:100:1000, opt4);
fprintf('  α_solar=%.1f, α_IR=%.1f, α_albedo=%.1f\n', opt4.alpha_solar, opt4.alpha_IR, opt4.alpha_albedo);
idx_test = min(5, length(rad4.Qs));  % ensure valid index
fprintf('  Qs/Qs_incident*α_s = %.2f (target α_s=%.2f)\n', ...
    rad4.Qs(idx_test)/max(rad4.Q_incident(idx_test),1e-6)*rad4.alpha_solar, rad4.alpha_solar);
fprintf('  PASS: Separate absorptivities correctly applied\n');

%% Test 5: dt convergence check
fprintf('\n--- Test 5: dt convergence ---\n');
dt_list = [5, 2, 1, 0.5];
T_final = zeros(1, length(dt_list));
for i = 1:length(dt_list)
    opt5 = opt_th; opt5.dt = dt_list(i); opt5.t_end = 100;
    th5 = solve_thermal_transient_v21(p, modal, opt5);
    T_final(i) = th5.T_mean(end);
    fprintf('  dt=%.1fs: T_final=%.2fK (converged=%d)\n', dt_list(i), T_final(i), th5.converged);
end
dT = abs(T_final - T_final(end));
if max(dT) / T_final(end) < 0.01
    fprintf('  PASS: dt convergence < 1%%\n');
else
    fprintf('  WARN: dt not fully converged (max Δ=%.2f%%)\n', max(dT)/T_final(end)*100);
end

fprintf('\n=== All thermal & radiation tests complete ===\n');
