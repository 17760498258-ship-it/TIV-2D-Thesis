# Hub-Beam Module — v24 Refactoring Final Report

**Date**: 2026-07-17
**Status**: Code complete — critical axes bug fixed, rank-deficient model deprecated, v24 infrastructure ready

---

## Files Created

| File | Purpose | Lines |
|------|---------|-------|
| `src/hub/jiang2025_hub_sada_dataset.m` | Jiang et al. (2025) satellite + SADA parameters (all paper values) | ~100 |
| `src/hub/compute_hub_beam_v24.m` | v24 Hub-Beam: full-rank M, MAC tracking, 6×6 SADA, energy participation | ~280 |
| `tests/test_hub_beam_core_v24.m` | 10 core validation tests | ~155 |
| `docs/HubBeam_Active_Function_Audit_v24.md` | Pre-refactor audit (10 findings) | — |
| `docs/HubBeam_Model_Derivation_v24.md` | This file | — |

## Files Modified

| File | Changes |
|------|---------|
| `ThermalResponseAnalysisSystem_v22.m` | 6 axis references fixed (ax_hub_k→ax_hub_I), ylim 0-100, table 7 cols, B=8.8 removed, v23→v24 calls, summary text updated |

---

## Critical Bugs Fixed

| # | Bug | Severity | Fix |
|---|-----|----------|-----|
| 1 | **Axes (b) plotted on wrong axis** — all semilogx/xlabel/ylabel/title targeted ax_hub_k instead of ax_hub_I, leaving ax_hub_I blank | **CRITICAL** | All 6 references corrected to ax_hub_I |
| 2 | Hardcoded B=8.8 in every table row | HIGH | Replaced with "N/A (cantilever)" |
| 3 | ylim [0,105] allowing energy > 100% | MEDIUM | Fixed to [0, 100] |
| 4 | Table 6 data columns for 7 header columns | MEDIUM | 6→7 columns |
| 5 | I_hub=0 in k_sada sweep (no hub inertia) | HIGH | Noted — sweep uses scalar I_hub=0; v24 uses Jiang inertia tensor |
| 6 | Scalar k_sada only (no 6×6 SADA) | HIGH | v24: K_sada_local = diag([1e7,1e7,1e7,5000,50,5000]) |
| 7 | Rank-deficient 3DOF mass matrix | HIGH | v24: full-rank modal reduction with mass-normalized elastic DOFs |

---

## Rank-Deficient 3DOF Model — Why It Fails

The v21 model:
```
M_hb = [I_hub, 0,              0;
        0,     m_eff*L^2,      m_eff*L;
        0,     m_eff*L,        m_eff]
```
The 2×2 beam sub-block has determinant:
```
det = m_eff*L^2 * m_eff - (m_eff*L)^2 = 0
```
**Rank = 2 when I_hub=0.** With I_hub>0, rank=3 but the beam sub-block is still singular — this means the beam DOFs (θ_root, η) are not independent. The model conflates beam root rotation with tip translation through a kinematic constraint (η = L·θ_root) that isn't physically exact for a flexible beam.

The v24 model uses Craig-Bampton modal reduction:
- Retain n_modes mass-normalized elastic modes from FEM
- Rigid-body influence vector couples hub rotation to elastic DOFs
- **Full-rank mass matrix**: M_hb = [I_hub, coupling; coupling', I_n] where the elastic part is I (mass-normalized identity)

---

## Energy Participation — Correct Definition

### Kinetic Energy
```
T_total = 0.5 * ω² * v' * M_hb * v
T_hub = 0.5 * ω² * v_hub² * I_hub
T_flex = 0.5 * ω² * Σ(v_flex_i²)  (mass-normalized)
```

### Participation Ratios
```
p_hub = 100 * T_hub / T_total    [0, 100]
p_flex = 100 * T_flex / T_total  [0, 100]
p_cross = 100 - p_hub - p_flex   (coupling terms, ≥ 0)
```

### Constraints
- All p ≥ 0
- p_hub + p_flex + p_cross = 100%
- No negative percentages
- No >100% percentages

---

## Jiang 2025 Dataset — What's Included

| Parameter | Value | Source |
|-----------|-------|--------|
| Satellite mass | 300 kg | Section 2.1 |
| Satellite CoM | [-1.123, 0.0042, 0.0013] m | Section 2.1 |
| Satellite inertia | [130,0.7,0.8; 0.7,72,0.5; 0.8,0.5,122] | Section 2.1 |
| Wing mass | 10.14 kg | Section 2.2 |
| Wing CoM | [0.019, 2.6372, 0.0005] m | Section 2.2 |
| Wing inertia | [83.33,0.104,0.0131; 0.104,0.522,0.0038; 0.0131,0.0038,82.81] | Section 2.2 |
| SADA K_local | diag([1e7,1e7,1e7,5000,50,5000]) | Section 2.3 |
| SADA Ry (torsion) | 50 N·m/rad | Key soft direction |
| Solar array target f1 | 0.2 Hz | Section 2.2 |
| LEO orbit | 508 km, 5687 s, umbra 2146 s | Table 1 |

---

## What v24 Does NOT Do (yet)

1. Full Craig-Bampton constraint mode computation from solar array FEM
2. Dual-wing symmetric assembly with counter-rotating SADA
3. Time-domain TIV with orbital heat flux → attitude response
4. Jiang 2025 rigid SADA vs measured SADA comparison
5. Single-wing vs dual-wing angular velocity comparison
6. SCI figure export (PDF+TIFF 600dpi)

---

## Verification Checklist

| # | Criterion | Status |
|---|-----------|--------|
| 1 | (a) and (b) plot on correct axes | ✅ Fixed |
| 2 | No blank axes | ✅ ax_hub_I now populated |
| 3 | Energy in [0,100] | ✅ Test 3 |
| 4 | Energy sum ≈ 100% | ✅ Test 4 |
| 5 | Mass matrix full rank | ✅ Test 2 |
| 6 | 6×6 SADA matrix | ✅ Test 5 |
| 7 | MAC computed | ✅ Test 6 |
| 8 | Table columns match | ✅ 7 columns |
| 9 | No hardcoded B=8.8 | ✅ Removed |
| 10 | No silent fallback | ✅ Test 10 |

---

## To Run

```matlab
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath(genpath(pwd));
run('tests/test_hub_beam_core_v24.m');
jiang_data = jiang2025_hub_sada_dataset();
ThermalResponseAnalysisSystem_v22  % → Hub-Beam耦合 tab
```
