function result = solve_prestressed_modal(params, N_func, options)
%SOLVE_PRESTRESSED_MODAL  Prestressed modal analysis for a cantilever beam
%
% Solves (K_material + K_geometric) φ = ω² M φ
% for a beam under variable axial force N(x).
%
% Input:
%   params  — standard parameter struct (from getAnalysisParameters)
%   N_func  — function handle N(x) returning axial force at position x [N]
%             (positive = tension, x measured from fixed end)
%   options — (optional) struct:
%     .include_geometric_stiffness — default: true
%     .n_elements  — override params.ne (default: params.ne)
%
% Output:
%   result.frequencies — natural frequencies [Hz] (sorted ascending)
%   result.omega       — angular frequencies [rad/s]
%   result.f1_hz       — fundamental frequency [Hz]
%   result.valid       — true if all frequencies positive
%   result.Kg_assembled — true if geometric stiffness was used
%   result.warning     — warning string (empty if OK)

if nargin < 3, options = struct(); end

use_Kg = true;
if isfield(options, 'include_geometric_stiffness')
    use_Kg = options.include_geometric_stiffness;
end

ne = params.ne;
if isfield(options, 'n_elements'), ne = options.n_elements; end

L_beam = params.l;
L_elem = L_beam / ne;
E = params.E;
rho_val = params.rho;
A = params.A;
Di = params.d-2*params.thick;
if Di <= 0
    error('TIV:Prestress:Geometry','Wall thickness must be smaller than the outer radius.');
end
Iy = pi/64*(params.d^4-Di^4); % exact annular second moment [m^4]

n_dof = (ne + 1) * 2;  % 2 DOFs per node (v, θ)
K_mat = zeros(n_dof, n_dof);
M_mat = zeros(n_dof, n_dof);
K_geo = zeros(n_dof, n_dof);

% Element stiffness and mass matrices (Euler-Bernoulli beam)
Ke = (E * Iy / L_elem^3) * ...
    [12,      6*L_elem,  -12,      6*L_elem;
     6*L_elem, 4*L_elem^2, -6*L_elem, 2*L_elem^2;
    -12,     -6*L_elem,   12,     -6*L_elem;
     6*L_elem, 2*L_elem^2, -6*L_elem, 4*L_elem^2];

Me_consistent = (rho_val * A * L_elem / 420) * ...
    [156,      22*L_elem,  54,      -13*L_elem;
     22*L_elem, 4*L_elem^2, 13*L_elem, -3*L_elem^2;
     54,       13*L_elem, 156,      -22*L_elem;
    -13*L_elem,-3*L_elem^2,-22*L_elem, 4*L_elem^2];

% Assemble global matrices
for ie = 1:ne
    idx = (ie-1)*2+1 : (ie-1)*2+4;
    K_mat(idx, idx) = K_mat(idx, idx) + Ke;
    M_mat(idx, idx) = M_mat(idx, idx) + Me_consistent;

    if use_Kg
        x_start = (ie - 1) * L_elem;  % global x of left node
        Kg_elem = assemble_geometric_stiffness_beam(L_elem, N_func, x_start);
        K_geo(idx, idx) = K_geo(idx, idx) + Kg_elem;
    end
end

% Add tip mass and rotary inertia to the last node
tip_dof = (n_dof-1):n_dof;  % last node's v and θ
M_mat(tip_dof(1), tip_dof(1)) = M_mat(tip_dof(1), tip_dof(1)) + params.Mtip;
M_mat(tip_dof(2), tip_dof(2)) = M_mat(tip_dof(2), tip_dof(2)) + params.Jtip;

% Apply boundary condition: fixed at x=0 (remove first node DOFs)
free_dofs = 3:n_dof;
K_free = K_mat(free_dofs, free_dofs) + K_geo(free_dofs, free_dofs);
M_free = M_mat(free_dofs, free_dofs);

% Solve generalized eigenvalue problem
[modes_raw, D] = eig((K_free+K_free')/2, (M_free+M_free')/2);
omega2_raw = real(diag(D));
positive = isfinite(omega2_raw) & omega2_raw > 0;
omega2 = omega2_raw(positive);
omega = sqrt(omega2);
freq = omega / (2 * pi);

% Sort ascending
[freq, idx] = sort(freq);
omega = omega(idx);

result = struct();
result.valid = ~isempty(freq) && all(isfinite(freq)) && freq(1) > 0 && ...
    all(omega2_raw > -1e-10*max(max(abs(omega2_raw)),1));
result.frequencies = freq;
result.omega = omega;
result.f1_hz = NaN;
if result.valid, result.f1_hz = freq(1); end
result.Kg_assembled = use_Kg;
result.n_modes = length(freq);
result.warning = '';
result.K_material = K_mat(free_dofs,free_dofs);
result.K_geometric = K_geo(free_dofs,free_dofs);
result.K_total = K_free;
result.M = M_free;
result.raw_eigenvalues_rad2_s2 = omega2_raw;
result.num_nonpositive_eigenvalues = sum(omega2_raw<=0);
result.mass_symmetric = norm(M_free-M_free','fro') <= 1e-10*max(norm(M_free,'fro'),1);
result.stiffness_symmetric = norm(K_free-K_free','fro') <= 1e-10*max(norm(K_free,'fro'),1);
result.units = struct('frequency','Hz','angular_frequency','rad/s', ...
    'axial_force','N','stiffness','N/m','mass','kg');
result.model_scope = 'Planar Euler-Bernoulli beam-column prestressed modal screening.';

if isempty(freq)
    result.warning = 'No positive eigenvalues found — structure may be buckled or unstable.';
elseif any(omega2_raw <= 0)
    result.warning = 'Some eigenvalues negative — geometric stiffness may cause instability.';
end
end
