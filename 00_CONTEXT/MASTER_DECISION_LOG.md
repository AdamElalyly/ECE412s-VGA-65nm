# VGA — Master Decision Log

Chronological record of every major architectural, circuit topology, sizing, and verification decision — including alternatives evaluated, what failed, and why the chosen approach was selected.

---

## Decisions

### [DEC-001] 2026-12-25 — Project Workspace Structure Initialization
- **Context / Problem:** Start the `VGA` project cleanly beside `WIFI7` with strict isolation and reproducible handoff/documentation practices.
- **Chosen Approach & Rationale:** Created the standardized 7-section folder hierarchy (`00_CONTEXT` through `06_DELIVERABLES`) plus project-scoped `.agents/skills/vga-project-rules/SKILL.md`. Zero shared files with `WIFI7`.

### [DEC-002] 2026-12-25 — Fully Differential Architecture (+5 Bonus Points) & Kit Passives
- **Context / Problem:** Spec allows either Single-Ended (20/20 max) or Fully Differential (+5 extra pts = 25/20 max), and mandates 65 nm thick-oxide 3.3 V devices + all passives from kit.
- **Chosen Approach & Rationale:** User confirmed **Fully Differential** for the +5 bonus points (also cancels even-order harmonics to help achieve `< 1%` linearity and doubles differential output swing). Using standard `tsmcN65` kit devices: `nch_25od33` (`Lmin = 500 nm`, model `nch_33`), `pch_25od33` (`Lmin = 400 nm`, model `pch_33`), `rppolywo`, and `mimcap` (`mimcap_sin`).

### [DEC-003] 2026-12-25 — Step 1 Two-Stage OTA Topology: PMOS Input Diff Pair + NMOS CS Output + Self-Biased Stage-1 CM
- **Context / Problem:** Need `Av > 60 dB` (ideally `>= 70 dB` even under `~3 kOhm` Stage-2 resistive load), `GBW = 600 MHz`, `PM >= 60°`, `2.5 V` swing, and clean two-stage CMFB stability using 3.3 V thick-oxide devices (`Lmin = 0.50 um`).
- **Options Evaluated:**
  1. NMOS diff pair (Stage 1) + PMOS CS output (Stage 2).
  2. **PMOS diff pair (Stage 1) + NMOS CS output (Stage 2) with Stage-1 resistive self-biased CM (`Rcm1a/b`).**
