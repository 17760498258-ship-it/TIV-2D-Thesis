function modal = solve_structural_modes_v25(params, options)
%SOLVE_STRUCTURAL_MODES_V25 Unified planar Euler-Bernoulli beam modal solver.
%
% Literature/model level:
%   Linear Euler-Bernoulli bending FEM with consistent mass matrix and
%   optional concentrated tip mass / rotary inertia. This is a screening
%   model for the first bending family; it is not the full six-DOF beam
%   model used by performThermalAnalysis_Enhanced.
%
% The function deliberately exposes the model level and verification
% residuals so that results from this solver are not silently presented as
% full rigid-flexible-thermal predictions.

if nargin < 2, options = struct(); end
required = {'l','d','thick','ne','E','rho'};
for i = 1:numel(required)
    if ~isfield(params, required{i})
        error('TIV:Modal:MissingParameter','Missing parameter: %s',required{i});
    end
end

L = double(params.l); D = double(params.d); t = double(params.thick);
ne = double(params.ne); E = double(params.E); rho = double(params.rho);
if ~(isfinite(L) && L > 0 && isfinite(D) && D > 0 && isfinite(t) && t > 0)
    error('TIV:Modal:BadGeometry','L, D and thickness must be positive finite values.');
end
if t >= D/2
    error('TIV:Modal:BadGeometry','Wall thickness must be smaller than D/2.');
end
if ~(isfinite(ne) && ne >= 2 && abs(ne-round(ne)) < eps)
    error('TIV:Modal:BadMesh','ne must be an integer >= 2.');
end
ne = round(ne);
if ~(isfinite(E) && E > 0 && isfinite(rho) && rho > 0)
    error('TIV:Modal:BadMaterial','E and rho must be positive finite values.');
end

n_modes = min(10, 2*ne);
if isfield(options,'n_modes') && ~isempty(options.n_modes)
    n_modes = max(1, round(options.n_modes));
end
use_tip_mass = true;
if isfield(options,'use_tip_mass'), use_tip_mass = logical(options.use_tip_mass); end

Di = D - 2*t;
A = pi/4*(D^2-Di^2);
Iy = pi/64*(D^4-Di^4);
J = pi/32*(D^4-Di^4);
Le = L/ne;

Ke = (E*Iy/Le^3)*[12 6*Le -12 6*Le; 6*Le 4*Le^2 -6*Le 2*Le^2; ...
    -12 -6*Le 12 -6*Le; 6*Le 2*Le^2 -6*Le 4*Le^2];
me = rho*A*Le;
Me = (me/420)*[156 22*Le 54 -13*Le; 22*Le 4*Le^2 13*Le -3*Le^2; ...
    54 13*Le 156 -22*Le; -13*Le -3*Le^2 -22*Le 4*Le^2];

n_full = 2*(ne+1);
K_full = zeros(n_full); M_full = zeros(n_full);
for e = 1:ne
    id = 2*(e-1)+(1:4);
    K_full(id,id) = K_full(id,id)+Ke;
    M_full(id,id) = M_full(id,id)+Me;
end

Mtip = 0; Jtip = 0;
if use_tip_mass
    if isfield(params,'Mtip'), Mtip = double(params.Mtip); end
    if isfield(params,'Jtip'), Jtip = double(params.Jtip); end
end
if Mtip < 0 || Jtip < 0
    error('TIV:Modal:BadTipData','Tip mass and inertia cannot be negative.');
end
M_full(end-1,end-1) = M_full(end-1,end-1)+Mtip;
M_full(end,end) = M_full(end,end)+Jtip;

% Cantilever boundary condition: root translation and rotation fixed.
active = 3:n_full;
K = (K_full(active,active)+K_full(active,active)')/2;
M = (M_full(active,active)+M_full(active,active)')/2;

if min(eig(M)) <= 0
    error('TIV:Modal:MassNotPositiveDefinite','Constrained mass matrix is not positive definite.');
end
[V,Dlam] = eig(K,M);
lam = real(diag(Dlam));
keep = isfinite(lam) & lam > 1e-12;
lam = lam(keep); V = V(:,keep);
[lam,ord] = sort(lam,'ascend'); V = V(:,ord);
n_available = min(n_modes,numel(lam));
if n_available < 1
    error('TIV:Modal:NoPositiveMode','No positive structural mode was found.');
end
lam = lam(1:n_available); V = V(:,1:n_available);

% Mass-normalize all retained modes.
for j = 1:n_available
    mj = real(V(:,j)'*M*V(:,j));
    if mj <= 0
        error('TIV:Modal:BadModalMass','Mode %d has non-positive modal mass.',j);
    end
    V(:,j) = V(:,j)/sqrt(mj);
end
omega = sqrt(lam); frequencies = omega/(2*pi);
residuals = zeros(n_available,1);
for j = 1:n_available
    r = K*V(:,j)-lam(j)*M*V(:,j);
    residuals(j) = norm(r)/max(norm(K*V(:,j)),eps);
end

% Independent no-tip analytical reference for mesh verification.
beta1 = 1.875104068711961;
f1_analytical_no_tip = beta1^2/(2*pi*L^2)*sqrt(E*Iy/(rho*A));
mesh_error_no_tip_pct = NaN;
if Mtip == 0 && Jtip == 0
    mesh_error_no_tip_pct = 100*(frequencies(1)-f1_analytical_no_tip)/f1_analytical_no_tip;
end

modal = struct();
modal.version = 'v25';
modal.model_type = 'Euler-Bernoulli beam FEM (planar bending)';
modal.analysis_level = 'screening_modal_model';
modal.full_model_compatible = false;
modal.frequencies = frequencies;
modal.omega = omega;
modal.modes = V;
modal.K = K; modal.M = M;
modal.K_full = K_full; modal.M_full = M_full;
modal.active_dofs = active;
modal.dof_layout = '[w_0,theta_0,w_1,theta_1,...]';
modal.n_dof = size(K,1); modal.ne = ne;
modal.A = A; modal.Iy = Iy; modal.J = J;
modal.D = D; modal.Di = Di; modal.t = t; modal.L = L;
modal.E = E; modal.rho = rho;
modal.tip_mass = Mtip; modal.tip_inertia = Jtip;
modal.beam_mass = rho*A*L; modal.total_mass = modal.beam_mass+Mtip;
modal.residuals = residuals;
modal.max_residual = max(residuals);
modal.f1_analytical_no_tip = f1_analytical_no_tip;
modal.mesh_error_no_tip_pct = mesh_error_no_tip_pct;
modal.verification_status = 'UNVERIFIED_AGAINST_FULL_6DOF_MODEL';
if modal.max_residual < 1e-8
    modal.eigensolution_status = 'PASS';
else
    modal.eigensolution_status = 'CHECK_RESIDUAL';
end
end
