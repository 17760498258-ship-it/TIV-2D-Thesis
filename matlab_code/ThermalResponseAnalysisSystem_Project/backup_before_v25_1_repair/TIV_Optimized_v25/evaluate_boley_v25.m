function boley = evaluate_boley_v25(params, modal, thermalResult, options)
%EVALUATE_BOLEY_V25 Literature-aware Boley and DAF evaluation.
%
% Convention used by Wang et al. (2022): B = omega_1 * tau_T and
% DAF = 1 + 1/sqrt(1+B^2). The effective TCT in Wang et al. is extracted
% from the calculated temperature-difference history. The RSS relation
% sqrt(tau_T^2+tau_r^2) is retained only as a code-defined engineering
% screening approximation and is never labelled as a Wang reproduction.

if nargin < 3 || isempty(thermalResult), thermalResult = struct(); end
if nargin < 4, options = struct(); end
if nargin < 2 || isempty(modal), modal = solve_structural_modes(params); end

required = {'rho','c','k','d','thick','T0','heat_flux_max'};
for i=1:numel(required)
    if ~isfield(params,required{i})
        error('TIV:Boley:MissingParameter','Missing parameter: %s',required{i});
    end
end

rho=params.rho; cp=params.c; k=params.k; D=params.d; thick=params.thick;
epsIR=0.13; if isfield(params,'epsilon'), epsIR=params.epsilon; end
alphaSolar=0.5; if isfield(params,'alpha_solar'), alphaSolar=params.alpha_solar; end
T0=params.T0; qsun=params.heat_flux_max;
if any(~isfinite([rho cp k D thick epsIR T0 qsun])) || any([rho cp k D thick] <= 0)
    error('TIV:Boley:BadParameter','Thermal/material parameters must be finite and positive.');
end

f1=modal.frequencies(1); omega1=modal.omega(1); R=D/2;
sigma=5.670374419e-8;

% Classical conductive TCT used by the existing thin-tube model.
tau_cond = rho*cp*R^2/k;

