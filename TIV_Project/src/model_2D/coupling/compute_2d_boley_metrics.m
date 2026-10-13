function boley = compute_2d_boley_metrics(tauTh, f1, tauRise, options)
%COMPUTE_2D_BOLEY_METRICS Compatibility wrapper for TIV screening.
%   The returned DAF is an engineering first-mode reference. The actual
%   two-dimensional FEM response must be taken from run_tiv_2d_case.

if nargin < 4
    options = struct();
end
if ~isfield(options,'modelType')
    options.modelType = 'RAMP';
end
if ~isfield(options,'xi_damp')
    options.xi_damp = 0;
end

boley = compute_tiv_screening_metrics( ...
    tauTh, f1, tauRise, options.modelType);
boley.DAF_actual = NaN;
boley.xi_damp = options.xi_damp;

% This damping value is reported for provenance only. Multiplying the
% undamped reference by an ad-hoc damping correction would not be a
% defensible exact solution for a two-dimensional plate.
boley.DAF_damped = NaN;
end
