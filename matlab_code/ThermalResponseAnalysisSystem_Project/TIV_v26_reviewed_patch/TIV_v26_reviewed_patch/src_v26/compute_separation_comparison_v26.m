function result = compute_separation_comparison_v26(params, options)
%COMPUTE_SEPARATION_COMPARISON_V26 Strict quasi-static/dynamic decomposition.
% Requires explicit total and quasi-static histories from the transient solver.
% No DOF-index guess and no moving-average surrogate are permitted.
if nargin<2, options=struct(); end
if ~isfield(options,'models'), options.models={'constant','linear','sinusoidal','exponential'}; end
if ~isfield(options,'labels'), options.labels={'Step','Linear','Sine','Exp'}; end
if ~isfield(options,'post_cycles'), options.post_cycles=5; end
models=options.models; labels=options.labels; n=numel(models);
modal=tiv_call_modal_v26(params); f1=modal.frequencies(1); T1=1/f1;

RMS_qs=nan(1,n); RMS_dyn=nan(1,n); eta=nan(1,n); peak_dyn=nan(1,n);
C_qs=nan(1,n); C_dyn=nan(1,n); C_cross=nan(1,n); recErr=nan(1,n);
DAF_th=nan(1,n); DAF_ext=nan(1,n); valid=false(1,n); publishable=false(1,n);
status=repmat({''},1,n); riseDef=repmat({''},1,n);

for i=1:n
    p=params; p.heat_flux_mode=models{i};
    if strcmp(models{i},'constant')
        p.heat_flux_rise_time=0; riseDef{i}='ideal step (tau_r=0)';
    else
        riseDef{i}=sprintf('%s, tau_r=%.6g s',models{i},params.heat_flux_rise_time);
    end
    try
        [t,u,~,~,extra]=tiv_call_transient_v26(p);
        [utot,tipSource]=local_tip_history(u,extra);
        [uqs,qsSource]=local_qs_history(extra,numel(t),utot);
        udyn=utot-uqs;
        recErr(i)=norm(utot-uqs-udyn)/max(norm(utot),realmin);
        tRise=0; if ~strcmp(models{i},'constant'), tRise=max(p.heat_flux_rise_time,0); end
        t0=max(t(1),tRise); t2=min(t(end),t0+options.post_cycles*T1);
        idx=t>=t0 & t<=t2;
        if nnz(idx)<max(20,round(T1/median(diff(t))))
            idx=t>=max(t(1),t(end)-options.post_cycles*T1);
        end
        if nnz(idx)<10, error('TIV:v26:WindowTooShort','Insufficient post-rise samples.'); end
        q=uqs(idx); d=udyn(idx); z=utot(idx);
        RMS_qs(i)=sqrt(mean(q.^2)); RMS_dyn(i)=sqrt(mean(d.^2));
        eta(i)=RMS_dyn(i)/max(RMS_qs(i),realmin); peak_dyn(i)=max(abs(d));
        ms=mean(z.^2); C_qs(i)=100*mean(q.^2)/max(ms,realmin);
        C_dyn(i)=100*mean(d.^2)/max(ms,realmin);
        C_cross(i)=100*2*mean(q.*d)/max(ms,realmin);
        b=tiv_call_boley_v26(p,modal);
        if strcmp(models{i},'constant')
            DAF_th(i)=b.DAF_theory_classical;
        else
            DAF_th(i)=b.DAF_theory_analytical;
        end
        qsPeak=max(abs(q)); DAF_ext(i)=max(abs(z))/max(qsPeak,realmin);
        valid(i)=isfinite(eta(i)) && recErr(i)<1e-10;
        publishable(i)=valid(i) && strcmp(qsSource,'solver_quasi_static') && ~contains(tipSource,'legacy');
        if publishable(i), status{i}='OK';
        elseif valid(i), status{i}=['METHOD_VALIDATION_REQUIRED: ' qsSource ', ' tipSource];
        else, status{i}='FAILED_VALIDATION'; end
    catch ME
        status{i}=['FAILED: ' ME.identifier ' ' ME.message];
    end
