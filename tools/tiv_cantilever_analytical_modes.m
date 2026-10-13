function result = tiv_cantilever_analytical_modes(params, nModes)
%TIV_CANTILEVER_ANALYTICAL_MODES Continuous Euler-Bernoulli reference.
%
% Independent of the finite-element assembly. The characteristic determinant
% enforces free-end shear/moment balance with a point mass and optional rotary
% inertia. It is used only as a validation reference, never as a FEM replacement.

if nargin < 2
    nModes = 10;
end

L = params.l;
D = params.d;
t = params.thick;
E = params.E;
rho = params.rho;
Mt = params.Mtip;
Jt = params.Jtip;
Di = D - 2*t;
A = pi/4 * (D^2 - Di^2);
I = pi/64 * (D^4 - Di^4);
mu = Mt / (rho*A*L);
rj = Jt / (rho*A*L^3);

detfun = @(b) local_characteristic_determinant(b, mu, rj);
grid = linspace(1e-5, (nModes + 3)*pi, 250000);
values = arrayfun(detfun, grid);
rootsFound = zeros(0,1);
for i = 1:numel(grid)-1
    if ~isfinite(values(i)) || ~isfinite(values(i+1))
        continue;
    end
    if values(i) == 0 || values(i)*values(i+1) < 0
        candidate = fzero(detfun, [grid(i), grid(i+1)]);
        if candidate > 0 && (isempty(rootsFound) || abs(candidate-rootsFound(end)) > 1e-6)
            rootsFound(end+1,1) = candidate; %#ok<AGROW>
            if numel(rootsFound) >= nModes
                break;
            end
        end
    end
end
if numel(rootsFound) < nModes
    error('TIV:Phase2:AnalyticalRoots', ...
        'Only %d analytical roots were found; %d requested.', numel(rootsFound), nModes);
end

omega = rootsFound.^2 .* sqrt(E*I/(rho*A*L^4));
result.beta = rootsFound;
result.omega = omega;
result.frequencies = omega/(2*pi);
result.A = A;
result.I = I;
result.mass_ratio = mu;
result.rotary_inertia_ratio = rj;
result.model = 'continuous Euler-Bernoulli characteristic determinant';
end

function value = local_characteristic_determinant(b, mu, rj)
ch = cosh(b); sh = sinh(b); c = cos(b); s = sin(b);
a0 = ch-c;             b0 = sh-s;
a1 = b.*(sh+s);        b1 = b.*(ch-c);
a2 = b.^2.*(ch+c);     b2 = b.^2.*(sh+s);
a3 = b.^3.*(sh-s);     b3 = b.^3.*(ch+c);
momentA = a2-rj.*b.^4.*a1;
momentB = b2-rj.*b.^4.*b1;
shearA = a3+mu.*b.^4.*a0;
shearB = b3+mu.*b.^4.*b0;
value = momentA.*shearB-momentB.*shearA;
end
