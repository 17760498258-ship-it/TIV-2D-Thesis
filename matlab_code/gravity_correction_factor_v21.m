function gcf = gravity_correction_factor_v21(params, modal, options)
% gravity_correction_factor_v21 [v21.1]
% Cf = f_orbit / f_ground. Vertical tension: Cf<1. Horizontal: calibration only.
if nargin < 3, options = struct(); end
if ~isfield(options, 'mode'), options.mode = 'physics'; end
if ~isfield(options, 'test_mode'), options.test_mode = 'orbit'; end
if ~isfield(options, 'g_value'), options.g_value = 9.81; end

f_orbit = modal.frequencies(1);
L = modal.L; E = modal.E; Iy = modal.Iy;
tm = modal.total_mass; g = options.g_value;

switch lower(options.mode)
    case 'calibration'
        switch lower(options.test_mode)
            case 'horizontal'
                Cf = 2.24;
                gcf.description = '[CALIBRATION] Cf=2.24 from Fan(2020). VALID ONLY for L=2.05m 304SS specimen.';
            case 'suspended'
                Cf = 0.98;
                gcf.description = '[CALIBRATION] Cf=0.98 from Wang(2022) suspension.';
            case 'vertical'
                Pc = pi^2*E*Iy/(4*L^2); sr = sqrt(1+tm*g/max(Pc,1e-15));
                Cf = 1/sr;
                gcf.description = sprintf('[CALIBRATION] Vertical. Cf=%s', num2str(Cf));
            case 'orbit'
                Cf = 1;
                gcf.description = '[CALIBRATION] Orbit microgravity.';
            otherwise, Cf = 1; gcf.description = '[CALIBRATION] Unknown mode.';
        end
        f_ground = f_orbit / Cf;

    case 'physics'
        switch lower(options.test_mode)
            case 'orbit'
                Cf = 1; f_ground = f_orbit;
                gcf.description = '[PHYSICS] Orbit: no gravity.';
            case 'horizontal'
                Pa = tm * g * 0.5; Pc = pi^2*E*Iy/(4*L^2);
                sr = sqrt(1 + Pa/max(Pc,1e-15)); Cf = sr; f_ground = f_orbit/Cf;
                gcf.description = sprintf('[PHYSICS] Horizontal (ROUGH). Cf=%s. Fan(2020) Cf=2.24 for L=2.05m. Use calibration for that geometry.', num2str(Cf));
            case 'vertical'
                Pa = tm * g; Pc = pi^2*E*Iy/(4*L^2);
                sr = sqrt(1 + Pa/max(Pc,1e-15));
                Cf = 1/sr;   % Cf<1 because f_ground > f_orbit (tension stiffening)
                f_ground = sr * f_orbit;
                gcf.description = sprintf('[PHYSICS] Vertical tension. Cf=%s (f_ground=%s > f_orbit=%s).', num2str(Cf), num2str(f_ground), num2str(f_orbit));
            case 'suspended'
                Cf = 0.98; f_ground = f_orbit/Cf;
                gcf.description = '[PHYSICS] Suspended: Cf=0.98 (Wang 2022).';
            otherwise, Cf = 1; f_ground = f_orbit; end
    otherwise
        error('gravity_correction_factor_v21: unknown mode %s', options.mode);
end

gcf.mode = options.mode;
gcf.test_mode = options.test_mode;
gcf.f_orbit = f_orbit;
gcf.f_ground = f_ground;
gcf.Cf = Cf;

% Warn if calibration used on non-standard geometry
if strcmp(options.mode, 'calibration') && abs(L - 2.05) > 0.01
    warning('[v21 Gravity] Calibration Cf=2.24 valid only for L=2.05m Fan specimen. Current L=%.2fm. Consider physics mode.', L);
end
end
