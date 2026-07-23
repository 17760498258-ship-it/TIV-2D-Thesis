function mat = material_database_v25(material_id,T)
%MATERIAL_DATABASE_V25 Traceable bulk-material database for screening.
% No value marked MISSING/ESTIMATED is allowed into publication ranking.
if nargin<2, T=293; end
validateattributes(T,{'numeric'},{'scalar','real','finite','positive'});
id=lower(strtrim(material_id));
mat=localBlank(material_id,T);

switch id
    case {'wang2022_304ss','304ss','304'}
        mat.E=199e9; mat.rho=7930; mat.nu=0.247; mat.c=502;
        [mat.k,exk]=interpFlag([348 373 398],[15.8 16.2 16.8],T);
        [a,exa]=interpFlag([348 373 398],[15.9 16.2 16.4],T);
        mat.alpha=a*1e-6; mat.epsilon=0.13;
        mat.valid_T_range=[348 398]; mat.extrapolated=exk||exa;
        mat.valid_for_publication=~mat.extrapolated;
        mat.data_source='Wang et al. (2022), Acta Astronautica 192, Table 2';
        mat.validation_status=localStatus(mat.extrapolated,'LITERATURE_VERIFIED','EXTRAPOLATED_OUTSIDE_SOURCE_RANGE');
    case {'liyan2014_ss','liyan_ss'}
        % Isotropic stainless-steel comparison data. The temperature
        % dependence is not reconstructed beyond source support.
        mat.E=199e9; mat.rho=7930; mat.nu=0.247; mat.c=502;
        mat.k=16.2; mat.alpha=16.2e-6; mat.epsilon=0.13;
        mat.valid_T_range=[293 400]; mat.extrapolated=T<293||T>400;
        mat.valid_for_publication=~mat.extrapolated;
        mat.data_source='Li and Yan (2014), Applied Thermal Engineering 71:419-432; isotropic SS comparison';
        mat.validation_status=localStatus(mat.extrapolated,'LITERATURE_COMPARISON_DATA','EXTRAPOLATED_OUTSIDE_SOURCE_RANGE');
    case {'al6061_ref','al-6061','al6061'}
        mat.E=68.9e9; mat.rho=2700; mat.nu=0.33; mat.c=896;
        [mat.k,exk]=interpFlag([200 293 400 500],[120 155 170 180],T);
        [a,exa]=interpFlag([200 293 400 500],[18.0 23.6 25.0 26.5],T);
        mat.alpha=a*1e-6; mat.epsilon=0.09;
        mat.valid_T_range=[200 500]; mat.extrapolated=exk||exa;
        mat.valid_for_publication=false; % reference handbook data not tied to one uploaded paper
        mat.data_source='Al-6061-T6 reference curve; verify against selected handbook/datasheet before publication';
        mat.validation_status='PARTIALLY_VERIFIED_REFERENCE';
    case {'generic_cfrp_estimate','cfrp'}
        mat.E=230e9; mat.rho=1600; mat.nu=0.30; mat.c=800;
        mat.k=10; mat.alpha=-1e-6; mat.epsilon=0.80;
        mat.valid_T_range=[100 450]; mat.extrapolated=T<100||T>450;
        mat.valid_for_publication=false; mat.is_isotropic=false;
        mat.data_source='Generic M60J axial estimate; use composite_material_database_v25 for CLT';
        mat.validation_status='ESTIMATED_DIRECTIONAL_DATA_NOT_FOR_BULK_RANKING';
    case {'becu_unverified','be-cu','becu'}
        % The legacy E=19.3 GPa may be a decimal-exponent transcription
        % error. Return NaN rather than propagating an unverified value.
        mat.E=NaN; mat.rho=7010; mat.nu=0.30; mat.c=500;
        mat.k=NaN; mat.alpha=NaN; mat.epsilon=0.13;
        mat.valid_T_range=[NaN NaN]; mat.extrapolated=false;
        mat.valid_for_publication=false;
        mat.data_source='Yuan and Xiang table requires manual verification of exponent and full properties';
        mat.validation_status='MISSING_OR_UNVERIFIED_DATA';
    otherwise
        error('TIV:Material:UnknownID','Unknown material ID: %s',material_id);
end

if all(isfinite([mat.k mat.rho mat.c])) && mat.k>0 && mat.rho>0 && mat.c>0
    mat.thermal_diffusivity=mat.k/(mat.rho*mat.c);
else
    mat.thermal_diffusivity=NaN;
end
mat.is_valid=isfinite(mat.E)&&isfinite(mat.rho)&&isfinite(mat.k)&&isfinite(mat.c)&&isfinite(mat.alpha);
end

function m=localBlank(id,T)
m=struct('material_id',id,'T_query',T,'E',NaN,'rho',NaN,'nu',NaN,'k',NaN,'c',NaN,...
    'alpha',NaN,'epsilon',NaN,'thermal_diffusivity',NaN,'valid_T_range',[NaN NaN],...
    'valid_for_publication',false,'is_isotropic',true,'data_source','','validation_status','UNSET',...
    'extrapolated',false,'is_valid',false);
end
function [v,ex]=interpFlag(x,y,T)
ex=T<x(1)||T>x(end); Tc=min(max(T,x(1)),x(end)); v=interp1(x,y,Tc,'linear');
end
function s=localStatus(ex,ok,bad); if ex, s=bad; else, s=ok; end; end
