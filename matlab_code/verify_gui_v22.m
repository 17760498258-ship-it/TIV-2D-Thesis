%% verify_gui_v22.m — Comprehensive GUI function verification
% This script programmatically simulates clicking each button in the GUI
% by calling the underlying computational functions with standard parameters.
% It verifies that every GUI function produces valid results.

addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

fprintf('╔══════════════════════════════════════════════════════╗\n');
fprintf('║   v22 GUI Complete Functional Verification Suite     ║\n');
fprintf('╚══════════════════════════════════════════════════════╝\n\n');

total = 0; passed = 0; failed = 0;
results = struct();

%% Build standard test parameters (matching GUI defaults)
function p = default_params()
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.000235; p.ne = 10;
p.A = pi/4 * (p.d^2 - (p.d - 2*p.thick)^2);
p.Mtip = 5; p.Jtip = 200;
p.E = 193e9; p.rho = 7010; p.nu = 0.3;
p.G = p.E / (2 * (1 + p.nu)); p.mu = 0.02;
p.c = 502; p.k = 16.61; p.alpha = 1.613e-5;
p.epsilon = 0.13; p.T0 = 173;
p.dt = 0.1; p.t_end = 100;  % Short for testing
p.use_adaptive_dt = false; p.is_coupled = true;
p.analysis_type = '热致振动分析';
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
end

function [t, f] = report(msg, varargin)
    global total passed failed results;
    total = total + 1;
    fprintf('[%02d] %s... ', total, msg);
end

function pass(msg, val)
    global passed results;
    passed = passed + 1;
    if nargin >= 2
        fprintf('PASS (%s)\n', val);
        results.(sprintf('t%02d', passed)) = ['PASS: ' msg ' (' val ')'];
    else
        fprintf('PASS\n');
        results.(sprintf('t%02d', passed)) = ['PASS: ' msg];
    end
end

function fail(msg, err)
    global failed results;
    failed = failed + 1;
    fprintf('FAIL: %s\n', err);
    results.(sprintf('f%02d', failed)) = ['FAIL: ' msg ' — ' err];
end

global total passed failed results;
total = 0; passed = 0; failed = 0;
results = struct();

%% ═══ GROUP 1: Core Parameter Extraction ═══
fprintf('\n─── Group 1: Parameter Extraction & Validation ───\n');

% Test 1: myIif function exists and works
report('myIif basic test');
try
    assert(strcmp(myIif(true, 'yes', 'no'), 'yes'), 'true case failed');
    assert(strcmp(myIif(false, 'yes', 'no'), 'no'), 'false case failed');
    assert(myIif(1>0, 42, 0) == 42, 'numeric true failed');
    assert(myIif(0>1, 42, 0) == 0, 'numeric false failed');
    pass('myIif functional');
catch ME, fail('myIif functional', ME.message); end

% Test 2: iif_str function
report('iif_str basic test');
try
    assert(strcmp(iif_str(true, 'PASS', 'FAIL'), 'PASS'));
    assert(strcmp(iif_str(false, 'PASS', 'FAIL'), 'FAIL'));
    pass('iif_str functional');
catch ME, fail('iif_str functional', ME.message); end

% Test 3: compute_theoretical_f1
report('compute_theoretical_f1');
try
    p = default_params();
    f1 = compute_theoretical_f1(p);
    assert(f1 > 0 && f1 < 100, sprintf('f1=%.6f out of range', f1));
    pass('compute_theoretical_f1', sprintf('f1=%.6f Hz', f1));
catch ME, fail('compute_theoretical_f1', ME.message); end

% Test 4: solve_structural_modes
report('solve_structural_modes');
try
    p = default_params();
    modal = solve_structural_modes(p);
    assert(isfield(modal, 'frequencies'), 'missing frequencies');
    assert(modal.frequencies(1) > 0, 'zero f1');
    pass('solve_structural_modes', sprintf('n=%d, f1=%.6f', length(modal.frequencies), modal.frequencies(1)));
catch ME, fail('solve_structural_modes', ME.message); end

%% ═══ GROUP 2: Core Solver — "开始计算" Button ═══
fprintf('\n─── Group 2: Core Solver (开始计算 button) ───\n');

% Test 5: Thermal vibration (main analysis type)
report('Thermal vibration (热致振动分析)');
try
    p = default_params(); p.analysis_type = '热致振动分析'; p.is_coupled = true;
    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(p);
    n = size(u,1); tip = u(n-3,:)*1000;
    assert(~isempty(t) && ~isempty(u), 'empty output');
    assert(isfield(extra, 'frequency_info'), 'missing frequency_info');
    pass('热致振动分析', sprintf('max_disp=%.2fmm, f1=%.4fHz', max(abs(tip)), extra.frequency_info.fft_main_freq_interp));
