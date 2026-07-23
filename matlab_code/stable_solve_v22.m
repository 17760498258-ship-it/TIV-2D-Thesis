function [x, info] = stable_solve_v22(A, b, options)
% stable_solve_v22 — Robust linear solver with diagnostics (v22)
% Never returns x = zeros(size(b)) on failure.
%
% OUTPUT:
%   x — solution vector (NaN if failed irrecoverably)
%   info — struct: .success, .rcond, .residual, .used_regularization,
%          .used_pinv, .warning

if nargin < 3, options = struct(); end
info = struct('success', false, 'rcond', NaN, 'residual', NaN, ...
    'used_regularization', false, 'used_pinv', false, 'warning', '');

strict = false;
max_rcond = 1e-12;
reg_diag = 1e-10;
if isfield(options, 'strict_validation'), strict = options.strict_validation; end
if isfield(options, 'max_rcond'), max_rcond = options.max_rcond; end

%% Try standard backslash
try
    x = A \ b;
    info.rcond = rcond(A);
    info.residual = norm(A*x - b) / max(norm(b), eps);

    if info.rcond < max_rcond || isnan(info.rcond)
        if strict
            error('stable_solve_v22: ill-conditioned matrix (rcond=%.2e) in strict mode.', info.rcond);
        end
        % Attempt regularization
        A_reg = A + reg_diag * eye(size(A));
        x = A_reg \ b;
        info.used_regularization = true;
        info.warning = sprintf('Regularized (rcond=%.2e, reg_diag=%.1e)', info.rcond, reg_diag);
        info.residual = norm(A*x - b) / max(norm(b), eps);
    end

    info.success = true;
    return;
catch ME
    info.warning = sprintf('Backslash failed: %s', ME.message);
end

%% Fallback: pseudoinverse
try
    x = pinv(A) * b;
    info.used_pinv = true;
    info.residual = norm(A*x - b) / max(norm(b), eps);
    info.success = true;
    info.warning = [info.warning '; used pinv.'];
    return;
catch ME2
    info.warning = sprintf('%s; pinv also failed: %s', info.warning, ME2.message);
end

%% Irrecoverable
x = nan(size(b));
if strict
    error('stable_solve_v22: all methods failed in strict mode.');
end
end
