function sep = compute_separation_metrics(tip_disp, quasi_static, t, Boley_number, options)
% Compatibility entry point for the reviewed v25 separation metrics.
if nargin < 5, options = struct(); end
sep = compute_separation_metrics_v25(tip_disp, quasi_static, t, Boley_number, options);
end
