function result=compute_orbit_comparison_v26(params,options)
%COMPUTE_ORBIT_COMPARISON_V26 Source-separated orbit/Boley screening.
if nargin<2,options=struct();end %#ok<NASGU>
keys={'LEO','SSO','MEO','GEO','DRO'};n=numel(keys);
names=cell(1,n);alt=nan(1,n);period=alt;umbra=alt;pen=alt;
gsrc=cell(1,n);fsrc=cell(1,n);auditPeriod=alt;auditUmbra=alt;auditPen=alt;
for i=1:n
    o=orbit_presets(keys{i});names{i}=keys{i};alt(i)=o.altitude_km;period(i)=o.period_s;
    umbra(i)=o.umbra_s;pen(i)=o.penumbra_s;gsrc{i}=o.geometry_source;fsrc{i}=o.flux_source;
    if ~strcmp(keys{i},'DRO')
        a=orbit_geometry_circular_beta0_v26(alt(i));auditPeriod(i)=a.period_s;
        auditUmbra(i)=a.umbra_s;auditPen(i)=a.penumbra_s;
    end
end
m=tiv_call_modal_v26(params);b=tiv_call_boley_v26(params,m);tau=b.tau_th_classical;
omega=2*pi*m.frequencies(1);Bcla=omega*tau;tauEff=hypot(tau,pen);
BRSS=omega*tauEff;DAF=1+1./sqrt(1+BRSS.^2);reg=cell(1,n);
for i=1:n
    if BRSS(i)<1,reg{i}='Dynamic-screening';elseif BRSS(i)<10,reg{i}='Transition-screening';else,reg{i}='Quasi-static-screening';end
end
td=logspace(log10(max(.1,min(pen)/2)),log10(max(pen)*2),300);
Be=omega*hypot(tau,td);De=1+1./sqrt(1+Be.^2);
crit=NaN;if 10/omega>tau,crit=sqrt((10/omega)^2-tau^2);end
orbits=struct('names',{names},'alt_km',alt,'period_s',period,'umbra_s',umbra, ...
    'pen_s',pen,'audit_period_s',auditPeriod,'audit_umbra_s',auditUmbra, ...
    'audit_pen_s',auditPen,'B_classical',repmat(Bcla,1,n),'B_RSS',BRSS, ...
    'DAF_RSS',DAF,'region',{reg},'geometry_source',{gsrc},'flux_source',{fsrc});
result=struct('orbits',orbits,'f1',m.frequencies(1),'tau_th',tau, ...
    'B_classical',Bcla,'tau_r_dense',td,'B_RSS_dense',Be,'DAF_RSS_dense',De, ...
    'B_eff_dense',Be,'DAF_eff_dense',De,'tau_r_crit',crit, ...
    'analysis_level','SOURCE_SEPARATED_ORBIT_TIME_SCALE_SCREENING');
result.table=table(names(:),alt(:),period(:),umbra(:),pen(:),auditPeriod(:), ...
    auditUmbra(:),auditPen(:),repmat(Bcla,n,1),BRSS(:),DAF(:),reg(:), ...
    gsrc(:),fsrc(:),'VariableNames',{'Orbit','Altitude_km','SourcePeriod_s', ...
    'SourceUmbra_s','SourcePenumbra_s','AuditPeriod_s','AuditUmbra_s', ...
    'AuditPenumbra_s','B_classical','B_RSS_sourcePenumbra','DAF_RSS', ...
    'Region','GeometrySource','FluxSource'});
result.summary_cn={
    '===== 轨道时间尺度与来源分离审计（v26） =====';
    sprintf('结构 f1=%.6f Hz，tau_th=%.4f s，B_classical=%.4f。',m.frequencies(1),tau,Bcla);
    'Source 列保留命名文献/代表工况；Audit 列独立计算圆轨道、球形地球、有限太阳、beta=0 的几何值。';
    'DRO 为非开普勒参考工况，不套用地心圆轨道审计公式。';
    'B_RSS 使用 SourcePenumbra 进行工程筛查；若用于当前任务，必须确认实际 beta 角、姿态和日影几何。';
    '半影时间进入 RSS 工程筛查，不代表完整轨道热响应；B=1/10 不是失稳阈值。';
    '轨道类别点不以折线连接，避免暗示不存在的连续轨道序列。'};
end
