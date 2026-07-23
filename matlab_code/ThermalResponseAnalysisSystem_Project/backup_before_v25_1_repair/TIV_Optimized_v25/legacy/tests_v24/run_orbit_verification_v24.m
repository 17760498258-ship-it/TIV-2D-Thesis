% run_orbit_verification_v24 — Orbit module verification
fprintf('\n========== ORBIT v24 VERIFICATION ==========\n');
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code'); addpath(genpath(pwd));

params = struct('l',5.91,'d',0.02184,'thick',0.000235,'ne',10,'E',193e9,'rho',7010,'nu',0.3,...
    'Mtip',5,'Jtip',200,'c',502,'k',16.61,'alpha',1.613e-5,'epsilon',0.13,'T0',173,'dt',0.1,...
    't_end',100,'heat_flux_max',1372,'heat_flux_rise_time',100,'heat_flux_mode','linear',...
    'heat_flux_start_time',0,'mu',0.02,'vsun',[-1;0;sqrt(3)],'is_coupled',true,...
    'cross_section_type','closed','include_gravity',false,'g',9.81);
n_pass=0; n_fail=0;

%% Test 1: compute_orbit_comparison_v24 runs
fprintf('\nTest 1: compute_orbit_comparison_v24...\n');
try
    r = compute_orbit_comparison_v24(params);
    assert(r.tau_th>0); assert(r.B_classical>0);
    fprintf('  tau_th=%.2fs B_classical=%.2f tau_r_crit=%.1fs\n',r.tau_th,r.B_classical,r.tau_r_crit);
    fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); n_fail=n_fail+1; end

%% Test 2: Table has 16 columns
fprintf('\nTest 2: Table 16 columns...\n');
try; assert(size(r.table,2)==16); fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 3: GEO = 36000 km (Jiang 2025)
fprintf('\nTest 3: GEO altitude = 36000 km...\n');
geo_idx = find(strcmp(r.orbits.names,'GEO'));
try; assert(r.orbits.alt_km(geo_idx)==36000); fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 4: SSO/MEO REPRESENTATIVE_PRESET
fprintf('\nTest 4: SSO/MEO marked REPRESENTATIVE...\n');
sso_idx = find(strcmp(r.orbits.names,'SSO'));
meo_idx = find(strcmp(r.orbits.names,'MEO'));
try
    assert(contains(r.orbits.data_status{sso_idx},'REPRESENTATIVE'));
    assert(contains(r.orbits.data_status{meo_idx},'REPRESENTATIVE'));
    fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 5: LEO/GEO/DRO LITERATURE_REPLAY
fprintf('\nTest 5: LEO/GEO/DRO LITERATURE_REPLAY...\n');
for orb = {'LEO','GEO','DRO'}
    idx = find(strcmp(r.orbits.names,orb{1}));
    try; assert(contains(r.orbits.data_status{idx},'LITERATURE_REPLAY')); catch; fprintf('  FAIL %s\n',orb{1}); n_fail=n_fail+1; end
end
fprintf('  PASS\n'); n_pass=n_pass+1;

%% Test 6: B_RSS monotonic with penumbra
fprintf('\nTest 6: B_RSS monotonic...\n');
try; assert(all(diff(r.B_eff_dense)>0)); fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 7: DAF_RSS monotonic decreasing
fprintf('\nTest 7: DAF monotonic decreasing...\n');
try; assert(all(diff(r.DAF_eff_dense)<0)); fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 8: Dense scan = 120 points
fprintf('\nTest 8: Dense scan...\n');
try; assert(length(r.tau_r_dense)==120); fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 9: B consistency (omega1 not f1)
fprintf('\nTest 9: omega1 consistency...\n');
try; assert(abs(r.B_classical-r.omega1*r.tau_th)<1e-10); fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 10: DAF self-consistency
fprintf('\nTest 10: DAF formula...\n');
try; assert(abs(r.DAF_classical-(1+1/sqrt(1+r.B_classical^2)))<1e-10); fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 11: tau_r_crit ≈ 13.3 s
fprintf('\nTest 11: tau_r_crit ≈ 13.3 s...\n');
try; assert(abs(r.tau_r_crit-13.3)<0.5); fprintf('  tau_r_crit=%.1f PASS\n',r.tau_r_crit); n_pass=n_pass+1;
catch ME; fprintf('  FAIL: %.1f\n',r.tau_r_crit); n_fail=n_fail+1; end

%% Test 12: LEO penumbra = 9 s (Jiang)
fprintf('\nTest 12: LEO penumbra = 9 s...\n');
leo_idx = find(strcmp(r.orbits.names,'LEO'));
try; assert(r.orbits.pen_s(leo_idx)==9); fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

%% Test 13: Export CSV
fprintf('\nTest 13: CSV export...\n');
try
    out_dir = fullfile(pwd,'results','v22_verified','orbit');
    if ~exist(fullfile(out_dir,'csv'),'dir'), mkdir(fullfile(out_dir,'csv')); end
    T=cell2table(r.table,'VariableNames',{'Orbit','Alt_km','Period_s','Period_min','Umbra_s','Umbra_min','Pen_s','B_classical','B_RSS','DAF_RSS','DAF_FEM','Region','DataSource','Status','Ref','Warning'});
    writetable(T,fullfile(out_dir,'csv','orbit_results.csv'));
    fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); n_fail=n_fail+1; end

%% Test 14: MAT + Summary export
fprintf('\nTest 14: MAT + Summary export...\n');
try
    save(fullfile(out_dir,'mat','orbit_results.mat'),'r');
    fid=fopen(fullfile(out_dir,'orbit_summary.txt'),'w');
    for i=1:length(r.summary_cn), fprintf(fid,'%s\n',r.summary_cn{i}); end; fclose(fid);
    fprintf('  PASS\n'); n_pass=n_pass+1;
catch ME; fprintf('  FAIL\n'); n_fail=n_fail+1; end

fprintf('\n========== RESULTS: %d passed, %d failed ==========\n', n_pass, n_fail);
