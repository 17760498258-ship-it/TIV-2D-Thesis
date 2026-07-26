function r=compute_probabilistic_risk_v22opt(params,nSamp,uLim)
%COMPUTE_PROBABILISTIC_RISK_V22OPT FEM-anchored scenario-mixture screening.
% Uniform +/-20% input distributions are engineering assumptions. Four heat
% flux shapes have explicit equal weights; no observational BMA is claimed.

validateattributes(nSamp,{'numeric'},{'scalar','integer','>=',30});
validateattributes(uLim,{'numeric'},{'scalar','finite','positive'});
if params.heat_flux_max<=0 || params.alpha==0
    error('TIV:Risk:Baseline','Positive heat flux and nonzero CTE are required for an anchored displacement surrogate.');
end

models={'Step','Ramp','Sine','Exponential'};
codes={'constant','linear','sinusoidal','exponential'};
nM=numel(models);
weights=ones(1,nM)/nM;
modal0=solve_structural_modes(params);
f10=modal0.frequencies(1);
omega0=2*pi*f10;
tau0=params.rho*params.c*(params.d/2)^2/params.k;
u_ref=nan(1,nM);
DAF_ref=nan(1,nM);
record_end=nan(1,nM);

for k=1:nM
    ps=params;
    ps.heat_flux_mode=codes{k};
    if k==1, ps.heat_flux_rise_time=0; end
    rise=max(ps.heat_flux_rise_time,0);
    needed=ps.heat_flux_start_time+rise+5/f10;
    ps.t_end=max(ps.t_end,needed);
    [~,u,~,~,~]=performThermalAnalysis_Enhanced(ps);
    tip=u(end-3,:)';
    nt=numel(tip);
    tv=(0:nt-1)'*ps.dt;
    pre=tv<ps.heat_flux_start_time;
    if any(pre), base=median(tip(pre)); else, base=tip(1); end
    u_ref(k)=max(abs(tip-base));
    record_end(k)=tv(end);
    tr=rise;
    DAF_ref(k)=local_daf(omega0*hypot(tau0,tr));
end
if any(~isfinite(u_ref)) || any(u_ref<=0)
    error('TIV:Risk:FEMAnchor','At least one nominal FEM anchor is invalid or zero.');
end

old_rng=rng;
cleanup=onCleanup(@()rng(old_rng)); %#ok<NASGU>
rng(42,'twister');
nVar=7; U=zeros(nSamp,nVar);
for j=1:nVar
    U(:,j)=(randperm(nSamp)'-rand(nSamp,1))/nSamp;
end
factor=0.8+0.4*U;
all_disp=cell(1,nM);
all_B=cell(1,nM);
valid_sample=false(nSamp,1);

for i=1:nSamp
    ps=params;
    ps.E=params.E*factor(i,1);
    ps.k=params.k*factor(i,2);
    ps.alpha=params.alpha*factor(i,3);
    ps.rho=params.rho*factor(i,4);
    ps.c=params.c*factor(i,5);
    q=params.heat_flux_max*factor(i,6);
    tr_factor=factor(i,7);
    try
        ms=solve_structural_modes(ps);
        omega=2*pi*ms.frequencies(1);
        tau=ps.rho*ps.c*(ps.d/2)^2/ps.k;
        for k=1:nM
            tr=params.heat_flux_rise_time*tr_factor;
            if k==1, tr=0; end
            B=omega*hypot(tau,tr);
            scale=(ps.alpha/params.alpha)*(q/params.heat_flux_max)* ...
                (params.k/ps.k)*(local_daf(B)/DAF_ref(k));
            all_disp{k}(i,1)=u_ref(k)*scale;
            all_B{k}(i,1)=B;
        end
        valid_sample(i)=true;
    catch
        for k=1:nM
            all_disp{k}(i,1)=NaN;
            all_B{k}(i,1)=NaN;
        end
    end
end

exceed=nan(1,nM); ci=nan(nM,2); nvalid=zeros(1,nM);
pooled=[];
for k=1:nM
    x=all_disp{k};
    x=x(isfinite(x));
    nvalid(k)=numel(x);
    if isempty(x), continue; end
    count=sum(x>uLim);
    exceed(k)=count/numel(x);
    ci(k,:)=local_wilson(count,numel(x),1.96);
    pooled=[pooled;x(:)]; %#ok<AGROW>
end
if isempty(pooled), error('TIV:Risk:NoSamples','No valid risk samples.'); end
pooled=sort(pooled);
VaR95=local_quantile(pooled,0.95);
tail=pooled(pooled>=VaR95);
CVaR95=mean(tail);
mixture_risk=sum(weights.*exceed);

r=struct();
r.models=models; r.weights=weights; r.n_samples=nSamp;
r.n_valid=nvalid; r.valid_fraction=mean(valid_sample);
r.u_limit=uLim; r.u_ref=u_ref; r.record_end=record_end;
r.displacements=all_disp; r.B_RSS=all_B; r.pooled=pooled;
r.exceedance=exceed; r.exceedance_CI95=ci;
r.mixture_risk=mixture_risk; r.VaR95=VaR95; r.CVaR95=CVaR95;
r.tail_sample_count=numel(tail);
r.surrogate_validated=false;
r.tail_convergence_checked=false;
r.input_assumption='Independent uniform +/-20% for E,k,alpha,rho,c,qmax,tau_r; stratified Latin hypercube.';
r.surrogate=['Nominal peak displacement is anchored by one transient FEM run per heat-flux shape; ', ...
    'samples scale by alpha*q/k and the Boley DAF ratio.'];
r.model_semantics='Equal-weight scenario mixture; NOT observational Bayesian model averaging.';
r.data_level='FEM_ANCHORED_SCREENING_SURROGATE_UNVALIDATED';
r.warning=['The tail estimate is based on an unvalidated algebraic surrogate. ', ...
    'Input distributions/correlations and surrogate error are not calibrated; ', ...
    'VaR/CVaR are screening outputs, not reliability-certification results.'];
end

function y=local_daf(B)
y=1+1/sqrt(1+B^2);
end

function ci=local_wilson(k,n,z)
p=k/n; d=1+z^2/n;
c=(p+z^2/(2*n))/d;
h=z/d*sqrt(p*(1-p)/n+z^2/(4*n^2));
ci=[max(0,c-h) min(1,c+h)];
end

function q=local_quantile(x,p)
n=numel(x);
pos=1+(n-1)*p;
lo=floor(pos); hi=ceil(pos);
if lo==hi, q=x(lo); else, q=x(lo)+(pos-lo)*(x(hi)-x(lo)); end
end
