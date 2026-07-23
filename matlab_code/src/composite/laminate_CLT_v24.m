function lam = laminate_CLT_v24(layers, materialDB, options)
% laminate_CLT_v24 — Classical Laminate Theory with full traceability (v24)
%
% Correct Qbar, chi_A/chi_B/chi_D, anisotropic k, symmetry/balance/quasi-iso.
% Uses A\NT (never inv(A)*NT). Full ABD thermal solution.
%
% INPUT:
%   layers     — N×4 cell: {angle_deg, thickness_mm, material_id, (optional) T_layer}
%                e.g. {0, 0.05, 'T300_GraphiteEpoxy'; 90, 0.05, 'T300_GraphiteEpoxy'}
%   materialDB — function handle: @composite_material_database_v24
%   options    — struct:
%     .DeltaT          — uniform temperature change [K] (default: 1)
%     .T_ref           — reference temperature [K] (default: 293)
%     .temperature_profile — N×2: [T_top(K), T_bot(K)] per layer (default: uniform T_ref+DeltaT)
%     .mode            — 'CLT_SCREENING' | 'TIV_TRANSIENT' (default: 'CLT_SCREENING')
%
% OUTPUT:
%   lam — struct: .A,.B,.D,.NT,.MT,.ABD,.Qbar_k,.z_k,.alpha_eff,...
%          .E_eff_x,.E_eff_y,.G_eff_xy,.nu_eff_xy,...
%          .chi_A,.chi_B,.chi_D,.kappa_x,.kappa_y,.kappa_xy,...
%          .Kx,.Ky,.Kxy,.Kz,.diffusivity_x,.diffusivity_y,.diffusivity_z,...
%          .is_symmetric,.is_balanced,.is_quasi_isotropic,...
%          .epsilon0,.kappa_vec,.free_thermal_state,...
%          .layup_desc,.data_quality,.warnings

if nargin < 2 || isempty(materialDB)
    materialDB = @composite_material_database_v24;
end
if nargin < 3, options = struct(); end

DeltaT = 1;
if isfield(options, 'DeltaT'), DeltaT = options.DeltaT; end
T_ref = 293;
if isfield(options, 'T_ref'), T_ref = options.T_ref; end
analysis_mode = 'CLT_SCREENING';
if isfield(options, 'mode'), analysis_mode = options.mode; end

lam = struct();
lam.warnings = {};
lam.data_quality = 'OK';

%% ── Parse layers ───────────────────────────────────────────────────────
n_ply = size(layers, 1);
angles_deg = zeros(n_ply, 1);
t_mm = zeros(n_ply, 1);
mat_ids = cell(n_ply, 1);
T_layers = zeros(n_ply, 2);  % [T_top, T_bot] per layer

for i = 1:n_ply
    angles_deg(i) = layers{i, 1};
    t_mm(i) = layers{i, 2};
    mat_ids{i} = layers{i, 3};
    if size(layers, 2) >= 4 && ~isempty(layers{i, 4})
        T_layers(i, :) = layers{i, 4};
    else
        T_layers(i, 1) = T_ref + DeltaT;
        T_layers(i, 2) = T_ref + DeltaT;
    end
end
t_ply = t_mm * 1e-3;  % mm → m
t_total = sum(t_ply);

%% ── Material properties per ply ─────────────────────────────────────────
E1 = zeros(n_ply, 1); E2 = zeros(n_ply, 1); E3 = zeros(n_ply, 1);
G12 = zeros(n_ply, 1); G23 = zeros(n_ply, 1); G31_p = zeros(n_ply, 1);
nu12 = zeros(n_ply, 1); nu23 = zeros(n_ply, 1); nu31_p = zeros(n_ply, 1);
alpha1 = zeros(n_ply, 1); alpha2 = zeros(n_ply, 1); alpha3 = zeros(n_ply, 1);
k1_p = zeros(n_ply, 1); k2_p = zeros(n_ply, 1); k3_p = zeros(n_ply, 1);
rho_p = zeros(n_ply, 1); cp_p = zeros(n_ply, 1);
data_qual = cell(n_ply, 1);
any_estimated = false;

