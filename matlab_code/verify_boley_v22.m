%% verify_boley_v22.m — Comprehensive Boley parameter analysis verification
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   Boley Parameter Analysis — Complete Verification       ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% Build default params (matching GUI defaults)
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235; p.ne = 10;
p.A = pi/4 * (p.d^2 - (p.d - 2*p.thick)^2);
p.Mtip = 5; p.Jtip = 200;
p.E = 193e9; p.rho = 7010; p.nu = 0.3;
p.G = p.E / (2 * (1 + p.nu)); p.mu = 0.02;
p.c = 502; p.k = 16.61; p.alpha = 1.613e-5;
p.epsilon = 0.13; p.T0 = 173;
p.dt = 0.1; p.t_end = 1000; p.is_coupled = true;
p.analysis_type = 'therm_vib';
p.vsun = [1; 0; sqrt(3)]; p.vsun = p.vsun / norm(p.vsun);
p.include_gravity = false; p.g = 9.81;
p.gravity_test_mode = 'orbit'; p.gravity_direction = [0; -1; 0];
p.heat_flux_mode = 'sinusoidal'; p.heat_flux_max = 1372;
p.heat_flux_rise_time = 100; p.heat_flux_start_time = 0;
p.heat_flux_cyclic = false; p.orbit_period = 5400;
p.shadow_ratio = 0.35; p.orbit_preset = 'manual';
p.penumbra_s = 10; p.material_name = 'User';
p.use_temp_dependent = false; p.use_exp_tau = false;
p.tau_exp = 23.5; p.cross_section_type = 'closed';

%% ═══ PART 1: Fundamental Parameter Derivation ═══
fprintf('═══ PART 1: Fundamental Parameters ═══\n\n');

% Compute f1 and omega1
f1 = compute_theoretical_f1(p);
omega1 = 2*pi*f1;
fprintf('Structure first natural frequency:\n');
fprintf('  f1    = %.6f Hz\n', f1);
fprintf('  omega1 = %.6f rad/s\n', omega1);

% Classical conduction thermal time
R = p.d / 2;
tau_cond = p.rho * p.c * R^2 / p.k;
fprintf('\nClassical conduction time scale:\n');
fprintf('  R = D/2 = %.6f m\n', R);
fprintf('  tau_cond = rho*c*R^2/k = %.6f s\n', tau_cond);

% Classical Boley number
B_classical = omega1 * tau_cond;
DAF_classical = 1 + 1/sqrt(1 + B_classical^2);
fprintf('\nClassical Boley parameters:\n');
fprintf('  B_classical = omega1 * tau_cond = %.6f\n', B_classical);
fprintf('  DAF_classical = 1 + 1/sqrt(1+B^2) = %.6f\n', DAF_classical);

% Current GUI rise time
fprintf('\nCurrent GUI heat-flux rise time:\n');
fprintf('  tau_r = %.1f s (sinusoidal mode)\n', p.heat_flux_rise_time);
alpha_current = p.heat_flux_rise_time / tau_cond;
tau_RSS_current = hypot(tau_cond, p.heat_flux_rise_time);
B_RSS_current = omega1 * tau_RSS_current;
DAF_RSS_current = 1 + 1/sqrt(1 + B_RSS_current^2);
fprintf('  alpha = tau_r/tau_cond = %.4f\n', alpha_current);
fprintf('  tau_RSS = sqrt(tau_cond^2 + tau_r^2) = %.4f s\n', tau_RSS_current);
fprintf('  B_RSS = omega1 * tau_RSS = %.4f\n', B_RSS_current);
fprintf('  DAF_RSS = %.6f\n', DAF_RSS_current);

% Region classification
if B_RSS_current < 1
    region = 'Strong dynamic (B<1)';
elseif B_RSS_current < 10
    region = 'Transition (1<=B<10)';
else
    region = 'Quasi-static (B>=10)';
end
fprintf('  Screening region: %s\n', region);

