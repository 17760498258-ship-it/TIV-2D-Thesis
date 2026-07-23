%% solve_postbuckling_equilibrium.m — Postbuckling equilibrium path (NL-3)
%  Load-control Newton-Raphson + line search.
%  Arc-length (Riks/Crisfield) continuation planned for future.
%
%  Theory: Crisfield (1991) Vol.1, Riks (1979)

function post = solve_postbuckling_equilibrium(nonlinearModel, thermalPath, bc, options)
if nargin < 4, options = struct(); end
if ~isfield(options,'method'), options.method = 'LOAD_CONTROL'; end
if ~isfield(options,'nSteps'), options.nSteps = 20; end
if ~isfield(options,'maxIter'), options.maxIter = 25; end
if ~isfield(options,'residualTol'), options.residualTol = 1e-7; end
if ~isfield(options,'dispTol'), options.dispTol = 1e-8; end
if ~isfield(options,'lineSearch'), options.lineSearch = true; end
if ~isfield(options,'imperfectionAmplitude'), options.imperfectionAmplitude = 0; end
if ~isfield(options,'imperfectionMode'), options.imperfectionMode = []; end

fprintf('\n========================================\n');
fprintf('  Postbuckling Equilibrium Path (%s)\n', options.method);
fprintf('========================================\n');

mesh = nonlinearModel.mesh;
material = nonlinearModel.material;
nDOF = 5 * mesh.nNodes;

% Initial imperfection
U = zeros(nDOF, 1);
if options.imperfectionAmplitude > 0 && ~isempty(options.imperfectionMode)
    eta_imp = options.imperfectionAmplitude * material.h;
    U = eta_imp * options.imperfectionMode / max(abs(options.imperfectionMode));
    fprintf('  Initial imperfection: eta=%.2e m (%.2f*h)\n', eta_imp, options.imperfectionAmplitude);
end

lambda = 0;
dLambda = 1 / options.nSteps;

% Storage
post = struct();
post.loadFactor = zeros(1, options.nSteps+1);
post.centerDeflection = zeros(1, options.nSteps+1);
post.maxDeflection = zeros(1, options.nSteps+1);
post.residualNorm = zeros(1, options.nSteps+1);
post.iterationCount = zeros(1, options.nSteps+1);
post.converged = false(1, options.nSteps+1);
post.minEigenvalue = zeros(1, options.nSteps+1);
post.lambda_cr = NaN;

post.loadFactor(1) = 0;
post.centerDeflection(1) = U(3);  % w at first node (approximate center)
post.converged(1) = true;

