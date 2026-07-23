function result = compute_hub_beam_sweep_v26(params, options)
%COMPUTE_HUB_BEAM_SWEEP_V26 Planar hub-root-spring/beam modal screening.
% DOFs are the root rotation plus all free Euler-Bernoulli beam DOFs; root
% transverse displacement is fixed. Hub inertia and SADA spring act on the
% root rotation. The first bending branch is tracked by mass-weighted MAC.
if nargin<2, options=struct(); end
options=local_opts(options);
[Mbeam,Kbeam,MhubUnit,ref,fCant]=local_matrices(params);
ks=sort(options.k_values(:).'); Is=sort(options.I_values(:).');
Kscan=local_track_k(ks,options.I_hub,Mbeam,Kbeam,MhubUnit,ref,fCant,options);
Iscan=local_track_I(Is,options.k_fixed,Mbeam,Kbeam,MhubUnit,ref,fCant,options);
result=struct('k',ks,'I_hub_fixed',options.I_hub,'f_cant',fCant, ...
    'f_k',Kscan.f,'ratio_k',Kscan.ratio,'MAC_k',Kscan.mac,'hub_pct',Kscan.hub, ...
    'beam_pct',Kscan.beam,'cross_pct',Kscan.cross,'closure_error_pct',Kscan.closure, ...
    'eigen_residual_k',Kscan.residual,'mode_index_k',Kscan.modeIndex,'valid_k',Kscan.valid, ...
    'I_values',Is,'k_fixed',options.k_fixed,'f_I',Iscan.f,'ratio_I',Iscan.ratio, ...
    'MAC_I',Iscan.mac,'closure_error_I',Iscan.closure,'eigen_residual_I',Iscan.residual, ...
    'valid_I',Iscan.valid,'analysis_level','PLANAR_MODAL_SCREENING');
result.table=table(ks(:),repmat(options.I_hub,numel(ks),1),Kscan.f(:),Kscan.ratio(:), ...
    Kscan.modeIndex(:),Kscan.mac(:),Kscan.hub(:),Kscan.beam(:),Kscan.cross(:), ...
    Kscan.closure(:),Kscan.residual(:),Kscan.valid(:),'VariableNames', ...
    {'k_theta_NmRad','I_hub_kgm2','f_tracked_Hz','f_over_cant','ModeIndex','MAC', ...
    'HubKinetic_pct','BeamKinetic_pct','Cross_pct','ClosureError_pct','EigenResidual','Valid'});
result.summary_cn={
    '===== Hub–Beam 平面耦合模态筛查（v26） =====';
    sprintf('内部固定悬臂参考频率 f_cant=%.6f Hz。',fCant);
    sprintf('刚度扫描 I_hub=%.6g kg m^2；惯量扫描 k_theta=%.6g N m/rad。',options.I_hub,options.k_fixed);
    '刚度分支从高刚度端向低刚度端跟踪；惯量分支从高惯量端向低惯量端跟踪。';
    sprintf('有效性条件：MAC>=%.2f，特征残差<=%.1e，动能闭合误差<=%.3g%%。',options.mac_min,options.residual_tol,options.closure_tol_pct);
    'Hub 与 Beam 动能均使用同一总模态质量归一化；参与率之和必须闭合到 100%。';
    '本模块是单平面被动模态筛查，不等同于六自由度航天器姿态—热—结构时域模型。'};
end

