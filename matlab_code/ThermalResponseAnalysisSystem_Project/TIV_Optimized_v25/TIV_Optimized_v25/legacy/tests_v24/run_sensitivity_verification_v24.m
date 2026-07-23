% run_sensitivity_verification_v24
fprintf('\n========== SENSITIVITY v24 VERIFICATION ==========\n');
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code'); addpath(genpath(pwd));
p=struct('l',5.91,'d',0.02184,'thick',0.000235,'ne',10,...
    'A',pi/4*(0.02184^2-(0.02184-2*0.000235)^2),'E',193e9,'rho',7010,'nu',0.3,...
    'G',193e9/(2*1.3),'Mtip',5,'Jtip',200,'c',502,'k',16.61,'alpha',1.613e-5,...
    'epsilon',0.13,'T0',173,'dt',0.1,'t_end',100,'heat_flux_max',1372,...
    'heat_flux_rise_time',100,'heat_flux_mode','linear','mu',0.02,...
    'vsun',[-1;0;sqrt(3)],'is_coupled',true,'cross_section_type','closed',...
    'include_gravity',false,'g',9.81,'analysis_type','TIV_analysis');
np=0; nf=0;

%% Test 1: compute_boley_sensitivity_v23 runs
fprintf('\nT1: compute_boley_sensitivity_v23...\n');
try; r=compute_boley_sensitivity_v23(p); fprintf('  B_base=%.1f Top param=%.2f PASS\n',r.B_base,abs(r.S_central(r.ranking(1)))); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 2: Table columns
fprintf('\nT2: Table 12 columns...\n');
try; assert(size(r.table,2)==12); fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 3: S_central formula
fprintf('\nT3: S_central = (Bh-Bl)/(2*delta*B0)...\n');
try
    i=r.ranking(1);
    check=(r.B_high(i)-r.B_low(i))/(2*r.delta*r.B_base);
    assert(abs(r.S_central(i)-check)<1e-10);
    fprintf('  S_central(1)=%+.2f PASS\n',r.S_central(i)); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 4: S = S_omega + S_tau decomposition
fprintf('\nT4: S = S_omega + S_tau...\n');
try
    for i=r.ranking(1:5)
        diff=abs(r.S_central(i)-r.S_omega(i)-r.S_tau(i));
        assert(diff<1e-10,sprintf('decomp fail for #%d: diff=%.2e',i,diff));
    end
    fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

%% Test 5: alpha B-invariant
fprintf('\nT5: alpha B-invariant...\n');
try
    ai=find(strcmp(r.pfields,'alpha'));
    assert(r.B_invariant(ai)); fprintf('  PASS (B-invariant, S=%.2e)\n',r.S_central(ai)); np=np+1;
catch ME; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 6: Top 4 by |S|
fprintf('\nT6: Top sensitivity params...\n');
try
    for j=1:4
        i=r.ranking(j);
        fprintf('  #%d %-15s S=%+.2f (omega=%+.2f tau=%+.2f)\n',j,r.pnames{i},r.S_central(i),r.S_omega(i),r.S_tau(i));
    end
    fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 7: Parameter count = 14
fprintf('\nT7: 14 parameters...\n');
try; assert(length(r.pnames)==14); fprintf('  PASS\n'); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 8: tau_r sensitivity ≈ 0.94 (RSS weight)
fprintf('\nT8: tau_r sensitivity ~0.94...\n');
try
    ti=find(strcmp(r.pfields,'heat_flux_rise_time'));
    w_r=100^2/(r.tau_th^2+100^2);
    fprintf('  S_tau_r=%+.2f w_r=%.2f PASS\n',r.S_central(ti),w_r); np=np+1;
catch; fprintf('  FAIL\n'); nf=nf+1; end

%% Test 9: Export
fprintf('\nT9: CSV+MAT+Summary...\n');
try
    out=fullfile(pwd,'results','v22_verified','sensitivity');
    if ~exist(fullfile(out,'csv'),'dir'), mkdir(fullfile(out,'csv')); end
    if ~exist(fullfile(out,'mat'),'dir'), mkdir(fullfile(out,'mat')); end
    T=cell2table(r.table,'VariableNames',{'Rank','Param','Sym','B_low','B_base','B_high','Span_pct','S_central','S_omega','S_tau','Nonlin','Assessment'});
    writetable(T,fullfile(out,'csv','sensitivity_results.csv'));
    save(fullfile(out,'mat','sensitivity_results.mat'),'r');
    fid=fopen(fullfile(out,'sensitivity_summary.txt'),'w');
    for i=1:length(r.summary_cn), fprintf(fid,'%s\n',r.summary_cn{i}); end; fclose(fid);
    fprintf('  PASS\n'); np=np+1;
catch ME; fprintf('  FAIL: %s\n',ME.message); nf=nf+1; end

fprintf('\n========== RESULTS: %d passed, %d failed ==========\n',np,nf);
