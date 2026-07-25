%% test_thermal_buckling_ssss_immovable.m — SSSS immovable plate thermal buckling (NL-2)
%  Reference: Timoshenko & Gere (1961) — simply-supported plate under uniform
%  in-plane compression. Critical N_cr = 4*pi^2*D/b^2 for square plate.
%  Equivalent DeltaT_cr = N_cr / (E*alpha*h) for immovable edges.

function results = test_thermal_buckling_ssss_immovable()
fprintf('\n========================================\n');
fprintf('  SSSS Immovable Thermal Buckling Test\n');
fprintf('========================================\n');

Lx=1; Ly=1; h=0.01; nx=8; ny=8;
E=70e9; nu=0.33; rho=2700; alpha=23.6e-6;

mesh = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);
material = struct('E',E,'nu',nu,'rho',rho,'h',h,'alpha',alpha);
bc = define_plate_boundary(mesh.nodeCoords, Lx, Ly, 'SSSS_IMMOVABLE', 5);

% Reference: uniform dT creates in-plane compression in immovable plate
% N_cr = 4*pi^2*D/b^2, where D = E*h^3/(12*(1-nu^2))
% DeltaT_cr = N_cr*(1-nu)/(E*alpha*h) (biaxial compression)
D_plate = E*h^3/(12*(1-nu^2));
N_cr_theory = 4*pi^2*D_plate/Ly^2;  % biaxial N_cr for square plate
DeltaT_cr_theory = N_cr_theory*(1-nu)/(E*alpha*h);
fprintf('  Theoretical N_cr=%.1e N/m, DeltaT_cr=%.1f K\n', N_cr_theory, DeltaT_cr_theory);

% Linear stiffness
sys = assemble_plate_system(mesh, material, 'MINDLIN');
K_L = sys.K; M = sys.M;

% Apply uniform temperature rise as reference shape
dT_ref = 100;  % Reference dT for shape (not the critical value)
T_top = ones(mesh.nNodes,1) * (293 + dT_ref);
T_bot = ones(mesh.nNodes,1) * (293 + dT_ref);

% Solve prebuckling state
thermalState = struct('T_top',T_top,'T_bot',T_bot,'T_ref',293);
[U_pre, converged] = solve_prebuckling_state(mesh, material, thermalState, bc);
fprintf('  Prebuckling: converged=%d, max|U|=%.3e m\n', converged, max(abs(U_pre)));

% Geometric stiffness from prebuckling state
[K_geo, geo_state] = compute_thermal_geometric_stiffness(mesh, U_pre, thermalState, material, bc);
fprintf('  K_geo assembled: sym=%.2e\n', norm(K_geo-K_geo','fro')/max(norm(K_geo,'fro'),eps));

% Buckling eigenvalue analysis
buckling = solve_thermal_buckling_eigen(K_L, K_geo, bc, thermalState);

DeltaT_cr_fem = buckling.DeltaT_cr;
err = abs(DeltaT_cr_fem - DeltaT_cr_theory)/DeltaT_cr_theory*100;
fprintf('  FEM DeltaT_cr=%.1f K, Theory=%.1f K, err=%.1f%%\n', DeltaT_cr_fem, DeltaT_cr_theory, err);

% Frequency softening
if ~isnan(buckling.lambda_cr)
    f0 = solve_prestressed_modes(K_L, M, sparse(size(K_L,1),size(K_L,1)), bc);
    f_T = solve_prestressed_modes(K_L, M, K_geo, bc);
    fprintf('  f1(0)=%.3f Hz, f1(dT=%.0fK)=%.3f Hz, ratio=%.4f\n', ...
        f0.f1, dT_ref, f_T.f1, f_T.f1/max(f0.f1,eps));
end

results = struct();
results.N_cr_theory = N_cr_theory;
results.DeltaT_cr_theory = DeltaT_cr_theory;
results.DeltaT_cr_fem = DeltaT_cr_fem;
results.error_pct = err;
results.buckling = buckling;
results.passed = (err < 5.0);

if results.passed
    fprintf('  OVERALL: PASS (err=%.1f%% < 5%%)\n', err);
else
    fprintf('  OVERALL: FAIL (err=%.1f%% >= 5%%)\n', err);
end
end
function s=iif_str(c,t,f), if c, s=t; else, s=f; end; end
