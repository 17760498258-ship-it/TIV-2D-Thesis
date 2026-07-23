%% Phase 2: Build formula evidence matrix and code traceability
restoredefaultpath;
outDir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code';
cd(outDir);

%% === 05_formula_evidence_matrix.csv ===
fid = fopen(fullfile(outDir, '05_formula_evidence_matrix.csv'), 'w');
fprintf(fid, ['Formula_ID,Topic,Formula_Name,Formula_Expression,Variables,UnitCheck,' ...
    'Literature,FilePath,Page,EqNumber,Context,ApplicableStructure,BoundaryCondition,' ...
    'HeatFluxCondition,IncludesDamping,IncludesGravity,ExperimentallyVerified,' ...
    'EvidenceLevel,RecommendedForCode,Notes\n']);

formulas = {
'F01','Boley','Classical Boley parameter','B = omega1 * tau_th','omega1=first angular frequency[rad/s]; tau_th=thermal characteristic time[s]','dimensionless','Wang et al.(2022) Acta Astronautica 192:341-350','1-s2.0-S009457652100686X-main.pdf','p.348 Section 3.3','Eq.(8)','Boley(1956) original; tau_th from rho*c*R^2/k','1D beam thin-walled tube','Cantilever','Step heat flux','No','No','Yes(Fan 2020 experiment)','A','YES','Core TIV parameter'
'F02','Boley','Effective Boley parameter','B_eff = omega1 * T_eff','T_eff=effective TCT from FEM TD data[s]','dimensionless','Wang et al.(2022) Acta Astronautica 192:341-350','1-s2.0-S009457652100686X-main.pdf','p.348-349 Section 4.3','Eq.(12)','T_eff is time to reach (1-e^-1) of stable TD from FEM. NOT RSS','1D beam thin-walled tube','Cantilever','Ramped heat flux','No','No','Yes(FEM+experiment)','A','YES','Teff extracted from FEM TD data statistically, NOT RSS formula'
'F03','Boley','RSS effective TCT','tau_eff = sqrt(tau_th^2 + tau_r^2)','tau_th=classical TCT[s]; tau_r=heat flux rise time[s]','seconds','CODE ENGINEERING ASSUMPTION','N/A','N/A','N/A','This RSS is code-defined approximation. Wang 2022 uses FEM-extracted Teff','1D beam','Any','Any','No','No','No','D','NO-mark as engineering approx','Wang 2022 Fig.5: Teff depends on flux rate. RSS NOT in Wang 2022'
'F04','Boley','DAF formula','DAF = 1 + 1/sqrt(1 + B^2)','B=Boley number[dimensionless]','dimensionless','Boley(1956); Wang et al.(2022) Eq.(9)(13)','1-s2.0-S009457652100686X-main.pdf','p.348 Section 3.3','Eq.(9)(13)','(umax/ust_max)=1+1/sqrt(1+B^2). Boley 1956 approximate analysis','1D beam 1-DOF analog','Cantilever','Step or near-step heat flux','No','No','Yes(Wang 2022)','A','YES','Valid for step/rapid flux on linear Euler-Bernoulli beam'
'F05','Boley','B=1 transition threshold','B<1:dynamic; 1<B<10:transitional; B>10:quasi-static','B=Boley number[dimensionless]','dimensionless','Boley(1956,1972)','N/A','N/A','N/A','B=1 where DAF~1.414. B>10 gives DAF<1.1. TRANSITION indicators','Any linear beam','Any','Step heat flux','No','No','Partially(analytical)','A','YES','B=1 is TRANSITION indicator, NOT flutter threshold'
'F06','Gravity','Frequency correction (horizontal)','Cf = f_orbit/f_ground = 2.24','f_orbit=on-orbit[Hz]; f_ground=ground horizontal[Hz]','dimensionless','Fan et al.(2020) IJAM','Experimentalinvestigationofthethermallyinducedvibrationofaspaceboomsection_ScienceChina.pdf','Section 4','N/A','Ground: gravity reduced f from 0.422 to 0.188Hz. VALID ONLY for specimen','1D thin-walled tube L=2.05m','Horizontal cantilever','IR lamp','No','Yes(1g vs 0g)','Yes(experimental)','A','YES-calibration only','SPECIMEN-SPECIFIC. Not for arbitrary structures'
'F07','Gravity','Suspension string correction','f_orbit/f_suspended = 0.98','~2pct frequency overestimate','dimensionless','Wang et al.(2022) Acta Astronautica','1-s2.0-S009457652100686X-main.pdf','Section 4.2','N/A','Suspended string adds ~2pct frequency overestimate vs true on-orbit','1D thin-walled tube','Suspended cantilever','IR lamp','No','Yes(ground)','Yes(experimental)','A','YES','Wang 2022 observation. Suspension slightly overestimates orbit frequency'
'F08','Separation','RMS separation ratio','eta = RMS_dyn / RMS_st','RMS_dyn=std(dynamic)[m]; RMS_st=std(quasi-static)[m]','dimensionless','Han Ruoyu(2022)','环形天线热-结构分析与优化研究_韩若宇.txt','N/A','N/A','RMS separation ratio as TIV metric','Ring antenna truss','Various','Orbital heating','No','No','Numerical only','B','YES-with caution','Can blow up when RMS_st~0'
'F09','Escape','Escape time detection','t_esc = first time amp_env > 3*sigma_noise sustained 5+windows','sigma_noise=initial noise[m]; sustain=5+windows','seconds','Zhang Shuo(2022); Li Boyang','航天器大挠性附件的热致振动及振动控制分析_张硕.txt','N/A','N/A','Dormant-to-sudden growth in spacecraft flexible appendage TIV','Cantilever plate/beam','Cantilever','Solar radiation','Yes','No','Numerical only','B','YES-clear definition','NOT standard TIV term. Code-defined metric'
'F10','Radiation','Multi-source radiation','Q_total = alpha_s*S*cos(theta)+alpha_e*E_e*Xe+alpha_a*a*S*Xa','alpha_s=solar absorptivity; S=solar const; E_e=Earth IR; Xe=IR view factor; a=albedo','W/m^2','Jiang et al.(2025) AST','s42405-025-01029-y.txt','Section 2','N/A','LEO/GEO/DRO radiation with IR+albedo components','Satellite+solar arrays','LEO/GEO/DRO','Orbital cyclic','No','No','Numerical only','A','YES','Reference values: LEO S=964.4 E_e=165.2 albedo=280.7. NOT universal constants'
'F11','Composite','CLT ABD matrices','A=sum(Qbar_k*t_k); B=sum(Qbar_k*t_k*zbar_k); D=sum(Qbar_k*(t_k*zbar_k^2+t_k^3/12))','Qbar=transformed stiffness[Pa]; t_k=ply thickness[m]; zbar=mid-plane dist[m]','A[N/m];B[N];D[Nm]','Jones RM(1999); Wu Jianchen(2021)','基于等几何分析的梁板结构热致振动研究_吴剑晨.txt','Chapter 2-3','N/A','Standard CLT. Wu applied to TIV of beam/plate','Flat laminate','Various','Various','No','No','Yes(extensively validated)','A','YES','Old code cos^4/0.3*alpha formulas are NOT CLT'
'F12','Hub-Beam','Hub-beam coupled FEM','det(K_hb-omega^2*M_hb)=0; M_hb includes I_hub; K_hb includes k_sada','I_hub=hub inertia[kgm2]; k_sada=SADA stiffness[Nm/rad]','Hz','Xue et al.(2008); Fan et al.(2017)','中心舱体_附件耦合系统热颤振有限元分析_薛明德.txt','Section 3-4','N/A','Lagrange+Fourier FEM for hub-beam coupled thermal-dynamic system','Hub+flexible beam','Hub rotation+beam bending','Solar radiation','Yes(Rayleigh)','No','FEM verified','A','YES','Old code added flexibilities with incompatible units: m/N+rad/Nm+1/kg. DIMENSIONALLY WRONG'
'F13','Flutter','Graham+Yuan criterion','Sub-criterion A(bending v); Sub-criterion B(bending w+torsion). Either violated=flutter','f_bending[Hz]; f_torsion[Hz]; incidence angle[deg]','dimensionless','Yuan&Xiang(2018) CJA','A thermal-flutter criterion for an open thin-walled circular cantilever beam subject to solar heating.txt','Section 2.5','Eq.(sub-criteria)','Closed: Graham. Open: Yuan with sub-criteria A and B','Thin-walled beam','Cantilever','Solar radiation(sudden)','No','No','FEM verified','A','YES','Graham for CLOSED. Yuan for OPEN with bending-torsion coupling'
};

