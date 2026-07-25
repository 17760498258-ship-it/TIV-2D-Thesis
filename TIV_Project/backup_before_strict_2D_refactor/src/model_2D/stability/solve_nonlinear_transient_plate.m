%% solve_nonlinear_transient_plate.m — Nonlinear transient TIV (NL-4)
%  M*a + C*v + f_int(u,T) = F_g + F_mech
%  Newmark average acceleration + Newton iteration per time step.
%
%  Theory: Bathe (1996) Ch.6, Crisfield (1991) Vol.2 Ch.18

function result = solve_nonlinear_transient_plate(nonlinearModel, thermalHistory, bc, t_vec, options)
if nargin < 5, options = struct(); end
if ~isfield(options,'maxNewtonIter'), options.maxNewtonIter = 25; end
if ~isfield(options,'residualTol'), options.residualTol = 1e-7; end
if ~isfield(options,'dispTol'), options.dispTol = 1e-8; end
if ~isfield(options,'lineSearch'), options.lineSearch = true; end
if ~isfield(options,'adaptiveTimeStep'), options.adaptiveTimeStep = true; end
if ~isfield(options,'verbose'), options.verbose = true; end

fprintf('\n========================================\n');
fprintf('  Nonlinear Transient TIV (Newmark-Newton)\n');
fprintf('========================================\n');

mesh = nonlinearModel.mesh;
material = nonlinearModel.material;
nDOF = 5 * mesh.nNodes;
nSteps = length(t_vec);
dt = t_vec(2) - t_vec(1);

% Rayleigh damping from initial linear stiffness
M = nonlinearModel.M;
K0 = nonlinearModel.K_linear;
a0 = 0.1; a1 = 1e-5;
if isfield(options,'damping')
    if isfield(options.damping,'a0'), a0 = options.damping.a0; end
    if isfield(options.damping,'a1'), a1 = options.damping.a1; end
end
C = a0 * M + a1 * K0;

% Newmark parameters
beta_n = 0.25; gamma_n = 0.5;
c0 = 1/(beta_n*dt^2); c1 = gamma_n/(beta_n*dt);
c2 = 1/(beta_n*dt);   c3 = 1/(2*beta_n)-1;
c4 = gamma_n/beta_n-1; c5 = dt*(gamma_n/(2*beta_n)-1);
c6 = dt*(1-gamma_n);  c7 = gamma_n*dt;

% Initialize
U = zeros(nDOF, nSteps);
V = zeros(nDOF, nSteps);
A = zeros(nDOF, nSteps);
U(:,1) = zeros(nDOF, 1);  % Start from zero (or gravity equilibrium)

% Gravity
F_g = zeros(nDOF, 1);

% Storage
newton_iters = zeros(1, nSteps);
converged = true(1, nSteps);
min_eigenvalue = zeros(1, nSteps);
kinetic_energy = zeros(1, nSteps);
strain_energy = zeros(1, nSteps);
time_steps_used = dt * ones(1, nSteps);

status = 'OK';
dt_current = dt;

freeDOF = bc.freeDOF;
M_ff = M(freeDOF, freeDOF);
C_ff = C(freeDOF, freeDOF);
K0_ff = K0(freeDOF, freeDOF);

if options.verbose
    fprintf('  %d steps, dt=%.4f s, %d free DOF\n', nSteps, dt, length(freeDOF));
end

