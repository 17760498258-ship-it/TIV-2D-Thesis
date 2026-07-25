function run_gui_functional_test()
fprintf('========================================\n');
fprintf('  GUI FUNCTIONAL TEST\n');
fprintf('========================================\n');

% Default case
p.geometry.Lx=1.0; p.geometry.Ly=0.5; p.geometry.h=0.005;
p.geometry.nx=6; p.geometry.ny=3; p.geometry.BC='cantilever';
p.material.E=8e9; p.material.rho=1800; p.material.nu=0.3;
p.material.alpha=40e-6; p.material.k=0.6; p.material.c=1000;
p.material.epsilon=0.7; p.material.zeta=0.03;
p.thermal.heat_mode='ramp'; p.thermal.I_max=1400;
p.thermal.tau_r=8; p.thermal.sun_angle=60; p.thermal.T0=293;
p.solver.dt=0.1; p.solver.t_end=5;

fprintf('Running pipeline...\n');
tic; R = run_tiv_2d_case(p); t_elapsed = toc;
fprintf('Pipeline: %.1fs, status=%s\n', t_elapsed, R.status);

% Verify fields
ok = true;
required = {'status','t_vec','mesh','thermal','dyn','modal','DAF','boley','frequency','heatFluxTimeHistory','summary'};
for i = 1:length(required)
    if ~isfield(R, required{i}) || isempty(R.(required{i}))
        fprintf('MISSING: %s\n', required{i}); ok = false;
    end
end
if ok, fprintf('TEST1: All fields present = PASS\n'); end

% Data integrity
fprintf('  Status: %s\n', R.status);
fprintf('  t_vec: %d steps\n', length(R.t_vec));
fprintf('  Mesh: %d nodes\n', R.mesh.nNodes);
fprintf('  T_max: %.1f K, dT_max: %.4f K\n', R.thermal.T_max, R.thermal.dT_max);
fprintf('  f1: %.3f Hz\n', R.modal.f1);
fprintf('  DAF_point: %.3f, DAF_field: %.3f\n', R.DAF.point, R.DAF.field);
fprintf('  Boley B_eff: %.2f\n', R.boley.B_effective);
fprintf('  W_total: %dx%d\n', size(R.dyn.W_total,1), size(R.dyn.W_total,2));
fprintf('  HeatFlux: %d pts, max=%.1f\n', length(R.heatFluxTimeHistory), max(R.heatFluxTimeHistory));

% Decomposition check
Wt = R.dyn.W_total*1000; Wq = R.dyn.W_qs*1000; Wd = R.dyn.W_dyn*1000;
err = norm(Wt-Wq-Wd,'fro')/max(norm(Wt,'fro'),eps);
fprintf('  Decomp error: %.2e\n', err);
if err < 1e-10, fprintf('TEST2: Decomposition = PASS\n'); else, fprintf('TEST2: Decomposition = FAIL\n'); end

% FFT check
fprintf('  FFT f_main: %.4f Hz\n', R.frequency.f_main);
if R.frequency.f_main > 0.1
    fprintf('TEST3: FFT frequency valid = PASS\n');
else
    fprintf('TEST3: FFT frequency = FAIL\n');
end

% Status check
if strcmp(R.status,'OK')
    fprintf('TEST4: Status OK = PASS\n');
else
    fprintf('TEST4: Status = FAIL (%s)\n', R.status);
end

% Identity check
if R.dyn.identity_residual_max < 1e-10
    fprintf('TEST5: Identity residual = PASS\n');
else
    fprintf('TEST5: Identity residual = FAIL (%.2e)\n', R.dyn.identity_residual_max);
end

% Render test
fprintf('\nRender test:\n');
f = figure('Visible','off');
try
    ax = gobjects(1,9);
    for i=1:9, ax(i)=subplot(3,3,i); end
    showAll_v6(R, ax(1),ax(2),ax(3), ax(4),ax(5), ax(4),ax(5), ...
        ax(6),ax(7), ax(8),ax(9),ax(9),ax(9), ...
        uitable(f), uitextarea(f), uitabgroup(f), uitab('Title','t1'));
    fprintf('TEST6: showAll_v6 render = PASS\n');
catch ME
    fprintf('TEST6: showAll_v6 render = FAIL (%s)\n', ME.message);
end
close(f);

fprintf('\n========================================\n');
fprintf('  TEST SUITE COMPLETE\n');
fprintf('========================================\n');
end
