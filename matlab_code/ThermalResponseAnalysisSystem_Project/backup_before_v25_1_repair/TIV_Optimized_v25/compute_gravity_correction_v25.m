function result=compute_gravity_correction_v25(params,modal)
%COMPUTE_GRAVITY_CORRECTION_V25 Prestressed beam frequency screening.
% Vertical tension/compression is evaluated by assembling the consistent
% Euler-Bernoulli geometric-stiffness matrix with the self-weight axial
% force varying along the beam. Horizontal sag and suspension are not
% fabricated when the required nonlinear equilibrium/support data are absent.
if nargin<2||isempty(modal), modal=solve_structural_modes(params); end
L=modal.L; ne=modal.ne; Le=L/ne; rho=modal.rho; A=modal.A; E=modal.E; Iy=modal.Iy;
Mtip=modal.tip_mass; beamMass=modal.beam_mass; g=9.81; if isfield(params,'g'), g=params.g; end
fOrbit=modal.frequencies(1); b=evaluate_boley_v25(params,modal);
tau=b.tau_th_classical; Pcr=pi^2*E*Iy/(4*L^2);
configs={'Orbit reference','Vertical tension','Vertical compression','Horizontal','Suspended','Fan ref. (L=2.05m)'};
cases={'orbit','vert_tension','vert_compress','horizontal','suspended','fan_ref'}; n=numel(cases);
fgr=nan(1,n); forb=nan(1,n); Cfgo=nan(1,n); Cfog=nan(1,n); valid=false(1,n);
stab=cell(1,n); model=cell(1,n); warn=cell(1,n); caseType=repmat({'current_model'},1,n);
Pratio=nan(1,n); Bgr=nan(1,n); Borb=nan(1,n); Dgr=nan(1,n); Dorb=nan(1,n);
source=cell(1,n); vstat=cell(1,n);
for i=1:n
    switch cases{i}
        case 'orbit'
            fgr(i)=fOrbit; forb(i)=fOrbit; valid(i)=true; stab{i}='stable'; model{i}='zero-gravity reference'; source{i}='model definition'; vstat{i}='VERIFIED_NUMERIC_REFERENCE';
        case {'vert_tension','vert_compress'}
            signN=1; if strcmp(cases{i},'vert_compress'), signN=-1; end
            [Keff,Nroot]=localPrestressedK(modal,signN,g);
            Pratio(i)=Nroot/Pcr;
            ev=eig((Keff+Keff')/2,modal.M); ev=real(ev(isfinite(ev)));
            pos=sort(ev(ev>1e-12));
            if signN<0 && (Nroot>=Pcr || isempty(pos) || min(eig((Keff+Keff')/2))<=0)
                valid(i)=false; stab{i}='BUCKLED_OR_NONPOSITIVE_TANGENT_STIFFNESS'; model{i}='geometric-stiffness FEM';
                warn{i}=sprintf('Root compression/Pcr=%.3f; no valid stable frequency.',Pratio(i)); source{i}='Euler-Bernoulli geometric stiffness'; vstat{i}='INVALID';
            else
                fgr(i)=sqrt(pos(1))/(2*pi); forb(i)=fOrbit; valid(i)=true; stab{i}='stable'; model{i}='variable-axial-force geometric-stiffness FEM'; source{i}='Euler-Bernoulli beam-column FEM'; vstat{i}='METHOD_IMPLEMENTED_NOT_EXPERIMENTALLY_VALIDATED';
            end
        case 'horizontal'
            stab{i}='not modeled'; model{i}='requires nonlinear static equilibrium and tangent stiffness'; warn{i}='No publication result returned.'; source{i}='N/A'; vstat{i}='NOT_MODELED';
        case 'suspended'
            stab{i}='not modeled'; model{i}='requires string positions, stiffness and pretension'; warn{i}='No suspension correction is fabricated.'; source{i}='N/A'; vstat{i}='NOT_MODELED';
        case 'fan_ref'
            caseType{i}='literature_reference'; fgr(i)=0.422; forb(i)=0.188; valid(i)=true; stab{i}='stable'; model{i}='independent specimen'; source{i}='gravity study specimen L=2.05 m'; vstat{i}='LITERATURE_REFERENCE'; warn{i}='Do not apply this ratio to the current geometry.';
    end
    if valid(i)
        Cfgo(i)=forb(i)/fgr(i); Cfog(i)=1/Cfgo(i);
        if strcmp(caseType{i},'current_model')
            Bgr(i)=2*pi*fgr(i)*tau; Borb(i)=2*pi*forb(i)*tau;
            Dgr(i)=1+1/sqrt(1+Bgr(i)^2); Dorb(i)=1+1/sqrt(1+Borb(i)^2);
        end
    end
end
T=cell(n,23);
for i=1:n
    T{i,1}=caseType{i}; T{i,2}=configs{i}; T{i,3}=model{i}; T{i,4}=tf(valid(i),'OK','INVALID'); T{i,5}=stab{i};
    T{i,6}='1.0'; T{i,7}=cases{i}; T{i,8}=fmt(Mtip*g); T{i,9}=fmt(beamMass*g); T{i,10}=fmt(Pratio(i));
    T{i,11}=fmt(fgr(i)); T{i,12}=fmt(forb(i)); T{i,13}=fmt(Cfgo(i)); T{i,14}=fmt(Cfog(i));
    T{i,15}=fmt(Bgr(i)); T{i,16}=fmt(Borb(i)); T{i,17}=fmt(Dgr(i)); T{i,18}=fmt(Dorb(i));
    T{i,19}='N/A'; T{i,20}='N/A'; T{i,21}='N/A'; T{i,22}=source{i}; T{i,23}=vstat{i};
end
summary={'===== 重力修正分析 (v25) =====';'';
    sprintf('在轨参考频率 %.6f Hz；Euler悬臂屈曲载荷 %.4g N。',fOrbit,Pcr);
    '竖直工况使用沿梁长变化的自重轴力和一致几何刚度矩阵，不再采用 sqrt(1±P/Pcr) 经验缩放。';
    'Cf=f_orbit/f_ground 仅是频率比，不能转换为位移或振幅修正因子。';
    '水平悬臂需要先求重力静平衡，再在线性化构形上求切线模态；当前返回 NOT_MODELED。';
    '悬丝补偿需要悬丝节点、方向、刚度和预张力；参数不足时不返回伪造结果。';
    'Fan参考为独立试件，只用于文献对照。'};
result=struct('version','v25','configs',{configs},'cases',{cases},'case_type',{caseType},...
    'f_orbit_Hz',fOrbit,'P_cr',Pcr,'tau_th',tau,'f_ground',fgr,'f_orbit',forb,...
    'Cf_go',Cfgo,'Cf_og',Cfog,'valid',valid,'stability_status',{stab},'P_ratio',Pratio,...
    'B_ground',Bgr,'B_orbit',Borb,'DAF_ground',Dgr,'DAF_orbit',Dorb,'model_level',{model},...
    'warnings',{warn},'data_source',{source},'val_status',{vstat},'table',{T},'summary_cn',{summary},...
    'has_FEM',true,'status','PRESTRESSED_MODAL_SCREENING');
end
function [Keff,Nroot]=localPrestressedK(modal,signN,g)
Kfull=modal.K_full; ne=modal.ne; L=modal.L; Le=L/ne; rho=modal.rho; A=modal.A; Mt=modal.tip_mass;
Kg=zeros(size(Kfull)); Nroot=(Mt+rho*A*L)*g;
G0=[36 3*Le -36 3*Le; 3*Le 4*Le^2 -3*Le -Le^2; -36 -3*Le 36 -3*Le; 3*Le -Le^2 -3*Le 4*Le^2];
for e=1:ne
    xmid=(e-0.5)*Le; N=(Mt+rho*A*(L-xmid))*g;
    Kge=N/(30*Le)*G0; id=2*(e-1)+(1:4); Kg(id,id)=Kg(id,id)+Kge;
end
active=3:size(Kfull,1); Keff=Kfull(active,active)+signN*Kg(active,active);
end
function s=fmt(x); if isfinite(x), s=sprintf('%.6g',x); else, s='N/A'; end; end
function s=tf(c,a,b); if c,s=a;else,s=b;end;end
