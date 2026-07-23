function gravity_model = build_gravity_correction_v25_1(params, modal)
%BUILD_GRAVITY_CORRECTION_V25_1 Unified gravity correction model.
%
% Single entry point for ALL gravity-related computations.
% Replaces scattered gravity logic in the transient solver and compute_gravity_correction_v25.
%
% Inputs:
%   params - standard parameter struct with:
%       .include_gravity   - logical
%       .g                 - gravitational acceleration (m/s^2)
%       .gravity_direction - 3x1 unit vector
%       .gravity_test_mode - 'orbit' | 'horizontal' | 'vertical' | 'suspended'
%       .l, .d, .thick, .E, .rho  - geometry and material
%   modal  - structural modes struct from solve_structural_modes_v25
%
% Output:
%   gravity_model - struct with fields:
%       .Kg               - geometric stiffness matrix (n_dof × n_dof)
%       .Fg               - gravity load vector (n_dof × 1)
%       .axial_force      - computed axial preload (N), positive = tension
%       .sign_convention  - sign convention description
%       .mode             - gravity test mode used
%       .valid            - validity flag
%       .status           - 'MODELED' | 'NOT_MODELED' | 'UNVERIFIED'
%       .assumptions      - key assumptions
%       .source           - source of the model
%       .reason           - explanation if not fully modeled

gravity_model = struct();
gravity_model.Kg = [];
gravity_model.Fg = [];
gravity_model.axial_force = 0;
gravity_model.sign_convention = 'positive = tension (stiffening), negative = compression (softening)';
gravity_model.mode = 'orbit';
gravity_model.valid = true;
gravity_model.status = 'NOT_MODELED';
gravity_model.assumptions = '';
gravity_model.source = 'v25.1 build_gravity_correction_v25_1';
gravity_model.reason = '';

if nargin < 2 || isempty(modal)
    gravity_model.valid = false;
    gravity_model.status = 'NO_MODAL_DATA';
    gravity_model.reason = 'Modal data required for gravity correction.';
    return;
end

% Check if gravity is enabled
if ~isfield(params, 'include_gravity') || ~params.include_gravity
    gravity_model.status = 'GRAVITY_DISABLED';
    gravity_model.reason = 'Gravity not included in analysis.';
    gravity_model.valid = true;
    return;
end

% Resolve gravity parameters
g_val = 9.81;
if isfield(params, 'g') && isfinite(params.g)
    g_val = double(params.g);
end

gravity_dir = [0; -1; 0];  % Default: downward
if isfield(params, 'gravity_direction') && numel(params.gravity_direction) == 3
    gd = double(params.gravity_direction(:));
    if norm(gd) > eps
        gravity_dir = gd / norm(gd);
    end
end

test_mode = 'orbit';
if isfield(params, 'gravity_test_mode')
    test_mode = lower(params.gravity_test_mode);
end
gravity_model.mode = test_mode;

% Note: abs() is NOT used on gravity_direction components.
% The sign of the y-component determines tension (+) vs compression (-).
% Using abs() would incorrectly convert compression to tension.

gy = gravity_dir(2);  % Preserve sign

% Compute axial force from tip mass
Mtip = 0;
if isfield(params, 'Mtip'), Mtip = double(params.Mtip); end

% Beam self-weight per unit length
A = modal.A;
rho = modal.rho;
w_self = rho * A * g_val;  % N/m