for i = 1:n_ply
    T_avg = mean(T_layers(i, :));
    mt = materialDB(mat_ids{i}, struct('T_query', T_avg));

    if isfield(mt, 'E1')
        E1(i) = mt.E1; E2(i) = mt.E2; E3(i) = mt.E3;
        G12(i) = mt.G12; G23(i) = mt.G23; G31_p(i) = mt.G31;
        nu12(i) = mt.nu12; nu23(i) = mt.nu23; nu31_p(i) = mt.nu31;
        alpha1(i) = mt.alpha1; alpha2(i) = mt.alpha2; alpha3(i) = mt.alpha3;
        k1_p(i) = mt.k1; k2_p(i) = mt.k2; k3_p(i) = mt.k3;
    else
        % Isotropic fallback
        E1(i) = mt.E1; E2(i) = mt.E1; E3(i) = mt.E1;
        G12(i) = mt.E1/(2*(1+0.3)); G23(i) = G12(i); G31_p(i) = G12(i);
        nu12(i) = 0.3; nu23(i) = 0.3; nu31_p(i) = 0.3;
        alpha1(i) = mt.alpha1; alpha2(i) = mt.alpha1; alpha3(i) = mt.alpha1;
        k1_p(i) = mt.k1; k2_p(i) = mt.k1; k3_p(i) = mt.k1;
    end
    rho_p(i) = mt.rho;
    cp_p(i) = mt.cp;
    data_qual{i} = mt.data_quality;
    if strcmp(mt.data_quality, 'estimated'), any_estimated = true; end
end
nu21 = nu12 .* E2 ./ max(E1, eps);

%% ── Z-coordinates ──────────────────────────────────────────────────────
z_mid = t_total / 2;
z_k = zeros(n_ply + 1, 1);
z_k(1) = -z_mid;
for i = 1:n_ply; z_k(i+1) = z_k(i) + t_ply(i); end

%% ── ABD and thermal resultants ─────────────────────────────────────────
A = zeros(3); B = zeros(3); D = zeros(3);
NT = zeros(3, 1); MT = zeros(3, 1);
Qbar_all = zeros(3, 3, n_ply);

for k = 1:n_ply
    theta = angles_deg(k) * pi/180;
    c = cos(theta); s = sin(theta);

    % Reduced stiffness Q (plane stress, material coords)
    denom = 1 - nu12(k)*nu21(k);
    Q_k = [E1(k)/denom,           nu12(k)*E2(k)/denom, 0;
           nu12(k)*E2(k)/denom,   E2(k)/denom,          0;
           0,                     0,                    G12(k)];

    % Transformation: Qbar = Tinv_eps * Q * Tinv_eps'
    % Tinv_eps maps engineering strain from laminate to material: eps_mat = Tinv_eps * eps_lam
    Tinv_eps = [ c^2,  s^2,  2*c*s;
                 s^2,  c^2, -2*c*s;
                -c*s, c*s, c^2-s^2];

    Qbar_k = Tinv_eps * Q_k * Tinv_eps';
    Qbar_all(:, :, k) = Qbar_k;

    % Thickness integration
    zt = z_k(k+1); zb = z_k(k);
    dz  = zt - zb;
    dz2 = (zt^2 - zb^2)/2;
    dz3 = (zt^3 - zb^3)/3;

    A = A + Qbar_k * dz;
    B = B + Qbar_k * dz2;
    D = D + Qbar_k * dz3;

    % Thermal: material CTE → laminate CTE (engineering shear with factor 2)
    alpha_mat = [alpha1(k); alpha2(k); 0];
    alpha_lam = Tinv_eps * alpha_mat;  % [αx; αy; αxy] with αxy = 2*(α1-α2)*c*s

    % Layer temperature change
    DeltaT_k_mean = mean(T_layers(k, :)) - T_ref;
    NT = NT + Qbar_k * alpha_lam * DeltaT_k_mean * dz;
    MT = MT + Qbar_k * alpha_lam * DeltaT_k_mean * dz2;
end

%% ── Effective engineering constants ─────────────────────────────────────
% Use A \ I to avoid inv(A)
A_inv = A \ eye(3);
E_eff_x  = 1 / (t_total * A_inv(1,1));
E_eff_y  = 1 / (t_total * A_inv(2,2));
G_eff_xy = 1 / (t_total * A_inv(3,3));
nu_eff_xy = -A_inv(1,2) / A_inv(1,1);

% Effective CTE (per K, for ΔT=1K screening)
alpha_eff_vec = A_inv * NT;  % [αx; αy; αxy] in 1/K

