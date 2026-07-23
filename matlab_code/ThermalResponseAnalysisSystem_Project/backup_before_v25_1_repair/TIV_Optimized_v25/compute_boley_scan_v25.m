function result = compute_boley_scan_v25(params, options)
%COMPUTE_BOLEY_SCAN_V25 Literature-aware Boley screening curves.
% The RSS curve is explicitly a code-defined engineering screening model.
% Wang et al. (2022) effective TCT requires extraction from a calculated
% cross-sectional temperature-difference history and is not reproduced by RSS.
if nargin < 2, options = struct(); end
modal = solve_structural_modes_v25(params);
base_opts = struct('thermal_time_model','conduction');
if isfield(options,'thermal_time_model'), base_opts.thermal_time_model=options.thermal_time_model; end
b0 = evaluate_boley_v25(params, modal, struct(), base_opts);
f1=b0.f1; omega1=b0.omega1; tau_th=b0.tau_th_classical;
B_classical=b0.B_classical; DAF_classical=b0.DAF_theory_classical;

tr_min=0.5; tr_max=1000; n_dense=160;
if isfield(options,'tau_r_range'), tr_min=options.tau_r_range(1); tr_max=options.tau_r_range(2); end
if isfield(options,'n_dense'), n_dense=options.n_dense; end
if ~(isfinite(tr_min)&&isfinite(tr_max)&&tr_min>0&&tr_max>tr_min)
    error('TIV:BoleyScan:BadRange','tau_r_range must contain positive increasing values.');
end
tau_r_dense=logspace(log10(tr_min),log10(tr_max),n_dense);
tau_eff_dense=hypot(tau_th,tau_r_dense);
B_eff_dense=omega1*tau_eff_dense;
DAF_eff_dense=1+1./sqrt(1+B_eff_dense.^2);
alpha_dense=tau_r_dense/tau_th;

marker_default=[1 5 10 12 13 15 20 30 50 100 500];
tau_r_mark=marker_default(marker_default>=tr_min & marker_default<=tr_max);
if isfield(options,'tau_r_mark'), tau_r_mark=sort(unique(options.tau_r_mark(:)')); end
tau_eff_mark=hypot(tau_th,tau_r_mark);
B_eff_mark=omega1*tau_eff_mark;
DAF_eff_mark=1+1./sqrt(1+B_eff_mark.^2);
alpha_mark=tau_r_mark/tau_th;

tau_r_crit=NaN;
if B_classical<10
    v=(10/omega1)^2-tau_th^2;
    if v>=0, tau_r_crit=sqrt(v); end
end
regions=cell(size(tau_r_mark));
for i=1:numel(tau_r_mark)
    if B_eff_mark(i)<1, regions{i}='Strong-dynamic';
    elseif B_eff_mark(i)<10, regions{i}='Transition';
    else, regions{i}='Quasi-static'; end
end

tbl=cell(numel(tau_r_mark),12);
for i=1:numel(tau_r_mark)
    tbl{i,1}=tau_r_mark(i); tbl{i,2}=tau_th; tbl{i,3}=tau_eff_mark(i);
    tbl{i,4}=alpha_mark(i); tbl{i,5}=B_classical; tbl{i,6}=B_eff_mark(i);
    tbl{i,7}=DAF_classical; tbl{i,8}=DAF_eff_mark(i);
    tbl{i,9}='--'; tbl{i,10}='--'; tbl{i,11}=regions{i}; tbl{i,12}='RSS_SCREENING';
end

if B_classical<1, reg='强动态区'; elseif B_classical<10, reg='过渡区'; else, reg='准静态主导区'; end
if isfinite(tau_r_crit)
    crit=sprintf('以 B_{RSS}=10 作为工程分区线时，tau_r ≈ %.2f s。该值不是热颤振临界时间。',tau_r_crit);
else
    crit='当前结构的经典 B 已不小于10，不存在正的 RSS 分区交点。';
end
summary_cn={
    '===== Boley 时间尺度筛查 (v25) =====';'';
    sprintf('f1 = %.6f Hz，omega1 = %.6f rad/s。',f1,omega1);
    sprintf('基础热特征时间 tau_T = %.4f s，来源：%s。',tau_th,b0.thermal_time_source);
    sprintf('B_classical = %.4f，DAF_classical = %.6f，工程分区：%s。',B_classical,DAF_classical,reg);'';
    'RSS 定义：tau_RSS=sqrt(tau_T^2+tau_r^2)，仅作为代码工程筛查。';
    'Wang等(2022)的有效TCT应由计算温差时程的统计分析提取，不能把RSS写成文献原式。';
    sprintf('扫描 tau_r=[%.2f, %.2f] s，B_RSS=[%.4f, %.4f]，DAF_RSS=[%.6f, %.6f]。',...
        tau_r_dense(1),tau_r_dense(end),B_eff_dense(1),B_eff_dense(end),DAF_eff_dense(1),DAF_eff_dense(end));
    crit;'';
    'B=1和B=10仅用于时间尺度响应分区，不是稳定性、热颤振或失效边界。';
    '最终验证需同时给出：FEM温差提取的tau_eff、B_eff，以及总位移/准静态位移得到的实际DAF。'};

result=struct('version','v25','analysis_level','RSS_ENGINEERING_SCREENING',...
    'f1',f1,'omega1',omega1,'tau_th',tau_th,'B_classical',B_classical,...
    'DAF_classical',DAF_classical,'tau_r_dense',tau_r_dense,'tau_eff_dense',tau_eff_dense,...
    'B_eff_dense',B_eff_dense,'DAF_eff_dense',DAF_eff_dense,'alpha_dense',alpha_dense,...
    'tau_r_mark',tau_r_mark,'tau_eff_mark',tau_eff_mark,'B_eff_mark',B_eff_mark,...
    'DAF_eff_mark',DAF_eff_mark,'alpha_mark',alpha_mark,'tau_r_crit',tau_r_crit,...
    'regions',{regions},'has_FEM',false,'status','SCREENING_ONLY','table',{tbl},...
    'summary_cn',{summary_cn},'method_note',b0.validity);
end