function o=local_opts(o)
if ~isfield(o,'I_hub'),o.I_hub=500;end;if ~isfield(o,'k_fixed'),o.k_fixed=5000;end
if ~isfield(o,'k_values'),o.k_values=logspace(0,6,41);end
if ~isfield(o,'I_values'),o.I_values=logspace(-1,3,31);end
if ~isfield(o,'n_modes'),o.n_modes=10;end;if ~isfield(o,'mac_min'),o.mac_min=0.80;end
if ~isfield(o,'residual_tol'),o.residual_tol=1e-8;end;if ~isfield(o,'closure_tol_pct'),o.closure_tol_pct=1e-6;end
validateattributes(o.I_hub,{'numeric'},{'scalar','positive','finite'});validateattributes(o.k_fixed,{'numeric'},{'scalar','positive','finite'});
end
function [Mb,Kb,Mh,ref,fCant]=local_matrices(p)
ne=round(p.ne);L=p.l;le=L/ne;D=p.d;tt=p.thick;Di=D-2*tt;
A=pi/4*(D^2-Di^2);I=pi/64*(D^4-Di^4);nd=2*(ne+1);
M=zeros(nd);K=zeros(nd);Ke=p.E*I/le^3*[12 6*le -12 6*le;6*le 4*le^2 -6*le 2*le^2;-12 -6*le 12 -6*le;6*le 2*le^2 -6*le 4*le^2];
Me=p.rho*A*le/420*[156 22*le 54 -13*le;22*le 4*le^2 13*le -3*le^2;54 13*le 156 -22*le;-13*le -3*le^2 -22*le 4*le^2];
for e=1:ne, idx=2*e-1:2*e+2;K(idx,idx)=K(idx,idx)+Ke;M(idx,idx)=M(idx,idx)+Me;end
if isfield(p,'Mtip')&&p.Mtip>0,M(end-1,end-1)=M(end-1,end-1)+p.Mtip;end
if isfield(p,'Jtip')&&p.Jtip>0,M(end,end)=M(end,end)+p.Jtip;end
% Remove root transverse w0 only; retain root rotation theta0 as hub DOF.
free=2:nd; Mb=M(free,free);Kb=K(free,free);Mh=zeros(size(Mb));Mh(1,1)=1;
% Fixed cantilever: additionally remove theta0.
Mf=Mb(2:end,2:end);Kf=Kb(2:end,2:end);[V,Dv]=eig(Kf,Mf,'vector');
[w,ix]=sort(real(Dv));ok=w>0&isfinite(w);ix=ix(ok);w=w(ok);V=V(:,ix);phi=V(:,1);phi=phi/sqrt(phi.'*Mf*phi);fCant=sqrt(w(1))/(2*pi);ref=[0;phi];
end
function s=local_track_k(vals,Ihub,Mb,Kb,Mh,ref,fC,o)
order=numel(vals):-1:1;s=local_empty(numel(vals));prev=[];prevF=NaN;
for q=order
    i=q;
    M=Mb+Ihub*Mh;
    K=Kb;
    K(1,1)=K(1,1)+vals(i);
    [V,f,res]=local_modes(K,M,o.n_modes);if isempty(f),continue;end
    if isempty(prev),macs=arrayfun(@(j)local_mac(ref,V(:,j),M),1:numel(f));[~,idx]=max(macs);
    else,[idx,macs]=local_select(prev,prevF,V,f,M);end
    [s,i,prev,prevF]=local_store(s,i,idx,macs,V,f,res,M,Mb,Ihub*Mh,fC,o);
end
end
function s=local_track_I(vals,k,Mb,Kb,Mh,ref,fC,o)
order=numel(vals):-1:1;s=local_empty(numel(vals));prev=[];prevF=NaN;
for q=order
    i=q;
    M=Mb+vals(i)*Mh;
    K=Kb;
    K(1,1)=K(1,1)+k;
    [V,f,res]=local_modes(K,M,o.n_modes);if isempty(f),continue;end
    if isempty(prev),macs=arrayfun(@(j)local_mac(ref,V(:,j),M),1:numel(f));[~,idx]=max(macs);
    else,[idx,macs]=local_select(prev,prevF,V,f,M);end
    [s,i,prev,prevF]=local_store(s,i,idx,macs,V,f,res,M,Mb,vals(i)*Mh,fC,o);
end
end
function [s,i,prev,prevF]=local_store(s,i,idx,macs,V,f,res,M,Mb,Mh,fC,o)
phi=V(:,idx);phi=phi/sqrt(real(phi.'*M*phi));Et=real(phi.'*M*phi);Eb=real(phi.'*Mb*phi);Eh=real(phi.'*Mh*phi);Ec=Et-Eb-Eh;
s.f(i)=f(idx);s.ratio(i)=f(idx)/fC;s.mac(i)=macs(idx);s.hub(i)=100*Eh/Et;s.beam(i)=100*Eb/Et;s.cross(i)=100*Ec/Et;
s.closure(i)=s.hub(i)+s.beam(i)+s.cross(i)-100;s.residual(i)=res(idx);s.modeIndex(i)=idx;
s.valid(i)=s.mac(i)>=o.mac_min&&s.residual(i)<=o.residual_tol&&abs(s.closure(i))<=o.closure_tol_pct;
if s.valid(i),prev=phi;prevF=f(idx);else,prev=phi;prevF=f(idx);end
end
function s=local_empty(n),z=nan(1,n);s=struct('f',z,'ratio',z,'mac',z,'hub',z,'beam',z,'cross',z,'closure',z,'residual',z,'modeIndex',z,'valid',false(1,n));end
function [V,f,res]=local_modes(K,M,nm)
if any(~isfinite(K(:)))||any(~isfinite(M(:)))||rcond(M)<1e-14,V=[];f=[];res=[];return;end
[V,D]=eig((K+K.')/2,(M+M.')/2,'vector');lam=real(D);ok=isfinite(lam)&lam>0;V=real(V(:,ok));lam=lam(ok);[lam,ix]=sort(lam);V=V(:,ix);nm=min(nm,numel(lam));lam=lam(1:nm);V=V(:,1:nm);f=sqrt(lam)/(2*pi);res=nan(1,nm);
for j=1:nm,v=V(:,j);v=v/sqrt(real(v.'*M*v));V(:,j)=v;res(j)=norm(K*v-lam(j)*M*v)/(norm(K*v)+lam(j)*norm(M*v)+realmin);end
end
function [idx,macs]=local_select(prev,prevF,V,f,M)
macs=arrayfun(@(j)local_mac(prev,V(:,j),M),1:numel(f));jump=abs(log(max(f,eps)/max(prevF,eps)));score=macs-0.15*jump;[~,idx]=max(score);
end
function m=local_mac(a,b,M),m=abs(a.'*M*b)^2/max(real(a.'*M*a)*real(b.'*M*b),realmin);m=min(max(real(m),0),1);end
