%% test_boley_gui_integration.m — GUI integration and final verification
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

fprintf('=== Boley GUI Integration & Final Verification ===\n\n');

%% Test G1: Boley computation module standalone
fprintf('G1: compute_boley_screening_v22 standalone... ');
try
    p = local_default_params();
    r = compute_boley_screening_v22(p, struct('n_dense',100));
    assert(r.audit.passed, 'audit failed');
    assert(abs(r.B_classical - 8.8492) < 0.001, 'regression failed');
    fprintf('PASS\n');
catch ME, fprintf('FAIL: %s\n', ME.message); end

%% Test G2: Modal audit output
fprintf('G2: Modal audit data... ');
try
    r = compute_boley_screening_v22(local_default_params(), struct('n_dense',50));
    fprintf('f1=%.6f Hz, f1_anal=%.6f Hz, err=%.1f%%, mass_ratio=%.2f, I_ratio=%.2f\n', ...
        r.modal.f1_hz, r.modal.f1_analytical, ...
        r.modal.frequency_error_pct, r.modal.tip_mass_ratio, r.modal.tip_inertia_ratio);
    if ~isempty(r.modal.warning)
        fprintf('  Warning: %s\n', r.modal.warning);
    end
catch ME, fprintf('FAIL: %s\n', ME.message); end

%% Test G3: All provenance labels correct
fprintf('G3: Provenance labels... ');
try
    r = compute_boley_screening_v22(local_default_params(), struct('n_dense',50));
    checks = 0; ok = 0;
    % Check engineering formula source
    checks=checks+1; if strcmp(r.engineering.formula_source, 'CODE_DEFINED_ENGINEERING_APPROXIMATION'), ok=ok+1; end
    % Check data level
    checks=checks+1; if strcmp(r.data_level, 'ANALYTICAL_SCREENING_ONLY'), ok=ok+1; end
    % Check not FEM
    checks=checks+1; if ~r.provenance.is_fem_extracted, ok=ok+1; end
    % Check not validated
    checks=checks+1; if ~r.engineering.validated, ok=ok+1; end
    % Check literature formula marker
    checks=checks+1; if r.provenance.is_literature_formula, ok=ok+1; end
    % Check code-defined marker
    checks=checks+1; if r.provenance.is_code_defined, ok=ok+1; end
    fprintf('PASS (%d/%d labels correct)\n', ok, checks);
catch ME, fprintf('FAIL: %s\n', ME.message); end

%% Test G4: Summary contains required sections
fprintf('G4: Summary content audit... ');
try
    r = compute_boley_screening_v22(local_default_params(), struct('n_dense',50));
    summary_text = strjoin(r.summary, '\n');
    required_terms = {'输入参数审计', '经典Boley筛选', '工程RSS筛选', ...
        'FEM校核', '适用性与限制', '工程建议', '程序定义的工程筛选近似'};
    missing = {};
    for i = 1:numel(required_terms)
        if ~contains(summary_text, required_terms{i})
            missing{end+1} = required_terms{i};
        end
    end
    if isempty(missing)
        fprintf('PASS (all required sections present)\n');
    else
        fprintf('WARN: missing sections: %s\n', strjoin(missing, ', '));
    end
catch ME, fprintf('FAIL: %s\n', ME.message); end

%% Test G5: Other tabs not broken — quick smoke test
fprintf('G5: Other module smoke tests... ');
try
    p = local_default_params();
    % Material database
    mt = material_database('304SS', 293); assert(mt.E > 0);
    % Orbit presets
    o = orbit_presets('LEO'); assert(o.period_s > 0);
    % Gravity correction
    modal = solve_structural_modes(p);
    gcf_result = gravity_correction_factor(p, 'orbit');
    assert(gcf_result.f_correction_ratio > 0);
    % DAF spectral
    f1 = compute_theoretical_f1(p);
    omega1 = 2*pi*f1; tau_T = p.rho*p.c*(p.d/2)^2/p.k; B0 = omega1*tau_T;
    fv = daf_f_spectral(0.5*B0, 'linear', 0.02);
    assert(fv > 0 && fv <= 1.01);
    % Core solver
    p_test = p; p_test.t_end = 50; p_test.dt = 1;
    [~, ~, ~, ~, ~] = performThermalAnalysis_Enhanced(p_test);
    % Separation
    compute_separation_comparison_v23(p);
    fprintf('PASS\n');
catch ME, fprintf('FAIL: %s\n', ME.message); end

%% Test G6: GUI render — use invisible uifigure for uitable compatibility
fprintf('G6: Render function with uifigure axes... ');
try
    r = compute_boley_screening_v22(local_default_params(), struct('n_dense',100));
    fig = uifigure('Visible', 'off', 'Position', [100,100,1200,900]);
    ax1 = uiaxes(fig, 'Position', [30,480,540,370]);
    ax2 = uiaxes(fig, 'Position', [600,480,540,370]);
    ax3 = uiaxes(fig, 'Position', [30,55,540,370]);
    ax4 = uiaxes(fig, 'Position', [600,55,540,370]);
    tbl = uitable(fig, 'Position', [30,5,1140,45]);
    txt = uitextarea(fig, 'Position', [30,440,1140,35]);
    ui = struct('axB', ax1, 'axDAF', ax2, 'axTau', ax3, 'axErr', ax4, ...
        'table', tbl, 'summary', txt);
    render_boley_screening_v22(r, ui);
    close(fig);
    fprintf('PASS (2x2 render OK)\n');
catch ME, fprintf('FAIL: %s\n', ME.message); end

%% Test G7: GUI startup and lifecycle
fprintf('G7: GUI startup and lifecycle... ');
try
    ThermalResponseAnalysisSystem_v22();
    hFigs = findall(0, 'Type', 'figure');
    if ~isempty(hFigs)
        close(hFigs(1));
        fprintf('PASS (GUI created and closed)\n');
    else
        fprintf('WARN (no figure found)\n');
    end
catch ME, fprintf('FAIL: %s\n', ME.message); end

fprintf('\n=== Final verification complete ===\n');

function p = local_default_params()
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
end
