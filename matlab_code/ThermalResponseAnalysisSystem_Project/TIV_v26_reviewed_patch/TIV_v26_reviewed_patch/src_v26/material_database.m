function m = material_database(name,T)
%MATERIAL_DATABASE Traceable compatibility material cards for GUI operation.
% No missing orthotropic or alloy data are replaced by plausible defaults.
if nargin < 2, T = 293; end
key = lower(strtrim(char(name)));
switch key
    case {'304ss','304 stainless steel'}
        m = card('304SS',199e9,7930,.29,15.8,502,15.9e-6,.80, ...
            'REFERENCE_CARD_RANGE_LIMITED',true);
        m.valid_T = [348 398];
    case {'ss','stainless steel','user'}
        m = card('SS baseline',193e9,7010,.29,16.6,502,16.9e-6,.80, ...
            'USER_BASELINE_CARD',true);
        m.valid_T = [200 500];
    case {'al-6061','al6061','al-6061-t6'}
        m = card('Al-6061-T6',69e9,2700,.33,155.7,896,23.7e-6,.20, ...
            'HANDBOOK_REFERENCE_CARD',true);
        m.valid_T = [200 500];
    case {'be-cu','becu','beryllium copper'}
        m = missing_card('Be-Cu generic', ...
            'MISSING_VERIFIED_ALLOY_AND_TEMPERATURE_DATA');
    case {'cfrp','carbon fiber'}
        m = missing_card('CFRP', ...
            'ANISOTROPIC_MATERIAL_REQUIRES_VERIFIED_PLY_CARD_AND_CLT');
    otherwise
        error('TIV:v26:Material','Unknown material: %s',name);
end
m.T = T;
m.extrapolated = all(isfinite(m.valid_T)) && ...
    (T < m.valid_T(1) || T > m.valid_T(2));
end

function m = card(n,E,rho,nu,k,c,a,e,src,verified)
m = struct('name',n,'E',E,'rho',rho,'nu',nu,'k',k,'c',c, ...
    'alpha',a,'epsilon',e,'source_status',src, ...
    'verified_for_isotropic_gui',logical(verified));
end

function m = missing_card(n,status)
m = struct('name',n,'E',NaN,'rho',NaN,'nu',NaN,'k',NaN,'c',NaN, ...
    'alpha',NaN,'epsilon',NaN,'source_status',status, ...
    'verified_for_isotropic_gui',false,'valid_T',[NaN NaN]);
end
