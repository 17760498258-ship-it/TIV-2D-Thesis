function [region, regionCode] = classify_boley_screening_region(B)
% classify_boley_screening_region — v25 Boley region classification
% B=10 → B10_BOUNDARY, B>10 → Large-B tendency
% Also embedded as nested function in ThermalResponseAnalysisSystem_v22.m
validateattributes(B, {'numeric'}, {'scalar','real','finite','nonnegative'}, mfilename, 'B');
tolB = 1e-4 * max(1, abs(B));
if B < 1 - tolB
    region = 'Small-B / inertia-sensitive screening'; regionCode = 'SMALL_B';
elseif abs(B - 1) <= tolB
    region = 'Boundary near B=1'; regionCode = 'B1_BOUNDARY';
elseif B < 10 - tolB
    region = 'Transition screening region'; regionCode = 'TRANSITION';
elseif abs(B - 10) <= tolB
    region = 'Boundary near B=10'; regionCode = 'B10_BOUNDARY';
else
    region = 'Large-B / quasi-static tendency'; regionCode = 'LARGE_B';
end
end
