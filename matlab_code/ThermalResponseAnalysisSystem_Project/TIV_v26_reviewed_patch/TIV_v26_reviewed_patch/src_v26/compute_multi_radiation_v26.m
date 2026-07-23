function result=compute_multi_radiation_v26(params,options) %#ok<INUSD>
%COMPUTE_MULTI_RADIATION_V26 Incident-environment source audit.
% No absorptivity is applied here because source-specific optical properties
% were not supplied. Therefore all values are environmental reference fluxes,
% not absorbed structural boundary loads.
if nargin<2,options=struct();end %#ok<NASGU>
orbits={'LEO','GEO','DRO','SSO','MEO'};n=numel(orbits);
labels=cell(1,n);sol=nan(1,n);ir=sol;alb=sol;src=cell(1,n);
period=sol;umbra=sol;pen=sol;
for i=1:n
    o=orbit_presets(orbits{i});labels{i}=o.name;sol(i)=o.solar_incident;
    ir(i)=o.earth_IR_incident;alb(i)=o.albedo_incident;src{i}=o.data_source;
    period(i)=o.period_s;umbra(i)=o.umbra_s;pen(i)=o.penumbra_s;
end
solF=nan(1,n);irF=solF;albF=solF;
for i=1:n
    T=period(i);u=min(umbra(i),T);p=min(pen(i),max((T-u)/2,0));
    % Exposure integral: full illumination plus two linear penumbra halves.
    solarVisible=max(T-u-2*p,0)+p;
    E=[sol(i)*solarVisible,ir(i)*T,alb(i)*solarVisible];
    f=100*E/max(sum(E),realmin);solF(i)=f(1);irF(i)=f(2);albF(i)=f(3);
end
o=orbit_presets('LEO');t=linspace(0,2*o.period_s,4001);ph=mod(t,o.period_s);
u=o.umbra_s;p=o.penumbra_s;vis=ones(size(t));
vis(ph<u-p)=0;idx=ph>=u-p&ph<u;vis(idx)=(ph(idx)-(u-p))/p;
idx=ph>o.period_s-p;vis(idx)=(o.period_s-ph(idx))/p;
Qs=sol(1)*vis;Qe=ir(1)*ones(size(t));Qa=alb(1)*vis;
result=struct('orbits',{orbits},'labels',{labels},'sol_abs',sol,'ir_abs',ir, ...
    'alb_abs',alb,'sol_efrac',solF,'ir_efrac',irF,'alb_efrac',albF, ...
    't_leo',t,'Qs_leo',Qs,'Qe_leo',Qe,'Qa_leo',Qa, ...
    'analysis_level','INCIDENT_ENVIRONMENT_REFERENCE_AUDIT');
result.table=table(orbits(:),src(:),sol(:),ir(:),alb(:),(sol+ir+alb).', ...
    100*sol(:)./(sol+ir+alb).',solF(:),irF(:),albF(:), ...
    'VariableNames',{'Orbit','DataSource','SolarIncident_Wm2','EarthIRIncident_Wm2', ...
    'AlbedoIncident_Wm2','TotalIncidentReference_Wm2','SolarPeakFraction_pct', ...
    'SolarExposureEnergyFraction_pct','IRExposureEnergyFraction_pct', ...
    'AlbedoExposureEnergyFraction_pct'});
result.summary_cn={
    '===== 多辐射源环境输入审计（v26） =====';
    '表中数值直接来自轨道预设中的环境参考入射热流；本模块未施加吸收率。';
    '因此这些量不能称为结构吸收热流。要生成吸收边界载荷，必须分别提供太阳、红外和反照吸收率及视角因子。';
    '峰值占比与轨道曝光积分占比分开计算；后者采用本影/半影可见性积分。';
    '地影内太阳与反照关闭，地球红外作为持续背景；真实响应仍需姿态和视角因子。';
    'SSO/MEO 为代表性参数，LEO/GEO/DRO 为命名重放条目，数据状态不得混用。'};
end