% Radiation-linearized parallel time is an engineering correction, not the
% classical Boley TCT. It is retained as a separate diagnostic quantity.
sinTheta=0.866025403784;
if isfield(params,'vsun') && numel(params.vsun)==3 && norm(params.vsun)>0
    ex=[1;0;0]; vv=params.vsun(:)/norm(params.vsun);
    sinTheta=max(sqrt(max(0,1-(ex'*vv)^2)),0.01);
end
Tspace=2.7; if isfield(params,'T_space'), Tspace=params.T_space; end
Tss=(alphaSolar*qsun*sinTheta/(pi*max(epsIR,eps)*sigma)+max(Tspace,2.7)^4)^0.25;
rad_rate=4*sigma*epsIR*Tss^3/(rho*cp*thick);
tau_cond_rad = 1/(1/tau_cond + rad_rate);

thermal_time_model='conduction';
if isfield(options,'thermal_time_model'), thermal_time_model=lower(options.thermal_time_model); end
if isfield(params,'boley_thermal_time_model'), thermal_time_model=lower(params.boley_thermal_time_model); end
switch thermal_time_model
    case 'conduction'
        tau_base=tau_cond;
        base_source='classical conductive TCT';
    case {'conduction_radiation','parallel'}
        tau_base=tau_cond_rad;
        base_source='engineering conduction-radiation parallel TCT';
    case 'experimental'
        if isfield(options,'tau_exp') && options.tau_exp>0
            tau_base=options.tau_exp;
        elseif isfield(params,'tau_exp') && params.tau_exp>0
            tau_base=params.tau_exp;
        else
            error('TIV:Boley:MissingTauExp','Experimental TCT requested but tau_exp is missing.');
        end
        base_source='experimentally calibrated TCT';
    otherwise
        error('TIV:Boley:BadThermalTimeModel','Unknown thermal_time_model: %s',thermal_time_model);
end

% A true step has zero prescribed rise time.
tau_r=0;
if isfield(params,'heat_flux_rise_time'), tau_r=max(0,double(params.heat_flux_rise_time)); end
if isfield(params,'heat_flux_mode') && any(strcmpi(params.heat_flux_mode,{'step','constant'}))
    tau_r=0;
end

tau_eff_rss=hypot(tau_base,tau_r);
B_classical=omega1*tau_base;
B_rss=omega1*tau_eff_rss;
DAF_classical=1+1/sqrt(1+B_classical^2);
DAF_rss=1+1/sqrt(1+B_rss^2);

% FEM temperature-difference estimate: use the magnitude of the first
% circumferential Fourier coefficients at the tip, not a root-tip average.
[tau_fem,td_info]=localExtractTCT(thermalResult,params);
B_fem=omega1*tau_fem;
DAF_fem_theory=1+1/sqrt(1+B_fem^2);

% Actual displacement ratio when total and quasi-static histories exist.
DAF_actual=NaN;
if isfield(thermalResult,'u_total_tip') && isfield(thermalResult,'u_qs_tip')
    ut=thermalResult.u_total_tip(:); uq=thermalResult.u_qs_tip(:);
    if numel(ut)==numel(uq) && ~isempty(ut)
        u0=ut(1); q0=uq(1);
        den=max(abs(uq-q0));
        if den>1e-12, DAF_actual=max(abs(ut-u0))/den; end
    end
end

B_for_class=B_rss;
if isfinite(B_fem), B_for_class=B_fem; end
if B_for_class<1, response='strong-dynamic';
elseif B_for_class<10, response='transitional';
else, response='quasi-static'; end

boley=struct();
boley.version='v25';
boley.definition='B = omega1 * tau_T (Wang 2022 convention)';
boley.source_primary='Boley (1956, 1972); Wang et al. (2022), Acta Astronautica 192:341-350';
boley.f1=f1; boley.omega1=omega1;
boley.tau_th_cond=tau_cond;
boley.tau_th_rad=rad_rate;
boley.tau_th_cond_rad=tau_cond_rad;
boley.tau_th_classical=tau_base; % compatibility name; source is explicit below
boley.tau_th_calibrated=tau_base;
boley.thermal_time_model=thermal_time_model;
boley.thermal_time_source=base_source;
boley.tau_r=tau_r;
boley.tau_eff_analytical=tau_eff_rss;
boley.tau_eff_rss=tau_eff_rss;
boley.tau_eff_fem=tau_fem;
boley.fem_tct_info=td_info;
boley.B_classical=B_classical;
boley.B_effective_analytical=B_rss;
boley.B_screening_RSS=B_rss;
boley.B_effective_fem=B_fem;
boley.DAF_theory_classical=DAF_classical;
boley.DAF_theory_analytical=DAF_rss;
boley.DAF_screening_RSS=DAF_rss;
boley.DAF_theory_femTCT=DAF_fem_theory;
boley.DAF_fem_extracted=DAF_actual;
boley.T_ss=Tss;
boley.response_type=response;
boley.is_calibrated=strcmp(thermal_time_model,'experimental');
boley.calib_factor=tau_base/tau_cond;
boley.material_name='User'; if isfield(params,'material_name'), boley.material_name=params.material_name; end
boley.use_temp_dep=isfield(params,'use_temp_dependent') && params.use_temp_dependent;
boley.T_eval=T0;
boley.analysis_level='RSS_SCREENING_UNLESS_FEM_TD_AVAILABLE';
boley.validity=['RSS is a code-defined screening approximation. The Wang et al. effective TCT ',...
    'must be extracted from a temperature-difference history. B=1 and B=10 are engineering ',...
    'regime indicators, not flutter boundaries.'];
end

function [tau,info]=localExtractTCT(tr,params)
tau=NaN; info=struct('method','not_available','valid',false,'TD',[],'t',[]);
if ~isstruct(tr), return; end
if isfield(tr,'T_cs'), Tcs=tr.T_cs; else, return; end
if isfield(tr,'t'), tt=tr.t(:); else
    if ~isfield(params,'dt'), return; end
    tt=(0:size(Tcs,1)-1)'*params.dt;
end
if size(Tcs,1)~=numel(tt) && size(Tcs,2)==numel(tt), Tcs=Tcs.'; end
if size(Tcs,1)~=numel(tt) || mod(size(Tcs,2),4)~=0, return; end
nnode=size(Tcs,2)/4; id=4*(nnode-1)+(1:2);
TD=hypot(Tcs(:,id(1)),Tcs(:,id(2)));
t0=0; if isfield(params,'heat_flux_start_time'), t0=params.heat_flux_start_time; end
idx=tt>=t0;
if nnz(idx)<5, return; end
trise=tt(idx)-t0; y=TD(idx)-median(TD(tt<t0),'omitnan');
y=abs(y); ycum=cummax(y);
yinf=median(ycum(max(1,round(0.9*numel(ycum))):end),'omitnan');
if ~(isfinite(yinf) && yinf>1e-10), return; end
j=find(ycum>=0.6321205588*yinf,1,'first');
if isempty(j), return; end
tau=max(trise(j),0);
info.method='tip_first_Fourier_gradient_63.2pct';
info.valid=true; info.TD=TD; info.t=tt; info.TD_asymptote=yinf;
end
