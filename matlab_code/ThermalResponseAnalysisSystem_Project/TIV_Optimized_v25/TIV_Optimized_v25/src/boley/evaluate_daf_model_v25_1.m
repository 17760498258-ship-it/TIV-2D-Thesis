function daf = evaluate_daf_model_v25_1(model_name, alpha_or_boley, options)
%EVALUATE_DAF_MODEL_V25_1 Unified DAF (Dynamic Amplification Factor) evaluation.
%
% Replaces the undefined daf_f_spectral and provides a single entry point
% for all DAF computations across the codebase.
%
% Inputs:
%   model_name     - string identifying the DAF model:
%       'boley_classical'  - DAF = 1 + 1/sqrt(1 + B^2)
%       'boley_effective'  - DAF = 1 + 1/sqrt(1 + B_eff^2)
%       'boley_rss'        - RSS approximation (same formula, RSS tau)
%       'wang2022'         - Wang et al. (2022) DAF from TD history
%       'step'             - Step response (alpha=0 limit): DAF = 2
%       'ramp_linear'      - Linear ramp DAF = 2/(alpha)*(1-exp(-alpha))
%       'ramp_exp'         - Exponential approach
%       'harmonic'         - Harmonic steady-state: DAF = 1/sqrt((1-beta^2)^2+(2*xi*beta)^2)
%   alpha_or_boley - alpha = tau_r/tau_th, or Boley number B, or beta = omega/omega_n
%   options        - struct with optional fields:
%       .xi        - damping ratio (for harmonic model, default 0.02)
%       .tau_th    - thermal characteristic time (for alpha-based models)
%       .omega1    - first natural frequency (rad/s)
%
% Output:
%   daf - struct with fields:
%       .value         - computed DAF value
%       .valid         - logical validity flag
%       .status        - 'VALID' | 'EXTRAPOLATED' | 'APPROXIMATE' | 'UNVERIFIED'
%       .method        - description of computation method
%       .source        - literature source
%       .assumptions   - key assumptions
%       .applicability - applicable range description
%       .reason        - explanation if status is not VALID

if nargin < 3, options = struct(); end

daf = struct();
daf.value = NaN;
daf.valid = true;
daf.status = 'VALID';
daf.method = '';
daf.source = '';
daf.assumptions = '';
daf.applicability = '';
daf.reason = '';

xi = 0.02;
if isfield(options, 'xi'), xi = options.xi; end

