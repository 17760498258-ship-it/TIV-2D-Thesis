function metrics = compute_tiv_screening_metrics(tauThermal, f1, tauRise, modelType)
%COMPUTE_TIV_SCREENING_METRICS Traceable time-scale screening for TIV.
%   This function does not claim an exact two-dimensional plate solution.
%   It combines:
%     (1) the thermal/structural time-scale ratio used in Boley screening;
%     (2) the exact undamped first-mode transition factor for the selected
%         normalized heat-flux rise history; and
%     (3) the first-order through-thickness thermal-gradient filter.
%
%   The resulting DAF reference is an engineering first-mode reference:
%       DAF_ref = 1 + H_transition(omega1)*H_gradient(omega1)
%   The coupled FEM response remains the authoritative result.

arguments
    tauThermal (1,1) double {mustBeFinite,mustBeNonnegative}
    f1 (1,1) double {mustBeFinite,mustBePositive}
    tauRise (1,1) double {mustBeFinite,mustBeNonnegative}
    modelType {mustBeTextScalar}
end

modelType = upper(char(modelType));
omega1 = 2*pi*f1;
period1 = 1/f1;
timeRatio = tauThermal/period1;

transitionFactor = transition_frequency_factor( ...
    modelType, omega1, tauRise);
gradientFactor = 1/sqrt(1 + (omega1*tauThermal)^2);
residualReference = transitionFactor*gradientFactor;

metrics = struct();
metrics.tau_th = tauThermal;
metrics.f1 = f1;
metrics.T1 = period1;
metrics.timeRatio = timeRatio;
metrics.B_sqrt = sqrt(timeRatio);
metrics.B_classical = metrics.B_sqrt;
metrics.omegaTau = omega1*tauThermal;
metrics.riseTimeRatio = tauRise/period1;
metrics.omegaTauRise = omega1*tauRise;
metrics.transitionFilter = transitionFactor;
metrics.gradientFilter = gradientFactor;
metrics.dynamicResidualReference = residualReference;
metrics.DAF_firstModeReference = 1 + residualReference;

% Backward-compatible names. These are explicitly references, not exact
% Boley plate solutions.
metrics.filterIndex = metrics.omegaTau;
metrics.B_effective = metrics.omegaTau;
metrics.DAF_screening = metrics.DAF_firstModeReference;
metrics.DAF_theoretical = metrics.DAF_firstModeReference;

if metrics.omegaTau < 0.3
    metrics.regime = 'rapid-thermal/dynamic';
elseif metrics.omegaTau <= 3
    metrics.regime = 'transition';
else
    metrics.regime = 'slow-thermal/quasi-static';
end
metrics.note = [ ...
    'B_sqrt=sqrt(tau_th/T1). DAF_firstModeReference uses the selected ' ...
    'heat-flux transition spectrum multiplied by a first-order ' ...
    'through-thickness gradient filter; it is not an exact 2D FEM result.'];
end

function factor = transition_frequency_factor(modelType, omega1, tauRise)
if strcmp(modelType,'STEP') || tauRise <= eps
    factor = 1;
    return;
end

switch modelType
    case {'RAMP','LINEAR'}
        ratio = omega1*tauRise/(2*pi);
        factor = abs(sinc(ratio));
    case {'SINUSOIDAL','EXPONENTIAL'}
        % The residual vibration of an undamped mode is proportional to
        % the magnitude of the Fourier transform of dg/dt at omega1.
        nIntegration = 4001;
        time = linspace(0,tauRise,nIntegration);
        normalizedRise = zeros(size(time));
        switch modelType
            case 'SINUSOIDAL'
                normalizedRise = sin(0.5*pi*time/tauRise);
            case 'EXPONENTIAL'
                tauConstant = -tauRise/log(1-0.982);
                normalizedRise = 1-exp(-time/tauConstant);
                normalizedRise(end) = 1;
        end
        increments = diff(normalizedRise);
        timeMid = 0.5*(time(1:end-1)+time(2:end));
        factor = abs(sum(increments.*exp(-1i*omega1*timeMid)));
    otherwise
        error('compute_tiv_screening_metrics:UnknownModel', ...
            'Unknown heat-flux temporal model "%s".',modelType);
end
factor = min(max(real(factor),0),1);
end
