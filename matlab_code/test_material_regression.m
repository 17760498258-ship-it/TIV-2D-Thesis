%% test_material_regression.m — Material module regression baseline
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
fprintf('=== Material Module Regression Baseline ===\n\n');

%% Build default params (matching GUI defaults at 173K)
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235; p.ne = 10;
p.A = pi/4*(p.d^2-(p.d-2*p.thick)^2);
p.Mtip = 5; p.Jtip = 200;
p.E = 193e9; p.rho = 7010; p.nu = 0.3;
p.G = p.E/(2*(1+p.nu)); p.mu = 0.02;
p.c = 502; p.k = 16.61; p.alpha = 1.613e-5;
p.epsilon = 0.13; p.T0 = 173;
p.dt = 0.1; p.t_end = 1000; p.is_coupled = true;
p.analysis_type = 'therm_vib';
p.vsun = [1;0;sqrt(3)]; p.vsun = p.vsun/norm(p.vsun);
p.include_gravity = false; p.g = 9.81;
p.gravity_test_mode = 'orbit'; p.gravity_direction = [0;-1;0];
p.heat_flux_mode = 'sinusoidal'; p.heat_flux_max = 1372;
p.heat_flux_rise_time = 100; p.heat_flux_start_time = 0;
p.heat_flux_cyclic = false; p.orbit_period = 5400;
p.shadow_ratio = 0.35; p.orbit_preset = 'manual';
p.penumbra_s = 10; p.material_name = 'User';
p.use_temp_dependent = false; p.use_exp_tau = false;
p.tau_exp = 23.5; p.cross_section_type = 'closed';

%% Test M1: Material database at T=173K (all 4 materials)
fprintf('M1: Material database at T=173K...\n');
mats = {'304SS','Be-Cu','Al-6061','CFRP'};
for i = 1:numel(mats)
    mt = material_database(mats{i}, 173);
    fprintf('  %-8s: E=%.1fGPa rho=%d k=%.2f c=%d alpha=%.2e epsilon=%.2f\n', ...
        mats{i}, mt.E/1e9, mt.rho, mt.k, mt.c, mt.alpha, mt.epsilon);
end
fprintf('  User:   E=%.1fGPa rho=%d k=%.2f c=%d alpha=%.2e epsilon=%.2f\n', ...
    p.E/1e9, p.rho, p.k, p.c, p.alpha, p.epsilon);

%% Test M2: compute_material_analysis_v24 (PROPERTY_AUDIT mode)
fprintf('\nM2: compute_material_analysis_v24 at T=173K...\n');
try
    opts = struct('mode','PROPERTY_AUDIT','T_ref',173,'T_range',[73,273],'n_T_points',10);
    raw = compute_material_analysis_v24(p, opts);
    fprintf('  mat_defs size: %dx%d\n', size(raw.mat_defs,1), size(raw.mat_defs,2));
    if isfield(raw, 'a_ref')
        fprintf('  a_ref values: %s\n', mat2str(raw.a_ref, 4));
    end
    if isfield(raw, 'sm_ref')
        fprintf('  sm_ref values: %s\n', mat2str(raw.sm_ref/1e6, 4));
    end
    if isfield(raw, 'extrapolated')
        fprintf('  extrapolated: %s\n', mat2str(logical(raw.extrapolated)));
    end
    if isfield(raw, 'mat_pub')
        fprintf('  mat_pub(verified): %s\n', mat2str(logical(raw.mat_pub)));
    end
catch ME
    fprintf('  ERROR: %s\n', ME.message);
end

%% Test M3: Regression values for User material
fprintf('\nM3: Regression baseline (User material, 173K)...\n');
f1 = compute_theoretical_f1(p);
modal = solve_structural_modes(p);
tau_cond = p.rho * p.c * (p.d/2)^2 / p.k;
B_classical = 2*pi*f1 * tau_cond;
DAF = 1 + 1/sqrt(1+B_classical^2);
a = p.k/(p.rho*p.c);
sm = p.E/p.rho;
fprintf('  a = %.4e m2/s  (target: ~4.72e-6)\n', a);
fprintf('  alpha = %.4e /K  (target: ~1.61e-5)\n', p.alpha);
fprintf('  E/rho = %.4e m2/s2  (target: ~2.75e7)\n', sm);
fprintf('  f1 = %.6f Hz  (target: ~0.055747)\n', f1);
fprintf('  tau_cond = %.4f s  (target: ~25.2637)\n', tau_cond);
fprintf('  B_classical = %.4f  (target: ~8.8492)\n', B_classical);
fprintf('  DAF = %.6f  (target: ~1.1123)\n', DAF);
fprintf('  Jtip/Jbeam ~ %.1f  (target: ~26)\n', p.Jtip / (p.rho*p.A*p.l * p.l^2/3));

%% Test M4: Check which render/export functions exist
fprintf('\nM4: Dependency check...\n');
deps = {'render_material_gui_optimized','plot_material_sci_optimized',...
    'compute_material_analysis_v24','solve_structural_modes',...
    'compute_theoretical_f1','material_database'};
for i = 1:numel(deps)
    w = which(deps{i});
    if isempty(w)
        fprintf('  MISSING: %s\n', deps{i});
    else
        fprintf('  FOUND: %s → %s\n', deps{i}, w);
    end
end

fprintf('\n=== Regression baseline established ===\n');