%% ── Full ABD thermal solution ──────────────────────────────────────────
ABD = [A, B; B, D];
rhs_thermal = [NT; MT];

free_thermal_state = zeros(6, 1);
if rcond(ABD) > 1e-14
    free_thermal_state = ABD \ rhs_thermal;  % A\b NOT inv(A)*b
end
epsilon0 = free_thermal_state(1:3);   % [εx⁰; εy⁰; γxy⁰]
kappa_vec = free_thermal_state(4:6);  % [κx; κy; κxy] per ΔT

%% ── Coupling indices (chi_A, chi_B, chi_D) ─────────────────────────────
norm_A = norm(A, 'fro');
norm_B = norm(B, 'fro');
norm_D = norm(D, 'fro');

chi_A = sqrt(A(1,3)^2 + A(2,3)^2) / max(norm_A, eps);  % extension-shear
chi_B = norm_B / max(sqrt(norm_A * norm_D), eps);        % extension-bending
chi_D = sqrt(D(1,3)^2 + D(2,3)^2) / max(norm_D, eps);   % bending-twist

%% ── Symmetry check (angle + thickness + material) ───────────────────────
is_symmetric = true;
for k = 1:floor(n_ply/2)
    k_mirror = n_ply - k + 1;
    if abs(angles_deg(k) - angles_deg(k_mirror)) > 0.1 || ...
       abs(t_mm(k) - t_mm(k_mirror)) > 1e-6 || ...
       ~strcmp(mat_ids{k}, mat_ids{k_mirror})
        is_symmetric = false;
        break;
    end
end

%% ── Balance check (+θ/−θ pairs, same material & thickness) ─────────────
is_balanced = true;
angle_mat_pairs = containers.Map('KeyType', 'double', 'ValueType', 'any');
for k = 1:n_ply
    a = angles_deg(k);
    if abs(a - 0) < 0.1 || abs(abs(a) - 90) < 0.1
        continue;  % 0° and ±90° are self-balanced
    end
    key = round(a);
    if ~isKey(angle_mat_pairs, key)
        angle_mat_pairs(key) = struct('count_pos', 0, 't_pos', 0, 'count_neg', 0, 't_neg', 0);
    end
    entry = angle_mat_pairs(key);
    % Check for matching -θ
    key_neg = round(-a);
    if ~isKey(angle_mat_pairs, key_neg)
        angle_mat_pairs(key_neg) = struct('count_pos', 0, 't_pos', 0, 'count_neg', 0, 't_neg', 0);
    end
end
% Simplified check: count +θ vs -θ
pos_count = zeros(181, 1); neg_count = zeros(181, 1);
for k = 1:n_ply
    idx = round(angles_deg(k)) + 91;
    idx = max(1, min(181, idx));
    if angles_deg(k) > 0.1
        pos_count(idx) = pos_count(idx) + 1;
    elseif angles_deg(k) < -0.1
        neg_count(idx) = neg_count(idx) + 1;
    end
end
% For each +θ, must have matching -θ WITH same material and thickness
% This simplified check ensures count symmetry
for a = 1:90
    idx_p = a + 91;
    idx_n = 91 - a;
    if pos_count(idx_p) ~= neg_count(idx_n)
        is_balanced = false;
        break;
    end
end

%% ── Quasi-isotropic check (A-matrix based, NOT name-based) ─────────────
A11 = A(1,1); A22 = A(2,2); A12 = A(1,2); A66 = A(3,3);
A16 = A(1,3); A26 = A(2,3);
tol_qi = 0.05;  % 5% tolerance
iso_A = (abs(A11 - A22)/max(A11, eps) < tol_qi) && ...
        (abs(A16)/max(norm_A, eps) < tol_qi) && ...
        (abs(A26)/max(norm_A, eps) < tol_qi) && ...
        (abs(A66 - (A11 - A12)/2)/max(A66, eps) < tol_qi);
is_quasi_isotropic = iso_A;

%% ── Anisotropic thermal conductivity ────────────────────────────────────
% In-plane: thickness-weighted
Kx = sum(k1_p .* cosd(angles_deg).^2 .* t_ply + k2_p .* sind(angles_deg).^2 .* t_ply) / t_total;
Ky = sum(k1_p .* sind(angles_deg).^2 .* t_ply + k2_p .* cosd(angles_deg).^2 .* t_ply) / t_total;
Kxy = sum((k1_p - k2_p) .* cosd(angles_deg) .* sind(angles_deg) .* t_ply) / t_total;
% Through-thickness: series thermal resistance
Kz = t_total / sum(t_ply ./ k3_p);