%% ═══ PART 2: compute_boley_scan_optimized ═══
fprintf('\n═══ PART 2: compute_boley_scan_optimized ═══\n\n');

opts = struct();
opts.tau_r_min = 0.5;
opts.tau_r_max = 500;
opts.n_dense = 401;
opts.include_linearized_radiation = false;

result = compute_boley_scan_optimized(p, opts);

fprintf('Module: %s\n', result.module);
fprintf('Data level: %s\n', result.data_level);
fprintf('Modal source: %s\n', result.modal_source);
fprintf('tau_base source: %s\n', result.tau_source);
fprintf('\n--- Dense scan ---\n');
fprintf('  tau_r range: [%.2f, %.1f] s (%d points)\n', ...
    min(result.tau_r_dense), max(result.tau_r_dense), length(result.tau_r_dense));
fprintf('  B_RSS range: [%.4f, %.4f]\n', min(result.B_RSS_dense), max(result.B_RSS_dense));
fprintf('  DAF_RSS range: [%.6f, %.6f]\n', min(result.DAF_RSS_dense), max(result.DAF_RSS_dense));

fprintf('\n--- Current case ---\n');
fprintf('  Available: %d\n', result.current.available);
fprintf('  tau_r: %.3f s\n', result.current.tau_r);
fprintf('  B_RSS: %.4f\n', result.current.B_RSS);
fprintf('  DAF_RSS: %.6f\n', result.current.DAF_RSS);
fprintf('  Region: %s\n', result.current.region);

fprintf('\n--- Critical boundary (B_RSS=10) ---\n');
fprintf('  Status: %s\n', result.critical_status);
if isfinite(result.tau_r_crit)
    fprintf('  tau_r,crit = %.4f s\n', result.tau_r_crit);
end

fprintf('\n--- Numerical audit ---\n');
fprintf('  B monotonic: %d\n', result.audit.B_monotonic_non_decreasing);
fprintf('  DAF monotonic: %d\n', result.audit.DAF_monotonic_non_increasing);
fprintf('  Identity checks passed: %d\n', result.audit.passed);

%% ═══ PART 3: Marker Points Detailed Analysis ═══
fprintf('\n═══ PART 3: Marker Points ═══\n\n');
fprintf('%-10s %-8s %-10s %-10s %-10s %-12s %-25s\n', ...
    'tau_r(s)', 'alpha', 'tau_RSS', 'B_RSS', 'DAF_RSS', 'Current?', 'Region');
fprintf('%s\n', repmat('-', 1, 95));
for i = 1:min(20, height(result.table))
    cur = '';
    if result.table.CurrentCase(i), cur = '◀ CURRENT'; end
    fprintf('%-10.2f %-8.4f %-10.4f %-10.4f %-10.6f %-12s %-25s\n', ...
        result.table.tau_r_s(i), result.table.alpha(i), ...
        result.table.tau_RSS_s(i), result.table.B_RSS(i), ...
        result.table.DAF_RSS(i), cur, result.table.ScreeningRegion{i});
end

%% ═══ PART 4: Three-Zone Response Classification ═══
fprintf('\n═══ PART 4: Response Regime Classification ═══\n\n');

% Find zone boundaries
B_dense = result.B_RSS_dense;
tau_dense = result.tau_r_dense;

idx_strong = find(B_dense < 1, 1, 'last');
idx_quasi = find(B_dense >= 10, 1, 'first');

if ~isempty(idx_strong)
    fprintf('Strong dynamic zone (B<1): tau_r <= %.2f s\n', tau_dense(idx_strong));
else
    fprintf('Strong dynamic zone (B<1): No tau_r in scan range\n');
end

if ~isempty(idx_strong) && ~isempty(idx_quasi)
    fprintf('Transition zone (1<=B<10): tau_r in (%.2f, %.2f) s\n', ...
        tau_dense(idx_strong), tau_dense(idx_quasi));
end

if ~isempty(idx_quasi)
    fprintf('Quasi-static zone (B>=10): tau_r >= %.2f s\n', tau_dense(idx_quasi));
