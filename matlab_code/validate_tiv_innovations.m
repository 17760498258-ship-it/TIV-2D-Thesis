%% validate_tiv_innovations.m — Validation for Innovation Modules 2 & 4
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
fprintf('=== TIV Innovation Validation ===\n\n');

p = local_tiv_params();

%% Test 1: USF through tiv_innovation_core
fprintf('Test 1: USF via tiv_innovation_core...\n');
models = {'step', 'linear', 'sinusoidal', 'exponential'};
t_test = (0:0.5:500)';
for i = 1:4
    p_test = p; p_test.heat_flux_mode = models{i};
    q_test = compute_heat_flux_profile(t_test, p_test);
    inputData.heatFlux.t = t_test;
    inputData.heatFlux.q = q_test;
    r = tiv_innovation_core('spectral', p_test, inputData);
    fprintf('  %s: USF=%.4f, SOF=%.4f\n', models{i}, r.spectral.USF, r.spectral.SOF);
end

%% Test 2: Model probability
fprintf('\nTest 2: Model probability (Step)...\n');
q_step = p.heat_flux_max * (t_test >= 10);
inputData2.heatFlux.t = t_test;
inputData2.heatFlux.q = q_step;
r2 = tiv_innovation_core('probability', p, inputData2);
fprintf('  Posterior: Step=%.3f Ramp=%.3f Sine=%.3f Exp=%.3f\n', r2.modelProbability.posterior);
fprintf('  Best: %s\n', r2.modelProbability.bestModel);

%% Test 3: Risk analysis (small sample)
fprintf('\nTest 3: Risk analysis (5 samples, minimal)...\n');
opts_risk = struct('nSamples', 5, 'seed', 42, 'u_limit', 0.9);
r3 = tiv_innovation_core('risk', p, struct(), opts_risk);
fprintf('  Model-avg risk: %.4f, VaR95: %.4f, CVaR95: %.4f\n', ...
    r3.risk.modelAveragedRisk, r3.risk.VaR95, r3.risk.CVaR95);

%% Test 4: Verify existing functionality unaffected
fprintf('\nTest 4: Existing Boley computation unchanged...\n');
r_boley = compute_boley_screening_v22(p, struct('n_dense', 50));
fprintf('  tau_cond=%.4f, B_classical=%.4f, DAF=%.6f\n', ...
    r_boley.tau_cond, r_boley.B_classical, r_boley.DAF_classical);
assert(abs(r_boley.tau_cond - 25.2637) < 0.001, 'tau_cond changed!');
assert(abs(r_boley.B_classical - 8.8492) < 0.001, 'B_classical changed!');
fprintf('  Regression PASS — existing results unchanged\n');

fprintf('\n=== All tests completed ===\n');
fprintf('Status: METHOD VALIDATION\n');
fprintf('Not validated against experimental data.\n');

function p = local_tiv_params()
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235; p.ne = 10;
p.A = pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip = 5; p.Jtip = 200;
p.E = 193e9; p.rho = 7010; p.nu = 0.3; p.G = p.E/(2*(1+p.nu)); p.mu = 0.02;
p.c = 502; p.k = 16.61; p.alpha = 1.613e-5; p.epsilon = 0.13; p.T0 = 173;
p.dt = 0.1; p.t_end = 500; p.is_coupled = true;
p.heat_flux_mode = 'sinusoidal'; p.heat_flux_max = 1372;
p.heat_flux_rise_time = 100; p.heat_flux_start_time = 10;
p.heat_flux_cyclic = false; p.cross_section_type = 'closed';
p.vsun = [1; 0; sqrt(3)]; p.vsun = p.vsun / norm(p.vsun);
p.include_gravity = false; p.g = 9.81;
p.gravity_test_mode = 'orbit'; p.gravity_direction = [0; -1; 0];
p.orbit_period = 5400; p.shadow_ratio = 0.35;
p.orbit_preset = 'manual'; p.penumbra_s = 10;
p.material_name = 'User'; p.use_temp_dependent = false;
end
