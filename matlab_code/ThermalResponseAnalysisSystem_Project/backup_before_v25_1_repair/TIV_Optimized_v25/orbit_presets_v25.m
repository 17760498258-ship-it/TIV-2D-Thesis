function orb = orbit_presets_v25(orbit_name,options)
%ORBIT_PRESETS_V25 Traceable orbit presets with explicit semantics.
if nargin<2, options=struct(); end
name=lower(strtrim(orbit_name));
orb=struct();
orb.reference_body='Earth'; orb.beta_deg=0; orb.analysis_level='screening';
orb.flux_semantics='applied_surface_boundary_flux';
orb.optics_already_applied=true;
orb.geometry_source=''; orb.data_source=''; orb.is_literature_replay=false;

switch name
    case {'leo','low earth orbit'}
        orb.name='LEO (508 km, Jiang 2025 replay)'; orb.altitude_km=508;
        orb.orbit_radius_reference='Earth-surface altitude';
        orb.period_s=5687; orb.umbra_s=2146; orb.penumbra_s=9;
        orb.solar_boundary=964.4; orb.earth_IR_boundary=165.2; orb.albedo_boundary=280.7;
        orb.data_source='Jiang et al. (2025), IJASS, orbit heat-flux replay';
        orb.geometry_source='Jiang et al. (2025)'; orb.is_literature_replay=true;
    case {'geo','geostationary'}
        orb.name='GEO (Jiang 2025 replay)'; orb.altitude_km=36000;
        orb.orbit_radius_reference='Earth-surface altitude used in source';
        orb.period_s=86400; orb.umbra_s=3860; orb.penumbra_s=150;
        orb.solar_boundary=964.4; orb.earth_IR_boundary=1.0; orb.albedo_boundary=0.5;
        orb.data_source='Jiang et al. (2025), IJASS, eclipse-season replay';
        orb.geometry_source='Jiang et al. (2025)'; orb.is_literature_replay=true;
    case {'dro','distant retrograde orbit'}
        orb.name='DRO (Jiang 2025 CR3BP replay)'; orb.altitude_km=70000;
        orb.reference_body='Earth-Moon CR3BP';
        orb.orbit_radius_reference='source-defined lunar/DRO scale; not Earth altitude';
        orb.period_s=1209600; orb.umbra_s=17280; orb.penumbra_s=2196;
        orb.solar_boundary=964.4; orb.earth_IR_boundary=0.01; orb.albedo_boundary=0.01;
        orb.data_source='Jiang et al. (2025), IJASS, CR3BP replay';
        orb.geometry_source='Jiang et al. (2025), not two-body geometry'; orb.is_literature_replay=true;
    case {'sso','sun-synchronous'}
        orb.name='SSO 600 km representative beta=0'; orb.altitude_km=600;
        orb.orbit_radius_reference='Earth-surface altitude';
        e=compute_eclipse_circular_v25(600,0);
        orb.period_s=e.period_s; orb.umbra_s=e.umbra_s; orb.penumbra_s=e.penumbra_single_s;
        orb.solar_boundary=NaN; orb.earth_IR_boundary=NaN; orb.albedo_boundary=NaN;
        orb.flux_semantics='not_defined_for_representative_geometry'; orb.optics_already_applied=false;
        orb.data_source='Representative circular SSO geometry only; heat flux requires beta/LTAN/attitude';
        orb.geometry_source=e.model; orb.is_literature_replay=false;
    case {'meo','medium earth orbit','gps'}
        orb.name='MEO/GPS 20200 km representative beta=0'; orb.altitude_km=20200;
        orb.orbit_radius_reference='Earth-surface altitude';
        e=compute_eclipse_circular_v25(20200,0);
        orb.period_s=e.period_s; orb.umbra_s=e.umbra_s; orb.penumbra_s=e.penumbra_single_s;
        orb.solar_boundary=NaN; orb.earth_IR_boundary=NaN; orb.albedo_boundary=NaN;
        orb.flux_semantics='not_defined_for_representative_geometry'; orb.optics_already_applied=false;
        orb.data_source='Representative GPS-like circular geometry; heat flux not replayed';
        orb.geometry_source=e.model; orb.is_literature_replay=false;
    otherwise
        error('TIV:Orbit:Unknown','Unknown orbit: %s',orbit_name);
end
orb.shadow_ratio=orb.umbra_s/orb.period_s;
orb.tau_r_equiv=orb.penumbra_s;
% Explicit legacy aliases: values are applied boundary fluxes, not raw incident irradiance.
orb.solar_flux=orb.solar_boundary; orb.earth_ir=orb.earth_IR_boundary; orb.albedo_flux=orb.albedo_boundary;
end
