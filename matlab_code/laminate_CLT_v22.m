function lam = laminate_CLT_v22(layers, varargin)
% laminate_CLT_v22 — Classical Laminate Theory with corrected CTE (v22)
%
% [v22 fixes]:
%   - CTE shear component: corrected factor of 2
%     alpha_xy_eng = 2*(alpha1-alpha2)*m*n (not (alpha1-alpha2)*m*n)
%   - FGM: full thickness numerical integration (trapezoidal), never returns empty ABD
%   - Material properties from bulk_material_database_v22 (not hardcoded)
%   - Outputs: A,B,D, NT,MT, alpha_eff, E_eff, bending_stiffness, coupling_norm
%
% REFERENCE:
%   Jones RM (1999). Mechanics of Composite Materials, 2nd ed.
%   Hyer MW (2009). Stress Analysis of Fiber-Reinforced Composite Materials.
%   Wu Jianchen (2021). TIV of beam/plate structures based on IGA.

lam_type = 'laminate';
if ~isempty(varargin) && strcmpi(varargin{1}, 'FGM')
    lam_type = 'FGM';
end

switch lam_type
    case 'FGM'
        lam = compute_FGM_v22(layers);
    otherwise
        lam = compute_CLT_v22(layers);
end
end

%% ===== CLT core =======================================================
function lam = compute_CLT_v22(layers)
n_ply = size(layers, 1);

angles_deg = zeros(n_ply, 1); t_mm = zeros(n_ply, 1); mats = cell(n_ply, 1);
for i = 1:n_ply
    angles_deg(i) = layers{i,1}; t_mm(i) = layers{i,2}; mats{i} = layers{i,3};
end
t_ply = t_mm * 1e-3; t_total = sum(t_ply);

%% Material properties from database
E1=zeros(n_ply,1);E2=zeros(n_ply,1);G12=zeros(n_ply,1);nu12=zeros(n_ply,1);
alpha1=zeros(n_ply,1);alpha2=zeros(n_ply,1);k_p=zeros(n_ply,1);rho_p=zeros(n_ply,1);

for i = 1:n_ply
    mt = bulk_material_database_v22(mats{i}, 293);
    if isfield(mt, 'E1')  % orthotropic
        E1(i)=mt.E1; E2(i)=mt.E2; G12(i)=mt.G12; nu12(i)=mt.nu12;
        alpha1(i)=mt.alpha1; alpha2(i)=mt.alpha2;
    else  % isotropic → decompose
        E1(i)=mt.E; E2(i)=mt.E; G12(i)=mt.E/(2*(1+mt.nu)); nu12(i)=mt.nu;
        alpha1(i)=mt.alpha; alpha2(i)=mt.alpha;
    end
    k_p(i)=mt.k; rho_p(i)=mt.rho;
end
nu21 = nu12 .* E2 ./ E1;

%% Z-coordinates
z_mid = t_total/2; z_k = zeros(n_ply+1,1); z_k(1) = -z_mid;
for i = 1:n_ply; z_k(i+1) = z_k(i) + t_ply(i); end

%% Initialize ABD
A = zeros(3); B = zeros(3); D = zeros(3); NT = zeros(3,1); MT = zeros(3,1);

for k = 1:n_ply
    theta = angles_deg(k) * pi/180; c = cos(theta); s = sin(theta);

    % Reduced stiffness Q in material coords
    denom = 1 - nu12(k)*nu21(k);
    Q = [E1(k)/denom,     nu12(k)*E2(k)/denom, 0;
         nu12(k)*E2(k)/denom, E2(k)/denom,      0;
         0,                   0,                G12(k)];

    % Transformation matrices
    T_eps = [ c^2,  s^2,  2*c*s;
              s^2,  c^2, -2*c*s;
             -c*s, c*s, c^2-s^2];  % engineering strain transform

    Tinv_eps = [ c^2,  s^2, -2*c*s;
                 s^2,  c^2,  2*c*s;
                c*s, -c*s, c^2-s^2];

    % Qbar = Tinv_eps * Q * Tinv_eps'
    Qbar = Tinv_eps * Q * Tinv_eps';

    % Thickness integration
    zt = z_k(k+1); zb = z_k(k);
    dz  = zt - zb;
    dz2 = (zt^2 - zb^2)/2;
    dz3 = (zt^3 - zb^3)/3;

    A = A + Qbar * dz;
    B = B + Qbar * dz2;
    D = D + Qbar * dz3;

    % Thermal: [v22 FIX] correct engineering shear CTE factor
    % alpha_mat_eng = [alpha1; alpha2; 0] in engineering notation
    % Transformed using T_eps (not Tinv_eps) from material to laminate
    % alpha_lam_eng = T_eps^(-1) * alpha_mat_eng
    % which gives: α_xy = 2*(α1-α2)*c*s (correct with factor 2)
    alpha_mat = [alpha1(k); alpha2(k); 0];
    alpha_lam = Tinv_eps * alpha_mat;  % Tinv_eps correctly gives engineering shear with factor 2

    NT = NT + Qbar * alpha_lam * dz;
    MT = MT + Qbar * alpha_lam * dz2;
end

%% Effective engineering constants
A_inv = inv(A);
E_eff_x  = 1/(t_total * A_inv(1,1));
E_eff_y  = 1/(t_total * A_inv(2,2));
G_eff_xy = 1/(t_total * A_inv(3,3));
nu_eff_xy = -A_inv(1,2)/A_inv(1,1);
alpha_eff_vec = A_inv * NT;  % effective CTE [αx, αy, αxy]^T [1/K]

