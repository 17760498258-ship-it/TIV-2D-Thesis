%% Phase 6: GUI smoke test + full regression + final report
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
diary('D:\CC——matlab\TIV_manuscript_Code\matlab_code\validation_console_log.txt');
fprintf('========================================\n');
fprintf('  v21 Final Validation\n');
fprintf('  %s\n', datestr(now));
fprintf('========================================\n\n');

%% 1. Environment
fprintf('--- 1. ENVIRONMENT ---\n');
fprintf('MATLAB: %s\n', version);
fprintf('OS: %s\n', computer);
ver_info = ver;
has_signal = any(contains({ver_info.Name}, 'Signal Processing'));
fprintf('Signal Processing Toolbox: %d\n', has_signal);
fprintf('\n');

%% 2. Key function inventory
fprintf('--- 2. FUNCTION INVENTORY ---\n');
funcs = {
    'solve_structural_modes', 'evaluate_boley', 'build_rayleigh_damping', ...
    'gravity_correction_factor_v21', 'compute_hub_beam_frequency_v21', ...
    'laminate_CLT_v21', 'compute_separation_metrics_v21', ...
    'detect_escape_time_v21', 'radiation_orbit_model_v21', ...
    'compute_sensitivity_v21', 'solve_thermal_transient_v21', ...
    'adapt_time_step_v21', 'validate_and_complete_params_v21', ...
    'orbit_presets', 'material_database'};
missing = {};
for i = 1:length(funcs)
    w = which(funcs{i});
    if isempty(w)
        missing{end+1} = funcs{i};
        fprintf('  MISSING: %s\n', funcs{i});
    else
        fprintf('  OK: %s\n', funcs{i});
    end
end
if ~isempty(missing)
    fprintf('\n  WARNING: %d functions missing!\n', length(missing));
end

%% 3. GUI launch test
fprintf('\n--- 3. GUI LAUNCH ---\n');
try
    fig = uifigure('Visible', 'off', 'Name', 'test');
    close(fig);
    fprintf('  uifigure support: OK\n');
catch
    fprintf('  uifigure: NOT AVAILABLE (headless mode)\n');
end

% Try launching the actual GUI
try
    ThermalResponseAnalysisSystem_v21_verified();
    figs = findall(0, 'Type', 'figure');
    if ~isempty(figs)
        guiFig = figs(end);
        fprintf('  GUI launched: %s\n', guiFig.Name);
        % Count tabs
        tg = findall(guiFig, 'Type', 'uitabgroup');
        if ~isempty(tg)
            tabs = tg(1).Children;
            fprintf('  Tabs: %d\n', length(tabs));
        end
        % Count buttons
        btns = findall(guiFig, 'Type', 'uibutton');
        fprintf('  Buttons: %d\n', length(btns));
        % List module buttons
        for i = 1:length(btns)
            txt = btns(i).Text;
            if contains(txt, {'执行','分析','对比','检测','扫描'})
                fprintf('    [BTN] %s\n', txt);
            end
        end
        close(guiFig);
        fprintf('  GUI closed.\n');
    else
        fprintf('  GUI: no figure found (headless?)\n');
    end
catch ME
    fprintf('  GUI launch error: %s\n', ME.message);
end

%% 4. Full integration test
fprintf('\n--- 4. INTEGRATION TESTS ---\n');
pass = 0; fail = 0;

% T1: Frequency
try
    pp=struct(); pp.l=5.91; pp.d=0.02184; pp.thick=0.000235; pp.ne=10;
    pp.E=193e9; pp.rho=7010; pp.nu=0.3; pp.Mtip=5; pp.Jtip=200;
    [pp,~]=validate_and_complete_params_v21(pp);
    mm=solve_structural_modes(pp);
    assert(abs(mm.frequencies(1)-0.055747)<0.001);
    fprintf('  T1 Frequency: PASS (%.6f Hz)\n', mm.frequencies(1)); pass=pass+1;
catch ME; fprintf('  T1 FAIL: %s\n', ME.message); fail=fail+1; end

% T2: Boley
try
    bb=evaluate_boley(pp,mm);
    assert(bb.B_classical>0 && bb.DAF_theory_classical>=1 && bb.DAF_theory_classical<=2);
    fprintf('  T2 Boley: PASS (B=%.2f, DAF=%.4f)\n', bb.B_classical, bb.DAF_theory_classical); pass=pass+1;
