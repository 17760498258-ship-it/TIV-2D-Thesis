# v25 Independent Static Numerical Audit

This audit was recomputed independently from the MATLAB source equations. It is **not a MATLAB runtime test**.

- **A_m2**: 1.5950415680989793e-05
- **Iy_m4**: 9.307690612970093e-10
- **beam_mass_kg**: 0.6608113662892943
- **f1_Hz**: 0.05574743408242083
- **f2_Hz**: 0.24979065217768495
- **tau_cond_s**: 25.263724655508728
- **B_classical**: 8.849161688281376
- **DAF_classical**: 1.1122903472580676
- **Pcr_N**: 12.690070657926793
- **Nroot_gravity_N**: 55.53255950329798
- **Nroot_over_Pcr**: 4.376063853404144
- **vertical_tension_f_Hz**: 0.10544159775395043
- **Cf_orbit_over_ground**: 0.5287043754070222
- **compression_stable**: False
- **hub_f_Hz**: 0.07748710554629587
- **hub_ratio**: 1.3899672123336406
- **hub_MAC**: 0.9094129772887675
- **hub_KE_pct**: 66.61631948656081
- **beam_KE_pct**: 33.38368051343921

## Circular Earth-orbit beta=0 screening

| case                   |   altitude_km |   period_s |   umbra_s |   single_penumbra_s |
|:-----------------------|--------------:|-----------:|----------:|--------------------:|
| LEO geometric          |           508 |    5686.89 |   2135.36 |             8.41824 |
| SSO geometric          |           600 |    5801.23 |   2120.68 |             8.58751 |
| MEO geometric          |         20200 |   43121.9  |   3262.58 |            63.8329  |
| GEO standard geometric |         35786 |   86164    |   4037.28 |           127.548   |