function result = compute_orbit_comparison_v24(params,options)
%COMPUTE_ORBIT_COMPARISON_V24 Orbit heat-history and transition-response audit.
%
% Geometry and heat-flux values come only from orbit_presets_v25. LEO, GEO
% and DRO are local-literature replay presets. SSO/MEO provide geometry
% only; their heat histories and transient responses remain NaN because
% beta angle, LTAN, attitude and source fluxes are unavailable.
%
% The dynamic solve covers the eclipse-to-sunlight transition plus six
% structural cycles. It is not a full-orbit thermoelastic propagation.

if nargin<2, options=struct(); end
[params,normalization]=normalize_tiv_params(params);
parameter_audit=validate_tiv_parameters(params);
modal=solve_structural_modes(params);
f1=modal.frequencies(1); omega1=modal.omega(1); T1=1/f1;
b=evaluate_boley(params,modal);
tau_th=b.tau_th_classical;
B_classical=b.B_classical;
DAF_classical=b.DAF_theory_classical;

codes={'LEO','SSO','MEO','GEO','DRO'};
nO=numel(codes);
presets=cell(1,nO);
names=cell(1,nO);
alt_km=nan(1,nO); period_s=nan(1,nO); umbra_s=nan(1,nO);
pen_s=nan(1,nO); shadow_ratio=nan(1,nO);
solar=nan(1,nO); earth_ir=nan(1,nO); albedo=nan(1,nO);
source=cell(1,nO); geometry_source=cell(1,nO);
is_literature=false(1,nO); flux_available=false(1,nO);

orbit_time=cell(1,nO); incident_flux=cell(1,nO);
absorbed_flux=cell(1,nO); heat_info=cell(1,nO);
transition_time=cell(1,nO); transition_temperature=cell(1,nO);
transition_total=cell(1,nO); transition_quasi_static=cell(1,nO);
transition_dynamic=cell(1,nO); transition_extra=cell(1,nO);
DAF_fem=nan(1,nO); peak_total_m=nan(1,nO);
peak_dynamic_m=nan(1,nO); rms_dynamic_m=nan(1,nO);
max_temperature_K=nan(1,nO); transient_valid=false(1,nO);
errors=strings(1,nO); elapsed_s=nan(1,nO);

for i=1:nO
    orb=orbit_presets_v25(codes{i});
    presets{i}=orb; names{i}=orb.name; alt_km(i)=orb.altitude_km;
    period_s(i)=orb.period_s; umbra_s(i)=orb.umbra_s;
    pen_s(i)=orb.penumbra_s; shadow_ratio(i)=orb.shadow_ratio;
    solar(i)=orb.solar_boundary; earth_ir(i)=orb.earth_IR_boundary;
    albedo(i)=orb.albedo_boundary; source{i}=orb.data_source;
    geometry_source{i}=orb.geometry_source;
    is_literature(i)=orb.is_literature_replay;
    flux_available(i)=all(isfinite([solar(i),earth_ir(i),albedo(i)]));
    if ~flux_available(i)
        errors(i)="无法验证：缺少 beta/LTAN/姿态或逐源热流参数。";
        continue;
    end

    % One-orbit external heat-flux history on a reporting grid.
    nOrbit=max(361,round(localOption(options,'orbit_history_points',721)));
    torb=linspace(0,period_s(i),nOrbit);
    po=params;
    po.orbit_preset=codes{i};
    po.use_multi_radiation=true;
    [qorb,hinfo]=compute_heat_flux_profile(torb,po);
    orbit_time{i}=torb(:);
    absorbed_flux{i}=qorb(:);
    incident_flux{i}=hinfo.incident(:); % NaN for already-applied source data
    heat_info{i}=hinfo;

    % Transition-only coupled 1D solve. Full-orbit integration would be
    % prohibitively long for GEO/DRO at a structure-resolving time step.
    ps=params;
    ps.orbit_preset='manual';
    ps.use_multi_radiation=true;
    ps.flux_semantics='applied_boundary_flux';
    ps.heat_flux_mode='linear';
    ps.heat_flux_max=solar(i);
    ps.earth_ir=earth_ir(i);
    ps.albedo_flux=albedo(i);
    ps.heat_flux_start_time=0;
    ps.heat_flux_rise_time=pen_s(i);
    ps.heat_flux_cyclic=false;
    ps.t_end=pen_s(i)+6*T1;
    try
        tic;
        [tt,u,T0,~,extra]=performThermalAnalysis_Enhanced(ps);
        elapsed_s(i)=toc;
        di=extra.displacement_info;
        transition_time{i}=tt(:);
        transition_temperature{i}=T0;
        transition_total{i}=u(end-3,:).';
        transition_quasi_static{i}=di.tip_quasi_static(:);
        transition_dynamic{i}=di.tip_dynamic(:);
        transition_extra{i}=extra;
        DAF_fem(i)=di.amplification_factor;
        peak_total_m(i)=max(abs(transition_total{i}));
        peak_dynamic_m(i)=max(abs(transition_dynamic{i}));
        rms_dynamic_m(i)=sqrt(mean(transition_dynamic{i}.^2));
        max_temperature_K(i)=max(T0(:));
        transient_valid(i)=all(isfinite([DAF_fem(i),peak_total_m(i), ...
            peak_dynamic_m(i),rms_dynamic_m(i),max_temperature_K(i)]));
    catch ME
        errors(i)=string(sprintf('%s: %s',ME.identifier,ME.message));
    end