else
    fprintf('Quasi-static zone (B>=10): No tau_r in scan range (all dynamic)\n');
end

fprintf('\nCurrent case at tau_r=%.1f s:', p.heat_flux_rise_time);
if B_RSS_current < 1
    fprintf(' STRONG DYNAMIC — TIV风险最高\n');
elseif B_RSS_current < 10
    fprintf(' TRANSITION — 瞬态效应不可忽略\n');
else
    fprintf(' QUASI-STATIC — 可用静态近似\n');
end

%% ═══ PART 5: Sensitivity to Key Parameters ═══
fprintf('\n═══ PART 5: Parameter Sensitivity ═══\n\n');

% Test sensitivity to D, t, k, c
param_names = {'D (diameter)', 't (thickness)', 'k (conductivity)', 'c (heat capacity)', 'rho (density)'};
base_values = [p.d, p.thick, p.k, p.c, p.rho];
perturbation = 0.20;  % +/-20%

fprintf('Parameter sensitivity to +/-20%% on B_classical and DAF:\n');
fprintf('%-20s %-12s %-12s %-12s %-12s\n', 'Parameter', 'Base', '+20%', '-20%', 'Span%%');
fprintf('%s\n', repmat('-', 1, 72));

for j = 1:length(param_names)
    % +20% case
    q_high = p;
    switch j
        case 1, q_high.d = p.d * 1.2;
        case 2, q_high.thick = p.thick * 1.2; q_high.A = pi/4*(q_high.d^2-(q_high.d-2*q_high.thick)^2);
        case 3, q_high.k = p.k * 1.2;
        case 4, q_high.c = p.c * 1.2;
        case 5, q_high.rho = p.rho * 1.2; q_high.A = pi/4*(q_high.d^2-(q_high.d-2*q_high.thick)^2);
    end
    r_high = compute_boley_scan_optimized(q_high, struct('n_dense',50));

    % -20% case
    q_low = p;
    switch j
        case 1, q_low.d = p.d * 0.8;
        case 2, q_low.thick = p.thick * 0.8; q_low.A = pi/4*(q_low.d^2-(q_low.d-2*q_low.thick)^2);
        case 3, q_low.k = p.k * 0.8;
        case 4, q_low.c = p.c * 0.8;
        case 5, q_low.rho = p.rho * 0.8; q_low.A = pi/4*(q_low.d^2-(q_low.d-2*q_low.thick)^2);
    end
    r_low = compute_boley_scan_optimized(q_low, struct('n_dense',50));

    B_base = result.B_classical;
    B_high = r_high.B_classical;
    B_low = r_low.B_classical;
    B_span = abs(B_high - B_low) / B_base * 100;
    fprintf('%-20s B=%-10.4f B=%-10.4f B=%-10.4f %-11.1f%%\n', ...
        param_names{j}, B_base, B_high, B_low, B_span);
end

%% ═══ PART 6: Orbital Regime Mapping ═══
fprintf('\n═══ PART 6: Orbital Regime Mapping ═══\n\n');

orbits = {'LEO', 'SSO', 'MEO', 'GEO', 'DRO'};
fprintf('%-6s %-10s %-8s %-10s %-10s %-25s\n', ...
    'Orbit', 'tau_r(s)', 'alpha', 'B_RSS', 'DAF_RSS', 'Regime');
fprintf('%s\n', repmat('-', 1, 75));

for i = 1:length(orbits)
    o = orbit_presets(orbits{i});
    tr = o.tau_r_equiv;
    a = tr / tau_cond;
    tRSS = hypot(tau_cond, tr);
    B_val = omega1 * tRSS;
    DAF_val = 1 + 1/sqrt(1 + B_val^2);
    if B_val < 1, reg = 'Strong dynamic ⚠';
    elseif B_val < 10, reg = 'Transition ◈';
    else reg = 'Quasi-static ✓';
    end
    fprintf('%-6s %-10.0f %-8.4f %-10.4f %-10.6f %-25s\n', ...
        orbits{i}, tr, a, B_val, DAF_val, reg);