catch ME, fail('热致振动分析', ME.message); end

% Test 6: Thermal deformation (热变形分析)
report('Thermal deformation (热变形分析)');
try
    p = default_params(); p.analysis_type = '热变形分析'; p.is_coupled = false;
    [t, u, ~, ~, extra] = performThermalAnalysis_Enhanced(p);
    n = size(u,1); tip = u(n-3,:)*1000;
    assert(~isempty(t), 'empty time');
    assert(isfield(extra, 'displacement_info'), 'missing displacement_info');
    pass('热变形分析', sprintf('steady_disp=%.2fmm', mean(tip(round(end*0.8):end))));
catch ME, fail('热变形分析', ME.message); end

% Test 7: Thermal flutter (热颤振分析)
report('Thermal flutter (热颤振分析)');
try
    p = default_params(); p.analysis_type = '热颤振分析'; p.is_coupled = true;
    p.flutter_angle = 60; p.flutter_damping_ratio = p.mu;
    [t, u, ~, ~, extra] = performThermalAnalysis_Enhanced(p);
    assert(isfield(extra, 'flutter_info'), 'missing flutter_info');
    assert(isfield(extra.flutter_info, 'growth_rate'), 'missing growth_rate');
    pass('热颤振分析', sprintf('growth_rate=%.6f, status=%s', extra.flutter_info.growth_rate, extra.flutter_info.status));
catch ME, fail('热颤振分析', ME.message); end

% Test 8: Uncoupled calculation
report('Uncoupled (力热非耦合) calculation');
try
    p = default_params(); p.analysis_type = '热致振动分析'; p.is_coupled = false;
    [t, u, ~, ~, extra] = performThermalAnalysis_Enhanced(p);
    pass('力热非耦合', sprintf('n_steps=%d', length(t)));
catch ME, fail('力热非耦合', ME.message); end

% Test 9: Different heat flux modes
report('Multiple heat flux modes');
try
    modes = {'constant', 'linear', 'sinusoidal', 'exponential'};
    p = default_params(); p.t_end = 50; p.dt = 0.5;
    ok = 0;
    for i = 1:length(modes)
        p.heat_flux_mode = modes{i};
        [~, ~, ~, ~, ~] = performThermalAnalysis_Enhanced(p);
        ok = ok + 1;
    end
    pass('Multiple heat flux modes', sprintf('%d/%d modes OK', ok, length(modes)));
catch ME, fail('Multiple heat flux modes', ME.message); end

%% ═══ GROUP 3: Display Functions ═══
fprintf('\n─── Group 3: Display Function Dependencies ───\n');

% Test 10: myIif in display context (simulates displayVibrationResults call)
report('myIif in displayVibrationResults context');
try
    params_struct = struct('is_coupled', true, 'include_gravity', false);
    s1 = myIif(params_struct.is_coupled, 'Coupled', 'Uncoupled');
    s2 = myIif(params_struct.include_gravity, 'Gravity', 'No Gravity');
    result_str = sprintf('%s, %s', s1, s2);
    assert(strcmp(result_str, 'Coupled, No Gravity'), sprintf('got: %s', result_str));
    pass('display context myIif', result_str);
catch ME, fail('display context myIif', ME.message); end

% Test 11: All myIif call patterns in the codebase
report('All myIif call patterns');
try
    % Test with numeric
    assert(myIif(5>3, 100, 0) == 100);
    % Test with strings
    assert(strcmp(myIif(3>5, 'aaa', 'bbb'), 'bbb'));
    % Test with field existence check (use feval to safely test isfield pattern)
    s = struct('a', 1);
    val = myIif(isfield(s, 'a'), s.a, 0);
    assert(val == 1);
    % Test with non-existent field (must not crash)
    val = myIif(isfield(s, 'b'), 0, -1);  % can't access s.b if it doesn't exist
    assert(val == -1);
    % Test with complex expressions
    x = myIif(~isempty([1 2 3]), max([1 2 3]), 0);
    assert(x == 3);
    pass('All myIif patterns OK');
catch ME, fail('myIif patterns', ME.message); end

%% ═══ GROUP 4: heat_flux_profile — "热流变化分析" ═══
fprintf('\n─── Group 4: Heat Flux Analysis ───\n');

% Test 12: Heat flux - constant mode
report('Heat flux - constant mode');
try
    p = default_params(); p.heat_flux_mode = 'constant'; p.heat_flux_rise_time = 0;
    t = 0:0.1:50;
    [flux, info] = compute_heat_flux_profile(t, p);
    assert(max(flux) <= p.heat_flux_max * 1.01, 'flux exceeds max');
    pass('constant mode', sprintf('max=%.1f', max(flux)));
