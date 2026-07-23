function result=compute_multi_radiation_v25(params)
%COMPUTE_MULTI_RADIATION_V25 Applied-boundary replay with explicit semantics.
ids={'LEO','GEO','DRO','SSO','MEO'}; n=numel(ids);
labels=cell(1,n); sol=nan(1,n); ir=nan(1,n); alb=nan(1,n);
src=cell(1,n); status=cell(1,n); warnings=cell(1,n);
for i=1:n
    o=orbit_presets_v25(ids{i}); labels{i}=o.name; src{i}=o.data_source;
    sol(i)=o.solar_boundary; ir(i)=o.earth_IR_boundary; alb(i)=o.albedo_boundary;
    if o.is_literature_replay, status{i}='LITERATURE_REPLAY_APPLIED_FLUX';
    else, status{i}='GEOMETRY_ONLY_NO_FLUX_DATA'; end
    if ~o.is_literature_replay, warnings{i}='No traceable applied heat-flux dataset; values are N/A.'; end
end
tot=sol+ir+alb; peakFrac=100*sol./tot;
% Energy fractions only for source-replay points. Integrate the actual
% piecewise orbital histories so that both penumbra intervals are included.
sef=nan(1,n); ief=nan(1,n); aef=nan(1,n);
for i=1:n
    if isfinite(sol(i))
        o=orbit_presets_v25(ids{i});
        dt_i=max(0.25,min(5,o.penumbra_s/8));
        ti=0:dt_i:o.period_s;
        pi=params; pi.orbit_preset=ids{i}; pi.heat_flux_cyclic=true;
        pi.use_multi_radiation=true; pi.flux_semantics='applied_boundary_flux';
        pi.heat_flux_mode='linear';
        [~,hii]=compute_heat_flux_profile_v25(ti,pi);
        Es=trapz(ti,hii.solar_component); Ea=trapz(ti,hii.albedo_component);
        Ei=trapz(ti,hii.earth_ir_component); den=Es+Ea+Ei;
        if den>0
            sef(i)=100*Es/den; aef(i)=100*Ea/den; ief(i)=100*Ei/den;
        end
    end
end
% LEO two-orbit replay at dt chosen to resolve the 9 s penumbra.
o=orbit_presets_v25('LEO'); dt=min(1,o.penumbra_s/5); t=0:dt:2*o.period_s;
pp=params; pp.orbit_preset='LEO'; pp.heat_flux_cyclic=true; pp.use_multi_radiation=true;
pp.flux_semantics='applied_boundary_flux'; pp.heat_flux_mode='linear';
[~,hi]=compute_heat_flux_profile_v25(t,pp);

T=cell(n,8);
for i=1:n
    T{i,1}=ids{i}; T{i,2}=status{i};
    T{i,3}=fmt(sol(i)); T{i,4}=fmt(ir(i)); T{i,5}=fmt(alb(i)); T{i,6}=fmt(tot(i));
    T{i,7}=fmtPct(peakFrac(i)); T{i,8}=fmtPct(sef(i));
end
summary={
    '===== 多辐射源分析 (v25) =====';'';
    'LEO/GEO/DRO 使用 Jiang (2025) 文献中的表面边界热流重放。';
    '这些数值不再乘吸收率、视角因子或入射角，避免重复吸收。';
    'SSO/MEO 仅保留代表性轨道几何；没有可追溯热流数据时返回 N/A。';
    '图中总量是外部施加/吸收边界热流，不是包含辐射散热的净热流。';
    '反照项随太阳照明比例变化，并在本影中归零；Earth IR 保留。';
    '轨道能量占比采用各自 eclipse duty cycle，仅用于文献重放筛查。';
};
result=struct('version','v25','orbits',{ids},'labels',{labels},'sol_abs',sol,'ir_abs',ir,'alb_abs',alb,...
    'tot_abs',tot,'sol_frac',peakFrac,'sol_efrac',sef,'ir_efrac',ief,'alb_efrac',aef,...
    't_leo',t,'Qs_leo',hi.solar_component,'Qe_leo',hi.earth_ir_component,'Qa_leo',hi.albedo_component,...
    'table',{T},'summary_cn',{summary},'data_source',{src},'status',{status},'warnings',{warnings},...
    'flux_semantics','applied_surface_boundary_flux','net_flux_includes_emission',false);
end
function s=fmt(x); if isfinite(x), s=sprintf('%.1f',x); else, s='N/A'; end; end
function s=fmtPct(x); if isfinite(x), s=sprintf('%.1f%%',x); else, s='N/A'; end; end
