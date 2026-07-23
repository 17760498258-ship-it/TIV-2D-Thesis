function result = case_template()
% CASE_TEMPLATE — Template for literature validation cases
% Copy and fill in for each validation case.
% All parameters must trace to a specific literature source (page/table/equation).

result = struct();
result.case_id = 'CASE_XXX';
result.case_name = '';
result.literature_source = '';  % Author, year, journal, DOI
result.literature_page_table = '';  % Specific page, table, or equation number
result.description = '';

%% ── Parameters (ALL must be from the paper, not estimated) ─────────────
result.params = struct();
% Geometry
result.params.geometry.L = NaN;     % [m] — source: ___
result.params.geometry.D = NaN;     % [m] — source: ___
result.params.geometry.t = NaN;     % [m] — source: ___
% Material
result.params.material.E = NaN;     % [Pa] — source: ___
result.params.material.rho = NaN;   % [kg/m³] — source: ___
result.params.material.k = NaN;     % [W/(m·K)] — source: ___
result.params.material.c = NaN;     % [J/(kg·K)] — source: ___
result.params.material.alpha = NaN; % [1/K] — source: ___
result.params.material.epsilon = NaN; % [-] — source: ___
% Thermal
result.params.thermal.heat_flux = NaN;  % [W/m²] — source: ___
result.params.thermal.rise_time = NaN;  % [s] — source: ___
result.params.thermal.T0 = NaN;         % [K] — source: ___

%% ── Expected results (from paper) ──────────────────────────────────────
result.expected = struct();
result.expected.f1 = NaN;          % [Hz] — source: ___
result.expected.Boley = NaN;       % [-] — source: ___
result.expected.u_qs = NaN;        % [m] — source: ___
result.expected.RMS_dyn = NaN;     % [m] — source: ___
result.expected.DAF = NaN;         % [-] — source: ___
result.expected.gamma = NaN;       % [1/s] — source: ___
result.expected.tol = 0.05;        % relative tolerance

%% ── Computed results (filled after running) ────────────────────────────
result.computed = struct();
result.computed.f1 = NaN;
result.computed.Boley = NaN;
result.computed.u_qs = NaN;
result.computed.RMS_dyn = NaN;
result.computed.DAF = NaN;
result.computed.gamma = NaN;

%% ── Validation ─────────────────────────────────────────────────────────
result.validation = struct();
result.validation.errors = struct();  % field_name -> relative_error
result.validation.passed = [];
result.validation.failed = [];
result.validation.status = 'NOT_RUN';  % NOT_RUN | PASS | PARTIAL_PASS | FAIL | CANNOT_REPRODUCE_MISSING_PARAMETERS
result.validation.note = '';

%% ── Missing parameters (explicitly listed) ─────────────────────────────
result.missing_parameters = {};  % List of parameter names not found in paper
end
