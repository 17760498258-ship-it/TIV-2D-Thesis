function result = inverse_heat_flux_tikhonov_v28(t,T_observed,params,options)
%INVERSE_HEAT_FLUX_TIKHONOV_V28 Regularized heat-flux reconstruction.
%   RESULT = ... solves the reduced inverse heat-conduction problem
%
%       min_q ||G q - (Tobs-T0)||_2^2 + lambda^2 ||D2 q||_2^2
%
%   using a piecewise-linear heat-flux basis. Lambda is selected by GCV.
%   The thermal sensitivity matrix G is built from a linearized radiative
%   average-temperature model. Supply options.q_reference only for a
%   synthetic recovery benchmark; it is never used by the inverse solve.
%
%   This kernel is suitable for method screening and data-quality studies.
%   Experimental validation still requires calibrated sensor dynamics,
%   optical properties, boundary conditions, and observation uncertainty.

if nargin<4, options=struct(); end
t=double(t(:)); T_observed=double(T_observed(:));
if numel(t)~=numel(T_observed) || numel(t)<16 || any(~isfinite(t)) || ...
        any(~isfinite(T_observed)) || any(diff(t)<=0)
    error('TIV:Inverse:Input', ...
        't and T_observed must be finite equal-length vectors (N>=16) on a strictly increasing grid.');
end

rho=local_positive(params,'rho');
c=local_positive(params,'c');
h=local_positive(params,'thick');
epsilon=local_unit(params,'epsilon');
absorptivity=local_option(options,'absorptivity', ...
    local_field(params,'solar_absorptivity',0.5));
validateattributes(absorptivity,{'numeric'},{'scalar','finite','>',0,'<=',1});
incidence=local_option(options,'incidence_factor',local_incidence_factor(params));
validateattributes(incidence,{'numeric'},{'scalar','finite','>',0,'<=',1});

max_obs=round(local_option(options,'max_observations',400));
n_obs=min(numel(t),max(40,max_obs));
t_obs=linspace(t(1),t(end),n_obs)';
T_obs=interp1(t,T_observed,t_obs,'pchip');
T_initial=local_option(options,'T_initial',median(T_obs(1:min(3,n_obs))));
T_ref=local_option(options,'T_reference',median(T_obs));
T_ref=max(T_ref,50);

sigma=5.670374419e-8;
capacity=rho*c*h;
decay=4*epsilon*sigma*T_ref^3/capacity;
input_gain=absorptivity*incidence/(pi*capacity);
dt=mean(diff(t_obs));
phi=exp(-decay*dt);
if decay>sqrt(eps)
    gamma=input_gain*(1-phi)/decay;
else
    gamma=input_gain*dt;
end

n_knots=round(local_option(options,'num_knots',min(80,max(20,ceil(n_obs/5)))));
n_knots=max(8,min(n_knots,n_obs-2));
knot_t=linspace(t_obs(1),t_obs(end),n_knots)';
B=interp1(knot_t,eye(n_knots),t_obs,'linear',0);
G=zeros(n_obs,n_knots);
for i=1:n_obs-1
    G(i+1,:)=phi*G(i,:)+gamma*0.5*(B(i,:)+B(i+1,:));
end
y=T_obs-T_initial;

D2=diff(eye(n_knots),2,1);
GtG=G'*G;
DtD=D2'*D2;
rhs=G'*y;
scale_G=max(norm(G,'fro'),realmin);
scale_D=max(norm(D2,'fro'),realmin);
lambda_grid=local_option(options,'lambda_grid', ...
    logspace(-7,1,41)*(scale_G/scale_D));
lambda_grid=double(lambda_grid(:));
if isempty(lambda_grid) || any(~isfinite(lambda_grid)) || any(lambda_grid<=0)
    error('TIV:Inverse:LambdaGrid','options.lambda_grid must contain finite positive values.');
end

