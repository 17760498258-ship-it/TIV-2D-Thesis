function lam = laminate_CLT_v21(layers, varargin)
% laminate_CLT_v21 — Classical Laminate Theory with ABD matrix (v21)
%
% [v21] Complete rewrite replacing the empirical cos⁴/0.3*alpha formulas
% with proper Classical Laminate Theory (CLT).
%
% THEORY:
%   Q    = reduced stiffness in material coordinates (plane stress)
%   Qbar = T⁻¹·Q·T⁻ᵀ  (transformed to laminate coordinates)
%   A    = Σ Qbar_k · (z_{k+1} - z_k)           [N/m]   extensional
%   B    = ½ Σ Qbar_k · (z²_{k+1} - z²_k)        [N]     coupling
%   D    = ⅓ Σ Qbar_k · (z³_{k+1} - z³_k)        [N·m]   bending
%   Nᵀ   = Σ Qbar_k · α_k · ΔT · t_k             [N/m]   thermal force
%   Mᵀ   = ½ Σ Qbar_k · α_k · ΔT · t_k · (z_k+z_{k+1}) [N] thermal moment
%
% INPUT:
%   layers — N×3 cell array: {angle_deg, thickness_mm, material_name}
%            e.g. {0, 0.1, 'CFRP'; 90, 0.1, 'CFRP'}
%   'FGM', [mat_top, mat_bottom, n_power] — FGM option
%
% OUTPUT:
%   lam — struct:
%     .A, .B, .D       — ABD matrices (3×3 each)
%     .NT, .MT         — thermal resultants (3×1 each) at ΔT=1K
%     .alpha_eff       — effective CTE vector [1/K] (αx, αy, αxy)
%     .E_eff_x, .E_eff_y — effective in-plane moduli [Pa]
%     .G_eff_xy        — effective shear modulus [Pa]
%     .nu_eff_xy       — effective Poisson ratio
%     .k_eff           — effective thermal conductivity [W/mK] (rule of mixtures)
%     .rho_eff         — effective density [kg/m³] (rule of mixtures)
%     .total_thickness — total laminate thickness [m]
%     .n_plies         — number of plies
%     .layup_desc      — human-readable description
%     .is_symmetric    — whether layup is symmetric
%     .is_balanced     — whether layup is balanced (±θ pairs)
%     .coupling_note   — assessment of B matrix coupling
%
% REFERENCE:
%   Jones RM. Mechanics of Composite Materials. 2nd ed., 1999.
%   Wu Jianchen (2021). TIV of beam/plate based on IGA.
%   Pandey & Pradyumna (2017). Composite Structures.

%% ── Parse input ──────────────────────────────────────────────────────
lam_type = 'laminate';
if ~isempty(varargin) && strcmpi(varargin{1}, 'FGM')
    lam_type = 'FGM';
end

switch lam_type
    case 'FGM'
        lam = compute_FGM_v21(layers);
    otherwise
        lam = compute_CLT_v21(layers);
end
end

%% ===== CLT core computation ===========================================
function lam = compute_CLT_v21(layers)

n_ply = size(layers, 1);

% ── Extract ply data ──────────────────────────────────────────────────
angles_deg = zeros(n_ply, 1);
t_mm       = zeros(n_ply, 1);
materials  = cell(n_ply, 1);

for i = 1:n_ply
    angles_deg(i) = layers{i, 1};
    t_mm(i)       = layers{i, 2};
    materials{i}  = layers{i, 3};
end
t_ply = t_mm * 1e-3;  % [m]
t_total = sum(t_ply);

% ── Get material properties for each ply ───────────────────────────────
E1  = zeros(n_ply, 1);  E2  = zeros(n_ply, 1);
G12 = zeros(n_ply, 1);  nu12 = zeros(n_ply, 1);
alpha1 = zeros(n_ply, 1);  alpha2 = zeros(n_ply, 1);
k_ply   = zeros(n_ply, 1);  rho_ply = zeros(n_ply, 1);

