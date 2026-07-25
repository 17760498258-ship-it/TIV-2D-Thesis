%% heat_flux_value.m — Single-point heat flux evaluation (NL-0.6: STEP fix)
%  Four temporal models: STEP, LINEAR, SINUSOIDAL, EXPONENTIAL
%  NL-0.6: STEP returns 0 for t < t0 (was incorrectly returning qMax)

function q = heat_flux_value(t, qMax, t0, tauRise, modelType, cos_factor)
if nargin < 6, cos_factor = 1; end
tau = t - t0;
switch upper(modelType)
    case 'STEP'
        if tau < 0, q = 0; else, q = qMax * cos_factor; end
    case {'LINEAR','RAMP'}
        if tau < 0, q = 0;
        elseif tau < tauRise, q = qMax * (tau/tauRise) * cos_factor;
        else, q = qMax * cos_factor;
        end
    case 'SINUSOIDAL'
        if tau < 0, q = 0;
        elseif tau < tauRise, q = qMax * sin(pi/2 * tau/tauRise) * cos_factor;
        else, q = qMax * cos_factor;
        end
    case 'EXPONENTIAL'
        if tauRise < eps, tauC = 1;
        else, tauC = -tauRise / log(1 - 0.982); end
        if tau < 0, q = 0;
        elseif tau < tauRise, q = qMax * (1 - exp(-tau/tauC)) * cos_factor;
        else, q = qMax * cos_factor;
        end
    otherwise
        q = 0;
end
q = max(q, 0);
end
