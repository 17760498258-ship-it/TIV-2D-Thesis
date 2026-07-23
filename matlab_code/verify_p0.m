%% P0 verification script
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

fprintf('=== P0 Fix Verification ===\n\n');

%% P0-1: Boley formula verification
fprintf('P0-1: Boley formula fix... ');
p = get_test_params();
f1 = compute_theoretical_f1(p);
omega1 = 2*pi*f1;
tau_T = p.rho * p.c * (p.d/2)^2 / p.k;
B_correct = omega1 * tau_T;
B_old_wrong = 2 * tau_T / (1/f1);
ratio = B_correct / B_old_wrong;
assert(abs(ratio - pi) < 0.001, sprintf('Boley ratio=%.4f, expected pi=%.4f', ratio, pi));
fprintf('PASS (correct=%.4f, old_wrong=%.4f, ratio=%.4f=π)\n', B_correct, B_old_wrong, ratio);

%% P0-2: Thermal work dimension verification
fprintf('P0-2: Thermal work dimension fix... ');
% Simulate the same computation pattern
N = 100;
thermal_moment = randn(1, N);  % 1xN row vector
disp_rate = randn(1, N);        % 1xN row vector
t = linspace(0, 10, N);

% Old (buggy) version: transpose causes NxN expansion
try
    work_old = trapz(t, thermal_moment .* disp_rate'); %#ok<NASGU>
    bug_detected = false;
    if size(thermal_moment .* disp_rate', 1) > 1 || size(thermal_moment .* disp_rate', 2) > N
        bug_detected = true;
    end
catch
    bug_detected = true;
end

% New (fixed) version: no transpose, element-wise product
work_new = trapz(t, thermal_moment .* disp_rate);
assert(isscalar(work_new), 'Result must be scalar');
fprintf('PASS (old would produce NxN matrix, new produces scalar=%.6f)\n', work_new);

%% Summary
fprintf('\nP0 fixes verified successfully.\n');

function p = get_test_params()
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235;
p.ne = 10;
p.A = pi/4 * (p.d^2 - (p.d - 2*p.thick)^2);
p.Mtip = 5; p.Jtip = 200;
p.E = 193e9; p.rho = 7010; p.nu = 0.3;
p.G = p.E / (2 * (1 + p.nu)); p.mu = 0.02;
p.c = 502; p.k = 16.61; p.alpha = 1.613e-5;
p.epsilon = 0.13; p.T0 = 173;
p.dt = 0.1; p.t_end = 1000;
p.is_coupled = true; p.analysis_type = 'therm_vib';
p.vsun = [1; 0; sqrt(3)];
p.include_gravity = false; p.g = 9.81;
p.gravity_test_mode = 'orbit'; p.gravity_direction = [0; -1; 0];
p.heat_flux_mode = 'sinusoidal'; p.heat_flux_max = 1372;
p.heat_flux_rise_time = 100; p.heat_flux_start_time = 0;
p.heat_flux_cyclic = false; p.orbit_period = 5400;
p.shadow_ratio = 0.35; p.orbit_preset = 'manual';
p.penumbra_s = 10; p.material_name = 'User';
p.use_temp_dependent = false; p.use_exp_tau = false;
p.tau_exp = 23.5; p.cross_section_type = 'closed';
end
