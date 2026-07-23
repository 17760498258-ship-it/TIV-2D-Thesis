function f1 = compute_theoretical_f1_v25_1(params)
%COMPUTE_THEORETICAL_F1_V25_1 Unified first natural frequency via modal solver.
%
% Replaces the undefined compute_theoretical_f1.
% All modules that need the first bending frequency MUST use this function
% (or call solve_structural_modes_v25 directly).
%
% Input:
%   params - standard parameter struct (must contain l, d, thick, ne, E, rho)
%
% Output:
%   f1     - first natural frequency (Hz)
%
% This is a thin wrapper. For full modal information, call solve_structural_modes_v25.

modal = solve_structural_modes_v25(params);
f1 = modal.frequencies(1);
end
