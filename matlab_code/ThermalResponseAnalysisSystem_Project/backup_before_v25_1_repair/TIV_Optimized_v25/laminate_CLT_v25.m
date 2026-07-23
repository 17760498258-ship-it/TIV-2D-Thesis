function lam = laminate_CLT_v25(layers, materialDB, options)
%LAMINATE_CLT_V25 Classical laminate theory with explicit Qbar equations.
% layers: N-by-3/4 cell {angle_deg, thickness_mm, material_id, [T_top T_bottom]}
% Thermal resultants are integrated exactly for a linear temperature field
% through each ply. Engineering shear strain/CTE convention is used.
if nargin<2||isempty(materialDB), materialDB=@composite_material_database_v25; end
if nargin<3, options=struct(); end
DT=1; if isfield(options,'DeltaT'), DT=options.DeltaT; end
Tref=293; if isfield(options,'T_ref'), Tref=options.T_ref; end
mode='CLT_SCREENING'; if isfield(options,'mode'), mode=options.mode; end
if ~iscell(layers)||size(layers,1)<1||size(layers,2)<3
    error('TIV:CLT:BadLayers','layers must be an N-by-3/4 cell array.');
end
n=size(layers,1); ang=zeros(n,1); tp=zeros(n,1); ids=cell(n,1); Tface=zeros(n,2);
for k=1:n
    ang(k)=double(layers{k,1}); tp(k)=double(layers{k,2})*1e-3; ids{k}=char(layers{k,3});
    if size(layers,2)>=4 && ~isempty(layers{k,4}), Tface(k,:)=double(layers{k,4});
    else, Tface(k,:)=[Tref+DT,Tref+DT]; end
end
if any(~isfinite(ang))||any(~isfinite(tp))||any(tp<=0), error('TIV:CLT:BadPly','Invalid angle or thickness.'); end
h=sum(tp); z=[-h/2; -h/2+cumsum(tp)];
A=zeros(3);B=zeros(3);D=zeros(3);NT=zeros(3,1);MT=zeros(3,1);
Qbar=zeros(3,3,n); alpha_bar=zeros(3,n); mats=cell(n,1); has_est=false;
rho=zeros(n,1);cp=zeros(n,1);k1=zeros(n,1);k2=zeros(n,1);k3=zeros(n,1);
for k=1:n
    mt=materialDB(ids{k},struct('T_query',mean(Tface(k,:)))); mats{k}=mt;
    req={'E1','E2','G12','nu12','alpha1','alpha2','k1','k2','k3','rho','cp'};
    for j=1:numel(req), if ~isfield(mt,req{j})||~isfinite(mt.(req{j})), error('TIV:CLT:MissingProperty','%s missing for %s.',req{j},ids{k}); end, end
    if isfield(mt,'publication_ready') && ~mt.publication_ready, has_est=true; end
    nu21=mt.nu12*mt.E2/mt.E1; den=1-mt.nu12*nu21;
    if den<=0, error('TIV:CLT:BadOrthotropy','Invalid reciprocity denominator for %s.',ids{k}); end
    Q11=mt.E1/den; Q22=mt.E2/den; Q12=mt.nu12*mt.E2/den; Q66=mt.G12;
    m=cosd(ang(k)); s=sind(ang(k)); m2=m*m; n2=s*s; m4=m2*m2; n4=n2*n2;
    q11=Q11*m4+2*(Q12+2*Q66)*m2*n2+Q22*n4;
    q22=Q11*n4+2*(Q12+2*Q66)*m2*n2+Q22*m4;
    q12=(Q11+Q22-4*Q66)*m2*n2+Q12*(m4+n4);
    q16=(Q11-Q12-2*Q66)*m^3*s-(Q22-Q12-2*Q66)*m*s^3;
    q26=(Q11-Q12-2*Q66)*m*s^3-(Q22-Q12-2*Q66)*m^3*s;
    q66=(Q11+Q22-2*Q12-2*Q66)*m2*n2+Q66*(m4+n4);
    qb=[q11 q12 q16;q12 q22 q26;q16 q26 q66]; Qbar(:,:,k)=qb;
    ab=[mt.alpha1*m2+mt.alpha2*n2; mt.alpha1*n2+mt.alpha2*m2; 2*(mt.alpha1-mt.alpha2)*m*s];
    alpha_bar(:,k)=ab;
    zb=z(k);zt=z(k+1); dz=zt-zb; dz2=(zt^2-zb^2)/2; dz3=(zt^3-zb^3)/3;
    A=A+qb*dz; B=B+qb*dz2; D=D+qb*dz3;
    % linear DeltaT(z)=aT+bT*z fitted to bottom/top values
    Tb=Tface(k,2)-Tref; Tt=Tface(k,1)-Tref; bT=(Tt-Tb)/dz; aT=Tb-bT*zb;
    intT=aT*dz+bT*dz2; intzT=aT*dz2+bT*dz3;
    NT=NT+qb*ab*intT; MT=MT+qb*ab*intzT;
    rho(k)=mt.rho;cp(k)=mt.cp;k1(k)=mt.k1;k2(k)=mt.k2;k3(k)=mt.k3;
