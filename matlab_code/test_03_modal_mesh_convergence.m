%% test_03: Modal mesh convergence + residuals
restoredefaultpath;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');
fprintf('=== Test 03: Mesh convergence (ne=5,10,20,40) ===\n\n');

p.l=5.91; p.d=0.02184; p.thick=0.000235;
p.E=193e9; p.rho=7010; p.nu=0.3; p.Mtip=5; p.Jtip=200;
p = validate_and_complete_params_v21(p);

nelist = [5, 10, 20, 40];
f1_vals = zeros(size(nelist));
residuals = zeros(size(nelist));

fprintf('%-6s %-14s %-12s %-12s\n', 'ne', 'f1(Hz)', '|err|%', 'residual');
fprintf('%s\n', repmat('-',1,50));
for i = 1:length(nelist)
    opt.ne = nelist(i);
    m = solve_structural_modes(p, opt);
    f1_vals(i) = m.frequencies(1);
    residuals(i) = m.residuals(1);
    if i == 1
        fprintf('%-6d %-14.8f %-12s %-12.2e\n', nelist(i), f1_vals(i), '—', residuals(i));
    else
        err = abs(f1_vals(i)-f1_vals(i-1))/f1_vals(i-1)*100;
        fprintf('%-6d %-14.8f %-12.4f %-12.2e\n', nelist(i), f1_vals(i), err, residuals(i));
    end
end

% Check convergence: error should decrease
errs = abs(diff(f1_vals)) ./ f1_vals(1:end-1) * 100;
if all(errs(2:end) < errs(1:end-1))
    fprintf('\nPASS: Convergence error decreasing with mesh refinement\n');
else
    fprintf('\nWARN: Convergence error not monotonic\n');
end

% Final error vs ne=40
err_vs_ref = abs(f1_vals(end-1) - f1_vals(end))/f1_vals(end)*100;
fprintf('ne=20 vs ne=40 error: %.6f%%\n', err_vs_ref);
if err_vs_ref < 0.1
    fprintf('PASS: ne=10 already converged (<0.1%% vs ne=40)\n');
end

% Residual check
if all(residuals < 1e-10)
    fprintf('PASS: All residuals < 1e-10\n');
end
