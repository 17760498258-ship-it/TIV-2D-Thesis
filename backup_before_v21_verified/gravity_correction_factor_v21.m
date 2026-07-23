function gcf = gravity_correction_factor_v21(params, modal, options)
% gravity_correction_factor_v21 — Ground-to-orbit gravity mapping (v21)
%
% Two modes:
%   'calibration' — uses literature experimental factors (specimen-specific)
%   'physics'     — computes geometric stiffness from gravity preload
%
% CRITICAL: The factor 2.24 from Fan et al. (2020) is valid ONLY for
% the specific test specimen (2.05m, t=0.15mm, 304SS tube). It must NOT
% be used as a universal correction for arbitrary structures.
%
% INPUT:
%   params  — standard parameter struct
%   modal   — from solve_structural_modes()
%   options — (optional):
%     .mode           — 'calibration' | 'physics' (default: 'physics')
%     .test_mode      — 'orbit' | 'horizontal' | 'vertical' | 'suspended'
%     .gravity_vector — [gx; gy; gz] in beam-local coordinates (default: [0;-1;0])
%     .g_value        — gravitational acceleration [m/s²] (default: 9.81)
%
% OUTPUT:
%   gcf — struct:
%     .mode               — 'calibration' or 'physics'
%     .f_orbit            — on-orbit fundamental frequency [Hz]
%     .f_ground           — ground-test fundamental frequency [Hz]
%     .Cf                 — frequency ratio: Cf = f_orbit / f_ground
%     .Cf_source          — where Cf comes from
%     .test_mode          — ground test configuration
%     .description        — human-readable description
%
% REFERENCE:
%   Fan et al. (2020) IJAM: f_orbit/f_ground = 2.24 (horizontal cantilever)
%     — Valid ONLY for: L=2.05m, t=0.15mm, 304SS, Mt=0.154kg
%   Wang et al. (2022) Acta Astronautica: f_orbit/f_suspended ≈ 0.98
%     — Suspended string method, ~2% frequency overestimate

if nargin < 3, options = struct(); end

if ~isfield(options, 'mode') || isempty(options.mode)
    options.mode = 'physics';
end
if ~isfield(options, 'test_mode') || isempty(options.test_mode)
    options.test_mode = 'orbit';
end
if ~isfield(options, 'gravity_vector')
    options.gravity_vector = [0; -1; 0];
end
if ~isfield(options, 'g_value')
    options.g_value = 9.81;
end

%% ── Compute on-orbit frequency (no gravity) ──────────────────────────
f_orbit = modal.frequencies(1);

%% ── Shared geometry ──────────────────────────────────────────────────
L   = modal.L;
E   = modal.E;
rho = modal.rho;
A   = modal.A;
Iy  = modal.Iy;
g   = options.g_value;
beam_mass = modal.beam_mass;
total_mass = modal.total_mass;

