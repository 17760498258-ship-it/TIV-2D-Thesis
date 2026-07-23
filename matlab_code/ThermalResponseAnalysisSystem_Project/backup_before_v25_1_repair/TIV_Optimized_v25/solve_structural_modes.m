function modal = solve_structural_modes(params, options)
% Compatibility entry point for the v25 unified planar modal solver.
if nargin < 2, options = struct(); end
modal = solve_structural_modes_v25(params, options);
end
