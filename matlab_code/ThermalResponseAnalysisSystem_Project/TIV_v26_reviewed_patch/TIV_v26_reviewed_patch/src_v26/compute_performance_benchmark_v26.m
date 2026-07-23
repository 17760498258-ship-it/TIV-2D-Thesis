function result = compute_performance_benchmark_v26(params, options)
%COMPUTE_PERFORMANCE_BENCHMARK_V26 Measured solver runtime/step audit.
% No assumed milliseconds-per-step or synthetic temperature response is used.
if nargin < 2, options = struct(); end
if ~isfield(options,'max_time_s'), options.max_time_s = 300; end
if ~isfield(options,'include_adaptive'), options.include_adaptive = true; end
if ~isfield(options,'repeat_count'), options.repeat_count = 1; end
validateattributes(options.max_time_s,{'numeric'},{'scalar','positive','finite'});
validateattributes(options.repeat_count,{'numeric'},{'scalar','integer','>=',1});
baseDt = params.dt;
validateattributes(baseDt,{'numeric'},{'scalar','positive','finite'});

labels = {'Fixed dt','Fixed dt/2'};
dtRequested = [baseDt,baseDt/2];
adaptive = [false,false];
if options.include_adaptive
    labels{end+1} = 'Adaptive request'; %#ok<AGROW>
    dtRequested(end+1) = baseDt; %#ok<AGROW>
    adaptive(end+1) = true; %#ok<AGROW>
end
n = numel(labels);
wall = nan(1,n); nSteps = nan(1,n); dtMin=wall;dtMax=wall;dtMed=wall;
nonuniform=wall; peakTip=wall; valid=false(1,n); status=repmat({''},1,n);
Tcase=cell(1,n);rateCase=cell(1,n);timeCase=cell(1,n);dtCase=cell(1,n);

for i=1:n
    p=params;
    p.dt=dtRequested(i);
    p.t_end=min(params.t_end,options.max_time_s);
    p.use_adaptive_dt=adaptive(i);
    elapsed=nan(options.repeat_count,1);
    try
        for r=1:options.repeat_count
            ticId=tic;
            [t,u,T0,~,extra]=tiv_call_transient_v26(p);
            elapsed(r)=toc(ticId);
        end
        dti=diff(t);
        wall(i)=median(elapsed);
        nSteps(i)=numel(t)-1;
        dtMin(i)=min(dti);dtMax(i)=max(dti);dtMed(i)=median(dti);
        nonuniform(i)=std(dti)/max(mean(dti),realmin);
        tip=local_tip(u,extra);
        peakTip(i)=1000*max(abs(tip));
        [Tavg,rate]=local_temperature(T0,t);
        Tcase{i}=Tavg;rateCase{i}=rate;timeCase{i}=t;dtCase{i}=[dti(1);dti];
        valid(i)=all(isfinite([wall(i),nSteps(i),dtMin(i),dtMax(i),peakTip(i)]));
        if adaptive(i) && nonuniform(i)<1e-8
            status{i}='ADAPTIVE_REQUEST_RETURNED_UNIFORM_TIME_GRID';
        else
            status{i}='OK_MEASURED';
        end
    catch ME
        status{i}=['FAILED: ' ME.identifier ' ' ME.message];
    end
end

ref=find(valid & ~adaptive,1,'last');
peakErr=nan(1,n);runtimeRatio=nan(1,n);stepRatio=nan(1,n);
if ~isempty(ref)
    peakErr(valid)=100*abs(peakTip(valid)-peakTip(ref))/max(abs(peakTip(ref)),realmin);
    runtimeRatio(valid)=wall(ref)./wall(valid);
    stepRatio(valid)=nSteps(ref)./nSteps(valid);
end
publishable=valid & peakErr<=2;
if any(adaptive)
    publishable(adaptive)=publishable(adaptive) & nonuniform(adaptive)>=1e-8;
end

result=struct();result.labels=labels;result.dt_requested=dtRequested;result.adaptive_requested=adaptive;
result.wall_time_s=wall;result.n_steps=nSteps;result.dt_min=dtMin;result.dt_max=dtMax;
result.dt_median=dtMed;result.nonuniformity=nonuniform;result.peak_tip_mm=peakTip;
result.peak_error_pct=peakErr;result.runtime_speedup_vs_finest_fixed=runtimeRatio;
result.step_ratio_vs_finest_fixed=stepRatio;result.valid=valid;result.publishable=publishable;
result.status=status;result.time_history=timeCase;result.dt_history=dtCase;
result.temperature_average_K=Tcase;result.temperature_rate_Ks=rateCase;
result.reference_index=ref;result.analysis_level='MEASURED_RUNTIME_AND_DISCRETIZATION_AUDIT';
result.table=table(labels(:),adaptive(:),dtRequested(:),nSteps(:),dtMin(:),dtMax(:),dtMed(:), ...
    nonuniform(:),wall(:),peakTip(:),peakErr(:),runtimeRatio(:),stepRatio(:), ...
    valid(:),publishable(:),status(:),'VariableNames', ...
    {'Mode','AdaptiveRequested','dt_requested_s','Steps','dt_min_s','dt_max_s', ...
    'dt_median_s','TimeGridNonuniformity','MeasuredWallTime_s','PeakTip_mm', ...
    'PeakError_vsFinest_pct','RuntimeSpeedup_vsFinest','StepRatio_vsFinest', ...
    'Valid','Publishable','Status'});
result.summary_cn={
    '===== 计算性能实测审计（v26） =====';
    sprintf('每个工况实际调用瞬态求解器 %d 次，耗时取中位数。',options.repeat_count);
    sprintf('基准仿真时长限制为 %.3g s；该限制仅用于性能审计并记录在结果中。',min(params.t_end,options.max_time_s));
    '步数、dt_min、dt_max 与墙钟时间均来自求解器实际输出，不使用“每步1 ms”等假设。';
    '固定 dt/2 工况作为当前精度参考；峰值差异不超过 2% 仅是最低数值筛查，不替代完整网格/时间步收敛。';
    '若勾选自适应但返回均匀时间网格，则标记 ADAPTIVE_REQUEST_RETURNED_UNIFORM_TIME_GRID，不能宣称自适应加速。'};
end

function tip=local_tip(u,extra)
tip=[];
if isstruct(extra)&&isfield(extra,'displacement_info')
    d=extra.displacement_info; names={'tip_total','tip_displacement','tip_disp','total_tip'};
    for k=1:numel(names)
        if isfield(d,names{k})&&isvector(d.(names{k})),tip=d.(names{k})(:);break;end
    end
end
if isempty(tip)
    error('TIV:v26:MissingTipMapping', ...
        'Performance accuracy audit requires extra.displacement_info.tip_total.');
end
end

function [Tavg,rate]=local_temperature(T0,t)
Tavg=nan(size(t));rate=Tavg;
if isempty(T0)||~isnumeric(T0),return;end
if isvector(T0)&&numel(T0)==numel(t)
    Tavg=T0(:);
elseif size(T0,2)==numel(t)
    Tavg=mean(T0,1,'omitnan').';
elseif size(T0,1)==numel(t)
    Tavg=mean(T0,2,'omitnan');
else
    return;
end
if all(isfinite(Tavg)),rate=gradient(Tavg,t);end
end