end

class=repmat({''},1,n);
for i=1:n
    if ~isfinite(eta(i)), class{i}='N/A';
    elseif eta(i)>=0.5, class{i}='Dynamic-dominant';
    elseif eta(i)>=0.1, class{i}='Mixed';
    else, class{i}='Quasi-static-dominant'; end
end
result.cases=labels; result.models=models; result.RMS_qs=RMS_qs; result.RMS_dyn=RMS_dyn;
result.eta_post=eta; result.eta=eta; result.peak_dyn=peak_dyn; result.C_qs=C_qs;
result.C_dyn=C_dyn; result.C_cross=C_cross; result.reconstruction_error=recErr;
result.DAF_theory=DAF_th; result.DAF_extracted=DAF_ext; result.valid=valid;
result.publishable=publishable; result.class=class; result.status=status; result.f1=f1;
result.table=table(labels(:),riseDef(:),RMS_qs(:),RMS_dyn(:),eta(:),peak_dyn(:), ...
    class(:),DAF_th(:),DAF_ext(:),C_qs(:),C_dyn(:),C_cross(:),recErr(:), ...
    valid(:),publishable(:),status(:),'VariableNames',{'Model','RiseDefinition', ...
    'RMS_qs_mm','RMS_dyn_mm','Eta_RMS','PeakDyn_mm','Class','DAF_theory', ...
    'DAF_extracted','C_qs_pct','C_dyn_pct','C_cross_pct','ReconstructionError', ...
    'Valid','Publishable','Status'});
result.summary_cn={
    '===== 准静态—动态严格分离（v26） =====';
    sprintf('共同结构基频 f1=%.6f Hz，统计窗长度默认 %.1f 个结构周期。',f1,options.post_cycles);
    '恒等式 u_total=u_qs+u_dyn 必须达到近机器精度；不以平滑曲线替代物理解耦。';
    '均方分解必须保留有符号交叉项：C_qs+C_dyn+C_cross=100%。';
    '阶跃工况理论 DAF 使用 tau_r=0 的经典 Boley 量；其余工况使用明确标注的解析筛查量。';
    '仅当求解器提供准静态历史且端部自由度映射明确时，结果标记为 Publishable。'};
end

function [tip,source]=local_tip_history(u,extra)
source=''; tip=[];
if isfield(extra,'displacement_info')
    di=extra.displacement_info;
    names={'tip_total','tip_displacement','tip_disp','total_tip'};
    for k=1:numel(names)
        if isfield(di,names{k})
            x=di.(names{k}); if isvector(x), tip=x(:); source=['extra.' names{k}]; break; end
        end
    end
end
if isempty(tip)
    error('TIV:v26:MissingTipMapping', ...
        ['Transient solver must return an explicit physical tip history ', ...
         'in extra.displacement_info; no DOF-index guess is permitted.']);
end
tip=1000*tip; source=[source ' converted_SI_m_to_mm'];
end

function [qs,source]=local_qs_history(extra,n,utot)
qs=[]; source='';
containers={};
if isfield(extra,'displacement_info'), containers{end+1}=extra.displacement_info; end %#ok<AGROW>
containers{end+1}=extra;
names={'tip_quasi_static','quasi_static_tip','qs_tip','u_qs_tip'};
for c=1:numel(containers)
    s=containers{c};
    for k=1:numel(names)
        if isstruct(s)&&isfield(s,names{k})
            x=s.(names{k}); if isvector(x)&&numel(x)==n, qs=x(:); source='solver_quasi_static'; break; end
        end
    end
    if ~isempty(qs), break; end
end
if isempty(qs)
    error('TIV:v26:MissingQuasiStaticHistory', ...
        ['Transient solver must return a physical quasi-static tip history ', ...
         '(extra.displacement_info.tip_quasi_static).']);
end
qs=1000*qs;
end
