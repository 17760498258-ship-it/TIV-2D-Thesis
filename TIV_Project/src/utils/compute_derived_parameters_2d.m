%% compute_derived_parameters_2d.m — Derived plate parameters (SI units, v5.1)
%  Single source of truth for all derived quantities.
%  Input: caseDef (in SI) or raw values
%  Output: derived struct with computed quantities in SI

function derived = compute_derived_parameters_2d(caseDef)
% Extract SI inputs
if isfield(caseDef,'geometry')
    Lx = caseDef.geometry.Lx;
    Ly = caseDef.geometry.Ly;
    h  = caseDef.geometry.h;
else
    Lx = caseDef.Lx; Ly = caseDef.Ly; h = caseDef.h;
end
if isfield(caseDef,'mesh')
    nx = caseDef.mesh.nx; ny = caseDef.mesh.ny;
elseif isfield(caseDef,'geometry')
    nx = caseDef.geometry.nx; ny = caseDef.geometry.ny;
else
    nx = caseDef.nx; ny = caseDef.ny;
end
if isfield(caseDef,'material')
    E   = caseDef.material.E;
    nu  = caseDef.material.nu;
    rho = caseDef.material.rho;
    if isfield(caseDef.material,'k'), k = caseDef.material.k;
    elseif isfield(caseDef.material,'kx'), k = caseDef.material.kx;
    else, k = 0.6; end
    if isfield(caseDef.material,'cp'), cp = caseDef.material.cp;
    elseif isfield(caseDef.material,'c'), cp = caseDef.material.c;
    else, cp = 1000; end
else
    E = caseDef.E; nu = caseDef.nu; rho = caseDef.rho;
    k = caseDef.k; cp = caseDef.c;
end

% Geometry
derived.area        = Lx * Ly;
derived.aspectRatio = Lx / Ly;
derived.nElements   = nx * ny;
derived.nNodes      = (nx + 1) * (ny + 1);
derived.nDOF        = 5 * derived.nNodes;  % Mindlin 5-DOF
derived.dx          = Lx / nx;
derived.dy          = Ly / ny;

% Material
derived.G  = E / (2 * (1 + nu));
derived.D  = E * h^3 / (12 * (1 - nu^2));
derived.surfaceDensity = rho * h;
derived.plateMass      = rho * h * Lx * Ly;

% Thermal
derived.thermalDiffusivity = k / (rho * cp);
derived.tauThickness       = h^2 / max(derived.thermalDiffusivity, eps);
derived.tauHalfThickness   = (h/2)^2 / max(derived.thermalDiffusivity, eps);

% Dimensionless
derived.LxOverH = Lx / max(h, eps);
derived.LyOverH = Ly / max(h, eps);
derived.elementAspectRatio = derived.dx / max(derived.dy, eps);

% Plate regime estimate
if derived.LxOverH > 100
    derived.estimatedPlateRegime = 'THIN_PLATE';
elseif derived.LxOverH > 20
    derived.estimatedPlateRegime = 'MODERATELY_THICK';
else
    derived.estimatedPlateRegime = 'THICK_PLATE';
end

% Derived SI values struct (complete)
derived.SI = derived;
end