gcv=nan(size(lambda_grid));
residual_norm=nan(size(lambda_grid));
roughness_norm=nan(size(lambda_grid));
solutions=cell(size(lambda_grid));
ridge=eps(max(1,norm(GtG,2)))*eye(n_knots);
for j=1:numel(lambda_grid)
    lam=lambda_grid(j);
    A=GtG+lam^2*DtD+ridge;
    qj=A\rhs;
    rj=G*qj-y;
    trace_hat=trace(A\GtG);
    denom=max((n_obs-trace_hat)^2,eps);
    gcv(j)=n_obs*(rj'*rj)/denom;
    residual_norm(j)=norm(rj);
    roughness_norm(j)=norm(D2*qj);
    solutions{j}=qj;
end
[~,idx]=min(gcv);
lambda=lambda_grid(idx);
q_knots=solutions{idx};

nonnegative=logical(local_option(options,'nonnegative',true));
nonnegative_solver='not requested';
if nonnegative
    augmented_A=[G;lambda*D2];
    augmented_b=[y;zeros(size(D2,1),1)];
    if exist('lsqnonneg','file')==2
        q_knots=lsqnonneg(augmented_A,augmented_b);
        nonnegative_solver='lsqnonneg';
    else
        q_knots=max(q_knots,0);
        nonnegative_solver='projection fallback';
    end
end

q_est=interp1(knot_t,q_knots,t,'linear','extrap');
T_fit_obs=T_initial+G*q_knots;
T_fit=interp1(t_obs,T_fit_obs,t,'pchip','extrap');
residual=T_obs-T_fit_obs;
rmse_T=sqrt(mean(residual.^2));
mae_T=mean(abs(residual));
ss_tot=sum((T_obs-mean(T_obs)).^2);
if ss_tot>realmin
    R2_T=1-sum(residual.^2)/ss_tot;
else
    R2_T=NaN;
end

s=svd(G,'econ');
positive_s=s(s>max(s)*eps(max(size(G))));
if isempty(positive_s)
    condition_number=Inf;
else
    condition_number=max(positive_s)/min(positive_s);
end
A_sel=GtG+lambda^2*DtD+ridge;
effective_dof=trace(A_sel\GtG);

q_reference=local_option(options,'q_reference',[]);
reference_metrics=struct('available',false,'NRMSE',NaN,'correlation',NaN, ...
    'peak_error_pct',NaN,'energy_error_pct',NaN);
if ~isempty(q_reference)
    q_reference=double(q_reference(:));
    if numel(q_reference)~=numel(t) || any(~isfinite(q_reference))
        error('TIV:Inverse:Reference','options.q_reference must match t and be finite.');
    end
    scale=max(max(abs(q_reference)),realmin);
    reference_metrics.available=true;
    reference_metrics.NRMSE=sqrt(mean((q_est-q_reference).^2))/scale;
    cc=corrcoef(q_est,q_reference);
    if numel(cc)>=4, reference_metrics.correlation=cc(1,2); end
    reference_metrics.peak_error_pct=100*(max(q_est)-max(q_reference))/scale;
    e_ref=trapz(t,q_reference);
    if abs(e_ref)>realmin
        reference_metrics.energy_error_pct=100*(trapz(t,q_est)-e_ref)/e_ref;
    end
end

measurement_sigma=local_option(options,'measurement_sigma',NaN);
if isfinite(measurement_sigma) && measurement_sigma>0
    normalized_residual_rms=rmse_T/measurement_sigma;
else
    normalized_residual_rms=NaN;
end

result=struct();
result.t=t;
result.T_observed=T_observed;
result.T_fitted=T_fit;
result.q_estimated=q_est;
result.knot_time=knot_t;
result.q_knots=q_knots;
result.lambda=lambda;
result.lambda_grid=lambda_grid;
result.gcv=gcv;
result.residual_norm=residual_norm;
result.roughness_norm=roughness_norm;
result.rmse_temperature_K=rmse_T;
result.mae_temperature_K=mae_T;
result.R2_temperature=R2_T;
result.normalized_residual_rms=normalized_residual_rms;
result.condition_number=condition_number;
result.effective_dof=effective_dof;
result.num_observations=n_obs;
result.num_knots=n_knots;
result.linearization_temperature_K=T_ref;
result.decay_rate_1_s=decay;
result.input_gain_K_m2_J=input_gain;
result.absorptivity=absorptivity;
result.incidence_factor=incidence;
result.regularization_order=2;
result.regularization_method='second-order Tikhonov; lambda by generalized cross-validation';
result.nonnegative=nonnegative;
result.nonnegative_solver=nonnegative_solver;
result.reference_metrics=reference_metrics;
result.inverse_performed=true;
result.method_validated=false;
result.data_level=local_option(options,'data_level','USER_OR_SYNTHETIC_TEMPERATURE_INPUT');
result.status='INVERSE_METHOD_SCREENING_NOT_EXPERIMENTALLY_VALIDATED';
result.limit_note=['The inverse uses a linearized cross-section-average thermal model. ', ...
    'Sensor lag, spatial gradients, uncertain optics, nonlinear boundary exchange, ', ...
    'and model discrepancy must be calibrated before physical inference.'];
end

function g=local_incidence_factor(params)
vs=local_field(params,'vsun',[1;0;0]);
vs=double(vs(:));
if numel(vs)~=3 || any(~isfinite(vs)) || norm(vs)<=eps
    error('TIV:Inverse:SunVector','params.vsun must be a finite nonzero 3-vector.');
end
cos_axis=abs(vs(1)/norm(vs));
g=max(1e-3,sqrt(max(0,1-min(1,cos_axis)^2)));
end

function v=local_positive(s,name)
v=local_field(s,name,NaN);
validateattributes(v,{'numeric'},{'scalar','finite','positive'},mfilename,name);
end

function v=local_unit(s,name)
v=local_field(s,name,NaN);
validateattributes(v,{'numeric'},{'scalar','finite','>=',0,'<=',1},mfilename,name);
end

function v=local_field(s,name,default)
if isstruct(s) && isfield(s,name) && ~isempty(s.(name))
    v=s.(name);
else
    v=default;
end
end

function v=local_option(s,name,default)
v=local_field(s,name,default);
end