end

tau_RSS=hypot(tau_th,pen_s);
B_RSS=omega1*tau_RSS;
DAF_RSS=1+1./sqrt(1+B_RSS.^2);
DAF_error_pct=100*abs(DAF_fem-DAF_RSS)./DAF_RSS;
regions=cell(1,nO);
for i=1:nO
    excess=100*(DAF_RSS(i)-1);
    if excess>10, regions{i}='Dynamic-transition';
    elseif excess>5, regions{i}='Weak-dynamic';
    elseif excess>2, regions{i}='Quasi-static screening';
    elseif excess>1, regions{i}='Deep quasi-static';
    else, regions{i}='Dynamic negligible'; end
end
data_status=cell(1,nO);
for i=1:nO
    if is_literature(i), data_status{i}='LITERATURE_REPLAY';
    else, data_status{i}='GEOMETRY_ONLY_REPRESENTATIVE'; end
end

tau_r_dense=logspace(log10(0.5),log10(max(3000,max(pen_s))),180);
tau_eff_dense=hypot(tau_th,tau_r_dense);
B_eff_dense=omega1*tau_eff_dense;
DAF_eff_dense=1+1./sqrt(1+B_eff_dense.^2);
alpha_dense=tau_r_dense/tau_th;
tau_r_crit=NaN;
if B_eff_dense(1)<10 && B_eff_dense(end)>10
    tau_r_crit=interp1(B_eff_dense,tau_r_dense,10,'pchip');
end

S_tau_th_pct=100*tau_th^2./(tau_th^2+pen_s.^2);
S_tau_r_pct=100*pen_s.^2./(tau_th^2+pen_s.^2);

table_labels={'Orbit','Altitude_km','Period_s','Umbra_s','Penumbra_s', ...
    'SolarApplied_W_m2','EarthIRApplied_W_m2','AlbedoApplied_W_m2', ...
    'B_classical','B_RSS','DAF_RSS','DAF_1D_Transition', ...
    'DAF_Error_pct','PeakTotal_m','PeakDynamic_m','RMSDynamic_m', ...
    'MaxTemperature_K','DataLevel','TransientValid','Source','Error'};
tbl=cell(nO,numel(table_labels));
for i=1:nO
    if is_literature(i), level='LITERATURE_REPLAY';
    else, level='GEOMETRY_ONLY_REPRESENTATIVE'; end
    tbl(i,:)={codes{i},alt_km(i),period_s(i),umbra_s(i),pen_s(i), ...
        solar(i),earth_ir(i),albedo(i),B_classical,B_RSS(i),DAF_RSS(i), ...
        DAF_fem(i),DAF_error_pct(i),peak_total_m(i),peak_dynamic_m(i), ...
        rms_dynamic_m(i),max_temperature_K(i),level,transient_valid(i), ...
        source{i},char(errors(i))};
