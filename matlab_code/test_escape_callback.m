%% Test escape time callback specifically
restoredefaultpath;
workDir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code';
cd(workDir);
addpath(genpath(workDir));

fprintf('=== Testing escape callback path ===\n');

% Setup same params as GUI default
params.l = 5.91; params.d = 0.02184; params.thick = 0.000235; params.ne = 10;
params.A = pi/4 * (params.d^2 - (params.d - 2*params.thick)^2);  % [v21] exact annular
params.E = 193e9; params.rho = 7010; params.nu = 0.3; params.Mtip = 5; params.Jtip = 200;
params.c = 502; params.k = 16.61; params.alpha = 1.613e-5; params.epsilon = 0.13;
params.T0 = 173; params.dt = 0.1; params.t_end = 100;
params.heat_flux_max = 1372; params.heat_flux_rise_time = 100;
params.heat_flux_mode = 'constant'; params.heat_flux_start_time = 0;
params.material_name = 'User'; params.use_temp_dependent = false;
params.use_exp_tau = false; params.mu = 0.02;
params.vsun = [-1; 0; sqrt(3)]; params.is_coupled = true;
params.cross_section_type = 'closed'; params.include_gravity = false;
params.g = 9.81; params.gravity_test_mode = 'orbit';
params.orbit_preset = 'manual'; params.orbit_period = 5400;
params.shadow_ratio = 0.35; params.penumbra_s = 10;
params.analysis_type = 'TIV_analysis';
params.use_adaptive_dt = false;

% Test 1: Frequency
fprintf('\nTest 1: Frequency...\n');
f1 = compute_theoretical_f1(params);
fprintf('  f1 = %.6f Hz\n', f1);
assert(abs(f1 - 0.055747) < 0.001);

% Test 2: Hub-Beam
fprintf('\nTest 2: Hub-Beam...\n');
hb = compute_hub_beam_frequency(params, f1);
fprintf('  has_hub_coupling = %d\n', hb.has_hub_coupling);
fprintf('  f1_hub = %.6f Hz\n', hb.f1_hub);
assert(isfield(hb, 'has_hub_coupling'), 'has_hub_coupling field missing');
assert(isfield(hb, 'omega_hub'), 'omega_hub field missing');

% Test 3: Boley
fprintf('\nTest 3: Boley...\n');
eb = compute_effective_boley_analytical(params, f1);
fprintf('  B_classical = %.3f\n', eb.B_classical);
assert(eb.B_classical > 0, 'Boley must be positive');

% Test 4: Run short thermal simulation
fprintf('\nTest 4: Short thermal sim (t_end=50s)...\n');
params_short = params; params_short.t_end = 50;
try
    [~, u_fem, ~, ~, extra] = performThermalAnalysis_Enhanced(params_short);
    fprintf('  Simulation completed. u_fem size: %dx%d\n', size(u_fem,1), size(u_fem,2));
    fprintf('  PASS: performThermalAnalysis_Enhanced works\n');
catch ME
    fprintf('  ERROR: %s\n', ME.message);
    fprintf('  Stack:\n');
    for k = 1:min(5, length(ME.stack))
        fprintf('    %s:%d\n', ME.stack(k).name, ME.stack(k).line);
    end
end

fprintf('\n=== All tests complete ===\n');
