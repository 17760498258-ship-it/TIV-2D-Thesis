function result = compute_composite_clt_v26(options)
%COMPUTE_COMPOSITE_CLT_V26 Full linear Classical Lamination Theory screening.
% Computes A/B/D, free thermal mid-plane strains and curvatures, engineering
% constants, and coupling indices. No default material properties are
% fabricated: a verified ply card must be supplied for scientific output.
if nargin<1, options=struct(); end
if ~isfield(options,'mode'), options.mode='CLT_SCREENING'; end
if ~isfield(options,'total_thickness_m'), options.total_thickness_m=0.20e-3; end
if ~isfield(options,'deltaT'), options.deltaT=1; end
layups={ [0 0 0 0], [90 90 90 90], [0 90 90 0], [45 -45 -45 45], ...
    [0 45 -45 90 90 -45 45 0], [0 90 0 90] };
names={'UD [0]4','UD [90]4','[0/90]s','[+45/-45]s','[0/+45/-45/90]s','[0/90/0/90]'};
n=numel(layups);
if ~isfield(options,'ply') || isempty(options.ply)
    result = local_missing_result(options,layups,names, ...
        'MISSING_VERIFIED_PLY_CARD');
    return;
end
p=options.ply; local_validate_ply(p);
if ~isfield(p,'source') || strlength(string(p.source))==0
    p.source='USER_SUPPLIED_WITHOUT_SOURCE';
end
if ~isfield(p,'verified'), p.verified=false; end
Ex=nan(1,n);Ey=nan(1,n);Gxy=nan(1,n);nuxy=nan(1,n);
ax=nan(1,n);ay=nan(1,n);axy=nan(1,n);kappa=nan(3,n);
chiA=nan(1,n);chiB=nan(1,n);chiD=nan(1,n);isSym=false(1,n);isBal=false(1,n);
Aall=cell(1,n);Ball=cell(1,n);Dall=cell(1,n);valid=false(1,n);warns=cell(1,n);
for i=1:n
    ang=layups{i}; np=numel(ang); tp=options.total_thickness_m/np;
    z=linspace(-options.total_thickness_m/2,options.total_thickness_m/2,np+1);
    A=zeros(3);B=zeros(3);D=zeros(3);NT=zeros(3,1);MT=zeros(3,1);
    for k=1:np
        [Qb,ab]=local_transformed(p,ang(k)); z0=z(k);z1=z(k+1);
        A=A+Qb*(z1-z0); B=B+0.5*Qb*(z1^2-z0^2); D=D+(1/3)*Qb*(z1^3-z0^3);
        NT=NT+Qb*ab*options.deltaT*(z1-z0);
        MT=MT+0.5*Qb*ab*options.deltaT*(z1^2-z0^2);
    end
    ABD=[A B;B D]; rhs=[NT;MT];
    if rcond(ABD)<1e-13
        warns{i}='SINGULAR_OR_ILL_CONDITIONED_ABD'; continue;
    end
    x=ABD\rhs; e0=x(1:3); kap=x(4:6);
    a=A\eye(3); h=options.total_thickness_m;
    Ex(i)=1/(a(1,1)*h); Ey(i)=1/(a(2,2)*h); Gxy(i)=1/(a(3,3)*h); nuxy(i)=-a(1,2)/a(1,1);
    ax(i)=e0(1)/options.deltaT; ay(i)=e0(2)/options.deltaT; axy(i)=e0(3)/options.deltaT;
    kappa(:,i)=kap/options.deltaT;
    chiA(i)=norm(A([1 2],3),'fro')/max(norm(A(1:2,1:2),'fro'),realmin);
    chiB(i)=norm(B,'fro')/sqrt(max(norm(A,'fro')*norm(D,'fro'),realmin));
    chiD(i)=norm(D([1 2],3),'fro')/max(norm(D(1:2,1:2),'fro'),realmin);
    isSym(i)=local_is_symmetric(ang); isBal(i)=local_is_balanced(ang);
    Aall{i}=A;Ball{i}=B;Dall{i}=D;valid(i)=true;
    if p.verified, warns{i}='OK_VERIFIED_PLY_CARD'; else, warns{i}='USER_PLY_CARD_NOT_VERIFIED'; end
end
pub=valid & logical(p.verified);
result=struct(); result.L_names=names; result.layups=layups; result.Ex=Ex/1e9; result.Ey=Ey/1e9;
result.Gxy=Gxy/1e9; result.nuxy=nuxy; result.ax=ax*1e6; result.ay=ay*1e6;
result.axy=axy*1e6; result.kappa_x=kappa(1,:);result.kappa_y=kappa(2,:);result.kappa_xy=kappa(3,:);
result.chi_A=chiA;result.chi_B=chiB;result.chi_D=chiD;result.is_sym=isSym;result.is_bal=isBal;
result.A=Aall;result.B=Ball;result.D=Dall;result.valid=valid;result.publishable=pub;result.warns=warns;
result.analysis_level='CLT_LINEAR_FREE_THERMAL_SCREENING';
result.table=table(names(:),cellfun(@numel,layups(:)),repmat(options.total_thickness_m*1e3,n,1), ...
    Ex(:)/1e9,Ey(:)/1e9,Gxy(:)/1e9,nuxy(:),ax(:)*1e6,ay(:)*1e6,axy(:)*1e6, ...
    kappa(1,:).',kappa(2,:).',kappa(3,:).',chiA(:),chiB(:),chiD(:), ...
    isSym(:),isBal(:),valid(:),pub(:),warns(:),'VariableNames', ...
    {'Layup','Nply','Thickness_mm','Ex_GPa','Ey_GPa','Gxy_GPa','nu_xy', ...
    'alpha_x_uK','alpha_y_uK','alpha_xy_uK','kappa_x_per_mK','kappa_y_per_mK', ...
    'kappa_xy_per_mK','chi_A','chi_B','chi_D','Symmetric','Balanced','Valid','Publishable','Warning'});
