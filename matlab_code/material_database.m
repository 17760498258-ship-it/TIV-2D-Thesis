function mat = material_database(material_id, T_query)
%MATERIAL_DATABASE Backward-compatible, source-aware material adapter.
%
% This adapter maps legacy GUI names to material_database_v24 identifiers.
% It never substitutes the historically mislabeled stainless-steel values
% for Be-Cu. Missing or estimate-only properties remain explicitly marked.
%
% Units: E,G [Pa], rho [kg/m^3], k [W/(m K)], c [J/(kg K)],
% alpha [1/K], epsilon and absorptivity [-], T_query [K].

if nargin < 1 || isempty(material_id)
    error('TIV:Material:MissingId', 'A material identifier is required.');
end
if nargin < 2 || isempty(T_query)
    T_query = 293;
end
if ~isscalar(T_query) || ~isfinite(T_query) || T_query <= 0
    error('TIV:Material:BadTemperature', 'T_query must be a finite positive temperature in K.');
end

legacyId = char(string(material_id));
key = lower(regexprep(strtrim(legacyId), '[^a-zA-Z0-9]', ''));
switch key
    case {'304ss','ss304','wang2022304ss'}
        sourceId = 'wang2022_304ss';
    case {'liyan2014ss','stainlesssteel','ss'}
        sourceId = 'liyan2014_ss';
    case {'becu','berylliumcopper','becuunverified'}
        sourceId = 'becu_unverified';
    case {'al6061','al6061t6','aluminum6061','al6061ref'}
        sourceId = 'al6061_ref';
    case {'cfrp','genericcfrp','genericcfrpestimate'}
        sourceId = 'generic_cfrp_estimate';
    case {'liyan2014graphiteepoxy','graphiteepoxy'}
        sourceId = 'liyan2014_graphite_epoxy';
    case {'user','custom'}
        error('TIV:Material:UserInputRequired', ...
            'User-defined material must come from the GUI input fields; it has no database record.');
    otherwise
        % Permit direct use of an audited v24 identifier.
        sourceId = lower(strtrim(legacyId));
end

mat = material_database_v24(sourceId, T_query);
mat.legacy_id = legacyId;
mat.name = legacyId;
mat.source_id = sourceId;

if ~isfield(mat, 'E') && isfield(mat, 'E1')
    mat.E = mat.E1;
end
if ~isfield(mat, 'nu') && isfield(mat, 'nu12')
    mat.nu = mat.nu12;
end
if ~isfield(mat, 'k') && isfield(mat, 'k1')
    mat.k = mat.k1;
end
if ~isfield(mat, 'alpha') && isfield(mat, 'alpha1')
    mat.alpha = mat.alpha1;
end
if isfield(mat, 'epsilon_bulk')
    mat.epsilon = mat.epsilon_bulk;
elseif ~isfield(mat, 'epsilon')
    mat.epsilon = NaN;
end
if ~isfield(mat, 'absorptivity')
    mat.absorptivity = NaN;
end
if isfield(mat, 'E') && isfield(mat, 'nu') && mat.is_isotropic && ...
        all(isfinite([mat.E, mat.nu])) && mat.nu > -1
    mat.G = mat.E/(2*(1+mat.nu));
else
    mat.G = NaN;
end

required = {'E','rho','nu','k','c','alpha','epsilon'};
missing = required(~cellfun(@(f)isfield(mat,f) && isscalar(mat.(f)) && ...
    isfinite(mat.(f)), required));
mat.missing_required_fields = missing;
mat.is_complete = isempty(missing);
if ~mat.is_complete
    mat.valid_for_publication = false;
    mat.validation_status = sprintf('无法验证：缺少参数 %s', strjoin(missing, ', '));
end
if strcmp(sourceId, 'al6061_ref')
    mat.valid_for_publication = false;
    mat.validation_status = ['Reference-only: local full-text source has not yet ' ...
        'been verified; do not use as a paper validation case.'];
end
end
