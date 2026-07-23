function boley = evaluate_boley(params, modal, thermalResult, options)
% Compatibility entry point for literature-aware v25 Boley evaluation.
if nargin < 2 || isempty(modal), modal=solve_structural_modes(params); end
if nargin < 3, thermalResult=struct(); end
if nargin < 4, options=struct(); end
boley=evaluate_boley_v25(params,modal,thermalResult,options);
end