result.summary_cn={
    '===== 复合材料线性 CLT 筛查（v26） =====';
    sprintf('统一总厚度 %.4f mm，热载荷 DeltaT=%.3g K。',options.total_thickness_m*1e3,options.deltaT);
    '通过完整 ABD 方程求自由热中面应变与热曲率；非对称铺层的 B 矩阵耦合不会被忽略。';
    'alpha_xy 使用工程剪切应变定义；平衡性判定把 0/90 度层视为自平衡。';
    sprintf('当前单层材料卡来源：%s。',p.source);
    '只有当 ply.verified=true 且 source 可追溯时，结果才允许标记为 Publishable。';
    'CLT 为线性小变形筛查；真实 TIV 还需铺层热传导、边界约束、温度场和结构瞬态耦合。'};
end


function result=local_missing_result(options,layups,names,status)
n=numel(layups); z=nan(1,n); tf=false(1,n); warns=repmat({status},1,n);
result=struct();result.L_names=names;result.layups=layups;result.Ex=z;result.Ey=z;
result.Gxy=z;result.nuxy=z;result.ax=z;result.ay=z;result.axy=z;
result.kappa_x=z;result.kappa_y=z;result.kappa_xy=z;
result.chi_A=z;result.chi_B=z;result.chi_D=z;result.is_sym=tf;result.is_bal=tf;
result.A=cell(1,n);result.B=cell(1,n);result.D=cell(1,n);
result.valid=tf;result.publishable=tf;result.warns=warns;
result.analysis_level='NOT_MODELED_MISSING_PLY_DATA';
result.table=table(names(:),cellfun(@numel,layups(:)),repmat(options.total_thickness_m*1e3,n,1), ...
    z(:),z(:),z(:),z(:),z(:),z(:),z(:),z(:),z(:),z(:),z(:),z(:),z(:), ...
    tf(:),tf(:),tf(:),tf(:),warns(:),'VariableNames', ...
    {'Layup','Nply','Thickness_mm','Ex_GPa','Ey_GPa','Gxy_GPa','nu_xy', ...
    'alpha_x_uK','alpha_y_uK','alpha_xy_uK','kappa_x_per_mK','kappa_y_per_mK', ...
    'kappa_xy_per_mK','chi_A','chi_B','chi_D','Symmetric','Balanced','Valid','Publishable','Warning'});
result.summary_cn={
    '===== 复合材料 CLT：无法计算（v26） =====';
    '缺少经过核验且可追溯的单层材料卡：E1、E2、G12、nu12、alpha1、alpha2。';
    '程序未使用通用 CFRP、代表值或估计值生成看似合理的铺层曲线。';
    '请通过 options.ply 提供参数，并设置 source 与 verified=true；否则结果保持 NaN。';
    '铺层角和总厚度已保留在表中，但不构成有效材料分析结果。'};
end

function local_validate_ply(p)
req={'E1','E2','G12','nu12','alpha1','alpha2'};
for i=1:numel(req), if ~isfield(p,req{i})||~isfinite(p.(req{i})), error('TIV:v26:PlyData','Missing %s',req{i});end,end
if p.E1<=0||p.E2<=0||p.G12<=0||p.nu12<=-1||p.nu12>=0.5, error('TIV:v26:PlyData','Invalid orthotropic ply constants.');end
end
function [Qb,ab]=local_transformed(p,deg)
nu21=p.nu12*p.E2/p.E1; den=1-p.nu12*nu21;
Q11=p.E1/den;Q22=p.E2/den;Q12=p.nu12*p.E2/den;Q66=p.G12;
m=cosd(deg);n=sind(deg);m2=m*m;n2=n*n;m4=m2*m2;n4=n2*n2;
Qb=zeros(3);Qb(1,1)=Q11*m4+2*(Q12+2*Q66)*m2*n2+Q22*n4;
Qb(2,2)=Q11*n4+2*(Q12+2*Q66)*m2*n2+Q22*m4;
Qb(1,2)=(Q11+Q22-4*Q66)*m2*n2+Q12*(m4+n4);Qb(2,1)=Qb(1,2);
Qb(1,3)=(Q11-Q12-2*Q66)*m*m*m*n-(Q22-Q12-2*Q66)*m*n*n*n;Qb(3,1)=Qb(1,3);
Qb(2,3)=(Q11-Q12-2*Q66)*m*n*n*n-(Q22-Q12-2*Q66)*m*m*m*n;Qb(3,2)=Qb(2,3);
Qb(3,3)=(Q11+Q22-2*Q12-2*Q66)*m2*n2+Q66*(m4+n4);
a12=0;if isfield(p,'alpha12'),a12=p.alpha12;end
ab=[p.alpha1*m2+p.alpha2*n2+a12*m*n; p.alpha1*n2+p.alpha2*m2-a12*m*n; 2*(p.alpha1-p.alpha2)*m*n+a12*(m2-n2)];
end
function tf=local_is_symmetric(a), tf=isequal(a,fliplr(a)); end
function tf=local_is_balanced(a)
tol=1e-10; pos=a(a>tol & abs(abs(a)-90)>tol); neg=-a(a<-tol & abs(abs(a)-90)>tol);
up=unique([pos neg]); tf=true; for x=up, if sum(abs(pos-x)<tol)~=sum(abs(neg-x)<tol),tf=false;return;end,end
end
