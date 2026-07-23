function result=compute_boley_sensitivity_v25(params,delta)
%COMPUTE_BOLEY_SENSITIVITY_V25 Multi-step local sensitivity screening.
% Sensitivity is logarithmic and dimensionless. Values are checked at
% 5,10,20,30% perturbations; the requested delta is retained for GUI plots.
if nargin<2,delta=0.30;end
pnames={'Length L','Diameter D','Wall t','Young E','CTE alpha','Conduct k','SpecHeat c','Density rho','Damping mu','Emissivity eps','Tip mass M_t','Tip inertia J_t','Rise time tau_r','Heat flux q_{max}'};
pfields={'l','d','thick','E','alpha','k','c','rho','mu','epsilon','Mtip','Jtip','heat_flux_rise_time','heat_flux_max'};
psym={'L','D','t','E','alpha','k','c','rho','mu','eps','M_t','J_t','tau_r','q_{max}'}; n=numel(pnames);
deltas=unique([0.05 0.10 0.20 0.30 delta]);
modal=solve_structural_modes_v25(params); b0=evaluate_boley_v25(params,modal); B0=b0.B_screening_RSS; f0=modal.frequencies(1); tau0=b0.tau_eff_rss;
Sgrid=nan(n,numel(deltas)); Sog=nan(n,numel(deltas)); Stg=nan(n,numel(deltas));
Bl=nan(1,n);Bh=nan(1,n);Scentral=nan(1,n);Somega=nan(1,n);Stau=nan(1,n);span=nan(1,n);notes=cell(1,n); valid=true(1,n);
invariant=ismember(pfields,{'alpha','mu','heat_flux_max'});
for i=1:n
    if ~isfield(params,pfields{i}) || ~isfinite(params.(pfields{i})) || params.(pfields{i})<=0
        valid(i)=false;notes{i}='non-positive or missing baseline';continue;
    end
    for j=1:numel(deltas)
        d=deltas(j); pl=params;ph=params;pl.(pfields{i})=params.(pfields{i})*(1-d);ph.(pfields{i})=params.(pfields{i})*(1+d);
        try
            ml=solve_structural_modes_v25(pl);mh=solve_structural_modes_v25(ph);
            bl=evaluate_boley_v25(pl,ml);bh=evaluate_boley_v25(ph,mh);
            den=log((1+d)/(1-d));
            Sgrid(i,j)=log(bh.B_screening_RSS/bl.B_screening_RSS)/den;
            Sog(i,j)=log(mh.frequencies(1)/ml.frequencies(1))/den;
            Stg(i,j)=log(bh.tau_eff_rss/bl.tau_eff_rss)/den;
            if abs(d-delta)<1e-12
                Bl(i)=bl.B_screening_RSS;Bh(i)=bh.B_screening_RSS;
            end
        catch ME
            notes{i}=ME.message;
        end
    end
    [~,j0]=min(abs(deltas-delta)); Scentral(i)=Sgrid(i,j0);Somega(i)=Sog(i,j0);Stau(i)=Stg(i,j0);
    if isfinite(Bl(i))&&isfinite(Bh(i)),span(i)=100*abs(Bh(i)-Bl(i))/B0;end
end
nonlin=nan(1,n);
for i=1:n
    x=Sgrid(i,isfinite(Sgrid(i,:)));
    if numel(x)>=3, nonlin(i)=std(x)/max(abs(mean(x)),1e-6); end
end
[~,ranking]=sort(abs(Scentral),'descend','MissingPlacement','last');
T=cell(n,12);
for r=1:n
    i=ranking(r);T{r,1}=sprintf('#%d',r);T{r,2}=pnames{i};T{r,3}=psym{i};T{r,4}=fmt(Bl(i));T{r,5}=fmt(B0);T{r,6}=fmt(Bh(i));T{r,7}=fmtpct(span(i));T{r,8}=fmts(Scentral(i));T{r,9}=fmts(Somega(i));T{r,10}=fmts(Stau(i));T{r,11}=fmt(nonlin(i));
    if invariant(i),T{r,12}='B-invariant by definition; not TIV-invariant';elseif ~valid(i),T{r,12}='INVALID';elseif nonlin(i)>0.2,T{r,12}='Perturbation-dependent';else,T{r,12}='Locally consistent';end
end
summary={'===== Boley时间尺度灵敏度 (v25) =====';'';
    sprintf('基准 B_RSS=%.3f, f1=%.6f Hz, tau_eff=%.3f s。',B0,f0,tau0);
    sprintf('GUI采用 %.0f%% 扰动；同时检查 5/10/20/30%% 扰动的一致性。',100*delta);
    'S_B、S_omega、S_tau 使用对数中心差分，因此满足局部关系 S_B≈S_omega+S_tau。';
    'alpha、阻尼和热流幅值不进入 B 的定义，B 灵敏度为零；这不表示实际位移、应力或稳定性不敏感。';
    '该模块是局部筛选，不替代 Morris/Sobol 全局灵敏度和参数交互分析。'};
result=struct('version','v25','pnames',{pnames},'pfields',{pfields},'psym',{psym},'ranking',ranking,'B_base',B0,'B_low',Bl,'B_high',Bh,'span_pct',span,'S_central',Scentral,'S_omega',Somega,'S_tau',Stau,'nonlin_idx',nonlin,'B_invariant',invariant,'prop_valid',valid,'notes',{notes},'deltas',deltas,'S_by_delta',Sgrid,'table',{T},'summary_cn',{summary});
end
function s=fmt(x);if isfinite(x),s=sprintf('%.3f',x);else,s='N/A';end;end
function s=fmts(x);if isfinite(x),s=sprintf('%+.3f',x);else,s='N/A';end;end
function s=fmtpct(x);if isfinite(x),s=sprintf('%.1f%%',x);else,s='N/A';end;end