switch lower(model_name)
    case {'boley_classical', 'boley_effective', 'boley_rss', 'boley'}
        % Boley (1972) DAF formula: DAF = 1 + 1/sqrt(1 + B^2)
        % This is the classical formula from Boley & Barber (1957)
        % B = omega_1 * tau_T where tau_T is the thermal characteristic time
        B = alpha_or_boley;
        if B < 0
            daf.valid = false;
            daf.status = 'INVALID';
            daf.reason = 'Boley number must be non-negative.';
            return;
        end
        daf.value = 1 + 1 / sqrt(1 + B^2);
        daf.method = 'Boley (1972): DAF = 1 + 1/sqrt(1 + B^2)';
        daf.source = 'Boley B A. Approximate analyses of thermally induced vibrations. J Appl Mech, 1972.';
        daf.assumptions = 'Step heat flux on beam surface. Quasi-static thermal moment proportional to temperature difference.';
        daf.applicability = 'Valid for thin beams with step-like thermal loading. B < 0.1: strong dynamic (DAF ~ 2). B > 10: quasi-static (DAF ~ 1).';

    case 'step'
        % Step response limit: as alpha → 0, DAF → 2
        daf.value = 2.0;
        daf.method = 'Step response limit (alpha=0): DAF = 2';
        daf.source = 'Boley B A. Thermally induced vibrations of beams. J Aeronaut Sci, 1956.';
        daf.assumptions = 'Instantaneous thermal loading (tau_r = 0). Upper bound for all finite rise times.';
        daf.applicability = 'Limiting case. Real structures with finite rise time will have DAF < 2.';

    case 'ramp_linear'
        % Linear ramp DAF: DAF = (2/alpha) * (1 - exp(-alpha))
        % where alpha = tau_r / tau_th (Boley's dimensionless rise time)
        alpha_val = alpha_or_boley;
        if alpha_val < 0
            daf.valid = false;
            daf.status = 'INVALID';
            daf.reason = 'alpha must be non-negative.';
            return;
        end
        if alpha_val < 1e-6
            daf.value = 2.0;  % Step limit
        else
            daf.value = (2 / alpha_val) * (1 - exp(-alpha_val));
        end
        daf.method = 'Linear ramp: DAF = (2/alpha)*(1-exp(-alpha))';
        daf.source = 'Thornton E A. Thermal Structures for Aerospace Applications. AIAA, 1996.';
        daf.assumptions = 'Linear heat flux ramp. Quasi-static thermal moment approximation. No damping.';
        daf.applicability = 'Reasonable for slow linear shadow transitions. Overestimates DAF for fast ramps due to neglected damping.';
        daf.status = 'APPROXIMATE';

    case 'ramp_exp'
        % Exponential approach: DAF depends on rise characteristic
        alpha_val = alpha_or_boley;
        if alpha_val < 0
            daf.valid = false;
            daf.status = 'INVALID';
            daf.reason = 'alpha must be non-negative.';
            return;
        end
        % Exponential ramp approximation (engineering screening)
        if alpha_val < 1e-6
            daf.value = 2.0;
        else
            daf.value = 1 + exp(-alpha_val);
        end
        daf.method = 'Exponential ramp (engineering screening): DAF ≈ 1 + exp(-alpha)';
        daf.source = 'Engineering screening approximation — NOT a published formula.';
        daf.assumptions = 'Exponential heat flux approach. Engineering screening only.';
        daf.applicability = 'Engineering screening. For paper results, use FEM-extracted DAF.';
        daf.status = 'UNVERIFIED';

    case 'harmonic'
        % Harmonic steady-state: DAF = 1/sqrt((1-beta^2)^2 + (2*xi*beta)^2)
        beta = alpha_or_boley;
        if beta < 0
            daf.valid = false;
            daf.status = 'INVALID';
            daf.reason = 'Frequency ratio beta must be non-negative.';
            return;
        end
        denom = (1 - beta^2)^2 + (2 * xi * beta)^2;
        if denom < eps
            daf.valid = true;
            daf.status = 'RESONANCE';
            daf.value = 1 / (2 * xi);  % At resonance
            daf.reason = sprintf('Near resonance (beta≈1). DAF limited by damping: DAF = 1/(2*xi) = %.2f.', daf.value);
        else
            daf.value = 1 / sqrt(denom);
        end
        daf.method = sprintf('Harmonic steady-state: DAF = 1/sqrt((1-beta^2)^2+(2*xi*beta)^2), xi=%.4f', xi);
        daf.source = 'Standard SDOF harmonic response (see e.g., Thomson, Theory of Vibration).';
        daf.assumptions = 'Linear SDOF system. Steady-state harmonic excitation. Viscous damping.';
        daf.applicability = 'Applicable when thermal loading is periodic (cyclic heat flux). Not valid during transient startup.';

    case 'wang2022'
        % Wang et al. (2022): DAF from TD history extraction
        % This requires actual TD data and cannot be computed from Boley alone
        daf.value = NaN;
        daf.valid = true;
        daf.status = 'REQUIRES_FEM_TD';
        daf.method = 'Wang et al. (2022): DAF from temperature-difference history extraction.';
        daf.source = 'Wang et al. (2022), Acta Astronautica 192:341-350.';
        daf.assumptions = 'Effective TCT extracted from computed TD history at 63.2% rise.';
        daf.applicability = 'Requires actual thermal FE results. Cannot be evaluated from Boley number alone.';
        daf.reason = 'This model requires FEM temperature-difference history. Use evaluate_boley_v25 to extract.';

    otherwise
        daf.valid = false;
        daf.status = 'UNKNOWN_MODEL';
        daf.reason = sprintf('Unknown DAF model: ''%s''. Valid models: boley_classical, step, ramp_linear, ramp_exp, harmonic, wang2022.', model_name);
end
end