for i = 1:size(formulas, 1)
    fprintf(fid, '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n', formulas{i,:});
end
fclose(fid);
fprintf('05_formula_evidence_matrix.csv: %d formulas\n', size(formulas,1));

%% === 06_literature_code_traceability.csv ===
fid2 = fopen(fullfile(outDir, '06_literature_code_traceability.csv'), 'w');
fprintf(fid2, ['CodeFile,FunctionName,CodeLine,Module,CurrentFormula,CurrentParams,' ...
    'LiteratureAnnotation,ActualLiteratureFound,PageEqNumber,IsConsistent,IssueType,' ...
    'Severity,SuggestedAction,AlternativeFormula,VerificationMethod\n']);

traces = {
'compute_effective_boley_analytical.m','compute_effective_boley_analytical','100','Boley','tau_eff=sqrt(tau_th^2+tau_r^2)','tau_th, tau_r','Claims Wang 2022','Wang 2022 uses FEM-extracted Teff NOT RSS','Section 4.3 Eq.12','NO','Formula error','P1','Mark as engineering approx; add FEM-extracted option','Use FEM TD 63.2pct rise time','Compare RSS vs FEM Teff for 5 tau_r values'
'compute_effective_boley_analytical.m','compute_effective_boley_analytical','107-108','Boley','DAF=1+1/sqrt(1+B^2)','B_classical,B_effective','Cites Boley 1956','Boley(1956) confirmed; Wang(2022) Eq.9,13','Boley 1956; Wang Eq.9,13','YES','None','P0','Keep formula; add validity note','N/A','Verify DAF monotonic decrease with B'
'compute_effective_boley_analytical.m','compute_effective_boley_analytical','111-117','Boley','B>10 quasi-static; B<1 dynamic','B_effective','General literature','Boley(1956) approximate thresholds','Boley 1956,1972','YES','Over-interpretation','P2','B=1 is TRANSITION not flutter threshold','N/A','Document threshold meaning'
'gravity_correction_factor.m','gravity_correction_factor','64','Gravity','Cf=2.24','freq_ratio','Cites Fan 2020','Fan(2020) specimen-specific L=2.05m only','Section 4','NO','Over-generalization','P0','Add calibration mode; warn for non-Fan geometry','Physics-based geometric stiffness','Compare physics vs calibration for 3 geometries'
'gravity_correction_factor.m','gravity_correction_factor','66','Gravity','u_orbit/u_ground ~ f^2','disp_correction','Unclear','NOT in Fan 2020. Engineering inference','N/A','NO','Formula error','P2','Remove; compare full time histories instead','Full FEM comparison','Compare displacement time histories'
'gravity_correction_factor.m','gravity_correction_factor','95-99','Gravity','Default mode: no correction','Cf=1.0','Orbit default','Correct for orbit mode','N/A','YES','None','P3','Keep','N/A','N/A'
'laminate_effective_props.m','compute_laminate_props','75-86','Composite','E(theta)=E0*(cos^4+0.1*sin^4); alpha(theta)=alpha0*(cos^2+0.3*sin^2)','angles, material props','No literature cited','NOT CLT. These are empirical approximations','N/A','NO','Formula error','P0','Replace with proper CLT: Q, Qbar, A, B, D','Jones 1999 CLT formulation','Compare ABD output for [0/90]s [45/-45]s [0/90] with textbook'
'compute_hub_beam_frequency.m','compute_hub_beam_frequency','79','Hub-Beam','flex_total=1/k_beam+flex_sada+flex_hub','k_beam[N/m]; k_sada[Nm/rad]; I_hub[kgm2]','Cites Jiang 2025','Dimensional inconsistency: m/N+rad/Nm+1/kg','Xue 2008; Fan 2017','NO','Unit error','P0','Build 3-DOF M_hb K_hb eigenvalue model','det(K_hb-omega^2*M_hb)=0','Verify k_sada->Inf and I_hub->0 limits'
'compute_hub_beam_frequency.m','compute_hub_beam_frequency','83','Hub-Beam','freq_ratio=max(0.5,min(1.0,freq_ratio))','Arbitrary clamp','No justification','No literature basis','N/A','NO','Model over-simplification','P1','Remove clamp; report actual ratio with warning if extreme','N/A','Test k_sada sweep from 10 to 1e6'
'compute_sensitivity_tornado.m','compute_sensitivity_tornado','26','Sensitivity','delta=0.30 (OAT local)','+-30pct','Cites Fan 2010 PhD; Wang 2025','OAT is correct naming but not Sobol/Morris','Fan 2010 PhD','YES','Naming','P2','Explicitly label as OAT local sensitivity','Add Sobol if needed','Verify Sx=(dy/y)/(dx/x) formula'
'detect_escape_time.m','detect_escape_time','49','Escape','A_threshold=3*A_noise','3x multiplier','Cites Zhang 2022; Li Boyang','3-sigma threshold is reasonable engineering choice','Zhang 2022','PARTIAL','Engineering assumption','P2','Document threshold source; allow user override','N/A','Test with synthetic signals'
'compute_theoretical_f1.m','compute_theoretical_f1','40-51','Modal','Euler-Bernoulli FEM K M','ne, E, Iy, rho, A','Standard FEM','Standard Euler-Bernoulli consistent mass','Standard FEM textbook','YES','None','P0','Keep as part of unified solve_structural_modes','N/A','Convergence test ne=5,10,20,40'
'performThermalAnalysis_Enhanced.m','(internal)','(internal)','Thermal','Explicit time integration','theta=0','Unclear','Explicit method unstable for stiff problems','N/A','NO','Numerical stability','P1','Switch to backward Euler theta=1 with Newton','Backward Euler+Newton iteration','Time step convergence dt,dt/2,dt/4'
'ThermalResponseAnalysisSystem_v20.m','escapeTimeAnalysisCallback','4620','Escape','t=extra.flutter_info.escape_time.amp_envelope','amp_envelope as time','N/A','amp_envelope is NOT a time vector','N/A','NO','Runtime error','P0','Use real time vector: t=0:dt:(N-1)*dt','N/A','Verify t has correct length and monotonic increase'
'ThermalResponseAnalysisSystem_v20.m','getAnalysisParamsSafe','5026-5048','All','Silent fallback to Be-Cu params on error','E=19.3GPa etc','No documentation','Silently switches to completely different specimen','N/A','NO','Runtime error','P0','Throw error on param read failure','N/A','Verify error propagates to GUI'
};

for i = 1:size(traces, 1)
    fprintf(fid2, '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n', traces{i,:});
end
fclose(fid2);
fprintf('06_literature_code_traceability.csv: %d traces\n', size(traces,1));
fprintf('Phase 2 CSV files complete.\n');
