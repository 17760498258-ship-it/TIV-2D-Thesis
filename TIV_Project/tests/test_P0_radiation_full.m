function results = test_P0_radiation_full()
fprintf('=== P0 THERMAL FULL VALIDATION ===\n');
results = struct(); allPass = true;

%% P0-A: Area conservation
mesh = build_rectangular_plate_mesh(1, 0.5, 10, 5, 5);
T = 300 * ones(mesh.nNodes, 1);
[~, ~, ~, audit] = assemble_surface_radiation_q4(mesh, T, 0.5, 5.67e-8, 4);
results.P0A_areaErr = audit.relativeAreaError;
okA = audit.relativeAreaError < 1e-12;
fprintf('P0-A Area: err=%.2e %s\n', audit.relativeAreaError, iif_str(okA,'PASS','FAIL'));
allPass = allPass && okA;

%% P0-B: Jacobian directional derivative
rng(42); maxJerr = 0;
for it = 1:5
    T = 200 + 200 * rand(mesh.nNodes, 1);
    [R, J, ~] = assemble_surface_radiation_q4(mesh, T, 0.7, 5.67e-8, 4);
    p = randn(mesh.nNodes, 1); p = p / norm(p);
    eps_val = 1e-6;
    [Rp, ~, ~] = assemble_surface_radiation_q4(mesh, T + eps_val*p, 0.7, 5.67e-8, 4);
    [Rm, ~, ~] = assemble_surface_radiation_q4(mesh, T - eps_val*p, 0.7, 5.67e-8, 4);
    err = norm(J*p - (Rp-Rm)/(2*eps_val)) / max(norm((Rp-Rm)/(2*eps_val)), eps);
    maxJerr = max(maxJerr, err);
    fprintf('P0-B Jtest %d: T=[%.0f %.0f]K err=%.2e\n', it, min(T), max(T), err);
end
results.P0B_maxJerr = maxJerr;
okB = maxJerr < 1e-6;
fprintf('P0-B Jacobian: maxErr=%.2e %s\n', maxJerr, iif_str(okB,'PASS','FAIL'));
allPass = allPass && okB;

%% P0-C: Uniform temperature power
Tvals = [200 250 293 350 400]; maxPerr = 0;
for i = 1:length(Tvals)
    T = Tvals(i) * ones(mesh.nNodes, 1);
    [~, ~, P, a] = assemble_surface_radiation_q4(mesh, T, 0.5, 5.67e-8, 4);
    Pth = 0.5 * 5.67e-8 * (Tvals(i)^4 - 4^4) * a.expectedArea;
    err = abs(P - Pth) / max(abs(Pth), eps);
    maxPerr = max(maxPerr, err);
    fprintf('P0-C T=%.0fK: P=%.6f th=%.6f err=%.2e\n', Tvals(i), P, Pth, err);
end
results.P0C_maxPerr = maxPerr;
okC = maxPerr < 1e-10;
fprintf('P0-C Power: maxErr=%.2e %s\n', maxPerr, iif_str(okC,'PASS','FAIL'));
allPass = allPass && okC;

%% Summary
results.allPassed = allPass;
fprintf('\nP0_A_to_D: ');
if okA, fprintf('A✅ '); else, fprintf('A❌ '); end
if okB, fprintf('B✅ '); else, fprintf('B❌ '); end
if okC, fprintf('C✅ '); else, fprintf('C❌ '); end
fprintf('\nTHERMAL_P0_FULLY_CLOSED=%d\n', allPass);
end
function s = iif_str(c,t,f), if c, s=t; else, s=f; end; end