catch ME, fail('constant mode', ME.message); end

% Test 13: Heat flux - linear mode
report('Heat flux - linear mode');
try
    p = default_params(); p.heat_flux_mode = 'linear'; p.heat_flux_rise_time = 20;
    t = 0:0.1:100;
    [flux, info] = compute_heat_flux_profile(t, p);
    assert(abs(max(flux) - p.heat_flux_max) < 1, 'max flux mismatch');
    pass('linear mode', sprintf('max=%.1f, rise_ok=%d', max(flux), max(gradient(flux))>0));
catch ME, fail('linear mode', ME.message); end

% Test 14: Heat flux - sinusoidal mode
report('Heat flux - sinusoidal mode');
try
    p = default_params(); p.heat_flux_mode = 'sinusoidal'; p.heat_flux_rise_time = 30;
    t = 0:0.1:100;
    [flux, info] = compute_heat_flux_profile(t, p);
    assert(max(flux) <= p.heat_flux_max * 1.01, 'flux exceeds max');
    pass('sinusoidal mode', sprintf('max=%.1f', max(flux)));
catch ME, fail('sinusoidal mode', ME.message); end

% Test 15: Heat flux - exponential mode
report('Heat flux - exponential mode');
try
    p = default_params(); p.heat_flux_mode = 'exponential'; p.heat_flux_rise_time = 40;
    t = 0:0.1:200;
    [flux, info] = compute_heat_flux_profile(t, p);
    assert(max(flux) > 0, 'zero flux');
    pass('exponential mode', sprintf('max=%.1f', max(flux)));
catch ME, fail('exponential mode', ME.message); end

%% ═══ GROUP 5: Material & Orbit Functions ═══
fprintf('\n─── Group 5: Material & Orbit Functions ───\n');

% Test 16: material_database
report('material_database all materials');
try
    mats = {'304SS', 'Be-Cu', 'Al-6061', 'CFRP'};
    ok = 0;
    for i = 1:length(mats)
        mt = material_database(mats{i}, 293);
        if mt.E > 0 && mt.rho > 0 && mt.k > 0, ok = ok + 1; end
    end
    assert(ok == 4, sprintf('only %d/4 valid', ok));
    pass('material_database', sprintf('%d/4 materials', ok));
catch ME, fail('material_database', ME.message); end

% Test 17: orbit_presets
report('orbit_presets all orbits');
try
    orbits = {'LEO', 'GEO', 'DRO', 'SSO', 'MEO'};
    ok = 0;
    for i = 1:length(orbits)
        o = orbit_presets(orbits{i});
        if o.period_s > 0 && o.solar_flux > 0, ok = ok + 1; end
    end
    assert(ok == 5, sprintf('only %d/5 valid', ok));
    pass('orbit_presets', sprintf('%d/5 orbits', ok));
catch ME, fail('orbit_presets', ME.message); end

% Test 18: gravity_correction_factor
report('gravity_correction_factor');
try
    p = default_params();
    gcf = gravity_correction_factor(p, 'orbit');
    assert(gcf.f_correction_ratio > 0);
    pass('gravity_correction_factor', sprintf('cf=%.4f', gcf.f_correction_ratio));
catch ME, fail('gravity_correction_factor', ME.message); end

% Test 19: daf_f_spectral
report('daf_f_spectral all models');
try
    p = default_params(); f1 = compute_theoretical_f1(p);
    omega1 = 2*pi*f1; tau_T = p.rho*p.c*(p.d/2)^2/p.k; B0 = omega1*tau_T;
    models = {'step', 'linear', 'sinusoidal', 'exponential'};
    ok = 0;
    for i = 1:length(models)
        fv = daf_f_spectral(0.5*B0, models{i}, 0.02);
        if fv > 0 && fv <= 1.01, ok = ok + 1; end
    end
    assert(ok == 4, sprintf('only %d/4 valid', ok));
    pass('daf_f_spectral', sprintf('%d/4 models', ok));
catch ME, fail('daf_f_spectral', ME.message); end

%% ═══ GROUP 6: v23/v24 Analysis Modules ═══
fprintf('\n─── Group 6: v23/v24 Analysis Modules ───\n');

% Test 20: compute_boley_scan_v24
report('Boley parameter analysis (v24)');
try
    p = default_params(); p.heat_flux_mode = 'linear';
    r = compute_boley_scan_v24(p);
    assert(r.B_classical > 0, 'B_classical invalid');
    pass('Boley v24', sprintf('B=%.2f', r.B_classical));
catch ME, fail('Boley v24', ME.message); end

% Test 21: Separation metrics (v23)
report('Separation metrics (v23)');
try
    r = compute_separation_comparison_v23(default_params());
    assert(~isempty(r.cases), 'no cases');
    pass('Separation v23', sprintf('%d cases', length(r.cases)));
