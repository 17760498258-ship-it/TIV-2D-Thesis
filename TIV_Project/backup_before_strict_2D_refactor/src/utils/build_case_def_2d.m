%% build_case_def_2d.m — GUI → caseDef (v5.1: SI conversion, no hardcoded params)
%  All inputs from GUI in display units, converted to SI here.
%  Explicit fields for absorptivity, emissivity, T_ref, T_space, damping.
function cd = build_case_def_2d(LxE,LyE,hE,nxE,nyE,EE,rE,nE,zE,aE,kE,cE,epE,t0E,...
        imE,trE,saE,dtE,teE,hfD,bcD,grC,cpC)
% ── Geometry (display→SI) ──────────────────────────────────────────
cd.geometry.Lx = LxE.Value;           % m
cd.geometry.Ly = LyE.Value;           % m
cd.geometry.h  = hE.Value / 1000;     % mm → m

% ── Mesh ────────────────────────────────────────────────────────────
cd.mesh.nx = round(nxE.Value);
cd.mesh.ny = round(nyE.Value);

% ── Material (display→SI) ───────────────────────────────────────────
cd.material.E   = EE.Value * 1e9;     % GPa → Pa
cd.material.nu  = nE.Value;
cd.material.rho = rE.Value;           % kg/m³
cd.material.alpha = aE.Value;         % /K
cd.material.kx = kE.Value;            % W/(m·K)
cd.material.ky = kE.Value;
cd.material.kz = kE.Value;
cd.material.cp = cE.Value;            % J/(kg·K)

% ── Surface properties (explicit, NOT hardcoded) ────────────────────
cd.surface.top.absorptivity    = 0.5;   % FIXME: add GUI control
cd.surface.top.emissivity      = epE.Value;
cd.surface.bottom.absorptivity = 0.0;
cd.surface.bottom.emissivity   = epE.Value;

% ── Thermal ─────────────────────────────────────────────────────────
cd.thermal.T_initial = t0E.Value;      % K
cd.thermal.T_ref     = t0E.Value;      % K (default = T_initial)
cd.thermal.T_space   = 4;              % K

% ── Boundary ────────────────────────────────────────────────────────
cd.boundary.type = bcD.Value;
cd.boundary.transverseType = bcD.Value;
cd.boundary.inPlaneType    = 'FREE';   % FIXME: add GUI control

% ── Heat flux ───────────────────────────────────────────────────────
hfVal = hfD.Value;
if contains(hfVal,'ramp')||contains(hfVal,'linear'); hm='RAMP';
elseif contains(hfVal,'sin'); hm='SINUSOIDAL';
elseif contains(hfVal,'exp'); hm='EXPONENTIAL';
else hm='STEP';
end
cd.heatFlux.temporalModel    = hm;
cd.heatFlux.incidentPeak     = imE.Value;     % W/m²
cd.heatFlux.riseTime         = trE.Value;      % s
cd.heatFlux.startTime        = 0;              % s
cd.heatFlux.incidenceAngle   = saE.Value;      % deg
cd.heatFlux.illuminationSurface = 'TOP';

% ── Solver ──────────────────────────────────────────────────────────
cd.solver.dt                = dtE.Value;       % s
cd.solver.tEnd              = teE.Value;       % s
cd.solver.thermalIntegrator = 'CRANK_NICOLSON';
cd.solver.structuralIntegrator = 'NEWMARK_AVERAGE_ACCELERATION';
cd.solver.radiationModel    = 'NONLINEAR_T4';

% ── Gravity ─────────────────────────────────────────────────────────
cd.gravity.enabled = grC.Value;
cd.gravity.mode    = 'OFF';
if cd.gravity.enabled
    cd.gravity.g_value = 9.81;
    cd.gravity.mode    = 'SUDDEN_APPLICATION';
end

% ── Damping ─────────────────────────────────────────────────────────
cd.damping.model = 'RAYLEIGH_MASS_PROPORTIONAL';
cd.damping.zeta  = zE.Value;
% a0 = 2*zeta*omega1 (computed after f1 known in solver)
cd.damping.a0 = 2 * cd.damping.zeta;  % will be multiplied by omega1
cd.damping.a1 = 0;

% ── Analysis (defaults for v5.1) ────────────────────────────────────
cd.analysis.structuralModel = 'LINEAR_MINDLIN';
cd.analysis.analysisType    = 'LINEAR_TRANSIENT';
cd.analysis.couplingMode    = 'ONE_WAY_SEQUENTIAL';
cd.analysis.qualityMode     = 'SCREENING';

% ── Observation ─────────────────────────────────────────────────────
cd.observation.autoSelect = true;
cd.observation.fftPoint   = 'FREE_CORNER';
cd.observation.dafPoint   = 'FREE_CORNER';

% ── Output ──────────────────────────────────────────────────────────
cd.output.outputDirectory = '';
cd.output.exportFormat    = 'PNG_TIF_CSV';
cd.output.dpi             = 600;

% ── Metadata ────────────────────────────────────────────────────────
cd.metadata.guiVersion = '5.1';
cd.metadata.timestamp  = datestr(now);
end