end
ABD=[A B;B D]; rABD=rcond(ABD); rA=rcond(A);
if rA<1e-14||rABD<1e-14, error('TIV:CLT:IllConditioned','A/ABD is ill-conditioned: rcond(A)=%.3e, rcond(ABD)=%.3e.',rA,rABD); end
Ai=A\eye(3); Ex=1/(h*Ai(1,1)); Ey=1/(h*Ai(2,2)); Gxy=1/(h*Ai(3,3)); nuxy=-Ai(1,2)/Ai(1,1);
% Effective CTE under free in-plane expansion for a uniform 1 K increment.
Nalpha=zeros(3,1); for k=1:n, Nalpha=Nalpha+Qbar(:,:,k)*alpha_bar(:,k)*tp(k); end
alpha_eff=A\Nalpha;
state=ABD\[NT;MT]; eps0=state(1:3);kap=state(4:6);
nA=norm(A,'fro');nB=norm(B,'fro');nD=norm(D,'fro');
chiA=hypot(A(1,3),A(2,3))/max(nA,eps); chiB=nB/max(sqrt(nA*nD),eps); chiD=hypot(D(1,3),D(2,3))/max(nD,eps);
% symmetry and balance include angle/thickness/material.
isSym=true; for k=1:floor(n/2), j=n-k+1; if abs(ang(k)-ang(j))>1e-10||abs(tp(k)-tp(j))>1e-12||~strcmp(ids{k},ids{j}),isSym=false;break;end,end
isBal=true; used=false(n,1); for k=1:n
    if used(k)||abs(ang(k))<1e-10||abs(abs(ang(k))-90)<1e-10, used(k)=true;continue;end
    j=find(~used & abs(ang+ang(k))<1e-10 & abs(tp-tp(k))<1e-12 & strcmp(ids,ids{k}),1);
    if isempty(j),isBal=false;break;else,used([k j])=true;end
end
isoTol=0.05; isQI=abs(A(1,1)-A(2,2))/max(A(1,1),eps)<isoTol && abs(A(1,3))/nA<isoTol && abs(A(2,3))/nA<isoTol && abs(A(3,3)-(A(1,1)-A(1,2))/2)/max(A(3,3),eps)<isoTol;
Kx=sum((k1.*cosd(ang).^2+k2.*sind(ang).^2).*tp)/h; Ky=sum((k1.*sind(ang).^2+k2.*cosd(ang).^2).*tp)/h;
Kxy=sum((k1-k2).*cosd(ang).*sind(ang).*tp)/h; Kz=h/sum(tp./k3);
rhoEff=sum(rho.*tp)/h; cpEff=sum(rho.*cp.*tp)/sum(rho.*tp);
lam=struct('version','v25','A',A,'B',B,'D',D,'ABD',ABD,'NT',NT,'MT',MT,'Qbar_all',Qbar,...
 'alpha_bar',alpha_bar,'z_k',z,'angles_deg',ang,'t_ply',tp,'t_total',h,'n_plies',n,'mat_ids',{ids},...
 'E_eff_x',Ex,'E_eff_y',Ey,'G_eff_xy',Gxy,'nu_eff_xy',nuxy,'alpha_eff_vec',alpha_eff,...
 'chi_A',chiA,'chi_B',chiB,'chi_D',chiD,'is_symmetric',isSym,'is_balanced',isBal,'is_quasi_isotropic',isQI,...
 'epsilon0',eps0,'kappa_vec',kap,'kappa_x',kap(1),'kappa_y',kap(2),'kappa_xy',kap(3),...
 'Kx',Kx,'Ky',Ky,'Kxy',Kxy,'Kz',Kz,'rho_eff',rhoEff,'cp_eff',cpEff,...
 'diffusivity_x',Kx/(rhoEff*cpEff),'diffusivity_y',Ky/(rhoEff*cpEff),'diffusivity_z',Kz/(rhoEff*cpEff),...
 'rcond_A',rA,'rcond_ABD',rABD,'DeltaT',DT,'T_ref',Tref,'analysis_mode',mode,...
 'data_quality',tern(has_est,'CONTAINS_ESTIMATES','SOURCE_TRACEABLE'),...
 'publication_ready',~has_est,'materials',{mats});
end
function s=tern(c,a,b);if c,s=a;else,s=b;end;end