for i = 1:n_ply
    mt = material_database(materials{i}, 293);
    % [v21] CFRP needs orthotropic properties
    if contains(lower(materials{i}), 'cfrp')
        E1(i)  = 230e9;   % axial [Pa] — M60J fiber direction
        E2(i)  = 15e9;    % transverse [Pa]
        G12(i) = 5e9;     % shear [Pa]
        nu12(i) = 0.30;   % major Poisson
        alpha1(i) = -1.0e-6;  % axial CTE [/K]
        alpha2(i) = 25e-6;    % transverse CTE [/K]
    else
        % Isotropic material — decompose into orthotropic form
        E1(i)  = mt.E;
        E2(i)  = mt.E;
        G12(i) = mt.E / (2*(1+mt.nu));
        nu12(i) = mt.nu;
        alpha1(i) = mt.alpha;
        alpha2(i) = mt.alpha;
    end
    k_ply(i)   = mt.k;
    rho_ply(i) = mt.rho;
end
nu21 = nu12 .* E2 ./ E1;  % minor Poisson (reciprocity)

% ── Z-coordinates (from mid-plane) ─────────────────────────────────────
z_mid = t_total / 2;
z_k = zeros(n_ply + 1, 1);
z_k(1) = -z_mid;
for i = 1:n_ply
    z_k(i+1) = z_k(i) + t_ply(i);
end

% ── Initialize ABD matrices ───────────────────────────────────────────
A = zeros(3, 3);  B = zeros(3, 3);  D = zeros(3, 3);
NT = zeros(3, 1);  MT = zeros(3, 1);  % thermal at ΔT=1K

% ── Loop over plies ───────────────────────────────────────────────────
for k = 1:n_ply
    theta = angles_deg(k) * pi / 180;
    c = cos(theta);
    s = sin(theta);

    % ── Reduced stiffness Q in material coords ─────────────────────────
    denom = 1 - nu12(k)*nu21(k);
    Q11 = E1(k) / denom;
    Q22 = E2(k) / denom;
    Q12 = nu12(k) * E2(k) / denom;
    Q66 = G12(k);
    Q = [Q11, Q12,    0;
         Q12, Q22,    0;
           0,   0, Q66];

    % ── Transformation matrix T ────────────────────────────────────────
    T_mat = [ c^2,  s^2,  2*c*s;
              s^2,  c^2, -2*c*s;
             -c*s, c*s, c^2-s^2];

    % ── Qbar = T⁻¹·Q·T⁻ᵀ (using inverse of T transpose) ───────────────
    Tinv = [ c^2,  s^2, -2*c*s;
             s^2,  c^2,  2*c*s;
            c*s, -c*s, c^2-s^2];
    Qbar = Tinv * Q * Tinv';

    % ── Integrate through thickness ────────────────────────────────────
    z_top = z_k(k+1);
    z_bot = z_k(k);
    dz   = z_top - z_bot;             % t_k
    dz2  = (z_top^2 - z_bot^2) / 2;   % ∫z dz
    dz3  = (z_top^3 - z_bot^3) / 3;   % ∫z² dz

    A = A + Qbar * dz;
    B = B + Qbar * dz2;
    D = D + Qbar * dz3;

    % ── Thermal resultants ─────────────────────────────────────────────
    alpha_vec = [alpha1(k); alpha2(k); 0];  % material coords
    alpha_lam = Tinv * alpha_vec;             % laminate coords
    NT = NT + Qbar * alpha_lam * dz;
    MT = MT + Qbar * alpha_lam * dz2;         % ΔT=1K
end

% ── Effective in-plane engineering constants ───────────────────────────
A_inv = inv(A);
E_eff_x  = 1 / (t_total * A_inv(1,1));  % [Pa]
E_eff_y  = 1 / (t_total * A_inv(2,2));  % [Pa]
G_eff_xy = 1 / (t_total * A_inv(3,3));  % [Pa]
nu_eff_xy = -A_inv(1,2) / A_inv(1,1);

% ── Effective CTE ─────────────────────────────────────────────────────
alpha_eff_vec = A_inv * NT;  % [1/K] — αx, αy, αxy at ΔT=1K

% ── Equivalent isotropic properties (for 1D beam model compatibility) ──
alpha_eff_1d = alpha_eff_vec(1);  % axial CTE for beam

% ── Rule of mixtures for thermal conductivity and density ──────────────
k_eff   = sum(k_ply .* t_ply) / t_total;
rho_eff = sum(rho_ply .* t_ply) / t_total;

% ── Symmetry and balance checks ────────────────────────────────────────
% Symmetric: angles(z) = angles(-z)
is_symmetric = true;
for k = 1:floor(n_ply/2)
    if abs(angles_deg(k) - angles_deg(n_ply-k+1)) > 0.1 || ...
       abs(t_mm(k) - t_mm(n_ply-k+1)) > 1e-6
        is_symmetric = false;
        break;
    end
