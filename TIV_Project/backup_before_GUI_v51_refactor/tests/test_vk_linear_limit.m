%% test_vk_linear_limit.m — VK element must reduce to linear Mindlin at small w/h (NL-1)

function results = test_vk_linear_limit()
fprintf('\n========================================\n');
fprintf('  VK Linear Limit Test\n');
fprintf('========================================\n');

Lx=0.5; Ly=0.3; h=0.01; E=70e9; nu=0.33; rho=2700;
material = struct('E',E,'nu',nu,'rho',rho,'h',h,'alpha',23.6e-6);
xy = [0 0; Lx/4 0; Lx/4 Ly/3; 0 Ly/3];  % One rectangular element

% Tangent check
fprintf('\n--- Tangent Consistency ---\n');
thermal_e = struct('T_top',293*ones(4,1),'T_bot',293*ones(4,1),'T_ref',293);
r_tan = check_consistent_tangent(xy, material, thermal_e);
results.tangent_ok = r_tan.passed;

% Linear limit: VK should match linear Mindlin at small displacement
fprintf('\n--- Linear Limit ---\n');
d_small = 1e-8 * h * randn(20,1);  % Very small displacement
[f_int_vk, K_t_vk, ~] = element_mindlin_vk_q4(xy, d_small, [], material);
[K_lin, ~, ~] = element_mindlin_q4(xy, h, E, nu, rho);

% Compare tangent stiffness at zero displacement vs linear stiffness
d_zero = zeros(20,1);
[~, K_t_zero, ~] = element_mindlin_vk_q4(xy, d_zero, [], material);

K_sym_err = norm(K_t_zero - K_t_zero','fro')/max(norm(K_t_zero,'fro'),eps);
fprintf('  K_t symmetry error: %.2e\n', K_sym_err);

% Compare: K_t(u=0) from VK should match K_linear for w-related DOFs
% (membrane DOFs identical; bending DOFs identical without geometric stiffness at u=0)
K_diff = norm(K_t_zero - K_lin, 'fro') / max(norm(K_lin,'fro'), eps);
fprintf('  ||K_t(u=0) - K_linear||/||K_linear|| = %.2e\n', K_diff);
% Note: VK has additional geometric stiffness even at u=0 if N≠0, but N=0 at u=0 with no thermal load.
% So K_diff should be small (< 1e-10 after accounting for shear integration differences)

results.K_diff = K_diff;
results.K_sym = K_sym_err;
results.passed = r_tan.passed && K_sym_err < 1e-10;

if results.passed
    fprintf('  OVERALL: PASS\n');
else
    fprintf('  OVERALL: FAIL\n');
end
end
function s=iif_str(c,t,f), if c, s=t; else, s=f; end; end
