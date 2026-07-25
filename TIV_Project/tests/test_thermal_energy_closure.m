function results = test_thermal_energy_closure()
fprintf('========================================\n');
fprintf('  THERMAL ENERGY + PATCH VALIDATION\n');
fprintf('========================================\n');
results = struct(); allPass = true;

%% Default case with power tracking
p.geometry.Lx=1; p.geometry.Ly=0.5; p.geometry.h=0.005;
p.geometry.nx=10; p.geometry.ny=5; p.geometry.BC='cantilever';
p.material.E=8e9; p.material.rho=1800; p.material.nu=0.3;
p.material.alpha=40e-6; p.material.k=0.6; p.material.c=1000;
p.material.epsilon=0.7; p.material.zeta=0.03;
p.thermal.heat_mode='ramp'; p.thermal.I_max=1400;
p.thermal.tau_r=8; p.thermal.sun_angle=60; p.thermal.T0=293;
p.solver.dt=0.05; p.solver.t_end=3;
try
    R = run_tiv_2d_case(p);
    nSteps = length(R.t_vec); dt = R.t_vec(2)-R.t_vec(1);
    C_T = R.thermal_sys.C_T; mesh = R.mesh;
    q_inc = R.heatFluxTimeHistory;
    q_proj = q_inc * cosd(60);
    % Absorbed power from Q4 thermal assembly (consistent with element_heat_q4)
    A_total = mesh.dx * mesh.dy * mesh.nElem;
    P_abs = q_proj * 0.5 * A_total;  % Approximate: alpha_s * q_projected * area
    P_stored = zeros(1,nSteps-1);
    P_rad_top = zeros(1,nSteps-1);
    P_rad_bot = zeros(1,nSteps-1);
    for n = 1:nSteps-1
        dT = R.thermal.T_field(:,n+1) - R.thermal.T_field(:,n);
        P_stored(n) = sum(C_T * dT) / dt;
        Ttm = (R.thermal.T_top(:,n)+R.thermal.T_top(:,n+1))/2;
        Tbm = (R.thermal.T_bot(:,n)+R.thermal.T_bot(:,n+1))/2;
        [~,~,pt] = assemble_surface_radiation_q4(mesh, Ttm, 0.7, 5.67e-8, 4);
        [~,~,pb] = assemble_surface_radiation_q4(mesh, Tbm, 0.7, 5.67e-8, 4);
        P_rad_top(n) = pt; P_rad_bot(n) = pb;
    end
    P_res = P_abs(1:nSteps-1) - P_rad_top - P_rad_bot - P_stored;
    relRes = abs(P_res) ./ max(abs(P_abs(1:nSteps-1)), 1);

    results.maxRelRes = max(relRes);
    results.rmsRelRes = sqrt(mean(relRes.^2));
    results.TtopSpan = max(R.thermal.T_top(:,end))-min(R.thermal.T_top(:,end));
    results.TbotSpan = max(R.thermal.T_bot(:,end))-min(R.thermal.T_bot(:,end));
    results.ident_resid = R.dyn.identity_residual_max;

    fprintf('  Ttop span: %.2e K (limit 1e-5)\n', results.TtopSpan);
    fprintf('  Tbot span: %.2e K (limit 1e-5)\n', results.TbotSpan);
    fprintf('  maxRelRes: %.2e\n', results.maxRelRes);
    fprintf('  rmsRelRes: %.2e\n', results.rmsRelRes);
    fprintf('  Ident resid: %.2e\n', results.ident_resid);

    okT = results.TtopSpan < 1e-5 && results.TbotSpan < 1e-5;
    okE = results.maxRelRes < 0.1;
    okD = results.ident_resid < 1e-10;
    fprintf('  UniformTop: %s\n', iif_str(okT,'PASS','FAIL'));
    fprintf('  Energy: %s\n', iif_str(okE,'PASS','FAIL'));
    fprintf('  Decomp: %s\n', iif_str(okD,'PASS','FAIL'));

    allPass = okT && okE && okD;
catch ME
    fprintf('  ERROR: %s\n', ME.message);
    allPass = false;
end

%% Top-bottom heating reversal
fprintf('\n--- Top-Bottom Heating Reversal ---\n');
try
    % Top-only: sun_angle=0 (normal incidence on top)
    p2 = p; p2.thermal.sun_angle = 0;
    R_top = run_tiv_2d_case(p2);
    dT_top = mean(R_top.thermal.T_top(:,end) - R_top.thermal.T_bot(:,end));
    w_top = max(abs(R_top.dyn.W_qs(:,end))) * 1000;

    % Bottom-only: same flux on bottom (simulate by swapping)
    p3 = p; p3.thermal.sun_angle = 0;
    p3.surface.top.absorptivity = 0;
    p3.surface.bottom.absorptivity = 0.5;
    R_bot = run_tiv_2d_case(p3);
    dT_bot = mean(R_bot.thermal.T_top(:,end) - R_bot.thermal.T_bot(:,end));
    w_bot = max(abs(R_bot.dyn.W_qs(:,end))) * 1000;

    fprintf('  Top-only: dT=%.4fK w_qs=%.4fmm\n', dT_top, w_top);
    fprintf('  Bot-only: dT=%.4fK w_qs=%.4fmm\n', dT_bot, w_bot);
    ok_sign = (dT_top > 0) && (dT_bot < 0);  % Top heating → top hotter, bottom heating → bottom hotter
    fprintf('  Sign reversal: %s\n', iif_str(ok_sign,'PASS','FAIL'));
    allPass = allPass && ok_sign;
catch ME
    fprintf('  Reversal ERROR: %s\n', ME.message);
    allPass = false;
end

%% Summary
fprintf('\n========================================\n');
results.allPassed = allPass;
fprintf('  OVERALL: %s\n', iif_str(allPass,'ALL PASS','SOME FAIL'));
end
function s = iif_str(c,t,f), if c, s=t; else, s=f; end; end