end

% Balanced: for every +θ ply there's a matching -θ ply (same count)
angle_counts = zeros(181, 1);  % indices 1→-90°, 91→0°, 181→+90°
for k = 1:n_ply
    idx = round(angles_deg(k)) + 91;
    idx = max(1, min(181, idx));
    angle_counts(idx) = angle_counts(idx) + 1;
end
is_balanced = true;
for a = 1:90  % check pairs -θ vs +θ (skip 0° at index 91)
    if angle_counts(91 - a) ~= angle_counts(91 + a)
        is_balanced = false;
        break;
    end
end

% ── Coupling assessment ───────────────────────────────────────────────
B_norm = norm(B) / max(norm(A)*t_total, 1e-15);
if B_norm < 1e-6
    coupling_note = 'No coupling (B ≈ 0) — symmetric layup';
elseif is_symmetric
    coupling_note = sprintf('B ≈ 0 (symmetric, numerical tolerance %.1e)', B_norm);
else
    coupling_note = sprintf('NON-ZERO B matrix (norm=%.2e) — stretch-bend coupling present', norm(B));
end

% ── Layup description ─────────────────────────────────────────────────
angle_str = '';
for i = 1:n_ply
    angle_str = [angle_str, sprintf('%d/', round(angles_deg(i)))]; %#ok<AGROW>
end
angle_str = angle_str(1:end-1);
if is_symmetric
    symmetry_note = 'symmetric';
else
    symmetry_note = 'unsymmetric';
end
layup_desc = sprintf('[%s] %d-ply %s, t=%.3fmm', ...
    angle_str, n_ply, symmetry_note, t_total*1000);

% ── Output assembly ───────────────────────────────────────────────────
lam.A = A;  lam.B = B;  lam.D = D;
lam.NT = NT;  lam.MT = MT;
lam.alpha_eff_vec = alpha_eff_vec;  % [αx; αy; αxy]
lam.alpha_eff_1d  = alpha_eff_1d;
lam.E_eff_x  = E_eff_x;
lam.E_eff_y  = E_eff_y;
lam.G_eff_xy = G_eff_xy;
lam.nu_eff_xy = nu_eff_xy;
lam.k_eff   = k_eff;
lam.rho_eff  = rho_eff;
lam.total_thickness = t_total;
lam.n_plies  = n_ply;
lam.layup_desc = layup_desc;
lam.is_symmetric = is_symmetric;
lam.is_balanced  = is_balanced;
lam.coupling_note = coupling_note;
lam.B_norm = B_norm;
lam.z_k = z_k;
lam.angles_deg = angles_deg;
end

%% ===== FGM power-law model ============================================
function lam = compute_FGM_v21(fgm_params)
mat_top    = fgm_params{1};
mat_bottom = fgm_params{2};
n_power    = fgm_params{3};

mt = material_database(mat_top, 293);
mb = material_database(mat_bottom, 293);

% Thickness integration
n_pts = 50;
z_pts = linspace(-0.5, 0.5, n_pts)';
Vf = (z_pts + 0.5).^n_power;

E_int   = mean(mb.E   + (mt.E - mb.E) .* Vf);
alpha_int = mean(mb.alpha + (mt.alpha - mb.alpha) .* Vf);
k_int   = mean(mb.k + (mt.k - mb.k) .* Vf);
rho_int = mean(mb.rho + (mt.rho - mb.rho) .* Vf);

lam.A = []; lam.B = []; lam.D = [];
lam.NT = []; lam.MT = [];
lam.alpha_eff_vec = [alpha_int; alpha_int; 0];
lam.alpha_eff_1d  = alpha_int;
lam.E_eff_x  = E_int;
lam.E_eff_y  = E_int;
lam.G_eff_xy = E_int / (2*(1+0.3));
lam.nu_eff_xy = 0.30;
lam.k_eff   = k_int;
lam.rho_eff  = rho_int;
lam.total_thickness = 0.0006;
lam.n_plies  = Inf;
lam.layup_desc = sprintf('FGM: %s→%s (n=%.1f)', mat_top, mat_bottom, n_power);
lam.is_symmetric = true;
lam.is_balanced  = true;
lam.coupling_note = 'FGM — through-thickness gradient, no discrete B matrix';
lam.B_norm = 0;
end