catch ME; fprintf('  T2 FAIL: %s\n', ME.message); fail=fail+1; end

% T3: Damping
try
    dd=build_rayleigh_damping(mm,pp);
    assert(abs(dd.zeta1-0.02)<0.001);
    fprintf('  T3 Damping: PASS (zeta1=%.4f)\n', dd.zeta1); pass=pass+1;
catch ME; fprintf('  T3 FAIL: %s\n', ME.message); fail=fail+1; end

% T4: Gravity
try
    opt4.mode='physics';opt4.test_mode='vertical';
    g4=gravity_correction_factor_v21(pp,mm,opt4);
    assert(g4.Cf<1 && g4.f_ground>g4.f_orbit);
    fprintf('  T4 Gravity: PASS (Cf=%.4f)\n', g4.Cf); pass=pass+1;
catch ME; fprintf('  T4 FAIL: %s\n', ME.message); fail=fail+1; end

% T5: Separation
try
    t=0:0.1:100; qs=0.01*ones(1,length(t)); dyn=0.002*sin(2*pi*0.5*t);
    s5=compute_separation_metrics_v21(qs+dyn,qs,t,NaN);
    assert(s5.eta_rms>0.05 && s5.eta_rms<0.5);
    fprintf('  T5 Separation: PASS (eta=%.4f)\n', s5.eta_rms); pass=pass+1;
catch ME; fprintf('  T5 FAIL: %s\n', ME.message); fail=fail+1; end

% T6: Escape
try
    te=0:0.1:500; T1=1/mm.frequencies(1);
    sig=0.001*sin(2*pi*te/T1).*exp(-0.005*te);
    e6=detect_escape_time_v21(te,sig,mm);
    assert(~e6.has_escape && isnan(e6.t_esc));
    fprintf('  T6 Escape: PASS (no false positive)\n', s5.eta_rms); pass=pass+1;
catch ME; fprintf('  T6 FAIL: %s\n', ME.message); fail=fail+1; end

% T7: CLT
try
    lam=laminate_CLT_v21({0,0.1,'CFRP';90,0.1,'CFRP';90,0.1,'CFRP';0,0.1,'CFRP'});
    assert(lam.B_norm<1e-6 && lam.is_symmetric);
    fprintf('  T7 CLT: PASS (B_norm=%.1e)\n', lam.B_norm); pass=pass+1;
catch ME; fprintf('  T7 FAIL: %s\n', ME.message); fail=fail+1; end

% T8: Hub-Beam
try
    ph=pp; ph.use_hub_coupling=true; ph.k_sada=1e12; ph.I_hub=0;
    h8=compute_hub_beam_frequency_v21(ph,mm);
    assert(abs(h8.freq_ratio-1.0)<1e-6);
    fprintf('  T8 Hub-Beam: PASS (ratio=%.6f)\n', h8.freq_ratio); pass=pass+1;
catch ME; fprintf('  T8 FAIL: %s\n', ME.message); fail=fail+1; end

% T9: Orbit
try
    o9=orbit_presets('LEO');
    assert(~isfield(o9,'tiv_severity') && isfield(o9,'data_source'));
    fprintf('  T9 Orbit: PASS\n'); pass=pass+1;
catch ME; fprintf('  T9 FAIL: %s\n', ME.message); fail=fail+1; end

% T10: Radiation
try
    pp10=pp; pp10.orbit_preset='LEO'; pp10.orbit_period=5687; pp10.shadow_ratio=2146/5687; pp10.penumbra_s=9;
    r10=radiation_orbit_model_v21(pp10,0:100:11374);
    assert(all(r10.Qa(r10.in_shadow)==0));
    fprintf('  T10 Radiation: PASS (albedo=0 in umbra)\n'); pass=pass+1;
catch ME; fprintf('  T10 FAIL: %s\n', ME.message); fail=fail+1; end

%% 5. Summary
fprintf('\n========================================\n');
fprintf('  PHASE 6 RESULTS: %d PASS, %d FAIL\n', pass, fail);
fprintf('========================================\n');

if fail == 0
    fprintf('\n  *** ALL TESTS PASSED — v21 VERIFIED ***\n');
end

diary off;
fprintf('\nLog saved: validation_console_log.txt\n');
