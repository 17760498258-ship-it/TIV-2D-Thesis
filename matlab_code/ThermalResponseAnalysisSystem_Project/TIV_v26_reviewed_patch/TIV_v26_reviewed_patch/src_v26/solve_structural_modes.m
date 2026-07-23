function modal = solve_structural_modes(params, options)
%SOLVE_STRUCTURAL_MODES Backward-compatible entry routed to v26.
if nargin < 2, options = struct(); end
modal = solve_structural_modes_v26(params, options);
end
