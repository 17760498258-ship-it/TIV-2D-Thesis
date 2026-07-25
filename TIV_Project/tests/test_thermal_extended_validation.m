function results = test_thermal_extended_validation()
fprintf('========================================\n');
fprintf('  EXTENDED THERMAL VALIDATION\n');
fprintf('========================================\n');
results = struct(); allPass = true;

%% 1. Extended radiation Jacobian (20 tests, 3 meshes, step scan)
fprintf('\n--- Radiation Jacobian Extended ---\n');
meshes = {build_rectangular_plate_mesh(0.5,0.3,4,2,5), ...
          build_rectangular_plate_mesh(0.5,0.3,6,3,5), ...
          build_rectangular_plate_mesh(0.5,0.3,8,4,5)};
epsVals = [1e-4 1e-5 1e-6 1e-7 1e-8];
rng(123); maxErr = 0; maxSymErr = 0;
for im = 1:3; mesh = meshes{im};
    for it = 1:20
        T = 100 + 400 * rand(mesh.nNodes, 1);
        [~, J, ~] = assemble_surface_radiation_q4(mesh, T, 0.7, 5.67e-8, 4);
        symErr = norm(J-J','fro')/max(norm(J,'fro'),1);
        maxSymErr = max(maxSymErr, symErr);
        p = randn(mesh.nNodes, 1); p = p/norm(p);
        bestErr = inf;
        for ie = 1:length(epsVals)
            ep = epsVals(ie);
            [Rp, ~, ~] = assemble_surface_radiation_q4(mesh, T+ep*p, 0.7, 5.67e-8, 4);
            [Rm, ~, ~] = assemble_surface_radiation_q4(mesh, T-ep*p, 0.7, 5.67e-8, 4);
            err = norm(J*p - (Rp-Rm)/(2*ep)) / max(norm((Rp-Rm)/(2*ep)), eps);
            bestErr = min(bestErr, err);
        end
        maxErr = max(maxErr, bestErr);
    end
end
results.J_symmetry = maxSymErr;
results.J_maxErr = maxErr;
fprintf('  Symmetry: %.2e (limit 1e-12)\n', maxSymErr);
fprintf('  Max FD error: %.2e (limit 1e-6)\n', maxErr);
okJ = maxSymErr < 1e-12 && maxErr < 1e-6;
fprintf('  Jacobian: %s\n', iif_str(okJ,'PASS','FAIL'));
allPass = allPass && okJ;

%% 2. Uniform heating patch
fprintf('\n--- Uniform Heating Patch ---\n');
p.geometry.Lx=1; p.geometry.Ly=0.5; p.geometry.h=0.005;
p.geometry.nx=10; p.geometry.ny=5; p.geometry.BC='cantilever';
p.material.E=8e9; p.material.rho=1800; p.material.nu=0.3;
p.material.alpha=40e-6; p.material.k=0.6; p.material.c=1000;
p.material.epsilon=0.7; p.material.zeta=0.03;
p.thermal.heat_mode='ramp'; p.thermal.I_max=1400;
p.thermal.tau_r=8; p.thermal.sun_angle=0; p.thermal.T0=293;
p.solver.dt=0.05; p.solver.t_end=1;
try
    R = run_tiv_2d_case(p);
    T_top_end = R.thermal.T_top(:,end);
    T_bot_end = R.thermal.T_bot(:,end);
    span_top = max(T_top_end) - min(T_top_end);
    span_bot = max(T_bot_end) - min(T_bot_end);
    results.span_top = span_top;
    results.span_bot = span_bot;
    fprintf('  span(Ttop)=%.2e K, span(Tbot)=%.2e K\n', span_top, span_bot);
    okU = span_top < 1e-5 && span_bot < 1e-5;
    fprintf('  Uniform patch: %s\n', iif_str(okU,'PASS','FAIL'));
    allPass = allPass && okU;
catch ME
    fprintf('  Uniform patch: ERROR %s\n', ME.message);
    allPass = false;
end

%% 3. Thermal energy balance
fprintf('\n--- Thermal Energy Balance ---\n');
try
    therm = R.thermal;
    nSteps = length(R.t_vec);
    dt = R.t_vec(2) - R.t_vec(1);
    C_T = R.thermal_sys.C_T;
    P_stored = zeros(1,nSteps-1);
    for n = 1:nSteps-1
        dT = therm.T_field(:,n+1) - therm.T_field(:,n);
        P_stored(n) = sum(C_T * dT) / dt;
    end
    P_absorbed = R.heatFluxTimeHistory * 0.5 * R.mesh.dx * R.mesh.dy * R.mesh.nElem;
    T_top_mid = (therm.T_top(:,1:end-1) + therm.T_top(:,2:end))/2;
    T_bot_mid = (therm.T_bot(:,1:end-1) + therm.T_bot(:,2:end))/2;
    P_rad_top = zeros(1,nSteps-1); P_rad_bot = zeros(1,nSteps-1);
    for n = 1:nSteps-1
        [~,~,pt] = assemble_surface_radiation_q4(R.mesh, T_top_mid(:,n), 0.7, 5.67e-8, 4);
        P_rad_top(n) = pt;
        [~,~,pb] = assemble_surface_radiation_q4(R.mesh, T_bot_mid(:,n), 0.7, 5.67e-8, 4);
        P_rad_bot(n) = pb;
    end
    P_res = P_absorbed(1:nSteps-1) - P_rad_top - P_rad_bot - P_stored;
    relRes = abs(P_res) ./ max(abs(P_absorbed(1:nSteps-1)), 1);
    results.E_maxRelRes = max(relRes);
    results.E_rmsRelRes = sqrt(mean(relRes.^2));
    fprintf('  maxRelRes=%.2e, rmsRelRes=%.2e\n', max(relRes), sqrt(mean(relRes.^2)));
    okE = max(relRes) < 0.1;
    fprintf('  Energy balance: %s\n', iif_str(okE,'PASS','FAIL'));
    allPass = allPass && okE;
catch ME
    fprintf('  Energy balance: ERROR %s\n', ME.message);
    allPass = false;
end

%% Summary
fprintf('\n========================================\n');
fprintf('  OVERALL: %s\n', iif_str(allPass,'ALL PASS','SOME FAIL'));
fprintf('========================================\n');
results.allPassed = allPass;
end
function s = iif_str(c,t,f), if c, s=t; else, s=f; end; end