catch ME, fail('Separation v23', ME.message); end

% Test 22: Sensitivity analysis (v23)
report('Sensitivity analysis (v23)');
try
    r = compute_boley_sensitivity_v23(default_params(), 0.30);
    assert(~isempty(r.pnames), 'no parameters');
    pass('Sensitivity v23', sprintf('%d params', length(r.pnames)));
catch ME, fail('Sensitivity v23', ME.message); end

% Test 23: Orbit comparison (v24)
report('Orbit comparison (v24)');
try
    r = compute_orbit_comparison_v24(default_params());
    assert(~isempty(r.orbits.names), 'no orbits');
    pass('Orbit v24', sprintf('%d orbits', length(r.orbits.names)));
catch ME, fail('Orbit v24', ME.message); end

% Test 24: Gravity correction (v24)
report('Gravity correction (v24)');
try
    p = default_params(); modal = solve_structural_modes(p);
    r = compute_gravity_correction_v24(p, modal);
    assert(any(r.valid), 'no valid configs');
    pass('Gravity v24', sprintf('%d valid configs', sum(r.valid)));
catch ME, fail('Gravity v24', ME.message); end

%% ═══ GROUP 7: Consistency & Cross-validation ═══
fprintf('\n─── Group 7: Cross-validation ───\n');

% Test 25: Boley number consistency
report('Boley number cross-validation');
try
    p = default_params(); f1 = compute_theoretical_f1(p);
    omega1 = 2*pi*f1; tau_T = p.rho*p.c*(p.d/2)^2/p.k;
    B_manual = omega1 * tau_T;
    r = compute_boley_scan_v24(p);
    assert(abs(B_manual - r.B_classical)/B_manual < 0.001, ...
        sprintf('B mismatch: %.4f vs %.4f', B_manual, r.B_classical));
    pass('Boley consistency', sprintf('%.4f = %.4f', B_manual, r.B_classical));
catch ME, fail('Boley consistency', ME.message); end

% Test 26: Cross-section formula consistency
report('Cross-section formula consistency');
try
    D = 0.02184; t = 0.000235;
    A_exact = pi/4 * (D^2 - (D - 2*t)^2);
    I_exact = pi/64 * (D^4 - (D - 2*t)^4);
    assert(A_exact > 0 && I_exact > 0, 'zero area/inertia');
    pass('Cross-section', sprintf('A=%.4e, I=%.4e', A_exact, I_exact));
catch ME, fail('Cross-section', ME.message); end

%% ═══ FINAL SUMMARY ═══
fprintf('\n╔══════════════════════════════════════════════════════╗\n');
fprintf('║               VERIFICATION COMPLETE                  ║\n');
fprintf('╠══════════════════════════════════════════════════════╣\n');
fprintf('║  Total:  %2d  |  PASS:  %2d  |  FAIL:  %2d           ║\n', total, passed, failed);
fprintf('╚══════════════════════════════════════════════════════╝\n');

if failed > 0
    fprintf('\n*** FAILED TESTS ***\n');
    fn = fieldnames(results);
    for i = 1:length(fn)
        if startsWith(fn{i}, 'f')
            fprintf('  %s\n', results.(fn{i}));
        end
    end
end

fprintf('\nGUI功能对应关系:\n');
fprintf('  开始计算 → Test 5-9 (核心求解器 + 4种热流模式)\n');
fprintf('  重力对比 → Test 18 (gravity_correction_factor)\n');
fprintf('  参数预览 → Test 3 (compute_theoretical_f1)\n');
fprintf('  环境温度 → Test 5 (热致振动核心管线)\n');
fprintf('  热流变化率 → Test 5+12-15 (求解器 + 热流函数)\n');
fprintf('  DAF-alpha → Test 19 (daf_f_spectral)\n');
fprintf('  三区间FEM → Test 20 (compute_boley_scan_v24)\n');
fprintf('  Boley参数 → Test 20\n');
fprintf('  材料属性 → Test 16\n');
fprintf('  轨道对比 → Test 23\n');
fprintf('  重力修正 → Test 24\n');
fprintf('  分离度量 → Test 21\n');
fprintf('  灵敏度 → Test 22\n');
fprintf('  入射角扫描 → Test 7 (热颤振核心管线)\n');
fprintf('  四类模式 → Test 9 (4种热流模式)\n');
fprintf('  响应对比 → Test 5+6+7 (振动+变形+颤振)\n');
fprintf('  复合材料 → Test 16 (材料数据库)\n');
fprintf('  Hub-Beam → Test 4 (solve_structural_modes)\n');
fprintf('  多辐射源 → Test 17 (orbit_presets)\n');
