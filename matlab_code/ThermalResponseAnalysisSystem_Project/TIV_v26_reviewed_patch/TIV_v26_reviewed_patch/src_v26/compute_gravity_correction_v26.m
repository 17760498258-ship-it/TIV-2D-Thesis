function result = compute_gravity_correction_v26(params, modal, options)
%COMPUTE_GRAVITY_CORRECTION_V26 Gravity/prestress modal screening.
% Current-structure values use an Euler-Bernoulli beam under uniform axial
% prestress. Horizontal and suspension configurations remain NOT_MODELED
% unless their support geometry is explicitly provided.
if nargin<2 || isempty(modal), modal=tiv_call_modal_v26(params); end
if nargin<3, options=struct(); end
validateattributes(params.l,{'numeric'},{'scalar','positive','finite'});
validateattributes(params.E,{'numeric'},{'scalar','positive','finite'});
validateattributes(params.rho,{'numeric'},{'scalar','positive','finite'});

D=params.d; t=params.thick; Di=D-2*t;
if Di<=0, error('TIV:v26:InvalidSection','Tube inner diameter must be positive.'); end
A=pi/4*(D^2-Di^2); I=pi/64*(D^4-Di^4);
L=params.l; E=params.E; rho=params.rho;
g=9.80665; if isfield(params,'g') && isfinite(params.g), g=params.g; end
Mtip=0; if isfield(params,'Mtip'), Mtip=max(params.Mtip,0); end
mBeam=rho*A*L;
fOrbit=modal.frequencies(1);
Pcr=pi^2*E*I/(4*L^2); % cantilever Euler load
Ptip=Mtip*g; Pself=mBeam*g; Peff=Ptip+0.5*Pself;

configs={'Orbit reference','Vertical tension','Vertical compression','Horizontal','Suspended','Fan reference'};
caseType={'current_model','current_model','current_model','not_modeled','not_modeled','literature_replay'};
n=numel(configs);
fGround=nan(1,n); fOrb=nan(1,n); Cf_go=nan(1,n); Cf_og=nan(1,n);
loadRatio=nan(1,n); stable=false(1,n); status=repmat({''},1,n);
PtipCol=nan(1,n); PselfCol=nan(1,n); PeffCol=nan(1,n);

% Axial-load frequency approximation for the first bending branch:
% omega^2(N) ~ omega0^2 * (1 + N/Pcr), tension N>0.
fOrb(1:3)=fOrbit;
fGround(1)=fOrbit; stable(1)=true; status{1}='REFERENCE';
fGround(2)=fOrbit*sqrt(1+Peff/Pcr); stable(2)=true; status{2}='PRESTRESS_SCREENING';
loadRatio(2)=Peff/Pcr;
if Peff/Pcr < 0.95
    fGround(3)=fOrbit*sqrt(max(0,1-Peff/Pcr)); stable(3)=true;
    status{3}='PRESTRESS_SCREENING';
else
    fGround(3)=NaN; stable(3)=false; status{3}='BUCKLING_SCREENING_FAILED';
end
loadRatio(3)=Peff/Pcr;
status{4}='NOT_MODELED_SUPPORT_GEOMETRY_REQUIRED';
status{5}='NOT_MODELED_SUSPENSION_PARAMETERS_REQUIRED';
% Independent literature replay is evaluated only when exact values and a
% source label are explicitly supplied. No remembered/representative values
% are inserted into the scientific result table.
if isfield(options,'literature_reference')
    lr=options.literature_reference;
    if isfield(lr,'f_ground')&&isfield(lr,'f_orbit')&&isfield(lr,'source')&& ...
            all(isfinite([lr.f_ground,lr.f_orbit]))&&lr.f_ground>0&&lr.f_orbit>0
        fGround(6)=lr.f_ground;fOrb(6)=lr.f_orbit;stable(6)=true;
        status{6}=['INDEPENDENT_LITERATURE_REPLAY: ' char(string(lr.source))];
    else
        status{6}='INVALID_LITERATURE_REFERENCE_INPUT';
    end
else
    status{6}='LITERATURE_CASE_PARAMETERS_NOT_LOADED';
end

PtipCol(2:3)=Ptip; PselfCol(2:3)=Pself; PeffCol(2:3)=Peff;
for i=1:n
    if isfinite(fGround(i)) && isfinite(fOrb(i)) && fGround(i)>0 && fOrb(i)>0
        Cf_go(i)=fOrb(i)/fGround(i); Cf_og(i)=fGround(i)/fOrb(i);
    end
end
b=tiv_call_boley_v26(params,modal);
tau=b.tau_th_classical;
Bground=2*pi*fGround*tau; Borbit=2*pi*fOrb*tau;
valid=isfinite(fGround)&isfinite(fOrb)&stable;
dataSource={'CURRENT_MODEL','CURRENT_MODEL','CURRENT_MODEL','NOT_MODELED','NOT_MODELED','LITERATURE_REFERENCE_OPTIONAL'};

result.configs=configs; result.case_type=caseType; result.f_ground=fGround; result.f_orbit=fOrb;
result.Cf_go=Cf_go; result.Cf_og=Cf_og; result.B_ground=Bground; result.B_orbit=Borbit;
result.valid=valid; result.stability_status=status; result.Pcr=Pcr; result.P_tip=PtipCol;
result.P_self=PselfCol; result.P_eff=PeffCol; result.load_ratio=loadRatio;
result.table=table(configs(:),caseType(:),dataSource(:),valid(:),status(:), ...
    PtipCol(:),PselfCol(:),PeffCol(:),repmat(Pcr,n,1),loadRatio(:), ...
    fGround(:),fOrb(:),Cf_go(:),Cf_og(:),Bground(:),Borbit(:), ...
    'VariableNames',{'Config','CaseType','DataSource','Valid','Status', ...
    'P_tip_N','P_self_N','P_eff_N','Pcr_N','P_over_Pcr','f_ground_Hz', ...
    'f_orbit_Hz','Cf_orbit_over_ground','Cf_ground_over_orbit', ...
    'B_ground_classical','B_orbit_classical'});
result.analysis_level='PRESTRESS_MODAL_SCREENING';
result.summary_cn={
    '===== 重力/轴向预应力模态筛查（v26） =====';
    sprintf('在轨参考频率 %.6f Hz；悬臂 Euler 临界载荷 %.4f N。',fOrbit,Pcr);
    sprintf('当前结构重力等效轴力 P_eff=P_tip+0.5P_self=%.4f N，P_eff/Pcr=%.4f。',Peff,Peff/Pcr);
    '竖直拉伸采用一阶轴向预应力频率筛查；压缩接近屈曲时不输出虚假频率。';
    '水平与悬丝工况缺少支承几何/丝参数，保持 NOT_MODELED。';
    '独立文献条目仅在显式提供原文 f_ground、f_orbit 和 source 后重放；默认保持 N/A。';
    '频率修正与位移/振幅修正是不同问题，本模块不将 Cf 直接换算为位移修正。'};
end
