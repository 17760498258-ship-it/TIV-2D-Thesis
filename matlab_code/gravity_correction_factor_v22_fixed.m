function gcf = gravity_correction_factor_v22_fixed(params, modal, test_mode, options)
% gravity_correction_factor_v22_fixed — Corrected gravity mapping (v22)
%
% UNIFIED DEFINITION: Cf = f_orbit / f_ground
%
% CRITICAL CORRECTION (v22):
%   Fan et al. reference case: L=2.05m, R≈2mm, t≈0.15mm, Mtip=0.154kg
%   VERTICAL HANGING (not horizontal cantilever)
%   Measured: f_ground=0.422 Hz, f_orbit=0.188 Hz
%   → Cf = f_orbit/f_ground = 0.188/0.422 ≈ 0.445
%   The 2.24 is f_ground/f_orbit — the INVERSE.
%
%   Wang et al. (2022): ~2% difference between suspended FEM and experiment
%   at ~0.51 Hz vs ~0.50 Hz. NOT a universal f_orbit/f_suspended = 0.98.
%
% MODES:
%   'prestressed_fem'     — compute from gravity preload + geometric stiffness
%   'literature_reference' — reproduce specific literature specimen only
%
% INPUT:
%   test_mode — 'orbit','vertical_tension','vertical_compression',
%               'horizontal','suspended','fan_reference'
% OUTPUT:
%   gcf.Cf = f_orbit / f_ground  (UNIFIED definition)

if nargin < 4, options = struct(); end

g = 9.81;
if isfield(options,'g_value'), g = options.g_value; end

f_orbit = modal.frequencies(1);
L = modal.L; E = modal.E; Iy = modal.Iy;
beam_mass = modal.beam_mass;
total_mass = modal.total_mass;

%% Mode dispatch
switch lower(test_mode)
    case 'orbit'
        Cf = 1.0;
        f_ground = f_orbit;
        gcf.description = 'Orbit microgravity — no gravity load. Cf=1.0.';
        gcf.model_level = 'reference';
        gcf.data_source = 'definition';

    case 'vertical_tension'
        % Gravity pulls beam DOWN (fixed at top) → axial tension
        % N(x) = Mtip*g + rho*A*g*(L-x)
        % Average tension ≈ (Mtip + beam_mass/2) * g
        P_avg = (modal.tip_mass + beam_mass/2) * g;
        P_cr = pi^2 * E * Iy / (4 * L^2);
        % Tension stiffening: f_ground/f_orbit = sqrt(1 + P/P_cr)
        stiffening_ratio = sqrt(1 + P_avg / max(P_cr, 1e-15));
        f_ground = stiffening_ratio * f_orbit;  % f_ground > f_orbit
        Cf = f_orbit / f_ground;  % Cf < 1 (correct for tension)
        gcf.description = sprintf('Vert. tension: f_ground=%.4f > f_orbit=%.4f, Cf=%.4f (<1).', f_ground, f_orbit, Cf);
        gcf.model_level = 'prestressed_fem_approx';
        gcf.data_source = 'Euler buckling analogy';

    case 'vertical_compression'
        % Gravity pushes beam UP → axial compression
        P_avg = (modal.tip_mass + beam_mass/2) * g;
        P_cr = pi^2 * E * Iy / (4 * L^2);
        if P_avg >= 0.9 * P_cr
            gcf.warning = sprintf('Compression load (%.1f N) near critical (%.1f N) — buckling risk.', P_avg, P_cr);
        end
        softening_ratio = sqrt(max(0, 1 - P_avg / max(P_cr, 1e-15)));
        f_ground = softening_ratio * f_orbit;
        Cf = f_orbit / max(f_ground, 1e-10);
        gcf.description = sprintf('Vert. compression: f_ground=%.4f < f_orbit=%.4f, Cf=%.4f (>1).', f_ground, f_orbit, Cf);
        gcf.model_level = 'prestressed_fem_approx';
        gcf.data_source = 'Euler buckling analogy';

    case 'horizontal'
        % Gravity ⊥ beam — requires full geometric nonlinear static solve
        % Simplified: gravity sag reduces effective stiffness
        % For accurate results, use finite element static equilibrium
        sag_factor = 1 + (total_mass * g * L^3) / (8 * E * Iy);
        f_ground = f_orbit / sqrt(sag_factor);
        Cf = f_orbit / max(f_ground, 1e-10);
        gcf.description = sprintf('Horizontal: f_ground=%.4f, Cf=%.4f (simplified). Full static equilibrium needed for accuracy.', f_ground, Cf);
        gcf.model_level = 'simplified_sag_estimate';
        gcf.data_source = 'beam deflection formula (approximate)';

    case 'suspended'
        % Suspension strings: additional stiffness from tension cables
        % NOT a universal 0.98 correction
        Cf = 1.0;  % default: no correction without full suspension model
        f_ground = f_orbit;
        gcf.description = 'Suspended: Cf=1.0 (no universal correction). Full suspension FEM needed.';
        gcf.model_level = 'reference_no_correction';
        gcf.data_source = 'definition';
        gcf.warning = 'Wang et al. (2022) 2% discrepancy is specimen-specific; NOT a universal 0.98.';

    case 'fan_reference'
        % Fan et al. reference: L=2.05m, R≈2mm, t≈0.15mm, Mtip≈0.154kg
        % VERTICAL HANGING 304SS tube
        % Literature: f_ground=0.422 Hz (measured), f_orbit=0.188 Hz (estimated)
        % Cf = 0.188/0.422 ≈ 0.445
        Cf = 0.445;
        f_ground = f_orbit / Cf;  % derived
        gcf.description = sprintf('FAN REFERENCE: L=2.05m 304SS vertical hanging. Cf=%.3f (f_orbit=0.188/f_ground=0.422). SPECIMEN-SPECIFIC.', Cf);
        gcf.model_level = 'literature_reference';
        gcf.data_source = 'Fan et al. (doctoral dissertation) — vertical hanging specimen only.';
        % Check geometry match
        if abs(L - 2.05) > 0.01
            gcf.warning = sprintf('FAN REFERENCE valid only for L=2.05m specimen. Current L=%.2fm. Do NOT apply this Cf. Use prestressed_fem mode.', L);
        end

    otherwise
        error('gravity_correction_factor_v22_fixed: unknown test_mode "%s".', test_mode);
end

%% Output
gcf.Cf = Cf;
gcf.f_orbit = f_orbit;
gcf.f_ground = f_ground;
gcf.test_mode = test_mode;
gcf.valid = true;
gcf.used_fallback = false;
gcf.warning = '';
if ~isfield(gcf, 'warning'), gcf.warning = ''; end
gcf.model_level = 'prestressed_fem_approx';
if ~isfield(gcf, 'model_level'), gcf.model_level = 'reference'; end
gcf.data_source = 'Euler buckling analogy';
if ~isfield(gcf, 'data_source'), gcf.data_source = 'definition'; end
% Note: Cf^2 displacement correction is REMOVED (v22) — no physical basis.
end