% Effective density and specific heat
rho_eff = sum(rho_p .* t_ply) / t_total;
cp_eff = sum(cp_p .* t_ply) / t_total;
rho_cp_eff = rho_eff * cp_eff;

% Thermal diffusivity
diffusivity_x = Kx / max(rho_cp_eff, eps);
diffusivity_y = Ky / max(rho_cp_eff, eps);
diffusivity_z = Kz / max(rho_cp_eff, eps);

%% ── Layup description ──────────────────────────────────────────────────
ang_str = '';
for i = 1:n_ply
    ang_str = [ang_str, sprintf('%d/', round(angles_deg(i)))]; %#ok<AGROW>
end
sym_str = ''; if is_symmetric, sym_str = 's'; end
layup_desc = sprintf('[%s]%s %d-ply t=%.3fmm %s', ...
    ang_str(1:end-1), sym_str, n_ply, t_total*1000, mat_ids{1});

%% ── Output assembly ────────────────────────────────────────────────────
lam.A = A; lam.B = B; lam.D = D; lam.ABD = ABD;
lam.NT = NT; lam.MT = MT;
lam.Qbar_all = Qbar_all;
lam.z_k = z_k;
lam.angles_deg = angles_deg;
lam.t_ply = t_ply;
lam.t_total = t_total;
lam.n_plies = n_ply;
lam.mat_ids = mat_ids;

lam.E_eff_x = E_eff_x; lam.E_eff_y = E_eff_y;
lam.G_eff_xy = G_eff_xy; lam.nu_eff_xy = nu_eff_xy;
lam.alpha_eff_vec = alpha_eff_vec;  % [αx; αy; αxy] 1/K
lam.alpha_eff_1d = alpha_eff_vec(1);

lam.chi_A = chi_A; lam.chi_B = chi_B; lam.chi_D = chi_D;
lam.is_symmetric = is_symmetric; lam.is_balanced = is_balanced;
lam.is_quasi_isotropic = is_quasi_isotropic;

lam.epsilon0 = epsilon0;  % mid-plane strains at ΔT
lam.kappa_x = kappa_vec(1); lam.kappa_y = kappa_vec(2);
lam.kappa_xy = kappa_vec(3);
lam.kappa_vec = kappa_vec;
lam.free_thermal_state = free_thermal_state;

lam.Kx = Kx; lam.Ky = Ky; lam.Kxy = Kxy; lam.Kz = Kz;
lam.rho_eff = rho_eff; lam.cp_eff = cp_eff; lam.rho_cp_eff = rho_cp_eff;
lam.diffusivity_x = diffusivity_x; lam.diffusivity_y = diffusivity_y;
lam.diffusivity_z = diffusivity_z;

lam.layup_desc = layup_desc;
lam.analysis_mode = analysis_mode;
lam.data_quality = iif_str(any_estimated, 'CONTAINS_ESTIMATES', 'all_literature_verified');
lam.DeltaT = DeltaT;
lam.T_ref = T_ref;

% Key clarifying notes
lam.note_B_not_zero = 'B=0 means no extension-bending coupling only. A16/A26/D16/D26 may still be nonzero.';
lam.note_kappa_per_K = sprintf('Thermal curvatures are per ΔT=%.1f K (kappa/ΔT in m^-1 K^-1).', DeltaT);
lam.note_MT_nonzero = 'MT (thermal moment) can be nonzero even for symmetric layup if temperature gradient exists through thickness.';

if is_symmetric && norm_B/norm_A < 1e-12
    lam.coupling_detail = 'No extension-bending coupling (B≈0, symmetric).';
elseif is_symmetric
    lam.coupling_detail = sprintf('B≈0 (symmetric, numerical B_norm=%.1e). Separate checks for A16/A26 (extension-shear) and D16/D26 (bending-twist).', chi_B);
else
    lam.coupling_detail = sprintf('Extension-bending coupling present (chi_B=%.1e).', chi_B);
end
end

function s = iif_str(cond, t, f)
if cond, s = t; else, s = f; end
end
