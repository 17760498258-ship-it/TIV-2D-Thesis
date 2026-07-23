%% Phase 3: Separation + Escape combined tests
clear; restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
pass=0; fail=0;

%% === SEPARATION TESTS ===
fprintf('=== S1: Separation — pure static ===\n');
t=0:0.1:100; N=length(t); qs=0.01*(1-exp(-t/50)); dyn=zeros(1,N); total=qs+dyn;
s1=compute_separation_metrics_v21(total,qs,t,NaN);
fprintf('  RMS_static=%.4e, RMS_dynamic=%.4e, eta_rms=%.4f, class=%s\n', s1.RMS_static,s1.RMS_dynamic,s1.eta_rms,s1.class);
% Dynamic near-zero → eta_rms should be very small
if ~isnan(s1.eta_rms) && s1.eta_rms < 0.01
    fprintf('  PASS: pure static gives low eta\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

fprintf('\n=== S2: Separation — constant static + dynamic ===\n');
t=0:0.1:100; N=length(t); qs2=0.01*ones(1,N); dyn2=0.002*sin(2*pi*0.5*t); total2=qs2+dyn2;
s2=compute_separation_metrics_v21(total2,qs2,t,NaN);
fprintf('  RMS_static=%.4e (should be ~0.01), static_mean=%.6f\n', s2.RMS_static,s2.static_mean);
fprintf('  eta_mean=%.4f, eta_rms=%.4f, DAF_ext=%.4f\n', s2.eta_mean,s2.eta_rms,s2.DAF_extracted);
% For constant static, RMS_static ~ |static_mean| ~ 0.01
% Dynamic RMS should be ~ 0.002/sqrt(2) ≈ 0.0014
% eta_rms ~ 0.0014/0.01 ≈ 0.14
if s2.eta_rms > 0.05 && s2.eta_rms < 0.5
    fprintf('  PASS: reasonable eta for known signal\n'); pass=pass+1;
else; fprintf('  FAIL: unexpected eta\n'); fail=fail+1; end

fprintf('\n=== S3: Separation — zero static (NaN handling) ===\n');
qs3=zeros(1,N); dyn3=0.001*sin(2*pi*0.5*t); total3=qs3+dyn3;
s3=compute_separation_metrics_v21(total3,qs3,t,NaN);
fprintf('  eta_mean=%s, DAF_extracted=%s\n', mat2str(s3.eta_mean), mat2str(s3.DAF_extracted));
if isnan(s3.eta_mean) && isnan(s3.DAF_extracted)
    fprintf('  PASS: returns NaN for zero-static (not Inf, not 1.0)\n'); pass=pass+1;
else; fprintf('  FAIL: should return NaN\n'); fail=fail+1; end

%% === ESCAPE TESTS ===
% Build minimal modal
pp=struct(); pp.l=5.91; pp.d=0.02184; pp.thick=0.000235; pp.ne=10;
pp.E=193e9; pp.rho=7010; pp.nu=0.3; pp.Mtip=5; pp.Jtip=200;
[pp,~]=validate_and_complete_params_v21(pp);
modal= solve_structural_modes(pp);
T1=1/modal.frequencies(1);
fprintf('\n=== E1: Escape — stable decay (no escape) ===\n');
t=0:0.1:500; sig1=0.001*sin(2*pi*t/T1).*exp(-0.005*t);
e1=detect_escape_time_v21(t,sig1,modal);
fprintf('  has_escape=%d, t_esc=%s\n', e1.has_escape, mat2str(e1.t_esc));
if ~e1.has_escape && isnan(e1.t_esc); fprintf('  PASS\n'); pass=pass+1; else; fprintf('  FAIL\n'); fail=fail+1; end

fprintf('\n=== E2: Escape — constant amplitude (no escape) ===\n');
sig2=0.001*sin(2*pi*t/T1);
e2=detect_escape_time_v21(t,sig2,modal);
fprintf('  has_escape=%d, t_esc=%s\n', e2.has_escape, mat2str(e2.t_esc));
if ~e2.has_escape; fprintf('  PASS\n'); pass=pass+1; else; fprintf('  FAIL\n'); fail=fail+1; end

fprintf('\n=== E3: Escape — late growth (should detect) ===\n');
t0=300; sig3=0.0005*sin(2*pi*t/T1);
sig3(t>t0)=sig3(t>t0).*exp(0.02*(t(t>t0)-t0));
e3=detect_escape_time_v21(t,sig3,modal);
fprintf('  has_escape=%d, t_esc=%.1f (expected near %d)\n', e3.has_escape, e3.t_esc, t0);
if e3.has_escape && e3.t_esc > 250 && e3.t_esc < 400
    fprintf('  PASS: detected near expected time\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

fprintf('\n=== E4: Escape — fast divergence (early detection) ===\n');
sig4=0.0005*sin(2*pi*t/T1);
sig4(t>50)=sig4(t>50).*exp(0.1*(t(t>50)-50));
e4=detect_escape_time_v21(t,sig4,modal);
fprintf('  has_escape=%d, t_esc=%.1f (expected early)\n', e4.has_escape, e4.t_esc);
if e4.has_escape && e4.t_esc < 150
    fprintf('  PASS: early detection\n'); pass=pass+1;
else; fprintf('  FAIL\n'); fail=fail+1; end

fprintf('\n=== E5: Escape — quasi-static drift (noise only) ===\n');
sig5=0.01*(1-exp(-t/200))+0.00001*randn(1,length(t));
e5=detect_escape_time_v21(t,sig5,modal);
fprintf('  has_escape=%d, t_esc=%s\n', e5.has_escape, mat2str(e5.t_esc));
if ~e5.has_escape; fprintf('  PASS\n'); pass=pass+1; else; fprintf('  FAIL\n'); fail=fail+1; end

%% SUMMARY
fprintf('\n========================================\n');
fprintf('  Phase 3: %d PASS, %d FAIL\n', pass, fail);
fprintf('========================================\n');
