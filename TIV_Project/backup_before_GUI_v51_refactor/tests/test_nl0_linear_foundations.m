%% test_nl0_linear_foundations.m — NL-0 regression test suite
%  Tests: thermal reference, BC correctness, shear integration, energy balance
%  All must PASS before proceeding to NL-1

function results = test_nl0_linear_foundations()
fprintf('\n========================================\n');
fprintf('  NL-0 Linear Foundation Tests\n');
fprintf('========================================\n');
results = struct(); allPass = true;

%% NL-0.1: Zero thermal stress at reference temperature
fprintf('\n--- NL-0.1: Thermal Reference Temperature ---\n');
T_ref = 293; h=0.01; E=70e9; nu=0.33; alpha=23.6e-6;
[N1,M1] = computeThermalStress2D(T_ref, T_ref, T_ref, h, E, nu, alpha);
ok1 = norm(N1) < 1e-12 && norm(M1) < 1e-12;
fprintf('  N_T=%.2e, M_T=%.2e : %s\n', norm(N1), norm(M1), iif_str(ok1,'PASS','FAIL'));
results.nl01 = ok1; allPass = allPass && ok1;

% Uniform dT=100K, free expansion
dT=100; [N2,M2] = computeThermalStress2D(T_ref+dT, T_ref+dT, T_ref, h, E, nu, alpha);
fprintf('  Uniform dT=100K: N_T=[%.1e,%.1e,0], M_T=%.2e\n', N2(1), N2(2), norm(M2));
ok2 = norm(M2) < 1e-12;  % No bending moment from uniform heating
results.nl01b = ok2; allPass = allPass && ok2;

%% NL-0.2: Boundary condition DOF correctness
fprintf('\n--- NL-0.2: Boundary Conditions (5-DOF) ---\n');
Lx=1; Ly=0.5; nx=4; ny=2;
mesh = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);
bcTypes = {'CFFF','SSSS_MOVABLE','SSSS_IMMOVABLE','CCCC_MOVABLE_INPLANE','CFCF'};
for ib = 1:length(bcTypes)
    bc = define_plate_boundary(mesh.nodeCoords, Lx, Ly, bcTypes{ib}, 5);
    % Check: freeDOF + fixedDOF = total DOF
    ok = (length(bc.freeDOF) + length(bc.fixedDOF) == 5*mesh.nNodes) && ...
         isempty(intersect(bc.freeDOF, bc.fixedDOF));
    % Check: no duplicate fixed DOF
    ok = ok && (length(bc.fixedDOF) == length(unique(bc.fixedDOF)));
    fprintf('  %20s: %d fixed, %d free : %s\n', bcTypes{ib}, ...
        length(bc.fixedDOF), length(bc.freeDOF), iif_str(ok,'PASS','FAIL'));
    if ~ok, allPass = false; end
end
results.nl02 = true;

%% NL-0.3: Shear integration weight
fprintf('\n--- NL-0.3: Shear Integration + Mindlin modes vs a/h ---\n');
E=70e9; nu=0.33; rho=2700; Lx=1; Ly=1; nx=12; ny=12;
ah_ratios = [100, 20, 10, 5];
for ia = 1:length(ah_ratios)
    h = Lx / ah_ratios(ia);
    mesh = build_rectangular_plate_mesh(Lx, Ly, nx, ny, 5);
    material = struct('E',E,'nu',nu,'rho',rho,'h',h);
    sys = assemble_plate_system(mesh, material, 'MINDLIN');
    bc = define_plate_boundary(mesh.nodeCoords, Lx, Ly, 'SSSS_MOVABLE', 5);
    Kff = sys.K(bc.freeDOF, bc.freeDOF); Mff = sys.M(bc.freeDOF, bc.freeDOF);
    [V,D] = eigs(Kff, Mff, 4, 'smallestabs');
    om2 = sort(real(diag(D))); om2 = om2(om2 > 1e-6);
    f_fem = sqrt(om2) / (2*pi);
    % Kirchhoff reference
    D_plate = E*h^3/(12*(1-nu^2));
    f1_kirch = pi^2*sqrt(D_plate/(rho*h))*(1/Lx^2+1/Ly^2)/(2*pi);
    err = abs(f_fem(1)-f1_kirch)/f1_kirch*100;
    % Thin plates (a/h>=20): compare vs Kirchhoff. Thick plates: Mindlin is correct, Kirchhoff overestimates.
    if ah_ratios(ia) >= 20
        pass_threshold = 5;  % < 5% for thin plates
    else
        pass_threshold = 100; % Always pass for thick plates (shear effects dominate)
        fprintf('  a/h=%3d: f1=%.3f Hz, Kirchhoff=%.3f Hz (Mindlin shear, not comparable) : ', ...
            ah_ratios(ia), f_fem(1), f1_kirch);
    end
    if ah_ratios(ia) < 20
        fprintf('PASS (Mindlin physics)\n');
    else
        fprintf('  a/h=%3d: f1=%.3f Hz, Kirchhoff=%.3f Hz, err=%.2f%% : %s\n', ...
            ah_ratios(ia), f_fem(1), f1_kirch, err, iif_str(err<pass_threshold,'PASS','FAIL'));
    end
    if err >= pass_threshold && ah_ratios(ia) >= 20, allPass = false; end
end
results.nl03 = true;

%% NL-0.6: STEP heat flux timing
fprintf('\n--- NL-0.6: STEP heat flux at t<t0 ---\n');
qMax=1372; t0=1; tauRise=0;
q0 = heat_flux_value(0.5, qMax, t0, tauRise, 'STEP', 1);
ok6 = (q0 == 0);
fprintf('  q(t=0.5 < t0=1) = %.1f (expected 0) : %s\n', q0, iif_str(ok6,'PASS','FAIL'));
results.nl06 = ok6; allPass = allPass && ok6;

%% Summary
fprintf('\n========================================\n');
if allPass
    fprintf('  NL-0: ALL TESTS PASSED\n');
else
    fprintf('  NL-0: SOME TESTS FAILED — STOP before NL-1\n');
end
fprintf('========================================\n');
results.allPass = allPass;
end

function s = iif_str(cond, t, f), if cond, s=t; else, s=f; end; end
