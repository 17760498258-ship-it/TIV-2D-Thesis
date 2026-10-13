function truth = tiv_phase2_structural_truth()
%TIV_PHASE2_STRUCTURAL_TRUTH Evidence-labelled structural benchmark fixture.
%
% This validation-only fixture transcribes the structural quantities in:
% Wei et al., Vibration 2026, 9, 41, DOI 10.3390/vibration9020041.
% Quantities not stated by that source remain explicitly assumed/defaulted.

truth.source.title = ['Research on the Influence of Gravity Environment on ' ...
    'Thermally Induced Vibration of Large-Scale Space Structures'];
truth.source.doi = '10.3390/vibration9020041';
truth.source.url = 'https://doi.org/10.3390/vibration9020041';
truth.source.pages = '4-5, 9-10, 13, 15-17';

truth.published.L_m = 2.05;
truth.published.Do_m = 0.004;
truth.published.Di_m = 0.0037;
truth.published.thickness_m = 0.00015;
truth.published.E_Pa = 196e9;
truth.published.rho_kg_m3 = 7800;
truth.published.tip_mass_kg = 0.154;
truth.published.element_number = 20;
truth.published.element_type = ['two-node Fourier thin-walled circular beam; ' ...
    'Euler-Bernoulli structural kinematics'];
truth.published.boundary_condition = 'root node fully clamped (all six DOFs)';
truth.published.dof_ordering = '[ux uy uz theta_x theta_y theta_z] per node';
truth.published.tip_mass_formulation = 'mass-point element at free end';
truth.published.frequency_ground_experiment_Hz = 0.429;
truth.published.frequency_ground_uncertainty_Hz = 0.007;
truth.published.frequency_ground_fem_Hz = 0.422;
truth.published.frequency_gravity_free_fem_Hz = 0.188;

truth.derived.A_m2 = pi/4 * (truth.published.Do_m^2 - truth.published.Di_m^2);
truth.derived.I_m4 = pi/64 * (truth.published.Do_m^4 - truth.published.Di_m^4);
truth.derived.beam_mass_kg = truth.published.rho_kg_m3 * truth.derived.A_m2 * truth.published.L_m;

% The paper does not publish these quantities.
truth.assumed.nu = 0.30; % inactive in the planar Euler-Bernoulli solver
truth.assumed.tip_rotational_inertia_kgm2 = 0;
truth.assumed.beam_mass_formulation = 'Euler-Bernoulli consistent mass matrix';
truth.default.gui_tip_rotational_inertia = 200;
truth.default.gui_tip_rotational_inertia_units = ['not displayed in GUI; backend ' ...
    'uses the value directly as kg m^2'];

% Values currently present in the repository benchmark catalog/smoke path.
truth.current_code.catalog_Do_m = 0.00385;
truth.current_code.catalog_Di_m = 0.00355;
truth.current_code.catalog_tip_mass_kg = 0.15412;
truth.current_code.smoke_tip_rotational_inertia_kgm2 = 0;
truth.current_code.gui_tip_rotational_inertia = 200;

% Frozen before numerical execution.
truth.tolerance.published_gravity_free_relative_percent = 2.0;
truth.tolerance.analytical_relative_percent = 0.5;
truth.tolerance.symmetry_relative = 1e-12;
truth.tolerance.eigen_residual_relative = 1e-8;
end
