function Kg = assemble_geometric_stiffness_beam(L_elem, N_func, x_elem_start, options)
%ASSEMBLE_GEOMETRIC_STIFFNESS_BEAM  Element geometric stiffness from axial force
%
% Assembles the 4x4 geometric stiffness matrix for a 2D beam element
% subject to a variable axial force N(x). Uses consistent interpolation
% of N(x) within the element via linear shape functions.
%
% Input:
%   L_elem       — element length [m]
%   N_func       — function handle N(x) returning axial force at position x [N]
%                  (positive = tension, negative = compression)
%   x_elem_start — global x-coordinate of element's left node [m]
%   options      — (optional) struct:
%     .n_gauss    — number of Gauss points (default: 2)
%     .use_lumped — use lumped geometric stiffness (default: false)
%
% Output:
%   Kg — 4x4 geometric stiffness matrix [N/m]
%        DOF order: [v1, θ1, v2, θ2]
%
% Reference: Przemieniecki (1968), Cook et al. (2002)
%   Standard consistent geometric stiffness for Hermite beam element.

if nargin < 4, options = struct(); end
n_gauss = 2;
if isfield(options, 'n_gauss'), n_gauss = options.n_gauss; end

% Gauss quadrature points and weights (2-point default)
switch n_gauss
    case 2
        xi_gauss = [-1/sqrt(3), 1/sqrt(3)];
        w_gauss  = [1, 1];
    case 3
        xi_gauss = [-sqrt(3/5), 0, sqrt(3/5)];
        w_gauss  = [5/9, 8/9, 5/9];
    otherwise
        [xi_gauss, w_gauss] = lgwt(n_gauss, -1, 1);
end

Kg = zeros(4, 4);
J = L_elem / 2;  % Jacobian: dx/dξ = L/2

for gp = 1:n_gauss
    xi = xi_gauss(gp);
    w  = w_gauss(gp);

    % Physical coordinate at Gauss point
    x_gp = x_elem_start + (xi + 1) * L_elem / 2;

    % Axial force at Gauss point (positive = tension)
    N_val = N_func(x_gp);

    % Hermite shape function derivatives w.r.t. ξ
    % H1 = 1/4*(1-ξ)²*(2+ξ), H2 = L/8*(1-ξ)²*(1+ξ)
    % H3 = 1/4*(1+ξ)²*(2-ξ), H4 = L/8*(1+ξ)²*(ξ-1)
    dH1 = (3*xi^2 - 3) / 4;           % dH1/dξ
    dH2 = L_elem * (3*xi^2 - 2*xi - 1) / 8;  % dH2/dξ
    dH3 = (3 - 3*xi^2) / 4;           % dH3/dξ
    dH4 = L_elem * (3*xi^2 + 2*xi - 1) / 8;  % dH4/dξ

    % Shape function derivatives w.r.t. x: dH/dx = dH/dξ * dξ/dx = dH/dξ / J
    dN_dx = [dH1, dH2, dH3, dH4] / J;

    % Geometric stiffness contribution: Kg += N * (dN/dx)'*(dN/dx) * J * w
    Kg = Kg + N_val * (dN_dx' * dN_dx) * J * w;
end

% Sign convention: Kg is assembled for (K + Kg) formulation
% Positive N (tension) → Kg positive-definite → frequency increases
% Negative N (compression) → Kg negative-definite → frequency decreases
end

function [x, w] = lgwt(N, a, b)
% Gauss-Legendre quadrature nodes and weights on [a,b]
% Fallback for n_gauss > 3
beta = (1:N-1) ./ sqrt(4*(1:N-1).^2 - 1);
J = diag(beta, 1) + diag(beta, -1);
[V, D] = eig(J);
x_nodes = diag(D);
w_nodes = 2 * V(1,:).^2;
% Map from [-1,1] to [a,b]
x = (b-a)/2 * x_nodes + (a+b)/2;
w = (b-a)/2 * w_nodes;
x = x'; w = w';
end
