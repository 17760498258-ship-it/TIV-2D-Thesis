function result = compute_orbit_boley_v22(orbit_names, params, modal, options)
% compute_orbit_boley_v22 — Full Boley chain for orbit comparison (v22)
%
% Orbit → Heat Flux Rise Time → Temperature Field → tau → Boley
% Produces Classical, RSS, and FEM (when available) for each orbit.
%
% OUTPUT: result struct per orbit with .environment, .boley, .daf, .summary

if nargin < 4, options = struct(); end

n_orb = length(orbit_names);
run_thermal = isfield(options, 'run_thermal') && options.run_thermal;

for io = 1:n_orb
    env = compute_orbit_environment_v22(orbit_names{io});

    % Build orbit-specific params
    ps = params;
    ps.orbit_preset = orbit_names{io};
    ps.heat_flux_max = env.solar_flux_incident;
    ps.heat_flux_rise_time = env.tau_r_equiv;
    ps.orbit_period = round(env.period_s);
    ps.shadow_ratio = env.shadow_ratio;
    ps.penumbra_s = env.penumbra_s;

    % Boley: Classical, RSS
    boley = evaluate_boley(ps, modal);

    % FEM extraction (if thermal sim available)
    tau_FEM = NaN; B_FEM = NaN; DAF_FEM = NaN; fem_valid = false;
    if run_thermal
        try
            ps_th = ps; ps_th.t_end = min(env.period_s, 5000); ps_th.dt = max(ps.dt, 1.0);
            thermal = solve_thermal_transient_v21(ps_th, modal, struct('dt',ps_th.dt,'t_end',ps_th.t_end));
            tmap = get_temperature_dof_map_v22(thermal, modal, ps_th);
            if tmap.has_harmonics
                TD_tip = tmap.delta_T_cs_tip;
                TD_ss = TD_tip(end);
                if TD_ss > 1e-6 && all(diff(TD_tip(round(length(TD_tip)*0.1):end)) >= -1e-12)
                    idx63 = find(TD_tip >= 0.632*TD_ss, 1, 'first');
                    if ~isempty(idx63) && idx63 > 1
                        tau_FEM = thermal.t(idx63) - ps_th.heat_flux_start_time;
                        B_FEM = modal.omega(1) * tau_FEM;
                        fem_valid = true;
                    end
                end
            end
        catch
        end
    end

    % Store results
    result(io).environment = env;
    result(io).classical.B = boley.B_classical;
    result(io).classical.DAF = boley.DAF_theory_classical;
    result(io).classical.tau = boley.tau_th_classical;
    result(io).rss.B = boley.B_effective_analytical;
    result(io).rss.DAF = boley.DAF_theory_analytical;
    result(io).rss.tau = boley.tau_eff_analytical;
    result(io).fem.B = B_FEM;
    result(io).fem.DAF = DAF_FEM;
    result(io).fem.tau = tau_FEM;
    result(io).fem.valid = fem_valid;

    % Error
    if fem_valid && B_FEM > 0
        result(io).err_B_pct = abs(boley.B_effective_analytical - B_FEM) / B_FEM * 100;
    else
        result(io).err_B_pct = NaN;
    end

    % Summary
    if boley.B_effective_analytical < 1
        region = 'Dynamic'; risk_level = 'High'; rec = 'Full coupled FEM required.';
    elseif boley.B_effective_analytical < 10
        region = 'Transition'; risk_level = 'Moderate'; rec = 'Coupled thermal-structural FEM recommended.';
    else
        region = 'Quasi-static'; risk_level = 'Low'; rec = 'Sequential (uncoupled) analysis sufficient.';
    end
    result(io).summary.region = region;
    result(io).summary.risk_level = risk_level;
    result(io).summary.recommendation = rec;
    result(io).summary.tau_r_equiv = env.tau_r_equiv;
end
end
