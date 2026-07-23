function result=compute_composite_clt_v25(options)
%COMPUTE_COMPOSITE_CLT_V25 Traceable static CLT screening.
% This module does not claim transient TIV prediction. All default M60J
% layups contain estimated transverse/thermal properties and are marked not
% publication-ready until a source-complete lamina dataset is supplied.
if nargin<1, options=struct(); end
mode='CLT_SCREENING'; if isfield(options,'mode'), mode=upper(options.mode); end
if ~strcmp(mode,'CLT_SCREENING')
    result=struct('mode',mode,'valid',false,'analysis_level','NOT_IMPLEMENTED',...
        'summary_cn',{{'Only CLT_SCREENING is implemented in v25. Full literature replay requires transient anisotropic thermal-structural FEM.'}});
    return;
end
hmm=0.20; if isfield(options,'total_thickness_mm'), hmm=options.total_thickness_mm; end
pt=hmm/4;
lay={
 {0,pt,'M60J_CFRP';0,pt,'M60J_CFRP';0,pt,'M60J_CFRP';0,pt,'M60J_CFRP'},'UD [0]4';
 {90,pt,'M60J_CFRP';90,pt,'M60J_CFRP';90,pt,'M60J_CFRP';90,pt,'M60J_CFRP'},'UD [90]4';
 {0,pt,'M60J_CFRP';90,pt,'M60J_CFRP';90,pt,'M60J_CFRP';0,pt,'M60J_CFRP'},'[0/90]s';
 {45,pt,'M60J_CFRP';-45,pt,'M60J_CFRP';-45,pt,'M60J_CFRP';45,pt,'M60J_CFRP'},'[+-45]s';
 {0,pt/2,'M60J_CFRP';45,pt/2,'M60J_CFRP';-45,pt/2,'M60J_CFRP';90,pt/2,'M60J_CFRP';90,pt/2,'M60J_CFRP';-45,pt/2,'M60J_CFRP';45,pt/2,'M60J_CFRP';0,pt/2,'M60J_CFRP'},'[0/+-45/90]s';
 {0,pt,'M60J_CFRP';90,pt,'M60J_CFRP';0,pt,'M60J_CFRP';90,pt,'M60J_CFRP'},'[0/90/0/90]'};
if isfield(options,'layups'), lay=options.layups; end
n=size(lay,1); names=lay(:,2); L=cell(1,n);
Ex=nan(1,n);Ey=Ex;Gxy=Ex;ax=Ex;ay=Ex;axy=Ex;kx=Ex;ky=Ex;kxy=Ex;
chiA=Ex;chiB=Ex;chiD=Ex;Kx=Ex;Ky=Ex;Kz=Ex;rABD=Ex;
sym=false(1,n);bal=sym;qi=sym;valid=sym;pub=sym;warn=cell(1,n);nply=zeros(1,n);tmm=nan(1,n);
for i=1:n
 try
  L{i}=laminate_CLT_v25(lay{i,1},@composite_material_database_v25,struct('DeltaT',1,'mode','CLT_SCREENING'));
  q=L{i}; Ex(i)=q.E_eff_x/1e9;Ey(i)=q.E_eff_y/1e9;Gxy(i)=q.G_eff_xy/1e9;
  ax(i)=q.alpha_eff_vec(1)*1e6;ay(i)=q.alpha_eff_vec(2)*1e6;axy(i)=q.alpha_eff_vec(3)*1e6;
  kx(i)=q.kappa_x;ky(i)=q.kappa_y;kxy(i)=q.kappa_xy;
  chiA(i)=q.chi_A;chiB(i)=q.chi_B;chiD(i)=q.chi_D;Kx(i)=q.Kx;Ky(i)=q.Ky;Kz(i)=q.Kz;rABD(i)=q.rcond_ABD;
  sym(i)=q.is_symmetric;bal(i)=q.is_balanced;qi(i)=q.is_quasi_isotropic;valid(i)=true;pub(i)=q.publication_ready;
  nply(i)=q.n_plies;tmm(i)=q.t_total*1000;warn{i}=q.data_quality;
 catch ME, warn{i}=ME.message; end
end
vn={'Layup','Nplies','t_mm','Ex_GPa','Ey_GPa','Gxy_GPa','Alpha_x_microK','Alpha_y_microK','Alpha_xy_microK',...
 'Kx_WmK','Ky_WmK','Kz_WmK','Chi_A','Chi_B','Chi_D','Kappa_x_perK','Kappa_y_perK','Kappa_xy_perK',...
 'Symmetric','Balanced','QuasiIsotropic','rcond_ABD','PublicationReady','DataQuality','Valid'};
T=cell2table(cell(n,numel(vn)),'VariableNames',vn);
for i=1:n
 T.Layup{i}=names{i};T.Nplies{i}=nply(i);T.t_mm{i}=tmm(i);T.Ex_GPa{i}=Ex(i);T.Ey_GPa{i}=Ey(i);T.Gxy_GPa{i}=Gxy(i);
 T.Alpha_x_microK{i}=ax(i);T.Alpha_y_microK{i}=ay(i);T.Alpha_xy_microK{i}=axy(i);T.Kx_WmK{i}=Kx(i);T.Ky_WmK{i}=Ky(i);T.Kz_WmK{i}=Kz(i);
 T.Chi_A{i}=chiA(i);T.Chi_B{i}=chiB(i);T.Chi_D{i}=chiD(i);T.Kappa_x_perK{i}=kx(i);T.Kappa_y_perK{i}=ky(i);T.Kappa_xy_perK{i}=kxy(i);
 T.Symmetric{i}=yn(sym(i));T.Balanced{i}=yn(bal(i));T.QuasiIsotropic{i}=yn(qi(i));T.rcond_ABD{i}=rABD(i);T.PublicationReady{i}=yn(pub(i));T.DataQuality{i}=warn{i};T.Valid{i}=yn(valid(i));
end
summary={
 '===== 复合材料层合板 CLT 筛查 (v25) =====';'';
 sprintf('所有默认铺层总厚度均为 %.3f mm，采用 ΔT=1 K 的每K热曲率。',hmm);
 'Qbar使用标准显式正交各向异性变换式；热合力/热力矩对各层线性温度场进行厚度精确积分。';
 '完整ABD方程用于自由中面应变和热曲率，表格同时报告rcond(ABD)。';
 '对称铺层B≈0只表示无拉伸-弯曲耦合；A16/A26或D16/D26仍可能非零。';
 '默认M60J横向模量、剪切模量、横向CTE和导热率含估计值，因此 PublicationReady=NO。';
 '当前输出是静态铺层属性/耦合筛查，不是瞬态温度场、TIV位移或热颤振稳定性结果。'};
result=struct('version','v25','mode','CLT_SCREENING','analysis_level','STATIC_CLT_SCREENING',...
 'same_t',hmm,'L_names',{names},'lam_data',{L},'Ex',Ex,'Ey',Ey,'Gxy',Gxy,'ax',ax,'ay',ay,'axy',axy,...
 'kx_th',kx,'ky_th',ky,'kxy_th',kxy,'chi_A',chiA,'chi_B',chiB,'chi_D',chiD,'Kx',Kx,'Ky',Ky,'Kz',Kz,...
 'is_sym',sym,'is_bal',bal,'is_qi',qi,'t_mm',tmm,'n_ply',nply,'valid',valid,'publication_ready',pub,...
 'warns',{warn},'rcond_ABD',rABD,'table',T,'summary_cn',{summary});
end
function s=yn(c);if c,s='YES';else,s='NO';end;end