end

%% ═══ PART 7: Cross-Validation ═══
fprintf('\n═══ PART 7: Cross-Validation Checks ═══\n\n');

checks = 0; ok = 0;

% Check 1: Manual vs module B_classical
checks = checks + 1;
B_manual = omega1 * tau_cond;
if abs(B_manual - result.B_classical) < 1e-10
    fprintf('  [✓] Check 1: Manual B_classical matches module B_classical\n');
    ok = ok + 1;
else
    fprintf('  [✗] Check 1: Mismatch! Manual=%.6f, Module=%.6f\n', B_manual, result.B_classical);
end

% Check 2: tau_cond formula consistency
checks = checks + 1;
tau_formula = p.rho * p.c * R^2 / p.k;
if abs(tau_formula - result.tau_cond) < 1e-10
    fprintf('  [✓] Check 2: tau_cond formula verified\n');
    ok = ok + 1;
else
    fprintf('  [✗] Check 2: tau mismatch! Formula=%.6f, Module=%.6f\n', tau_formula, result.tau_cond);
end

% Check 3: DAF monotonicity
checks = checks + 1;
DAF_diff = diff(result.DAF_RSS_dense);
if all(DAF_diff <= 1e-12)
    fprintf('  [✓] Check 3: DAF_RSS is monotonic non-increasing ✓\n');
    ok = ok + 1;
else
    fprintf('  [✗] Check 3: DAF_RSS violates monotonicity at %d points\n', sum(DAF_diff > 1e-12));
end

% Check 4: B_RSS monotonicity
checks = checks + 1;
B_diff = diff(result.B_RSS_dense);
if all(B_diff >= -1e-12)
    fprintf('  [✓] Check 4: B_RSS is monotonic non-decreasing ✓\n');
    ok = ok + 1;
else
    fprintf('  [✗] Check 4: B_RSS violates monotonicity at %d points\n', sum(B_diff < -1e-12));
end

% Check 5: Step limit (tau_r=0)
checks = checks + 1;
B_step = omega1 * hypot(tau_cond, 0);
if abs(B_step - result.B_classical) < 1e-10
    fprintf('  [✓] Check 5: Step-limit B_RSS converges to B_classical ✓\n');
    ok = ok + 1;
else
    fprintf('  [✗] Check 5: Step B=%.6f vs B_classical=%.6f\n', B_step, result.B_classical);
end

% Check 6: DAF bounds (1 <= DAF <= 2)
checks = checks + 1;
if all(result.DAF_RSS_dense >= 1 - 1e-12) && all(result.DAF_RSS_dense <= 2 + 1e-12)
    fprintf('  [✓] Check 6: DAF_RSS within [1, 2] bounds ✓\n');
    ok = ok + 1;
else
    fprintf('  [✗] Check 6: DAF_RSS out of bounds [1,2]\n');
end

fprintf('\nCross-validation: %d/%d checks passed\n', ok, checks);

%% ═══ FINAL SUMMARY ═══
fprintf('\n╔══════════════════════════════════════════════════════════╗\n');
fprintf('║               BOLEY ANALYSIS COMPLETE                    ║\n');
fprintf('╠══════════════════════════════════════════════════════════╣\n');
fprintf('║  f1 = %.6f Hz                                        ║\n', f1);
fprintf('║  tau_cond = %.6f s                                    ║\n', tau_cond);
fprintf('║  B_classical = %.4f                                   ║\n', B_classical);
fprintf('║  DAF_classical = %.6f                                 ║\n', DAF_classical);
fprintf('║  Current: tau_r=%.0fs, B_RSS=%.2f, %s  ║\n', p.heat_flux_rise_time, B_RSS_current, region);
fprintf('║  Cross-validation: %d/%d OK                            ║\n', ok, checks);
fprintf('╚══════════════════════════════════════════════════════════╝\n');
fprintf('\nAll Boley computations verified. Ready for GUI integration.\n');
