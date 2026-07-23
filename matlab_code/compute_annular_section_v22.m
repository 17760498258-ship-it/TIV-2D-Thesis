function section = compute_annular_section_v22(D, thickness)
% compute_annular_section_v22 — Exact annular cross-section (v22)
% Single source of truth for all cross-section computations.
% Replaces scattered pi*D*t and pi*D^3*t/8 throughout the project.
%
% FORMULAS (standard mechanics of materials):
%   Di = D - 2*t
%   A  = π/4*(D² - Di²)
%   Iy = π/64*(D⁴ - Di⁴)
%   J  = π/32*(D⁴ - Di⁴)
%
% INPUT:  D — outer diameter [m], thickness — wall thickness [m]
% OUTPUT: section struct with SI units

if nargin < 2, error('compute_annular_section_v22: requires D and thickness'); end
if thickness <= 0, error('compute_annular_section_v22: thickness must be > 0'); end
if thickness >= D/2
    error('compute_annular_section_v22: thickness (%.6f) >= radius (%.6f)', thickness, D/2);
end

section.Do = D;
section.thickness = thickness;
section.Di = D - 2*thickness;

% Exact annular ring formulas
section.A  = pi/4 * (D^2 - section.Di^2);
section.Iy = pi/64 * (D^4 - section.Di^4);
section.Iz = section.Iy;  % symmetric
section.J  = pi/32 * (D^4 - section.Di^4);
section.perimeter = pi * D;

% Thin-wall validation
section.thin_wall_ratio = thickness / D;
section.is_thin_wall_valid = (section.thin_wall_ratio < 0.05);
if ~section.is_thin_wall_valid
    section.thin_wall_note = 'Thickness/D > 0.05; thin-wall approximation not recommended.';
else
    section.thin_wall_note = 'Thin-wall valid (t/D < 0.05).';
end
end
