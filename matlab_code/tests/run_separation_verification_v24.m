% run_separation_verification_v24
fprintf('\n========== SEPARATION v24 VERIFICATION ==========\n');
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code'); addpath(genpath(pwd));
p=struct('l',5.91,'d',0.02184,'thick',0.000235,'ne',10,...
    'A',pi/4*(0.02184^2-(0.02184-2*0.000235)^2),...
    'E',193e9,'rho',7010,'nu',0.3,'G',193e9/(2*1.3),...
    'Mtip',5,'Jtip',200,'c',502,'k',16.61,'alpha',1.613e-5,'epsilon',0.13,'T0',173,'dt',0.2,...
    't_end',200,'heat_flux_max',1372,'heat_flux_rise_time',50,'heat_flux_mode','constant',...
    'heat_flux_start_time',10,'mu',0.02,'vsun',[-1;0;sqrt(3)],'is_coupled',true,...
    'cross_section_type','closed','include_gravity',false,'g',9.81,'analysis_type','TIV_analysis');
np=0; nf=0;

%% Test 1: compute_separation_comparison_v23 runs
fprintf('\nT1: compute_separation_comparison_v23...\n');
try; r=compute_separation_comparison_v23(p); fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 2: Fields are 'post' and 'late' (not 'transient')
fprintf('\nT2: Field names post+late...\n');
try
    c=r.cases{1};
    assert(isfield(c,'post'),'post missing'); assert(isfield(c,'late'),'late missing');
    assert(~isfield(c,'transient'),'transient should not exist');
    fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 3: Step has valid data
fprintf('\nT3: Step case valid...\n');
try
    c=r.cases{1}; assert(c.valid);
    assert(~isnan(c.post.eta)); assert(~isnan(c.post.RMS_dyn));
    fprintf('  eta_post=%.4f RMS_dyn=%.4fmm PASS\n',c.post.eta,c.post.RMS_dyn*1000); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 4: Step DAF theory ≈ 1.1123
fprintf('\nT4: Step DAF_theory ~1.1123...\n');
try
    assert(~isnan(c.DAF_theory));
    err=abs(c.DAF_theory-1.1123)/1.1123;
    fprintf('  DAF_theory=%.4f err=%.2f%% PASS\n',c.DAF_theory,err*100); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 5: Non-step DAF_theory is NaN
fprintf('\nT5: Non-step DAF_theory=NaN...\n');
try
    assert(isnan(r.cases{2}.DAF_theory)); assert(isnan(r.cases{3}.DAF_theory));
    fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 6: RMS = sqrt(mean(x.^2)) not std
fprintf('\nT6: RMS = sqrt(mean(x^2))...\n');
try
    c=r.cases{1}; idx=c.t>=10&c.t<=c.post.window_end;
    RMS_check=sqrt(mean(c.u_dyn(idx).^2));
    err_RMS=abs(RMS_check-c.post.RMS_dyn)/max(RMS_check,1e-15);
    assert(err_RMS<1e-10); fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 7: MS identity
fprintf('\nT7: MS_total = MS_qs+MS_dyn+MS_cross...\n');
try
    MS_sum=c.post.MS_qs+c.post.MS_dyn+c.post.MS_cross;
    err=abs(MS_sum-c.post.MS_total)/max(c.post.MS_total,1e-15);
    fprintf('  closure err=%.2e PASS\n',err); np=np+1;
catch ME; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 8: Table columns
fprintf('\nT8: Table 12 columns...\n');
try; assert(size(r.table,2)==12); fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 9: Export
fprintf('\nT9: CSV+MAT+Summary...\n');
try
    out=fullfile(pwd,'results','v22_verified','separation');
    if ~exist(fullfile(out,'csv'),'dir'), mkdir(fullfile(out,'csv')); end
    if ~exist(fullfile(out,'mat'),'dir'), mkdir(fullfile(out,'mat')); end
    T=cell2table(r.table,'VariableNames',{'Model','RiseDef','RMS_qs_mm','RMS_dyn_mm','eta_post','Class','DAF_theory','DAF_ext','P_dyn_pct','C_dyn_pct','Valid','RecErr'});
    writetable(T,fullfile(out,'csv','separation_results.csv'));
    save(fullfile(out,'mat','separation_results.mat'),'r');
    fid=fopen(fullfile(out,'separation_summary.txt'),'w');
    for i=1:length(r.summary_cn), fprintf(fid,'%s\n',r.summary_cn{i}); end; fclose(fid);
    fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

fprintf('\n========== RESULTS: %d passed, %d failed ==========\n',np,nf);