switch test_mode
    case 'orbit'
        % In-orbit microgravity: gravity is essentially zero
        gravity_model.axial_force = 0;
        gravity_model.status = 'MODELED';
        gravity_model.assumptions = 'In-orbit microgravity: g_eff ≈ 0, no geometric stiffness from gravity.';

    case 'horizontal'
        % Horizontal cantilever: gravity acts perpendicular to beam axis
        % This produces bending but NO axial preload
        % The gravity load vector is computed but Kg = 0
        gravity_model.axial_force = 0;
        gravity_model.status = 'MODELED';
        gravity_model.assumptions = 'Horizontal cantilever: gravity perpendicular to beam, no axial geometric stiffness.';
        gravity_model.reason = 'Gravity produces transverse bending only. No frequency shift from geometric stiffness.';
        % Fg is computed as distributed transverse load
        ne = modal.ne;
        n_full = 2 * (ne + 1);
        gravity_model.Fg = zeros(n_full, 1);
        Le = modal.L / ne;
        % Consistent nodal loads for uniform distributed load
        for e = 1:ne
            id = 2*(e-1) + (1:4);
            % Euler-Bernoulli consistent load vector for uniform w
            fe = w_self * Le / 2 * [1; Le/6; 1; -Le/6];
            gravity_model.Fg(id) = gravity_model.Fg(id) + fe;
        end

    case 'vertical'
        % Vertical cantilever: gravity acts along beam axis
        % Tip mass + beam self-weight produce axial compression or tension
        % Sign of gy determines direction:
        %   gy < 0 (downward): tip mass hangs → tension if beam below support
        %   gy > 0 (upward): tip mass sits on top → compression
        P_tip = Mtip * g_val * gy;  % Negative gy = tension (tip hanging)
        P_beam = w_self * modal.L * gy;  % Beam self-weight contribution

        gravity_model.axial_force = P_tip + P_beam;
        gravity_model.sign_convention = sprintf('gy=%.4f, axial_force=%.4f N (positive=tension)', gy, gravity_model.axial_force);

        % Check for buckling
        Pcr = pi^2 * modal.E * modal.Iy / (4 * modal.L^2);  % Euler buckling (cantilever)
        if gravity_model.axial_force < -0.5 * Pcr
            gravity_model.status = 'COMPRESSION_NEAR_BUCKLING';
            gravity_model.reason = sprintf('Axial compression (%.2f N) > 50%% of Euler buckling load (%.2f N). Results unreliable.', ...
                -gravity_model.axial_force, Pcr);
        elseif gravity_model.axial_force < 0
            gravity_model.status = 'MODELED_COMPRESSION';
            gravity_model.reason = sprintf('Compressive axial force (%.2f N) reduces effective stiffness.', -gravity_model.axial_force);
        else
            gravity_model.status = 'MODELED_TENSION';
            gravity_model.reason = sprintf('Tensile axial force (%.2f N) increases effective stiffness.', gravity_model.axial_force);
        end
        gravity_model.assumptions = 'Euler-Bernoulli beam with constant axial force. Cantilever Euler buckling formula used for Pcr.';

        % Build geometric stiffness matrix
        gravity_model.Kg = buildGeometricStiffness(modal, gravity_model.axial_force);

    case 'suspended'
        % Suspended beam with compensation: requires suspension point,
        % stiffness, and pre-tension parameters
        gravity_model.status = 'NOT_MODELED';
        gravity_model.valid = true;
        gravity_model.reason = ['Suspended compensation model requires suspension point location, ', ...
            'suspension stiffness, and pre-tension. These are not provided in current params. ', ...
            'Cannot fabricate suspension compensation results.'];
        gravity_model.assumptions = 'Suspension model NOT implemented — missing physical parameters.';

        % Still compute the bare gravity load for reference
        ne = modal.ne;
        n_full = 2 * (ne + 1);
        gravity_model.Fg = zeros(n_full, 1);
        Le = modal.L / ne;
        for e = 1:ne
            id = 2*(e-1) + (1:4);
            fe = w_self * Le / 2 * [1; Le/6; 1; -Le/6];
            gravity_model.Fg(id) = gravity_model.Fg(id) + fe;
        end

    otherwise
        gravity_model.valid = false;
        gravity_model.status = 'UNKNOWN_MODE';
        gravity_model.reason = sprintf('Unknown gravity test mode: ''%s''.', test_mode);
end
end

function Kg = buildGeometricStiffness(modal, P)
%BUILDGEOMETRICSTIFFNESS Build geometric stiffness matrix for axial load P.
% P > 0: tension (adds stiffness)
% P < 0: compression (reduces stiffness, may cause buckling)

ne = modal.ne;
L = modal.L;
Le = L / ne;
n_full = 2 * (ne + 1);

% Euler-Bernoulli geometric stiffness element (consistent formulation)
kge = (P / (30 * Le)) * [36, 3*Le, -36, 3*Le; ...
    3*Le, 4*Le^2, -3*Le, -Le^2; ...
    -36, -3*Le, 36, -3*Le; ...
    3*Le, -Le^2, -3*Le, 4*Le^2];

Kg_full = zeros(n_full);
for e = 1:ne
    id = 2*(e-1) + (1:4);
    Kg_full(id, id) = Kg_full(id, id) + kge;
end

% Apply cantilever boundary conditions (fix root)
active = 3:n_full;
Kg = Kg_full(active, active);
Kg = (Kg + Kg') / 2;  % Ensure symmetry
end
