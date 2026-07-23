function result=compute_growth_event_v26(params,options)
%COMPUTE_GROWTH_EVENT_V26 Native measured-envelope growth/event analysis.
% Every reported growth rate is fitted from an actually computed physical
% dynamic-tip history. Positive measured growth is not labelled flutter.
if nargin<2,options=struct();end
options=local_options(params,options);
modal=tiv_call_modal_v26(params);T1=1/modal.frequencies(1);

cases=local_cases(params,options);n=numel(cases);
gamma=nan(n,1);lo=gamma;hi=gamma;R2=gamma;gamma10=gamma;
obsMax=gamma;eventTime=gamma;obsEnd=gamma;regime=strings(n,1);
eventStatus=strings(n,1);censorType=strings(n,1);valid=false(n,1);status=strings(n,1);
baseData=struct();
for i=1:n
    try
        d=local_analyze_case(cases(i).params,T1,options);
        gamma(i)=d.gamma;lo(i)=d.gamma_lo;hi(i)=d.gamma_hi;R2(i)=d.R2;
        gamma10(i)=d.gamma10_pct;obsMax(i)=d.observed_max_mm;
        eventTime(i)=d.event_time_s;obsEnd(i)=d.observation_end_s;
        regime(i)=d.regime;eventStatus(i)=d.event_status;censorType(i)=d.censor_type;
        valid(i)=d.valid;status(i)=d.status;
        if i==1,baseData=d;end
    catch ME
        regime(i)="failed";eventStatus(i)="NOT_EVALUATED_SOLVER_FAILED";
        censorType(i)="not_evaluated";status(i)=string(ME.identifier)+": "+string(ME.message);
    end
end
T=table(string({cases.name}).',string({cases.parameter_type}).',[cases.parameter_value].', ...
    gamma,lo,hi,gamma10,R2,obsMax,eventStatus,eventTime,obsEnd,censorType,regime,valid,status, ...
    'VariableNames',{'Case','ParameterType','ParameterValue','Gamma_sInv','GammaCI_low', ...
    'GammaCI_high','Gamma10_pct','R2','ObservedMax_mm','EventStatus','EventTime_s', ...
    'ObservationEnd_s','CensorType','ResponseRegime','Valid','Status'});
result=struct();result.table=T;result.gamma=gamma(1);result.gamma_CI_low=lo(1);
result.gamma_CI_high=hi(1);result.gamma10_pct=gamma10(1);result.R2=R2(1);
result.regime=char(regime(1));result.event_enabled=options.event_enabled;
result.Acrit_mm=options.Acrit_mm;result.model_supports_nonlinear_escape=false;
result.analysis_level='MEASURED_DYNAMIC_ENVELOPE_GROWTH_AND_EVENT_AUDIT';
if options.event_enabled
    result.event_definition=sprintf('First cycle amplitude >= %.6g mm',options.Acrit_mm);
else
    result.event_definition='NOT_EVALUATED_NO_USER_THRESHOLD';
end
if ~isempty(fieldnames(baseData))
    result.t=baseData.t;result.tip_disp_mm=baseData.dynamic_mm;
    result.cycle_time=baseData.cycle_time;result.cycle_amp_mm=baseData.cycle_amp_mm;
    result.t_end=baseData.observation_end_s;
end
result.summary_cn={
    '===== 增长率与阈值事件分析（v26） =====';
    sprintf('结构周期 T1=%.6g s；包络拟合至少需要 %d 个完整周期。',T1,options.fit_min_cycles);
    '增长率仅从求解器提供的物理动态端部位移或 total-minus-quasi-static 历史提取；不使用移动平均构造动态分量。';
    '每个热流/阻尼扫描工况独立求解、独立拟合和独立分类，不以基准工况覆盖整张表。';
    '95%置信区间完全大于零才标记 measured_growth，完全小于零才标记 measured_decay。';
    '正增长率只是有限观察窗内的测量结果，不自动等同于热颤振或非线性逃逸。';
    '阈值未启用时为 NOT_EVALUATED；启用后未观测到事件时为 right-censored，而不是“永不发生”。';
    sprintf('扫描：%d 个工况；有效拟合 %d 个。',n,sum(valid))};
end

function o=local_options(p,o)
if ~isfield(o,'event_enabled'),o.event_enabled=false;end
if ~isfield(o,'Acrit_mm'),o.Acrit_mm=NaN;end
if ~isfield(o,'fit_min_cycles'),o.fit_min_cycles=8;end
if ~isfield(o,'run_sweeps'),o.run_sweeps=true;end
if ~isfield(o,'flux_values')
    q=local_get(p,'heat_flux_max',NaN);
    if isfinite(q)&&q>0,o.flux_values=q*[0.5 0.75 1.25 1.5];else,o.flux_values=[];end
end
if ~isfield(o,'damping_values')
    z=local_get(p,'mu',NaN);
    if isfinite(z)&&z>0,o.damping_values=unique(z*[0.5 0.75 1.25 1.5]);else,o.damping_values=[];end
end
if o.event_enabled && ~(isscalar(o.Acrit_mm)&&isfinite(o.Acrit_mm)&&o.Acrit_mm>0)
    error('TIV:v26:EventThreshold','Enabled threshold must be a positive finite value in mm.');
