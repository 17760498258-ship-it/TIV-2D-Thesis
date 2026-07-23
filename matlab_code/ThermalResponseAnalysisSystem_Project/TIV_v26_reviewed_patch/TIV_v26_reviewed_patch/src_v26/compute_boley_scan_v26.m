function result = compute_boley_scan_v26(params, options)
%COMPUTE_BOLEY_SCAN_V26 Classical Boley and RSS screening scan.
% The RSS relation tau_RSS = hypot(tau_th,tau_r) is explicitly treated as
% an engineering screening approximation, not a FEM result or a replacement
% for the literature definition B = omega_1*tau_th.

if nargin < 2
    options = struct();
end
if ~isfield(options,'tau_r_dense')
    options.tau_r_dense = logspace(log10(0.5),log10(1000),220);
end
if ~isfield(options,'tau_r_mark')
    options.tau_r_mark = [1 5 10 12 13 15 20 30 50 100 500];
end

tauDense = unique(options.tau_r_dense(:).');
tauMark = unique(options.tau_r_mark(:).');
if any(~isfinite(tauDense)) || any(tauDense <= 0) || ...
        any(~isfinite(tauMark)) || any(tauMark <= 0)
    error('TIV:v26:InvalidRiseTimeScan', ...
        'All Boley scan rise times must be positive and finite.');
end

modal = tiv_call_modal_v26(params);
params0 = params;
params0.heat_flux_rise_time = 0;
b0 = tiv_call_boley_v26(params0,modal);

tauTh = b0.tau_th_classical;
omega1 = b0.omega1;
Bclass = omega1*tauTh;
DAFclass = 1 + 1/sqrt(1+Bclass^2);

tauEffDense = hypot(tauTh,tauDense);
BRssDense = omega1*tauEffDense;
DAFRssDense = 1 + 1./sqrt(1+BRssDense.^2);
alphaDense = tauDense/tauTh;

tauEffMark = hypot(tauTh,tauMark);
BRssMark = omega1*tauEffMark;
DAFRssMark = 1 + 1./sqrt(1+BRssMark.^2);
alphaMark = tauMark/tauTh;

if omega1 > 0 && 10/omega1 > tauTh
    tauCrit = sqrt((10/omega1)^2-tauTh^2);
else
    tauCrit = NaN;
end

regime = strings(numel(tauMark),1);
for i = 1:numel(tauMark)
    if BRssMark(i) < 1
        regime(i) = "Dynamic-screening";
    elseif BRssMark(i) < 10
        regime(i) = "Transition-screening";
    else
        regime(i) = "Quasi-static-screening";
    end
end
status = repmat("SCREENING_ONLY",numel(tauMark),1);
DAFFem = nan(numel(tauMark),1);
DAFErr = nan(numel(tauMark),1);

result.table = table(tauMark(:),repmat(tauTh,numel(tauMark),1), ...
    tauEffMark(:),alphaMark(:),repmat(Bclass,numel(tauMark),1), ...
    BRssMark(:),repmat(DAFclass,numel(tauMark),1),DAFRssMark(:), ...
    DAFFem,DAFErr,regime,status, ...
    'VariableNames',{'tau_r_s','tau_th_s','tau_RSS_s','alpha', ...
    'B_classical','B_RSS','DAF_classical','DAF_RSS', ...
    'DAF_FEM','DAF_error_pct','ScreeningRegime','Status'});

result.f1 = modal.frequencies(1);
result.omega1 = omega1;
result.tau_th = tauTh;
result.B_classical = Bclass;
result.DAF_classical = DAFclass;
result.tau_r_dense = tauDense;
result.alpha_dense = alphaDense;
result.tau_eff_dense = tauEffDense;
result.B_eff_dense = BRssDense;      % compatibility alias
result.B_RSS_dense = BRssDense;
result.DAF_eff_dense = DAFRssDense;  % compatibility alias
result.DAF_RSS_dense = DAFRssDense;
result.tau_r_mark = tauMark;
result.alpha_mark = alphaMark;
result.tau_eff_mark = tauEffMark;
result.B_eff_mark = BRssMark;
result.B_RSS_mark = BRssMark;
result.DAF_eff_mark = DAFRssMark;
result.DAF_RSS_mark = DAFRssMark;
result.tau_r_crit = tauCrit;
result.analysis_level = 'SCREENING_ONLY';
result.fem_connected = false;
result.rss_definition = 'tau_RSS = sqrt(tau_th^2 + tau_r^2)';

critText = 'N/A';
if isfinite(tauCrit)
    critText = sprintf('%.2f s',tauCrit);
end
result.summary_cn = {
    '===== Boley 时间尺度筛查（v26） =====';
    sprintf('结构基频 f1 = %.6f Hz，omega1 = %.6f rad/s。',result.f1,omega1);
    sprintf('经典热特征时间 tau_th = %.4f s，B_classical = %.4f，DAF_classical = %.4f。', ...
        tauTh,Bclass,DAFclass);
    sprintf('RSS 筛查定义：%s。',result.rss_definition);
    sprintf('B_RSS=10 对应的经验分区上升时间约为 %s。',critText);
    'B=1 与 B=10 仅为本程序采用的时间尺度筛查分区，不是失稳或失效阈值。';
    'B_RSS 与 DAF_RSS 为工程筛查量；未连接瞬态 FEM 时，DAF_FEM 必须保持 NaN。';
    '热流上升越慢时，B_RSS 增大、DAF_RSS 趋近 1，表示动态放大估计减弱。'};
end
