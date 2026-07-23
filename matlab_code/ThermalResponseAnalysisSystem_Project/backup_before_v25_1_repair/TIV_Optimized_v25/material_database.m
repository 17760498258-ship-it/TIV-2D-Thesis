function mat = material_database(material_name,T)
% Compatibility wrapper. New code should call material_database_v25 IDs.
if nargin<2, T=293; end
switch lower(material_name)
    case {'304ss','304','304不锈钢'}, id='wang2022_304ss';
    case {'al-6061','al6061','铝合金6061'}, id='al6061_ref';
    case {'cfrp','m60j','碳纤维'}, id='generic_cfrp_estimate';
    case {'be-cu','becu','铍青铜'}, id='becu_unverified';
    case {'user','用户自定义'}
        error('TIV:Material:UserOverride','User material must come from GUI parameters; database must not overwrite user inputs.');
    otherwise, error('TIV:Material:UnknownName','Unknown material name: %s',material_name);
end
mat=material_database_v25(id,T);
end
