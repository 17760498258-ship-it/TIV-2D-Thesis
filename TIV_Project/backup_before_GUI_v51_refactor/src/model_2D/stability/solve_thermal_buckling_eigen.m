%% solve_thermal_buckling_eigen.m — Eigenvalue thermal buckling analysis (NL-2)
%  (K_L + lambda * K_geo_ref) * phi = 0
%  lambda_cr = critical load multiplier for reference temperature field shape.
%  DeltaT_cr_equivalent = lambda_cr * DeltaT_ref_shape.
%
%  Theory: Bathe (1996) Ch.6, Crisfield (1991) Vol.2 Ch.15

function buckling = solve_thermal_buckling_eigen(K_L, K_geo_ref, bc, thermalState, options)
if nargin < 5, options = struct(); end
if ~isfield(options,'nModes'), options.nModes = 6; end
if ~isfield(options,'T_ref'), options.T_ref = 293; end

fprintf('\n========================================\n');
fprintf('  Thermal Buckling Eigenvalue Analysis\n');
fprintf('========================================\n');

freeDOF = bc.freeDOF;
K_L_ff = K_L(freeDOF, freeDOF);
K_geo_ff = K_geo_ref(freeDOF, freeDOF);

% Solve generalized eigenvalue problem
[V, D] = eigs(K_L_ff, -K_geo_ff, options.nModes, 'smallestabs');
lambda_all = real(diag(D));

% Filter: keep finite, real, positive critical multipliers
valid = isfinite(lambda_all) & imag(lambda_all) == 0 & lambda_all > 0;
lambda_cr_all = lambda_all(valid);
[lambda_cr_all, idx] = sort(lambda_cr_all);
phi_cr_all = V(freeDOF, valid);
phi_cr_all = phi_cr_all(:, idx);

if isempty(lambda_cr_all)
    warning('solve_thermal_buckling_eigen: No positive buckling multipliers found');
    buckling.lambda_cr = NaN;
    buckling.DeltaT_cr = NaN;
    return;
end

% Critical multiplier
lambda_cr = lambda_cr_all(1);
phi_cr = phi_cr_all(:,1);

% Equivalent critical temperature
DeltaT_ref = max(abs(thermalState.T_top(:) - options.T_ref));
DeltaT_cr = lambda_cr * DeltaT_ref;

% Expand critical mode to full DOF
phi_full = zeros(length(K_L), 1);
phi_full(freeDOF) = phi_cr;

fprintf('  lambda_cr = %.4f\n', lambda_cr);
fprintf('  DeltaT_cr = %.2f K (reference shape max dT=%.1f K)\n', DeltaT_cr, DeltaT_ref);
fprintf('  First %d positive multipliers: %s\n', min(5,length(lambda_cr_all)), ...
    mat2str(lambda_cr_all(1:min(5,end))',4));

buckling = struct();
buckling.lambda_cr = lambda_cr;
buckling.DeltaT_cr = DeltaT_cr;
buckling.DeltaT_ref_shape = DeltaT_ref;
buckling.lambda_spectrum = lambda_cr_all;
buckling.phi_cr = phi_full;
buckling.phi_cr_free = phi_cr;
buckling.nModes = options.nModes;
buckling.boundaryType = bc.type;
buckling.status = 'OK';
end