switch lower(options.mode)
    case 'calibration'
        % ==============================================================
        % CALIBRATION MODE: Use literature experimental factors
        % These factors are specimen-specific and should NOT be
        % extrapolated to arbitrary geometries.
        % ==============================================================

        switch lower(options.test_mode)
            case 'horizontal'
                % Fan et al. (2020): f_orbit/f_ground ≈ 2.24
                % Specimen: L=2.05m, D≈10mm?, t=0.15mm, 304SS, Mt=0.154kg
                Cf = 2.24;
                Cf_source = 'Fan et al. (2020) IJAM — horizontal cantilever experiment (L=2.05m 304SS tube)';
                gcf.description = sprintf(['[CALIBRATION] Horizontal cantilever. ', ...
                    'Cf=%.2f from Fan (2020). VALID ONLY for Fan specimen geometry. ', ...
                    'DO NOT use for arbitrary structures.'], Cf);

            case 'suspended'
                % Wang et al. (2022): f_orbit/f_suspended ≈ 0.98
                Cf = 0.98;
                Cf_source = 'Wang et al. (2022) Acta Astronautica — suspension string method';
                gcf.description = sprintf(['[CALIBRATION] Suspended string. ', ...
                    'Cf=%.2f from Wang (2022). ~2%% frequency overestimate.'], Cf);

            case 'vertical'
                % Vertical: gravity ∥ beam axis → axial stiffening only
                P_g = total_mass * g;
                P_cr = pi^2 * E * Iy / (4 * L^2);
                Cf = sqrt(1 + P_g / max(P_cr, 1e-15));
                Cf = max(1.0, min(Cf, 3.0));
                Cf_source = 'Euler buckling axial stiffening (physics-based, not experimental)';
                gcf.description = sprintf('[CALIBRATION] Vertical hanging. Cf=%.3f from axial stiffening.', Cf);

            case 'orbit'
                Cf = 1.0;
                Cf_source = 'Definition: on-orbit microgravity, no correction';
                gcf.description = '[CALIBRATION] On-orbit microgravity — no gravity effect.';

            otherwise
                Cf = 1.0;
                Cf_source = 'Unknown mode, defaulting to 1.0';
                gcf.description = sprintf('[CALIBRATION] Unknown mode "%s", defaulting to Cf=1.0.', options.test_mode);
        end

        f_ground = f_orbit / Cf;

    case 'physics'
        % ==============================================================
        % PHYSICS MODE: Compute geometric stiffness from gravity preload
        % ==============================================================

        grav_vec = options.gravity_vector(:);
        grav_dir_sign = grav_vec(2);  % component perpendicular to beam axis

        switch lower(options.test_mode)
            case 'orbit'
                % No gravity
                Cf = 1.0;
                f_ground = f_orbit;
                Cf_source = 'physics: zero-g, no preload';
                gcf.description = '[PHYSICS] On-orbit microgravity — no correction.';

            case 'horizontal'
                % Gravity ⊥ beam → bending preload
                % P_eff ≈ total_mass * g (axial component from bending deflection)
                % This is an approximate model; full solution requires
                % geometric stiffness matrix assembly.
                P_axial_equiv = total_mass * g * (L / 2) / L;  % simplified
                P_cr = pi^2 * E * Iy / (4 * L^2);
                freq_ratio = sqrt(1 + abs(grav_dir_sign) * P_axial_equiv / max(P_cr, 1e-15));
                freq_ratio = max(1.0, min(freq_ratio, 5.0));
                Cf = freq_ratio;
                f_ground = f_orbit / Cf;
                Cf_source = sprintf('physics: geometric stiffening from [%s] gravity (P_axial=%.2f N, P_cr=%.2f N)', ...
                    mat2str(grav_vec'), P_axial_equiv, P_cr);
                gcf.description = sprintf(['[PHYSICS] Horizontal. Gravity ⊥ beam. ', ...
                    'Cf=%.3f (P_axial=%.2fN, P_cr=%.2fN). ', ...
                    'NOTE: Fan (2020) Cf=2.24 for specific specimen.'], ...
                    Cf, P_axial_equiv, P_cr);

            case 'vertical'
                % Gravity ∥ beam → pure axial preload
                P_axial = total_mass * g;
                P_cr = pi^2 * E * Iy / (4 * L^2);
                freq_ratio = sqrt(1 + P_axial / max(P_cr, 1e-15));
                freq_ratio = max(1.0, min(freq_ratio, 3.0));
                Cf = freq_ratio;
                f_ground = f_orbit / Cf;
                Cf_source = sprintf('physics: axial stiffening P=%.2fN, P_cr=%.2fN', P_axial, P_cr);
                gcf.description = sprintf('[PHYSICS] Vertical. Cf=%.3f from axial stiffening.', Cf);

            case 'suspended'
                % Approximation: pendulum effect + string constraint
                % Wang (2022): ~2% overestimate
                Cf = 0.98;
                f_ground = f_orbit / Cf;
                Cf_source = 'physics: suspended (Wang 2022, ~2% overestimate)';
                gcf.description = '[PHYSICS] Suspended. Cf≈0.98 (Wang 2022 estimate).';

            otherwise
                Cf = 1.0;
                f_ground = f_orbit;
                Cf_source = 'unknown mode, default 1.0';
                gcf.description = sprintf('[PHYSICS] Unknown mode "%s".', options.test_mode);
        end

    otherwise
        error('gravity_correction_factor_v21: unknown mode "%s"', options.mode);
end

%% ── Output assembly ──────────────────────────────────────────────────
gcf.mode         = options.mode;
gcf.test_mode    = options.test_mode;
gcf.f_orbit      = f_orbit;
gcf.f_ground     = f_ground;
gcf.Cf           = Cf;          % Cf = f_orbit / f_ground (unified definition)
gcf.Cf_source    = Cf_source;
gcf.beam_mass    = beam_mass;
gcf.total_mass   = total_mass;
gcf.A            = A;
gcf.Iy           = Iy;
gcf.L            = L;
gcf.E            = E;

% Warn if using calibration mode on non-standard geometry
if strcmp(options.mode, 'calibration') && abs(L - 2.05) > 0.01
    warning(['[v21 Gravity] Calibration mode used with L=%.2fm. ', ...
        'Fan (2020) Cf=2.24 valid only for L=2.05m specimen. ', ...
        'Consider using physics mode.'], L);
end

end