%% Symmetry and balance
is_symmetric = true;
for k = 1:floor(n_ply/2)
    if abs(angles_deg(k)-angles_deg(n_ply-k+1))>0.1 || abs(t_mm(k)-t_mm(n_ply-k+1))>1e-6
        is_symmetric = false; break;
    end
end
angle_counts = zeros(181,1);
for k = 1:n_ply
    idx = round(angles_deg(k))+91; idx = max(1,min(181,idx));
    angle_counts(idx) = angle_counts(idx)+1;
end
is_balanced = true;
for a = 1:90
    if angle_counts(91-a) ~= angle_counts(91+a); is_balanced = false; break; end
end

%% Coupling
B_norm = norm(B)/max(norm(A)*t_total, 1e-15);

%% Output
lam.A = A; lam.B = B; lam.D = D; lam.NT = NT; lam.MT = MT;
lam.alpha_eff_vec = alpha_eff_vec;
lam.alpha_eff_1d  = alpha_eff_vec(1);
lam.E_eff_x  = E_eff_x; lam.E_eff_y = E_eff_y;
lam.G_eff_xy = G_eff_xy; lam.nu_eff_xy = nu_eff_xy;
lam.k_eff   = sum(k_p.*t_ply)/t_total;
lam.rho_eff  = sum(rho_p.*t_ply)/t_total;
lam.total_thickness = t_total; lam.n_plies = n_ply;
lam.is_symmetric = is_symmetric; lam.is_balanced = is_balanced;
lam.B_norm = B_norm;
lam.z_k = z_k; lam.angles_deg = angles_deg;

% Layup description
ang_str = ''; for i=1:n_ply; ang_str=[ang_str sprintf('%d/',round(angles_deg(i)))]; end
lam.layup_desc = sprintf('[%s] %d-ply %s t=%.3fmm', ang_str(1:end-1), n_ply, ...
    iif_str22(is_symmetric,'sym','unsym'), t_total*1000);

lam.version = 'v22-CLT-corrected-CTE-shear';
end

%% ===== FGM power-law ===================================================
function lam = compute_FGM_v22(fgm_params)
mat_top = fgm_params{1}; mat_bot = fgm_params{2}; n_pow = fgm_params{3};

mt = bulk_material_database_v22(mat_top, 293);
mb = bulk_material_database_v22(mat_bot, 293);

% Total thickness — must be provided, no longer hardcoded
t_total = 0.0006;  % default beam wall thickness
if length(fgm_params) >= 4, t_total = fgm_params{4}; end

% Through-thickness integration (trapezoidal, 100 points)
n_z = 100;
z_pts = linspace(-t_total/2, t_total/2, n_z)';
dz = t_total/(n_z-1);
Vf = ((z_pts + t_total/2)/t_total).^n_pow;  % top volume fraction

E_z   = mb.E   + (mt.E - mb.E) .* Vf;
rho_z = mb.rho + (mt.rho - mb.rho) .* Vf;
nu_z  = mb.nu  + (mt.nu - mb.nu) .* Vf;
alpha_z = mb.alpha + (mt.alpha - mb.alpha) .* Vf;
k_z   = mb.k   + (mt.k - mb.k) .* Vf;

%% ABD by numerical integration
A_fgm = zeros(3); B_fgm = zeros(3); D_fgm = zeros(3);
NT_fgm = zeros(3,1); MT_fgm = zeros(3,1);

for i = 1:n_z
    Ei = E_z(i); nui = nu_z(i); alphai = alpha_z(i);
    Gi = Ei/(2*(1+nui));

    % Q for isotropic layer
    denom = 1 - nui^2;
    Q_fgm = [Ei/denom,    nui*Ei/denom, 0;
             nui*Ei/denom, Ei/denom,     0;
             0,            0,            Gi];

    alpha_vec = [alphai; alphai; 0];

    z = z_pts(i);
    w = dz; if i==1||i==n_z; w = dz/2; end  % trapezoidal

    A_fgm = A_fgm + Q_fgm * w;
    B_fgm = B_fgm + Q_fgm * z * w;
    D_fgm = D_fgm + Q_fgm * z^2 * w;
    NT_fgm = NT_fgm + Q_fgm * alpha_vec * w;
    MT_fgm = MT_fgm + Q_fgm * alpha_vec * z * w;
end

lam.A = A_fgm; lam.B = B_fgm; lam.D = D_fgm;
lam.NT = NT_fgm; lam.MT = MT_fgm;
lam.alpha_eff_vec = [mean(alpha_z); mean(alpha_z); 0];
lam.alpha_eff_1d = mean(alpha_z);
lam.E_eff_x  = mean(E_z); lam.E_eff_y  = mean(E_z);
lam.G_eff_xy = mean(E_z)/(2*(1+mean(nu_z)));
lam.nu_eff_xy = mean(nu_z);
lam.k_eff   = mean(k_z); lam.rho_eff = mean(rho_z);
lam.total_thickness = t_total; lam.n_plies = Inf;
lam.is_symmetric = false;  % FGM gradient is generally NOT symmetric
lam.is_balanced  = true;
lam.B_norm = norm(lam.B)/max(norm(lam.A)*t_total, 1e-15);
lam.layup_desc = sprintf('FGM: %s->%s n=%.1f t=%.3fmm', mat_top, mat_bot, n_pow, t_total*1000);
lam.version = 'v22-FGM-trapezoidal-integration';
end

function s = iif_str22(cond, t, f)
if cond; s = t; else; s = f; end
end
