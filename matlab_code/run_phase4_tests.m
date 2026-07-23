%% Phase 4: Orbit + Gravity verification
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
pass=0; fail=0;

%% O1: Orbit — no more hardcoded risk
fprintf('=== O1: Orbit no hardcoded risk ===\n');
o = orbit_presets('LEO');
if ~isfield(o, 'tiv_severity') && ~isfield(o, 'boley_note')
    fprintf('  PASS: tiv_severity/boley_note removed\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end
if isfield(o, 'solar_incident') && isfield(o, 'earth_IR_incident')
    fprintf('  PASS: incident/absorbed naming separated\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% O2: Orbit — unknown orbit errors
fprintf('\n=== O2: Unknown orbit error ===\n');
try
    orbit_presets('MARS');
    fprintf('  FAIL: should have errored\n'); fail=fail+1;
catch ME
    if contains(ME.message, 'Unknown')
        fprintf('  PASS: errors on unknown orbit (not silently returning LEO)\n'); pass=pass+1;
    else; fprintf('  FAIL\n'); fail=fail+1; end
end

%% O3: Orbit — data source field
fprintf('\n=== O3: Data source traceability ===\n');
for orb = {'LEO','GEO','DRO','SSO','MEO'}
    oo = orbit_presets(orb{1});
    fprintf('  %s: %s\n', orb{1}, oo.data_source);
end
fprintf('  PASS: all orbits have data source\n'); pass=pass+1;

%% G1: Gravity — vertical Cf < 1
fprintf('\n=== G1: Vertical tension Cf < 1 ===\n');
pp=struct(); pp.l=5.91; pp.d=0.02184; pp.thick=0.000235; pp.ne=10;
pp.E=193e9; pp.rho=7010; pp.nu=0.3; pp.Mtip=5; pp.Jtip=200;
[pp,~]=validate_and_complete_params_v21(pp);
mm=solve_structural_modes(pp);
opt.mode='physics'; opt.test_mode='vertical';
gv=gravity_correction_factor_v21(pp,mm,opt);
fprintf('  Cf=%.4f, f_orbit=%.4f, f_ground=%.4f\n', gv.Cf, gv.f_orbit, gv.f_ground);
if gv.Cf < 1 && gv.f_ground > gv.f_orbit
    fprintf('  PASS: Cf<1, f_ground>f_orbit (correct for tension)\n'); pass=pass+1;
else; fprintf('  FAIL: Cf direction wrong\n'); fail=fail+1; end

%% G2: Gravity — orbit Cf=1
fprintf('\n=== G2: Orbit Cf=1 ===\n');
opt2.mode='physics'; opt2.test_mode='orbit';
go=gravity_correction_factor_v21(pp,mm,opt2);
if abs(go.Cf-1)<1e-10; fprintf('  PASS: Cf=1 for orbit\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

%% G3: Gravity — calibration warning on wrong geometry
fprintf('\n=== G3: Calibration warning on wrong geometry ===\n');
opt3.mode='calibration'; opt3.test_mode='horizontal';
lastwarn('');
gv3=gravity_correction_factor_v21(pp,mm,opt3);
[wmsg,~]=lastwarn();
if contains(wmsg,'L=')
    fprintf('  PASS: Warning fired for L=%.2fm != 2.05m\n', pp.l); pass=pass+1;
else; fprintf('  FAIL: no warning\n'); fail=fail+1; end

%% SUMMARY
fprintf('\n========================================\n');
fprintf('  Phase 4: %d PASS, %d FAIL\n', pass, fail);
fprintf('========================================\n');
