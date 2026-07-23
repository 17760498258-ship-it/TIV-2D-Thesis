function lam = laminate_effective_props(layers, varargin)
% [v21] delegates to laminate_CLT_v21(). Real CLT replaces empirical formulas.
try
    l = laminate_CLT_v21(layers, varargin{:});
    lam.E_eff = l.E_eff_x;
    lam.alpha_eff = l.alpha_eff_1d;
    lam.k_eff = l.k_eff;
    lam.rho_eff = l.rho_eff;
    lam.nu_eff = l.nu_eff_xy;
    lam.total_thickness = l.total_thickness;
    lam.n_plies = l.n_plies;
    lam.layup_description = l.layup_desc;
    lam.angles = l.angles_deg;
    lam.A = l.A; lam.B = l.B; lam.D = l.D;
    lam.NT = l.NT; lam.MT = l.MT;
catch
    lam = laminate_effective_props_fallback(layers, varargin{:});
end
end
function lam=laminate_effective_props_fallback(layers,varargin)
lam=struct();if~isempty(varargin)&&strcmpi(varargin{1},'FGM');fg=layers;mt=material_database(fg{1},293);mb=material_database(fg{2},293);n=fg{3};z=linspace(-0.5,0.5,20)';V=(z+0.5).^n;lam.E_eff=mean(mb.E+(mt.E-mb.E).*V);lam.alpha_eff=mean(mb.alpha+(mt.alpha-mb.alpha).*V);lam.k_eff=mean(mb.k+(mt.k-mb.k).*V);lam.rho_eff=mean(mb.rho+(mt.rho-mb.rho).*V);lam.total_thickness=0.0006;lam.layup_description=sprintf('FGM:%s->%s',fg{1},fg{2});return;end;n=size(layers,1);E=zeros(1,n);a=zeros(1,n);k=zeros(1,n);r=zeros(1,n);tk=zeros(1,n);for i=1:n;ang=layers{i,1};tm=layers{i,2};mat=layers{i,3};mt=material_database(mat,293);ct=cosd(ang);st=sind(ang);if abs(ang)<5;E(i)=mt.E;elseif abs(ang-90)<5;E(i)=mt.E*0.1;else;E(i)=mt.E*(ct^4+st^4*0.1);end;a(i)=mt.alpha*(ct^2+0.3*st^2);k(i)=mt.k;r(i)=mt.rho;tk(i)=tm*1e-3;end;tt=sum(tk);lam.E_eff=sum(E.*tk)/tt;lam.alpha_eff=sum(E.*a.*tk)/max(sum(E.*tk),1e-6);lam.k_eff=sum(k.*tk)/tt;lam.rho_eff=sum(r.*tk)/tt;lam.total_thickness=tt;lam.n_plies=n;lam.layup_description='fallback-empirical';lam.A=[];lam.B=[];lam.D=[];end
