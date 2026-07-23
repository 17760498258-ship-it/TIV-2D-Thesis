function modal = tiv_call_modal_v26(params)
%TIV_CALL_MODAL_V26 Resolve the project modal solver without silent fallback.
% Prefers the versioned v25 implementation when present.

if exist('solve_structural_modes_v26','file') == 2
    modal = solve_structural_modes_v26(params);
elseif exist('solve_structural_modes_v25','file') == 2
    modal = solve_structural_modes_v25(params);
elseif exist('solve_structural_modes','file') == 2
    modal = solve_structural_modes(params);
else
    error('TIV:v26:MissingModalSolver', ...
        ['None of solve_structural_modes_v26/v25/unversioned ', ...
         'is available on the MATLAB path.']);
end

if ~isstruct(modal) || ~isfield(modal,'frequencies') || isempty(modal.frequencies)
    error('TIV:v26:InvalidModalResult', ...
        'The modal solver did not return modal.frequencies.');
end

f = modal.frequencies(:);
if any(~isfinite(f)) || any(f <= 0)
    error('TIV:v26:InvalidModalFrequency', ...
        'The modal solver returned non-finite or non-positive frequencies.');
end
end