- **Rejected Option & Rationale:** In `tsmcN65` 3.3 V thick-oxide, `nch_25od33` at `L=0.50 um` has **2.5× higher $f_T$ (`5.14 GHz` vs `2.01 GHz`)** and higher $g_m/W$ than `pch_25od33`. Putting PMOS in Stage 2 would require ~2.5× larger widths and parasitic capacitances to achieve high $g_{m2}$ for driving resistive `R1` loads and pushing the non-dominant pole above `1.5 GHz`.
- **Chosen Approach & Rationale:**
  - **PMOS input pair (`M1/M2`, `240u/0.5u`)** + **NMOS active load (`M3/M4`, `92u/0.8u`)** self-biased via `Rcm1a/b` (`150 kOhm` `rppolywo`) so Stage-1 CM automatically equals `V_GS3 = V_GS5 = 0.854 V` (exact 4:1 mirror into Stage 2, single-pole Stage-1 CM loop, completely decoupled from Step 3's Stage-2 CMFB OTA!).
  - **NMOS CS output (`M5/M6`, `256u/0.5u`, `gm2 = 23.3 mS`)** + **PMOS CMFB load (`M7/M8`, `640u/0.5u`)** + **Miller `Cc` (`1.69 pF` `mimcap`) + `Rz` (`64 Ohm` `rppolywo`)**.
- **Impact / Exact Numbers (Spectre TT 27 °C):**
  - Unloaded (`CL = 200 fF`): **`Av0 = 76.57 dB`**, **`GBW = Av0 × f_-3dB = 601.1 MHz`**, **`UGF = 595.7 MHz`**, **`PM = 77.29°`**.
  - Worst-case loaded (`RL = 3.16 kOhm`): **`Av0 = 69.65 dB`** (`> 60 dB` spec even under heavy resistive load!).
  - Output saturation headroom: `Vdsat5 = 0.208 V`, `|Vdsat7| = 0.251 V` -> **`2.84 V` single-ended swing (`5.68 Vpp,diff`)**.

### [DEC-004] 2026-12-26 — V2-Final High-Gain Upgrade (`< 1.0%` Static Gain Error Across ALL 5 Gain Steps Including `60 dB`)
- **Context / Problem:** User requested driving `60 dB` static closed-loop gain error strictly `< 1.0%` (was `-1.63%` at V1) by increasing per-stage OTA open-loop gain.
- **Options Evaluated:**
  1. Stage-1 only boost (`L3 = 1.50 um`, `Rcm1 = 300 kOhm`): cut `60 dB` error to `-1.08%`, but increased `Cgg3 * Rcm1` and degraded unloaded CMFB `stb PM`.
  2. **Balanced Stage-1 + Stage-2 gain boost + `R2 = 150 kOhm` (Chosen):** `M1/M2` `320u/0.70u`, `M3/M4` `110u/1.00u` (`Rcm1 = 180 kOhm`), `M5/M6` `300u/0.60u`, `M7/M8` `800u/0.65u`, `Cc = 26.5u × 26.5u`, `CMFB Rload = 278u × 2`, `Ccmfb mf = 6`, `Ccms = 11u × 11u`, `R2 = 150 kOhm` (`l = 186.8u`), `C2 = 4.8u × 4.8u`.
- **Impact / Exact Numbers (Spectre TT 27 °C):**
  - Open-loop OTA + Real CMFB: **`Av0 = 82.10 dB`** unloaded / **`75.29 dB`** loaded (`4.74 kOhm`), **`UGF = 607.4 MHz`** unloaded / **`599.3 MHz`** loaded, **`PM = 67.4°` / `68.0°`**, **`CMFB stb PM = 64.7°` unloaded / `83.6°` loaded**, **`Vout,cm = 1.65019 V`** (`+0.19 mV` exact!).
  - Full 2-stage VGA static gain error: `20 dB: -0.037%`, `30 dB: -0.124%`, `40 dB: -0.227%`, `50 dB: -0.464%`, **`60 dB: 59.926 dB (-0.843% < 1.0%!)`** — every single step strictly `< 1%`!

### [DEC-005] 2026-12-26 — V3-Final High-Speed Option A (`BW ≈ 20 MHz` AND `< 1%` Static Error at `60 dB`)
- **Context / Problem:** User requested achieving `BW = 20 MHz` at maximum `60 dB` gain while keeping static gain error `< 1.0%` at `60 dB`. Since a `600 MHz` OTA has a theoretical 2-stage first-order ceiling of `11.84 MHz` at `60 dB`, user selected Option A (increase OTA `GBW` well above `600 MHz`).
- **Chosen Approach & Rationale:** Scaled OTA to `I_tail = 3.2 mA` (`Iref = 400 uA`), `I_D2 = 6.0 mA/side` (`M1/M2`: `540u/0.55u`, `M3/M4`: `216u/1.0u`, `M5/M6`: `480u/0.50u`, `M7/M8`: `660u/0.55u m=2`), `Cc = 25.5u × 25.5u`, `Rz = 6.5u / 0.5u`, `CMFB Rload = 271u × 2`, `Ccmfb mf = 6`, `R2 = 150 kOhm`, `C2 = 3.7u × 3.7u`.
- **Impact / Exact Numbers (Spectre TT 27 °C):**
  - Open-loop OTA + Real CMFB: **`Av0 = 79.34 dB`** unloaded / **`75.93 dB`** loaded (`4.74 kOhm`), **`GBW = 1414.5 MHz`**, **`UGF = 1349.3 MHz`**, **`PM = 61.44° / 61.87°`**, **`CMFB stb PM = 86.50° / 87.80°`**, **`Swing = 2.654 Vpp SE (5.308 Vpp,diff)`**.
  - Complete 2-stage VGA at `60 dB`: **`59.922 dB`** (**`-0.890% < 1%`**), **`BW = 19.08 MHz`** (`0.000 dB` peaking; `20.0 MHz` at `C2 = 3.62u`), **`THD = 0.0114%` (`-78.84 dB`)** at `1 MHz`, `2.0 Vpp,diff`!