for step = 1:options.nSteps
    lambda_target = step * dLambda;

    % Assemble tangent + residual at current state
    K_t = nonlinearModel.K_linear;
    F_int = zeros(nDOF, 1);
    F_ext_ref = nonlinearModel.F_T_ref;  % Reference thermal load at dT=1

    % Compute F_int from VK elements
    for eid = 1:mesh.nElem
        nodes = mesh.elemConn(eid,:); xy = mesh.nodeCoords(nodes,:);
        d_e = zeros(20,1);
        for k=1:4; nd=nodes(k);
            for d=1:5; d_e(5*(k-1)+d)=U(5*(nd-1)+d); end
        end
        T_elem = [thermalPath.T_top(nodes,step+1), thermalPath.T_bot(nodes,step+1)];
        therm_e = struct('T_top',T_elem(:,1),'T_bot',T_elem(:,2),'T_ref',thermalPath.T_ref);
        mat_e = struct('E',material.E,'nu',material.nu,'rho',material.rho,'h',material.h,'alpha',material.alpha);
        [f_e, Kt_e, ~] = element_mindlin_vk_q4(xy, d_e, therm_e, mat_e);
        edof = zeros(1,20);
        for k=1:4; nd=nodes(k);
            for d=1:5; edof(5*(k-1)+d)=5*(nd-1)+d; end
        end
        F_int(edof) = F_int(edof) + f_e;
        K_t(edof,edof) = K_t(edof,edof) + Kt_e - nonlinearModel.K_linear(edof,edof);
    end

    % Newton iteration
    converged = false;
    for iter = 1:options.maxIter
        resid = F_int(bc.freeDOF) - lambda_target * F_ext_ref(bc.freeDOF);
        resid_norm = norm(resid) / max(norm(F_ext_ref(bc.freeDOF))*lambda_target, eps);

        if resid_norm < options.residualTol
            converged = true; break;
        end

        dU_free = stable_linear_solve(K_t(bc.freeDOF, bc.freeDOF), -resid);
        dU = zeros(nDOF, 1);
        dU(bc.freeDOF) = dU_free;

        % Line search
        alpha = 1.0;
        if options.lineSearch && iter > 1
            alpha = min(1.0, 2.0 / max(1, iter-1));
        end

        U_new = U + alpha * dU;

        % Recompute F_int at new U
        F_int_new = zeros(nDOF, 1);
        for eid = 1:mesh.nElem
            nodes = mesh.elemConn(eid,:); xy = mesh.nodeCoords(nodes,:);
            d_e = zeros(20,1);
            for k=1:4; nd=nodes(k);
                for d=1:5; d_e(5*(k-1)+d)=U_new(5*(nd-1)+d); end
            end
            T_elem = [thermalPath.T_top(nodes,step+1), thermalPath.T_bot(nodes,step+1)];
            therm_e = struct('T_top',T_elem(:,1),'T_bot',T_elem(:,2),'T_ref',thermalPath.T_ref);
            mat_e = struct('E',material.E,'nu',material.nu,'rho',material.rho,'h',material.h,'alpha',material.alpha);
            [f_e, ~, ~] = element_mindlin_vk_q4(xy, d_e, therm_e, mat_e);
            edof = zeros(1,20);
            for k=1:4; nd=nodes(k);
                for d=1:5; edof(5*(k-1)+d)=5*(nd-1)+d; end
            end
            F_int_new(edof) = F_int_new(edof) + f_e;
        end
        resid_new = F_int_new(bc.freeDOF) - lambda_target * F_ext_ref(bc.freeDOF);
        if norm(resid_new) < norm(resid)
            U = U_new; F_int = F_int_new;
        else
            alpha = alpha * 0.5; U = U + alpha * dU;
        end

        % Recompute tangent for next iteration
        for eid = 1:mesh.nElem
            nodes = mesh.elemConn(eid,:); xy = mesh.nodeCoords(nodes,:);
            d_e = zeros(20,1);
            for k=1:4; nd=nodes(k);
                for d=1:5; d_e(5*(k-1)+d)=U(5*(nd-1)+d); end
            end
            T_elem = [thermalPath.T_top(nodes,step+1), thermalPath.T_bot(nodes,step+1)];
            therm_e = struct('T_top',T_elem(:,1),'T_bot',T_elem(:,2),'T_ref',thermalPath.T_ref);
            mat_e = struct('E',material.E,'nu',material.nu,'rho',material.rho,'h',material.h,'alpha',material.alpha);
            [~, Kt_e, ~] = element_mindlin_vk_q4(xy, d_e, therm_e, mat_e);
            edof = zeros(1,20);
            for k=1:4; nd=nodes(k);
                for d=1:5; edof(5*(k-1)+d)=5*(nd-1)+d; end
            end
            K_t(edof,edof) = nonlinearModel.K_linear(edof,edof) + Kt_e(edof,edof) - nonlinearModel.K_linear(edof,edof);
        end
    end

    % Store step results
    lambda = lambda_target;
    w_center = U(5*(ceil(mesh.nNodes/2)-1)+3);
    w_max = max(abs(U(3:5:end)));

    post.loadFactor(step+1) = lambda;
    post.centerDeflection(step+1) = w_center;
    post.maxDeflection(step+1) = w_max;
    post.residualNorm(step+1) = resid_norm;
    post.iterationCount(step+1) = iter;
    post.converged(step+1) = converged;

    if ~converged
        fprintf('  Step %d: lambda=%.3f, FAILED to converge (iter=%d, resid=%.2e)\n', step, lambda, iter, resid_norm);
        break;
    end
end

post.nSteps = options.nSteps;
post.method = options.method;

fprintf('  Max load factor: %.4f, max w/h: %.4f\n', max(post.loadFactor), max(abs(post.centerDeflection))/material.h);
end
