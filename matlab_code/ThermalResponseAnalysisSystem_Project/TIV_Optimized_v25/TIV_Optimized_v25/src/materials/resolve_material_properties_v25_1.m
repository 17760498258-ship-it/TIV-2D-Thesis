function [params, report] = resolve_material_properties_v25_1(params)
%RESOLVE_MATERIAL_PROPERTIES_V25_1 Unified material property resolution.
%
% Single entry point for resolving material properties used by ALL modules.
% Ensures GUI display values match solver actual values.
%
% Input:
%   params - parameter struct with at minimum:
%       .material_name   - material identifier string
%       .use_temp_dependent - logical flag
%       .T0              - evaluation temperature (K)
%
% Output:
%   params - params struct augmented with resolved material fields
%   report - diagnostics struct

report = struct();
report.valid = true;
report.status = 'RESOLVED';
report.reason = '';
report.warnings = {};

% Default material identifier
if ~isfield(params, 'material_name')
    params.material_name = 'User';
end
if ~isfield(params, 'use_temp_dependent')
    params.use_temp_dependent = false;
end

mat_name = params.material_name;
use_temp = params.use_temp_dependent;
T_eval = params.T0;
if ~isfield(params, 'T0') || ~isfinite(params.T0)
    T_eval = 293.15;
    params.T0 = T_eval;
    report.warnings{end+1} = 'T0 not set, using 293.15 K.';
end

% Check for special materials that cannot use isotropic solver
if contains(lower(mat_name), 'cfrp') || contains(lower(mat_name), '碳纤维')
    report.valid = true;
    report.status = 'CFRP_REQUIRES_CLT_PATH';
    report.reason = sprintf('Material ''%s'' (CFRP) requires CLT/laminate path, not isotropic beam solver.', mat_name);
    report.warnings{end+1} = report.reason;
    % Do NOT silently convert CFRP to isotropic - let caller handle this
end

% Check for Be-Cu with incomplete data
if contains(lower(mat_name), 'be-cu') || contains(lower(mat_name), '铍青铜')
    report.valid = true;
    report.status = 'BeCu_INCOMPLETE_DATA';
    report.reason = 'Be-Cu lacks complete temperature-dependent property data. Results are SCREENING only.';
    report.warnings{end+1} = report.reason;
end

% Resolve from material database
try
    mt = material_database_v25(mat_name, T_eval);
    if ~use_temp
        % Use constant (temperature-independent) properties
        % material_database_v25 returns nominal values at T_eval
    end

    % Augment params with resolved material properties
    params.E_resolved       = mt.E;
    params.rho_resolved     = mt.rho;
    params.nu_resolved      = mt.nu;
    params.alpha_resolved   = mt.alpha;
    params.k_resolved       = mt.k;
    params.c_resolved       = mt.cp;
    params.emissivity_resolved = mt.epsilon;
    params.material_id      = mt.id;
    params.material_display_name = mt.display_name;
    params.material_model_type   = mt.model_type;
    params.T_eval_material  = T_eval;
    params.material_extrapolated = mt.extrapolated;
    params.material_source  = mt.source;
    params.material_data_quality = mt.data_quality;

    report.material = mt;

    if mt.extrapolated
        report.warnings{end+1} = sprintf('Material properties for ''%s'' at %.0f K are extrapolated.', mat_name, T_eval);
    end
catch ME
    % If database lookup fails but User material, keep existing params
    if strcmpi(mat_name, 'User') || contains(lower(mat_name), 'user')
        report.status = 'USER_DEFINED';
        report.reason = 'User-defined material — using GUI-entered values directly.';
        report.warnings{end+1} = 'User material not validated against database.';
    else
        report.valid = false;
        report.status = 'MATERIAL_RESOLUTION_FAILED';
        report.reason = sprintf('Failed to resolve material ''%s'': %s', mat_name, ME.message);
    end
end
end
