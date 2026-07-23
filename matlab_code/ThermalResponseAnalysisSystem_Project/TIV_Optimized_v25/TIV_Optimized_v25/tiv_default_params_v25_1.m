function p = tiv_default_params_v25_1()
%TIV_DEFAULT_PARAMS_V25_1 Reproducible baseline parameters for v25.1.
%
% Changes from v25:
%   - Sun direction: pure numeric unit vector for 60° incidence
%     (replaces [1;0;sqrt(3)] which required expression parser)
%   - Gravity direction normalized
%   - Version field added
%   - All vectors are normalized column vectors

p = struct();

% --- Version ---
p.app_version = 'v25.1';

% --- Geometry ---
p.l     = 5.91;        % Length (m)
p.d     = 0.02184;     % Outer diameter (m)
p.thick = 0.000235;    % Wall thickness (m)
p.ne    = 10;          % Number of elements

% Derived geometry
p.A = pi/4 * (p.d^2 - (p.d - 2*p.thick)^2);

% Tip mass/inertia
p.Mtip = 5;            % Tip mass (kg)
p.Jtip = 200;          % Tip rotary inertia (kg·m^2)

% --- Material (304SS default) ---
p.E     = 193e9;       % Elastic modulus (Pa)
p.rho   = 7010;        % Density (kg/m^3)
p.nu    = 0.3;         % Poisson ratio
p.G     = p.E / (2*(1+p.nu));  % Shear modulus (Pa)
p.mu    = 0.02;        % Damping ratio

% --- Thermal ---
p.c       = 502;        % Specific heat capacity (J/kg·K)
p.k       = 16.61;      % Thermal conductivity (W/m·K)
p.alpha   = 1.613e-5;   % Thermal expansion coefficient (/K)
p.epsilon = 0.13;       % Surface emissivity
p.alpha_solar = 0.5;    % Solar absorptivity
p.T0      = 173;        % Initial temperature (K)

% --- Temporal ---
p.dt               = 0.1;     % Time step (s)
p.t_end            = 1000;    % Simulation end time (s)
p.use_adaptive_dt  = false;   % Adaptive time stepping

% --- Analysis ---
p.is_coupled    = true;                     % Thermo-mechanical coupling
p.analysis_type = '热致振动分析';            % Analysis type

% --- Sun direction ---
% Unit vector at 60° incidence: cos(60°)=0.5, sqrt(1-0.5²)=0.866025403784
% Pure numeric — no expression parsing required
p.vsun = [0.5; 0; 0.866025403784];
p.vsun = p.vsun / norm(p.vsun);  % Ensure unit length

% --- Gravity ---
p.include_gravity   = false;
p.g                 = 9.81;        % Gravitational acceleration (m/s²)
p.gravity_direction = [0; -1; 0];  % Downward (unit vector)
p.gravity_direction = p.gravity_direction / norm(p.gravity_direction);
p.gravity_test_mode = 'orbit';     % 'orbit' | 'horizontal' | 'vertical' | 'suspended'

% --- Heat flux ---
p.heat_flux_mode       = 'constant';   % 'constant' | 'linear' | 'sinusoidal' | 'exponential'
p.heat_flux_max        = 1372;         % Maximum heat flux (W/m²)
p.heat_flux_rise_time  = 100;          % Rise time (s)
p.heat_flux_start_time = 0;            % Start time (s)
p.heat_flux_cyclic     = false;        % Cyclic heat flux flag

% --- Orbit (representative screening, not mission-specific) ---
p.orbit_period   = 5687;               % Orbit period (s)
p.shadow_ratio   = 2146/5687;          % Shadow fraction
p.orbit_preset   = 'manual';           % Orbit preset identifier
p.penumbra_s     = 9;                  % Penumbra duration (s)

% --- Material settings ---
p.material_name     = 'User';          % Material identifier
p.use_temp_dependent = false;          % Temperature-dependent properties
p.use_exp_tau       = false;           % Experimental TCT
p.tau_exp           = NaN;             % Experimental TCT value

% --- Cross-section ---
p.cross_section_type = 'closed';       % 'closed' | 'open'

% --- Hub coupling ---
p.use_hub_coupling = false;            % Hub-beam coupling flag
p.I_hub            = 130;              % Hub inertia (kg·m²)
p.k_sada           = 50;               % SADA stiffness (Nm/rad)

% --- Space environment ---
p.T_space = 2.7;                       % Space background temperature (K)
end
