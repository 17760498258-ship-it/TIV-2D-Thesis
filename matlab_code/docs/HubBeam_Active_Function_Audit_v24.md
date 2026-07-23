# Hub-Beam Module — Active Function Audit v24

**Date**: 2026-07-17

---

## 1. Active Call Chain

```
GUI Button "执行Hub耦合分析" (@hubBeamAnalysisCallback, line 1203)
  → hubBeamAnalysisCallback(~,~) (line 4776)
    → params = getAnalysisParameters()
    → modal = solve_structural_modes(params)
    → compute_hub_beam_v23(ps, modal)  ← for each k_sada/I_hub sweep point
      → evaluate_boley(params, modal)   ← for Boley number
```

## 2. CRITICAL Axes Bug (Confirmed)

Lines 4807-4814:
```matlab
cla(ax_hub_I); hold(ax_hub_I,'on');           % clears INERTIA axis
semilogx(ax_hub_k, k_list, hub_p_k, 'r-s',...);  % PLOTS ON SADA AXIS (wrong!)
semilogx(ax_hub_k, k_list, beam_p_k, 'b-^',...);  % PLOTS ON SADA AXIS (wrong!)
xlabel(ax_hub_k,...); ylabel(ax_hub_k,...);        % LABELS SADA AXIS (wrong!)
title(ax_hub_k, '(b) Energy Participation...');   % TITLES SADA AXIS (wrong!)
```
**All (b) plot commands target ax_hub_k instead of ax_hub_I.** This means:
- ax_hub_I is blank/empty
- ax_hub_k receives two overlapping semilogx plots
- Title "(b)" appears on axis (a)'s target

## 3. Rank-Deficient 3DOF Model (v21)

M_hb = [I_hub, 0, 0; 0, m_eff·L², m_eff·L; 0, m_eff·L, m_eff]
det(M_hb(2:3,2:3)) = m_eff·L²·m_eff − (m_eff·L)² = 0
**The 2×2 beam sub-block is singular.** Rank = 2 for I_hub=0.

## 4. Three Competing Models

| File | Role | Status |
|------|------|--------|
| `compute_hub_beam_frequency_v21.m` | 3DOF rank-deficient | Marked deprecated in comments |
| `compute_hub_beam_frequency_v22.m` | Modal reduction (delegates to v22 body) | Active, same K_HB/M_HB as v23 |
| `compute_hub_beam_v23.m` | Same modal reduction, adds Boley | **Actually called by GUI** |

All three build essentially the same M_HB/K_HB.

## 5. Scalar k_sada Only

No 6×6 SADA matrix anywhere. Jiang reference data is displayed in summary text only (lines 4848-4851).

## 6. Energy Participation Errors

`hub_part = abs(V_HB(1,1))^2 * M_HB(1,1) / (V_HB(:,1)'*M_HB*V_HB(:,1))`
`beam_part = 1 - hub_part`
These can exceed 100% because hub_part is based on diagonal M_HB(1,1) only, ignoring off-diagonal coupling contributions. The sum of properly defined kinetic energy fractions must be 100%.

## 7. I_hub=0 in k_sada Sweep

Line 4788: `ps.I_hub = 0` — hub inertia set to zero during SADA stiffness sweep. This eliminates hub rotational kinetic energy, making participation percentages meaningless.

## 8. Fixed B=8.8 Hardcoded

Table line 4838: `T{i,5} = '8.8 (cantilever)'` — every row shows the same hardcoded value.

## 9. No MAC Tracking

`result.MAC = NaN` — line 72 of compute_hub_beam_v23.m

## 10. Table Column Mismatch

Header (line 1229): 7 columns
```
{k_sada, I_hub, f1(Hz), f1/f1_0, B_eff, DAF, 评估}
```
Data (line 4834-4840): 6 columns
```
{k_sada_value, '0', freq_ratio, beam_p%, '8.8 (cantilever)', 'Simplified model'}
```
7 headers × 6 data columns — column 7 is empty.
