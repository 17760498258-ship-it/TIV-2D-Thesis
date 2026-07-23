% run_gravity_verification_v24
fprintf('\n========== GRAVITY v24 VERIFICATION ==========\n');
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code'); addpath(genpath(pwd));
p=struct('l',5.91,'d',0.02184,'thick',0.000235,'ne',10,'E',193e9,'rho',7010,'nu',0.3,...
    'Mtip',5,'Jtip',200,'c',502,'k',16.61,'alpha',1.613e-5,'epsilon',0.13,'T0',173,'dt',0.1,...
    't_end',100,'heat_flux_max',1372,'heat_flux_rise_time',100,'heat_flux_mode','linear','mu',0.02,...
    'vsun',[-1;0;sqrt(3)],'is_coupled',true,'cross_section_type','closed','include_gravity',false,'g',9.81);
modal=solve_structural_modes(p); np=0; nf=0;

%% Test 1
fprintf('\nT1: compute_gravity_correction_v24 runs...\n');
try; r=compute_gravity_correction_v24(p,modal);
    fprintf('  Cf_go(orbit)=%.2f Cf_go(fan)=%.3f\n',r.Cf_go(1),r.Cf_go(end));
    fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 2: Table columns
fprintf('\nT2: Table 23 columns...\n');
try; assert(size(r.table,2)==23); fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 3: Cf identity
fprintf('\nT3: Cf_go * Cf_og = 1...\n');
try
    for i=find(r.valid)
        assert(abs(r.Cf_go(i)*r.Cf_og(i)-1)<1e-10,sprintf('Cf product=%.6f',r.Cf_go(i)*r.Cf_og(i)));
    end
    fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 4: Fan Cf = 0.445
fprintf('\nT4: Fan Cf_go=0.445...\n');
try; assert(abs(r.Cf_go(end)-0.445)<0.001); fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL: %.4f\n',r.Cf_go(end)); nf=nf+1; end

%% Test 5: Orbit baseline
fprintf('\nT5: Orbit Cf_go=1...\n');
try; assert(abs(r.Cf_go(1)-1)<1e-10); fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 6: Tension stiffening
fprintf('\nT6: Tension Cf_go<1 (stiffer on ground)...\n');
try; assert(r.Cf_go(2)<1); fprintf('  f_gr=%.4fHz f_orbit=%.4fHz Cf=%.4f PASS\n',r.f_ground(2),r.f_orbit(2),r.Cf_go(2)); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 7: Compression P/Pcr
fprintf('\nT7: Compression P_ratio...\n');
try; assert(~isnan(r.P_ratio(3))); fprintf('  P/Pcr=%.3f PASS\n',r.P_ratio(3)); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 8: Horizontal UNVERIFIED
fprintf('\nT8: Horizontal UNVERIFIED...\n');
try; assert(~r.valid(4)); assert(contains(r.model_level{4},'UNVERIFIED'));
    fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 9: Suspended NOT_MODELED
fprintf('\nT9: Suspended NOT_MODELED...\n');
try; assert(~r.valid(5)); assert(contains(r.model_level{5},'NOT_MODELED'));
    fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 10: B consistency
fprintf('\nT10: B_ground/B_orbit = f_ground/f_orbit...\n');
try
    for i=find(r.valid & strcmp(r.case_type,'current_model'))
        if ~isnan(r.B_ground(i))
            assert(abs(r.B_ground(i)/r.B_orbit(i)-r.f_ground(i)/r.f_orbit(i))<1e-10);
        end
    end
    fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 11: Export
fprintf('\nT11: CSV+MAT+Summary export...\n');
try
    out=fullfile(pwd,'results','v22_verified','gravity');
    if ~exist(fullfile(out,'csv'),'dir'), mkdir(fullfile(out,'csv')); end
    if ~exist(fullfile(out,'mat'),'dir'), mkdir(fullfile(out,'mat')); end
    T=cell2table(r.table,'VariableNames',{'Case','Config','Model','Valid','Stability','gg0','LoadDir','Ptip','Pself','PPcr','fgr','forb','Cfgo','Cfog','Bgr','Borb','DAFgr','DAForb','Agr','Aorb','Arat','Source','Status'});
    writetable(T,fullfile(out,'csv','gravity_results.csv'));
    save(fullfile(out,'mat','gravity_results.mat'),'r');
    fid=fopen(fullfile(out,'gravity_summary.txt'),'w');
    for i=1:length(r.summary_cn), fprintf(fid,'%s\n',r.summary_cn{i}); end; fclose(fid);
    fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

fprintf('\n========== RESULTS: %d passed, %d failed ==========\n',np,nf);
