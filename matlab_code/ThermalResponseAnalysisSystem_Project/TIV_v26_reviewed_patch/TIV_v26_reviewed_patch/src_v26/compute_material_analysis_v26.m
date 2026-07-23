function result=compute_material_analysis_v26(params,options)
%COMPUTE_MATERIAL_ANALYSIS_V26 Traceable property and time-scale audit.
if nargin<2,options=struct();end
Tref=local_get(options,'T_ref',293);Trange=local_get(options,'T_range',[200 500]);nT=local_get(options,'n_T_points',50);
defs={
 '304SS','304SS (reference range)';
 'SS','SS baseline (user model)';
 'Al-6061','Al-6061-T6 handbook';
 'CFRP','CFRP (verified ply card required)';
 'Be-Cu','Be-Cu (missing verified card)'};
n=size(defs,1);rho=nan(1,n);cp=rho;E=rho;k=rho;alpha=rho;nu=rho;epsv=rho;
status=strings(n,1);source=strings(n,1);matPub=false(1,n);matIso=true(1,n);extrap=false(n,nT);Tgrid=linspace(Trange(1),Trange(2),nT);
for i=1:n
    key=defs{i,1};
    m=material_database(key,Tref);source(i)=m.source_status;
    if ~isfield(m,'verified_for_isotropic_gui') || ~m.verified_for_isotropic_gui
        if strcmp(key,'CFRP'), matIso(i)=false; end
        status(i)=string(m.source_status);
        continue;
    end
    rho(i)=m.rho;cp(i)=m.c;E(i)=m.E;k(i)=m.k;alpha(i)=m.alpha;nu(i)=m.nu;epsv(i)=m.epsilon;
    extrap(i,:)=isfield(m,'valid_T')&&all(isfinite(m.valid_T))&(Tgrid<m.valid_T(1)|Tgrid>m.valid_T(2));
    if any(extrap(i,:))
        status(i)="REFERENCE_WITH_EXTRAPOLATION";matPub(i)=true;
    else
        status(i)="REFERENCE_OR_USER_CARD";matPub(i)=true;
    end
end
a=rho.*0; a(:)=NaN;sm=a;f1=a;tau=a;B=a;
for i=1:n
    if all(isfinite([rho(i),cp(i),E(i),k(i)]))
        a(i)=k(i)/(rho(i)*cp(i));sm(i)=E(i)/rho(i);
        p=params;p.rho=rho(i);p.c=cp(i);p.E=E(i);p.k=k(i);p.alpha=alpha(i);p.nu=nu(i);p.epsilon=epsv(i);
        try,m=tiv_call_modal_v26(p);f1(i)=m.frequencies(1);tau(i)=rho(i)*cp(i)*(params.d/2)^2/k(i);B(i)=2*pi*f1(i)*tau(i);catch,end
    end
end
warns=cellstr(status);publishable=matPub&matIso&isfinite(E)&isfinite(a);
result=struct('mat_defs',{defs},'rho',rho,'cp_ref',cp,'E_ref',E,'k_ref',k,'alpha_ref',alpha, ...
 'nu_ref',nu,'epsilon_ref',epsv,'a_ref',a,'sm_ref',sm,'f1_ref',f1,'tau_ref',tau,'B_RSS',B, ...
 'mat_pub',matPub,'mat_iso',matIso,'extrapolated',extrap,'publishable',publishable, ...
 'warns',{warns},'T_ref',Tref,'T_grid',Tgrid,'analysis_level','PROPERTY_SCREENING');
result.table=table(defs(:,2),source,rho(:),cp(:),E(:)/1e9,k(:),alpha(:)*1e6,a(:),sm(:)/1e6,f1(:),tau(:),B(:), ...
 status,publishable(:),'VariableNames',{'Material','Source','rho_kgm3','cp_JkgK','E_GPa','k_WmK','alpha_uK','diffusivity_m2s','specific_modulus_1e6','f1_Hz','tau_th_s','B_classical','DataStatus','Publishable'});
result.summary_cn={
 '===== 材料属性审计（v26） =====';
 sprintf('参考温度 %.1f K；温度范围 %.1f–%.1f K。',Tref,Trange(1),Trange(2));
 '热扩散率、CTE、比模量和 Boley 时间尺度分别报告，不合成为单一材料优劣排名。';
 '304SS 在参考温度外使用时明确标记 extrapolation；Al-6061 为手册级参考卡。';
 'CFRP 必须提供可追溯的正交各向异性单层卡并转入 CLT；Be-Cu 缺少核验卡，二者均保持 NaN。';
 '只有各向同性且数据可追溯的条目才标记 Publishable。'};
end
function v=local_get(s,n,d),if isfield(s,n),v=s.(n);else,v=d;end,end
