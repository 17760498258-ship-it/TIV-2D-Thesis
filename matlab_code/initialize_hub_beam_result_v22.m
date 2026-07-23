function hb = initialize_hub_beam_result_v22()
% initialize_hub_beam_result_v22 — Always returns complete Hub-Beam fields (v22)
% Never returns empty or partial struct. All consumers can safely access fields.

hb = struct();
hb.has_coupling = false;
hb.has_hub_coupling = false;
hb.valid = true;
hb.used_fallback = false;
hb.model_level = 'v22-initialized';
hb.warnings = {};

% Frequencies
hb.f1_cantilever = NaN;
hb.f1_hub = NaN;
hb.freq_ratio = NaN;
hb.omega_cant = NaN;
hb.omega_hub = NaN;

% Parameters
hb.I_hub = 0;
hb.k_sada = Inf;
hb.k_sada_matrix = [];  % 6x6 SADA stiffness [N/m, N·m/rad]

% Mass/Stiffness
hb.M_HB = [];
hb.K_HB = [];
hb.C_HB = [];
hb.M_hb = [];
hb.K_hb = [];

% Modal data
hb.frequencies = [];
hb.mode_shapes = [];
hb.rigid_mode_indices = [];
hb.elastic_mode_indices = [];
hb.selected_thermal_mode = NaN;
hb.modal_participation = [];
hb.hub_rotation_participation = NaN;
hb.appendage_participation = NaN;
hb.SADA_relative_rotation = NaN;
hb.MAC = [];

% Boley
hb.B_hub = NaN;
hb.DAF_hub = NaN;
hb.B_cantilever = NaN;
hb.DAF_cantilever = NaN;

% Dynamic response
hb.hub_angle = [];
hb.hub_velocity = [];
hb.tip_displacement = [];
hb.SADA_angle = [];
hb.coupled_eigenvalues = [];
hb.max_real_part = NaN;

% Diagnostics
hb.stability_note = '';
hb.method = '';
hb.version = 'v22-unified-fields';
end
