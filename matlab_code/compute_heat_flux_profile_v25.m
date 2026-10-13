function [q_total,info]=compute_heat_flux_profile_v25(t,params)
%COMPUTE_HEAT_FLUX_PROFILE_V25 Traceable external heat-flux history.
%
% Two semantics are supported:
%  1) applied_boundary_flux: values are already the heat flux applied to the
%     thermal boundary (e.g. Jiang 2025 replay); no optical coefficient is
%     applied again.
%  2) incident_irradiance: solar/albedo values are converted using
%     alpha_solar/alpha_albedo and Earth IR using epsilon_IR.
%
% Temperature-dependent emitted radiation is intentionally not subtracted
% here; it belongs in the thermal boundary operator where surface T is known.

t=double(t(:)');
if isempty(t)||any(~isfinite(t))||any(diff(t)<0), error('TIV:HeatFlux:BadTime','t must be finite and nondecreasing.'); end
mode='constant'; if isfield(params,'heat_flux_mode'), mode=lower(params.heat_flux_mode); end
qmax=1372; if isfield(params,'heat_flux_max'), qmax=params.heat_flux_max; end
tr=100; if isfield(params,'heat_flux_rise_time'), tr=max(0,params.heat_flux_rise_time); end
t0=0; if isfield(params,'heat_flux_start_time'), t0=params.heat_flux_start_time; end
cyclic=false; if isfield(params,'heat_flux_cyclic'), cyclic=params.heat_flux_cyclic; end
period=5400; if isfield(params,'orbit_period'), period=params.orbit_period; end
shadow=0.35; if isfield(params,'shadow_ratio'), shadow=params.shadow_ratio; end
useMulti=false; if isfield(params,'use_multi_radiation'), useMulti=params.use_multi_radiation; end

semantics='applied_boundary_flux';
if isfield(params,'flux_semantics'), semantics=lower(params.flux_semantics); end
qIR=0; qAlb=0;
if isfield(params,'earth_ir'), qIR=params.earth_ir; end
if isfield(params,'albedo_flux'), qAlb=params.albedo_flux; end
source='manual'; opticsAlready=strcmp(semantics,'applied_boundary_flux');
if isfield(params,'orbit_preset') && ~strcmpi(params.orbit_preset,'manual')
    orb=orbit_presets_v25(params.orbit_preset);
    period=orb.period_s; shadow=orb.shadow_ratio; tr=orb.penumbra_s;
    if isfinite(orb.solar_boundary), qmax=orb.solar_boundary; end
    if isfinite(orb.earth_IR_boundary), qIR=orb.earth_IR_boundary; end
    if isfinite(orb.albedo_boundary), qAlb=orb.albedo_boundary; end
    semantics=orb.flux_semantics; opticsAlready=orb.optics_already_applied;
    source=orb.data_source; useMulti=true; cyclic=true;
end

if any(strcmp(mode,{'step','constant'})), tr=0; end
illum=localIllumination(t,mode,t0,tr,cyclic,period,shadow);
qSolarBase=qmax.*illum;
qAlbBase=qAlb.*illum; % albedo vanishes with illumination in this screening model
qIRBase=qIR.*ones(size(t));

alphaS=0.5; if isfield(params,'alpha_solar'), alphaS=params.alpha_solar; elseif isfield(params,'absorptivity'), alphaS=params.absorptivity; end
alphaA=alphaS; if isfield(params,'alpha_albedo'), alphaA=params.alpha_albedo; end
epsIR=0.13; if isfield(params,'epsilon_IR'), epsIR=params.epsilon_IR; elseif isfield(params,'epsilon'), epsIR=params.epsilon; end
if any(~isfinite([qmax,tr,t0,qIR,qAlb,alphaS,alphaA,epsIR]))
    error('TIV:HeatFlux:NonFiniteInput','Heat-flux and optical inputs must be finite.');
end
if any([alphaS,alphaA,epsIR] < 0 | [alphaS,alphaA,epsIR] > 1)
    error('TIV:HeatFlux:OpticsRange','Absorptivity and emissivity must lie in [0,1].');
end
if opticsAlready || strcmp(semantics,'applied_surface_boundary_flux') || strcmp(semantics,'applied_boundary_flux')
    qSolar=qSolarBase; qAlbAbs=qAlbBase; qIRAbs=qIRBase;
    opticsMode='already_applied_no_reabsorption';
else
    qSolar=alphaS*qSolarBase; qAlbAbs=alphaA*qAlbBase; qIRAbs=epsIR*qIRBase;
    opticsMode='incident_to_absorbed';
end
if ~useMulti
    qAlbBase(:)=0; qIRBase(:)=0;
    qAlbAbs(:)=0; qIRAbs(:)=0;
end
q_total=qSolar+qIRAbs+qAlbAbs;

info=struct();
info.version='v25'; info.mode=mode; info.source=source;
info.flux_semantics=semantics; info.optics_mode=opticsMode;
info.time=t; info.illumination_fraction=illum;
info.solar_component=qSolar; info.earth_ir_component=qIRAbs; info.albedo_component=qAlbAbs;
info.total_flux=q_total; info.history=q_total;
info.solar_only=qSolar; info.ir_component=qIRAbs;
info.earth_ir=qIR; info.albedo_flux=qAlb;
info.rise_time=tr; info.start_time=t0; info.is_cyclic=cyclic;
info.orbit_period=period; info.shadow_ratio=shadow;
info.mean_value=mean(q_total); info.max_actual=max(q_total); info.min_actual=min(q_total);
info.max_value=info.max_actual; info.min_value=info.min_actual;
info.rms_value=sqrt(mean(q_total.^2));
info.model_name=mode; info.units='W/m^2';
info.absorbed=q_total;
if strcmp(opticsMode,'incident_to_absorbed')
    info.incident=qSolarBase+qIRBase+qAlbBase;
    incidentSolar=qSolarBase; incidentIR=qIRBase; incidentAlbedo=qAlbBase;
    validationStatus='verified_structure: incident and absorbed histories are both available';
else
    % An already-applied boundary history cannot be inverted to unique
    % incident irradiance without source-specific optical coefficients.
    info.incident=nan(size(q_total));
    incidentSolar=nan(size(qSolar)); incidentIR=nan(size(qIRAbs));
    incidentAlbedo=nan(size(qAlbAbs));
    validationStatus=['无法验证 incident：输入已定义为施加/吸收边界热流；' ...
        '缺少逐辐射源光学参数。'];
end
info.source_breakdown=struct( ...
    'solar',struct('incident',incidentSolar,'absorbed',qSolar,'units','W/m^2'), ...
    'earth_ir',struct('incident',incidentIR,'absorbed',qIRAbs,'units','W/m^2'), ...
    'albedo',struct('incident',incidentAlbedo,'absorbed',qAlbAbs,'units','W/m^2'));
info.validation_status=validationStatus;
info.total_energy=trapz(t,q_total); info.emitted_radiation_included=false;
info.net_flux_available=false;
info.note='q_total is absorbed/applied external input; emitted radiation is solved in the temperature-dependent boundary operator.';
if numel(t)>1
    info.rate_history=gradient(q_total,t); info.max_rate=max(abs(info.rate_history));
else
    info.rate_history=0; info.max_rate=0;
end
end

function f=localIllumination(t,mode,t0,tr,cyclic,period,shadow)
f=zeros(size(t));
if cyclic
    if period<=0, error('TIV:HeatFlux:BadPeriod','orbit_period must be positive.'); end
    ph=mod(t-t0,period); tsh=period*shadow;
    if tr<=0
        f=double(ph>=tsh);
    else
        % cycle starts in full umbra. orb.umbra_s excludes penumbra.
        % [0,tsh): full umbra; [tsh,tsh+tr): exit penumbra;
        % [tsh+tr,period-tr): sunlight; [period-tr,period): entry penumbra.
        a=tsh; b=min(tsh+tr,period-tr); c=max(period-tr,b);
        i1=ph<a; i2=ph>=a & ph<b; i3=ph>=b & ph<c; i4=ph>=c;
        f(i1)=0; f(i2)=(ph(i2)-a)/max(b-a,eps); f(i3)=1; f(i4)=(period-ph(i4))/max(tr,eps);
    end
    return;
end
x=(t-t0)/max(tr,eps);
switch mode
    case {'constant','step'}
        f=double(t>=t0);
    case {'linear','ramp'}
        f=min(max(x,0),1);
    case {'sinusoidal','quarter_sine'}
        f(t>=t0 & t<t0+tr)=sin(pi/2*x(t>=t0 & t<t0+tr)); f(t>=t0+tr)=1;
    case {'half_cosine','raised_cosine','smooth_sine','smooth_trigonometric'}
        f(t>=t0 & t<t0+tr)=0.5*(1-cos(pi*x(t>=t0 & t<t0+tr))); f(t>=t0+tr)=1;
    case 'exponential'
        id=t>=t0 & t<t0+tr; f(id)=(1-exp(-4*x(id)))/(1-exp(-4)); f(t>=t0+tr)=1;
    case 'exponential_continuous'
        tau=max(tr,eps)/log(9);
        id=t>=t0; f(id)=1-exp(-(t(id)-t0)/tau);
    case 'exponential_truncated_legacy'
        id=t>=t0 & t<t0+tr; f(id)=1-exp(-4*x(id)); f(t>=t0+tr)=1;
    otherwise
        error('TIV:HeatFlux:UnknownMode','Unknown heat-flux mode: %s',mode);
end
end