n = 1;
while n < nSteps
    % Predictor
    U_pred = U(:,n) + dt*V(:,n) + dt^2/2*(1-2*beta_n)*A(:,n);
    V_pred = V(:,n) + dt*(1-gamma_n)*A(:,n);

    % Current temperature
    T_top_n = thermalHistory.T_top(:, min(n+1, size(thermalHistory.T_top,2)));
    T_bot_n = thermalHistory.T_bot(:, min(n+1, size(thermalHistory.T_bot,2)));

    % Newton iteration
    U_cur = U_pred;
    converged_n = false;
    for iter = 1:options.maxNewtonIter
        % Compute f_int and K_t at U_cur
        F_int = zeros(nDOF, 1);
        K_t = K0;
        for eid = 1:mesh.nElem
            nodes = mesh.elemConn(eid,:); xy = mesh.nodeCoords(nodes,:);
            d_e = zeros(20,1);
            for k=1:4; nd=nodes(k);
                for d=1:5; d_e(5*(k-1)+d)=U_cur(5*(nd-1)+d); end
            end
            T_elem = [T_top_n(nodes), T_bot_n(nodes)];
            therm_e = struct('T_top',T_elem(:,1),'T_bot',T_elem(:,2),'T_ref',293);
            mat_e = struct('E',material.E,'nu',material.nu,'rho',material.rho,'h',material.h,'alpha',material.alpha);
            [f_e, Kt_e, ~] = element_mindlin_vk_q4(xy, d_e, therm_e, mat_e);
            edof = zeros(1,20);
            for k=1:4; nd=nodes(k);
                for d=1:5; edof(5*(k-1)+d)=5*(nd-1)+d; end
            end
            F_int(edof) = F_int(edof) + f_e;
            K_t(edof,edof) = K_t(edof,edof) + Kt_e(edof,edof) - K0(edof,edof);
        end

        % Effective residual: M*a + C*v + f_int - F_g = 0
        % where a = c0*(U_cur - U_n) - c2*V_n - c3*A_n
        A_cur = c0*(U_cur(freeDOF) - U(freeDOF,n)) - c2*V(freeDOF,n) - c3*A(freeDOF,n);
        V_cur = V(freeDOF,n) + c6*A(freeDOF,n) + c7*A_cur;

        resid = M_ff*A_cur + C_ff*V_cur + F_int(freeDOF) - F_g(freeDOF);
        resid_norm = norm(resid) / max(norm(F_int(freeDOF)), eps);

        if resid_norm < options.residualTol
            converged_n = true; break;
        end

        % Effective tangent
        K_eff = K_t(freeDOF, freeDOF) + c0*M_ff + c1*C_ff;
        dU_free = stable_linear_solve(K_eff, -resid);
        U_cur(freeDOF) = U_cur(freeDOF) + dU_free;
    end

    newton_iters(n+1) = iter;
    converged(n+1) = converged_n;

    if converged_n
        U(:, n+1) = U_cur;
        A(freeDOF, n+1) = c0*(U_cur(freeDOF) - U(freeDOF,n)) - c2*V(freeDOF,n) - c3*A(freeDOF,n);
        V(freeDOF, n+1) = V(freeDOF,n) + c6*A(freeDOF,n) + c7*A(freeDOF,n+1);

        % Energy metrics
        kinetic_energy(n+1) = 0.5 * V(:,n+1)' * M * V(:,n+1);

        n = n + 1;
        dt_current = dt;
    else
        if options.adaptiveTimeStep && dt_current > dt/8
            dt_current = dt_current / 2;
            if options.verbose
                fprintf('  Step %d: Newton failed, reducing dt to %.4f\n', n, dt_current);
            end
            % Recompute Newmark constants with new dt
            c0=1/(beta_n*dt_current^2); c1=gamma_n/(beta_n*dt_current);
            c2=1/(beta_n*dt_current); c3=1/(2*beta_n)-1;
            c4=gamma_n/beta_n-1; c5=dt_current*(gamma_n/(2*beta_n)-1);
            c6=dt_current*(1-gamma_n); c7=gamma_n*dt_current;
        else
            status = 'FAILED';
            break;
        end
    end

    time_steps_used(n) = dt_current;
end

result = struct();
result.U = U; result.V = V; result.A = A;
result.W_total = U(3:5:end, :);
result.newton_iters = newton_iters;
result.converged = converged;
result.kinetic_energy = kinetic_energy;
result.strain_energy = strain_energy;
result.time_steps_used = time_steps_used;
result.status = status;
result.nSteps = nSteps;
result.dt = dt;

fprintf('  Status: %s | max Newton iter: %d\n', status, max(newton_iters));
end
