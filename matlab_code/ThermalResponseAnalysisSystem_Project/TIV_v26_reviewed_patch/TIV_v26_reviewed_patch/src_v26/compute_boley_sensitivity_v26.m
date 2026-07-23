function result = compute_boley_sensitivity_v26(params, delta, options)
%COMPUTE_BOLEY_SENSITIVITY_V26 Logarithmic OAT sensitivity decomposition.
if nargin<2 || isempty(delta), delta=0.30; end
if nargin<3, options=struct(); end
if ~isfield(options,'deltas'), options.deltas=unique([0.05 0.10 0.20 delta]); end
params=local_complete(params);
keys={'d','heat_flux_rise_time','l','E','thick','Jtip','Mtip','k','c','rho','alpha','mu','epsilon','heat_flux_max'};
names={'Diameter D','Rise time tau_r','Length L','Young E','Wall t','Tip inertia J_t', ...
    'Tip mass M_t','Conductivity k','Specific heat c','Density rho','CTE alpha', ...
    'Damping mu','Emissivity eps','Heat flux q_max'};
symbols={'D','tau_r','L','E','t','J_t','M_t','k','c','rho','alpha','mu','eps','q_max'};
base=local_eval(params); n=numel(keys);
Blow=nan(1,n); Bhigh=nan(1,n); S=nan(1,n); Somega=nan(1,n); Stau=nan(1,n);
closure=nan(1,n); span=nan(1,n); status=repmat({''},1,n);
for i=1:n
    x0=params.(keys{i});
    if x0==0, status{i}='ZERO_BASE_NOT_PERTURBED'; continue; end
    pL=params; pH=params; pL.(keys{i})=local_bound(keys{i},x0*(1-delta));
    pH.(keys{i})=local_bound(keys{i},x0*(1+delta));
    try
        a=local_eval(pL); b=local_eval(pH);
        Blow(i)=a.B; Bhigh(i)=b.B;
        den=log(pH.(keys{i})/pL.(keys{i}));
        S(i)=log(b.B/a.B)/den;
        Somega(i)=log(b.omega/a.omega)/den;
        Stau(i)=log(b.tau/a.tau)/den;
        closure(i)=S(i)-Somega(i)-Stau(i);
        span(i)=100*(max(Blow(i),Bhigh(i))-min(Blow(i),Bhigh(i)))/base.B;
        status{i}='OK';
    catch ME
        status{i}=['FAILED: ' ME.message];
    end
end
[~,ranking]=sort(abs(S),'descend','MissingPlacement','last');
% Delta convergence of the logarithmic sensitivity.
D=options.deltas(:).'; Sdelta=nan(n,numel(D));
for j=1:numel(D)
    dj=D(j);
    for i=1:n
        x0=params.(keys{i}); if x0==0, continue; end
        try
            pL=params;pH=params;pL.(keys{i})=local_bound(keys{i},x0*(1-dj));
            pH.(keys{i})=local_bound(keys{i},x0*(1+dj));
            a=local_eval(pL);b=local_eval(pH);
            Sdelta(i,j)=log(b.B/a.B)/log(pH.(keys{i})/pL.(keys{i}));
        catch, end
    end
end
result.pnames=names; result.symbols=symbols; result.keys=keys; result.B_base=base.B;
result.B_low=Blow; result.B_high=Bhigh; result.S_central=S; result.S_omega=Somega;
result.S_tau=Stau; result.closure=closure; result.span_pct=span; result.ranking=ranking;
result.delta=delta; result.delta_grid=D; result.S_delta=Sdelta; result.status=status;
result.table=table((1:n).',names(:),symbols(:),Blow(:),repmat(base.B,n,1),Bhigh(:), ...
    span(:),S(:),Somega(:),Stau(:),closure(:),status(:),'VariableNames', ...
    {'RankInput','Parameter','Symbol','B_low','B_base','B_high','Span_pct', ...
    'S_B','S_omega','S_tau','ClosureError','Status'});
result.summary_cn={
    '===== Boley 参数灵敏度（v26） =====';
    sprintf('基准 B=%.6g；主图扰动幅度 ±%.0f%%。',base.B,100*delta);
    '采用对数中心灵敏度 S=d ln(B)/d ln(p)，并验证 S_B=S_omega+S_tau。';
    '同时计算 ±5%、±10%、±20%、±30% 以识别非线性和排序不稳健。';
    'alpha、阻尼、发射率和热流若不进入当前时间尺度公式，零灵敏度表示“当前筛查模型不含该机制”，不是物理上永远无影响。'};
end

function p=local_complete(p)
def=struct('Mtip',0,'Jtip',0,'heat_flux_rise_time',0,'alpha',0,'mu',0,'epsilon',0,'heat_flux_max',0);
f=fieldnames(def); for i=1:numel(f), if ~isfield(p,f{i}), p.(f{i})=def.(f{i}); end, end
end
function o=local_eval(p)
m=tiv_call_modal_v26(p); b=tiv_call_boley_v26(p,m); o.omega=2*pi*m.frequencies(1);
o.tau=b.tau_eff_analytical; o.B=o.omega*o.tau;
if ~(isfinite(o.B)&&o.B>0), error('Invalid B'); end
end
function x=local_bound(key,x)
pos={'d','l','E','thick','Jtip','Mtip','k','c','rho','heat_flux_rise_time','heat_flux_max'};
if any(strcmp(key,pos)), x=max(x,eps); end
if strcmp(key,'epsilon'), x=min(max(x,0),1); end
if strcmp(key,'mu'), x=max(x,0); end
end