end

validErrors=DAF_error_pct(transient_valid);
if isempty(validErrors), meanErr=NaN; maxErr=NaN;
else, meanErr=mean(validErrors); maxErr=max(validErrors); end

summary_cn={
    '【1. 功能目的】比较五类轨道的几何、逐源施加热流、轨道热流时程与日照过渡瞬态响应。';
    sprintf('【2. 结果正确性与理论解释】几何预设 %d/%d 可用；热流与一维过渡瞬态 %d/%d 可用。',nO,nO,sum(transient_valid),nO);
    sprintf('Boley-RSS 与一维过渡 DAF 的平均/最大差为 %.2f%% / %.2f%%；该差异包含模型形式误差。',meanErr,maxErr);
    sprintf('【3. 能否用于论文】LEO/GEO/DRO 为本地文献重放参数；SSO/MEO 因缺少 beta/LTAN/姿态/热流，无法定量验证。');
    '【4. 创新性、适用条件与风险提示】动态结果只覆盖出影过渡及六个结构周期，不是完整一轨热—结构传播；incident 字段因来源给出施加边界热流而保持 NaN。';
    };

result=struct();
result.status='ORBIT_HISTORY_PLUS_TRANSITION_1D_PARTIAL';
result.has_FEM=any(transient_valid);
result.full_orbit_structural_FEM=false;
result.f1=f1; result.omega1=omega1; result.tau_th=tau_th;
result.B_classical=B_classical; result.DAF_classical=DAF_classical;
result.tau_r_crit=tau_r_crit;
result.tau_r_dense=tau_r_dense; result.tau_eff_dense=tau_eff_dense;
result.B_eff_dense=B_eff_dense; result.DAF_eff_dense=DAF_eff_dense;
result.alpha_dense=alpha_dense;
result.presets=presets;
result.orbits=struct('codes',{codes},'names',{names},'alt_km',alt_km, ...
    'period_s',period_s,'umbra_s',umbra_s,'pen_s',pen_s, ...
    'shadow_ratio',shadow_ratio,'solar_applied_W_m2',solar, ...
    'earth_ir_applied_W_m2',earth_ir,'albedo_applied_W_m2',albedo, ...
    'B_RSS',B_RSS,'DAF_RSS',DAF_RSS,'DAF_fem',DAF_fem, ...
    'DAF_error_pct',DAF_error_pct,'regions',{regions}, ...
    'data_status',{data_status},'transient_valid',transient_valid, ...
    'source',{source},'geometry_source',{geometry_source}, ...
    'is_literature',is_literature,'flux_available',flux_available);
result.orbit_time=orbit_time;
result.incident_flux=incident_flux;
result.absorbed_flux=absorbed_flux;
result.heat_flux_info=heat_info;
result.transition=struct('time_s',{transition_time}, ...
    'temperature_K',{transition_temperature},'total_m',{transition_total}, ...
    'quasi_static_m',{transition_quasi_static},'dynamic_m',{transition_dynamic}, ...
    'extra',{transition_extra},'peak_total_m',peak_total_m, ...
    'peak_dynamic_m',peak_dynamic_m,'rms_dynamic_m',rms_dynamic_m, ...
    'max_temperature_K',max_temperature_K,'elapsed_s',elapsed_s, ...
    'valid',transient_valid,'errors',errors);
result.sensitivity=struct('S_tau_th_pct',S_tau_th_pct, ...
    'S_tau_r_pct',S_tau_r_pct, ...
    'note','Local log-sensitivity of B_RSS, not energy/displacement share.');
result.table_labels=table_labels;
result.table=tbl;
result.summary_cn=summary_cn;
result.validation=struct('parameter_audit',parameter_audit, ...
    'normalization',normalization,'mean_DAF_error_pct',meanErr, ...
    'max_DAF_error_pct',maxErr);
result.units=tiv_units_schema();
end

function value=localOption(options,name,defaultValue)
if isfield(options,name) && ~isempty(options.(name))
    value=options.(name);
else
    value=defaultValue;
end
end
