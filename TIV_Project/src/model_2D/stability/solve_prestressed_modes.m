%% solve_prestressed_modes.m — Frequency analysis with thermal prestress (NL-2)
%  K_eff = K_L + K_geo(prestress) + lambda*K_geo_ref
%  At reference load (lambda=1): K_eff(1)*phi = omega^2 * M * phi
%  f_i(T)/f_i0 shows thermal softening effect.

function prestress_modes = solve_prestressed_modes(K_L, M, K_geo, bc, options)
if nargin < 5, options = struct(); end
if ~isfield(options,'nModes'), options.nModes = 4; end

freeDOF = bc.freeDOF;
K_eff = K_L(freeDOF, freeDOF) + K_geo(freeDOF, freeDOF);
M_ff = M(freeDOF, freeDOF);

[V, D] = eigs(K_eff, M_ff, options.nModes, 'smallestabs');
om2 = sort(real(diag(D)));
om2 = om2(om2 > 0);

prestress_modes = struct();
prestress_modes.frequencies = sqrt(om2(1:min(options.nModes,length(om2))))/(2*pi);
prestress_modes.omegas = sqrt(om2(1:min(options.nModes,length(om2))));
prestress_modes.modes = V(:,1:min(options.nModes,length(om2)));
prestress_modes.f1 = prestress_modes.frequencies(1);
prestress_modes.success = ~isempty(om2);

fprintf('  [solve_prestressed_modes] f1=%.3f Hz', prestress_modes.f1);
if length(prestress_modes.frequencies) >= 2
    fprintf(', f2=%.3f Hz', prestress_modes.frequencies(2));
end
fprintf('\n');
end
