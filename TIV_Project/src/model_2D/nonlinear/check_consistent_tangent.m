%% check_consistent_tangent.m — Finite difference tangent stiffness verification (NL-1)
%  Checks: K_t * p ≈ [f_int(u+eps*p) - f_int(u-eps*p)] / (2*eps)
%  Relative error target: < 1e-4

function result = check_consistent_tangent(xy, material, thermal_e, options)
if nargin < 4, options = struct(); end
if ~isfield(options,'n_tests'), options.n_tests = 5; end
if ~isfield(options,'eps_fd'), options.eps_fd = 1e-6; end
if ~isfield(options,'tolerance'), options.tolerance = 1e-4; end

fprintf('\n========================================\n');
fprintf('  Consistent Tangent Check (FD)\n');
fprintf('========================================\n');

h = material.h;

result = struct();
result.errors = [];
result.max_error = 0;
result.passed = false;
result.n_tests = options.n_tests;

for itest = 1:options.n_tests
    % Random displacement (small for linear limit, larger for nonlinear)
    if itest == 1
        d_e = zeros(20,1);  % Zero displacement test
    else
        scale = h * (0.01 * itest);  % Scale with thickness
        d_e = scale * randn(20,1);
    end

    % Compute f_int and K_t
    [~, K_t, ~] = element_mindlin_vk_q4(xy, d_e, thermal_e, material, options);

    % Random direction for FD check
    p = randn(20,1); p = p / norm(p);

    eps_fd = options.eps_fd;
    [f_plus, ~] = element_mindlin_vk_q4(xy, d_e + eps_fd*p, thermal_e, material, options);
    [f_minus, ~] = element_mindlin_vk_q4(xy, d_e - eps_fd*p, thermal_e, material, options);

    Kt_p = K_t * p;
    Kfd_p = (f_plus - f_minus) / (2*eps_fd);

    err = norm(Kt_p - Kfd_p) / max(norm(Kfd_p), eps);
    result.errors(end+1) = err;

    fprintf('  Test %d (scale=%.1e*h): err=%.2e %s\n', ...
        itest, itest*0.01, err, ...
        iif_str(err < options.tolerance, 'PASS', 'FAIL'));
end

result.max_error = max(result.errors);
result.tolerance = options.tolerance;
result.passed = all(result.errors < result.tolerance);

if result.passed
    fprintf('  OVERALL: PASS (max err=%.2e < %.1e)\n', ...
        result.max_error,result.tolerance);
else
    fprintf('  OVERALL: FAIL (max err=%.2e >= %.1e)\n', ...
        result.max_error,result.tolerance);
end
end

function s = iif_str(c,t,f), if c, s=t; else, s=f; end; end