end
end

function c=local_cases(p,o)
c=struct('name','Base','parameter_type','base','parameter_value',NaN,'params',p);
if ~o.run_sweeps,return;end
for q=o.flux_values(:).'
    pc=p;pc.heat_flux_max=q;c(end+1)=struct('name',sprintf('Flux %.6g',q), ...
        'parameter_type','heat_flux_max_Wm2','parameter_value',q,'params',pc); %#ok<AGROW>
end
for z=o.damping_values(:).'
    pc=p;pc.mu=z;c(end+1)=struct('name',sprintf('Damping %.6g',z), ...
        'parameter_type','damping_input','parameter_value',z,'params',pc); %#ok<AGROW>
end
end

function d=local_analyze_case(p,T1,o)
[t,u,~,~,extra]=tiv_call_transient_v26(p);
[y,source]=local_dynamic_history(u,extra,numel(t));
y=1000*y(:); % structural solver displacement is SI metres
[a,tc]=local_cycle_amplitudes(t,y,T1);
[g,lo,hi,R2]=local_fit(tc,a,o.fit_min_cycles);
reg=local_regime(g,lo,hi);gamma10=NaN;if isfinite(g),gamma10=100*(exp(g*10*T1)-1);end
obs=max(a,[],'omitnan');evt=NaN;
if o.event_enabled,j=find(a>=o.Acrit_mm,1,'first');if ~isempty(j),evt=tc(j);end,end
if ~o.event_enabled,es="NOT_EVALUATED_NO_USER_THRESHOLD";ct="not_evaluated";
elseif isfinite(evt),es="EVENT_OBSERVED";ct="none";
else,es="RIGHT_CENSORED_NO_EVENT";ct="right";end
d=struct('t',t(:),'dynamic_mm',y,'cycle_time',tc,'cycle_amp_mm',a, ...
    'gamma',g,'gamma_lo',lo,'gamma_hi',hi,'R2',R2,'gamma10_pct',gamma10, ...
    'observed_max_mm',obs,'event_time_s',evt,'observation_end_s',t(end), ...
    'event_status',es,'censor_type',ct,'regime',reg,'valid',isfinite(g)&&isfinite(R2), ...
    'status',"OK: "+string(source));
end

function [y,source]=local_dynamic_history(u,extra,n)
y=[];source='';
if isstruct(extra)&&isfield(extra,'displacement_info')
    di=extra.displacement_info;
    names={'tip_dynamic','dynamic_tip','u_dynamic_tip'};
    for k=1:numel(names)
        if isfield(di,names{k})&&isvector(di.(names{k}))&&numel(di.(names{k}))==n
            y=di.(names{k})(:);source=['extra.displacement_info.' names{k}];return;
        end
    end
    totalNames={'tip_total','tip_displacement','tip_disp','total_tip'};
    qsNames={'tip_quasi_static','quasi_static_tip','qs_tip','u_qs_tip'};
    total=[];qs=[];
    for k=1:numel(totalNames),if isfield(di,totalNames{k})&&isvector(di.(totalNames{k}))&&numel(di.(totalNames{k}))==n,total=di.(totalNames{k})(:);break;end,end
    for k=1:numel(qsNames),if isfield(di,qsNames{k})&&isvector(di.(qsNames{k}))&&numel(di.(qsNames{k}))==n,qs=di.(qsNames{k})(:);break;end,end
    if ~isempty(total)&&~isempty(qs),y=total-qs;source='solver total minus solver quasi-static';return;end
end
error('TIV:v26:MissingDynamicHistory', ...
    ['Growth analysis requires extra.displacement_info.tip_dynamic or ', ...
     'both physical tip_total and tip_quasi_static histories.']);
end

function [a,tc]=local_cycle_amplitudes(t,y,T)
edges=t(1):T:t(end);a=[];tc=[];
for i=1:numel(edges)-1
    idx=t>=edges(i)&t<edges(i+1);
    if nnz(idx)>=4,a(end+1,1)=0.5*(max(y(idx))-min(y(idx)));tc(end+1,1)=mean(t(idx));end %#ok<AGROW>
end
end
function [g,lo,hi,R2]=local_fit(t,a,minN)
ok=isfinite(t)&isfinite(a)&a>0;t=t(ok);a=a(ok);
if numel(a)<minN,g=NaN;lo=NaN;hi=NaN;R2=NaN;return;end
X=[ones(numel(t),1),t(:)];z=log(a(:));b=X\z;r=z-X*b;dof=max(numel(z)-2,1);
s2=sum(r.^2)/dof;C=s2*((X.'*X)\eye(2));se=sqrt(max(C(2,2),0));
g=b(2);lo=g-1.96*se;hi=g+1.96*se;R2=1-sum(r.^2)/max(sum((z-mean(z)).^2),realmin);
end
function r=local_regime(g,lo,hi)
if ~isfinite(g),r="insufficient_data";elseif isfinite(lo)&&lo>0,r="measured_growth";elseif isfinite(hi)&&hi<0,r="measured_decay";else,r="statistically_neutral";end
end
function v=local_get(s,n,d),if isfield(s,n),v=s.(n);else,v=d;end,end
