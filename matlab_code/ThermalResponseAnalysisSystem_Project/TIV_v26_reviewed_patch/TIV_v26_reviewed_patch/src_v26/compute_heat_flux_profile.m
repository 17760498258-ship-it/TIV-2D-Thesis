function [qTotal,info]=compute_heat_flux_profile(t,params)
%COMPUTE_HEAT_FLUX_PROFILE Traceable solar-boundary heat-flux history.
% The primary output is a boundary heat-flux history in W/m^2. Orbit preset
% incident values are never silently treated as absorbed structural loads.
validateattributes(t,{'numeric'},{'vector','real','finite','nonempty'});
t=double(t(:).');
if numel(t)>1 && any(diff(t)<=0),error('TIV:v26:HeatFluxTime','Time must be strictly increasing.');end
qmax=local_get(params,'heat_flux_max',1372);mode=lower(string(local_get(params,'heat_flux_mode','linear')));
tr=local_get(params,'heat_flux_rise_time',100);t0=local_get(params,'heat_flux_start_time',0);
cyclic=logical(local_get(params,'heat_flux_cyclic',false));period=local_get(params,'orbit_period',5400);
shadow=local_get(params,'shadow_ratio',0.35);
if mode=="step",mode="constant";elseif mode=="ramp",mode="linear";end
validateattributes(qmax,{'numeric'},{'scalar','nonnegative','finite'});validateattributes(tr,{'numeric'},{'scalar','nonnegative','finite'});
if cyclic
    validateattributes(period,{'numeric'},{'scalar','positive','finite'});
    validateattributes(shadow,{'numeric'},{'scalar','>=',0,'<=',1,'finite'});
end
vis=local_visibility(t,t0,tr,mode,cyclic,period,shadow);
qSolar=qmax*vis;
qIR=zeros(size(t));qAlb=zeros(size(t));multi=logical(local_get(params,'use_multi_radiation',false));
sourceStatus='SOLAR_BOUNDARY_INPUT_ONLY';
if multi
    [qIRref,qAlbref,sourceStatus]=local_secondary_fluxes(params);
    qIR=qIRref*ones(size(t));qAlb=qAlbref*vis;
end
qTotal=qSolar+qIR+qAlb;
info=struct();info.mode=char(mode);info.max_value=max(qTotal);info.rise_time=tr;
info.start_time=t0;info.is_cyclic=cyclic;info.history=qTotal;info.time=t;
info.visibility=vis;info.solar_only=qSolar;info.ir_component=qIR;info.albedo_component=qAlb;
info.total_flux=qTotal;info.use_multi_radiation=multi;info.source_status=sourceStatus;
info.mean_value=mean(qTotal);info.max_actual=max(qTotal);info.min_actual=min(qTotal);
info.std_value=std(qTotal);info.total_energy=trapz(t,qTotal);
if numel(t)>1
    info.rate_history=gradient(qTotal,t);info.max_rate=max(abs(info.rate_history));
else
    info.rate_history=0;info.max_rate=0;
end
E=[trapz(t,qSolar),trapz(t,qIR),trapz(t,qAlb)];den=max(sum(E),realmin);
info.solar_energy_fraction_pct=100*E(1)/den;info.ir_energy_fraction_pct=100*E(2)/den;
info.albedo_energy_fraction_pct=100*E(3)/den;
end

function vis=local_visibility(t,t0,tr,mode,cyclic,T,shadowRatio)
vis=zeros(size(t));
if ~cyclic
    x=(t-t0)/max(tr,realmin);
    if mode=="constant"||tr==0,vis=double(t>=t0);else,vis=local_shape(x,mode);end
    return;
end
phase=mod(t-t0,T);shadowT=shadowRatio*T;sunT=T-shadowT;
if mode=="constant"||tr==0
    vis=double(phase>=shadowT);return;
end
trEff=min([tr,shadowT,max(sunT,0)]);
if trEff<=0,vis=double(phase>=shadowT);return;end
vis(phase>=shadowT & phase<=T-trEff)=1;
idx=phase>=shadowT-trEff & phase<shadowT;
x=(phase(idx)-(shadowT-trEff))/trEff;vis(idx)=local_shape(x,mode);
idx=phase>T-trEff;
x=(phase(idx)-(T-trEff))/trEff;vis(idx)=local_shape(1-x,mode);
vis=max(min(vis,1),0);
end

function y=local_shape(x,mode)
y=zeros(size(x));inside=x>0 & x<1;y(x>=1)=1;
switch mode
    case "linear"
        y(inside)=x(inside);
    case "sinusoidal"
        y(inside)=sin(0.5*pi*x(inside));
    case "exponential"
        c=4;y(inside)=(1-exp(-c*x(inside)))/(1-exp(-c));
    otherwise
        error('TIV:v26:HeatFluxMode','Unsupported heat-flux mode: %s',mode);
end
end

function [qIR,qAlb,status]=local_secondary_fluxes(p)
if isfield(p,'earth_ir_boundary_flux')&&isfield(p,'albedo_boundary_flux')
    qIR=p.earth_ir_boundary_flux;qAlb=p.albedo_boundary_flux;status='USER_SUPPLIED_BOUNDARY_FLUXES';
elseif isfield(p,'earth_ir')&&isfield(p,'albedo_flux')&& ...
        isfinite(p.earth_ir)&&isfinite(p.albedo_flux)
    qIR=p.earth_ir;qAlb=p.albedo_flux;status='LEGACY_USER_BOUNDARY_FIELDS';
elseif isfield(p,'orbit_preset')&&~strcmpi(string(p.orbit_preset),'manual')
    required={'alpha_ir','alpha_albedo'};
    for k=1:numel(required)
        if ~isfield(p,required{k})||~isfinite(p.(required{k}))
            error('TIV:v26:MissingOpticalProperty', ...
                ['Orbit presets contain incident environment values. ', ...
                 'Provide alpha_ir and alpha_albedo before enabling multi-radiation.']);
        end
    end
    o=orbit_presets(p.orbit_preset);qIR=p.alpha_ir*o.earth_IR_incident;
    qAlb=p.alpha_albedo*o.albedo_incident;status='ORBIT_INCIDENT_TIMES_USER_ABSORPTIVITY';
else
    error('TIV:v26:MissingRadiationInput', ...
        'Multi-radiation requires explicit boundary fluxes or orbit incident values plus absorptivities.');
end
validateattributes(qIR,{'numeric'},{'scalar','nonnegative','finite'});
validateattributes(qAlb,{'numeric'},{'scalar','nonnegative','finite'});
end
function v=local_get(s,n,d),if isfield(s,n),v=s.(n);else,v=d;end,end
