# VGA — Transistor & Passive Sizing Tables (V3-Final: 20 MHz & <1% Static Error at 60 dB!)

> **Rule:** Always record exact `W`, `L`, fingers (`nf`), multipliers (`m`), `R`/`C` values, bias currents, and simulated DC operating points (`V_GS`, `V_DS`, `V_th`, `g_m`, `g_ds`, `r_o`, `V_dsat`, region).

---

## 1. Two-Stage Fully Differential OTA (`VGA_ECE412s/ota_2stg_diff`, V3-Final)
*Upgraded per `[DEC-005]` (Option A) so the complete 2-stage VGA simultaneously hits **`BW ≈ 20 MHz` (`19.1–20.0 MHz`, `0.00 dB` peaking)** AND **static gain error `-0.890%` (`< 1.0%`)** at maximum `60 dB` gain, with `Av0 = 79.34 dB` unloaded / `75.93 dB` loaded, `GBW = 1414.5 MHz`, `UGF = 1349.3 MHz`, `PM = 61.44° / 61.87°`, `Swing = 2.654 Vpp SE (5.308 Vpp,diff)`, and `CMFB stb PM = 86.5° / 87.8°`.*

### 1.1 Active Devices (`tsmcN65/nch_25od33` -> `nch_33`, `tsmcN65/pch_25od33` -> `pch_33`, `Iref_ota = 400 uA`)
| Device | Role | Cell / Model | Finger `w` | Fingers (`nf`) | Mult (`simM`) | Total `W` | `L` | `I_D` (Nom) | Region |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `Mb_p` | Bias diode (`Iref = 400 uA`) | `pch_25od33` (`pch_33`) | `10.0 um` | `10` | `1` | `100 um` | `0.80 um` | `-400 uA` | `sat` |
| `Mtail` | Stage-1 tail current source (8× mirror) | `pch_25od33` (`pch_33`) | `10.0 um` | `40` | `2` | `800 um` | `0.80 um` | `-3.16 mA` | `sat` |
| `M1, M2` | Stage-1 PMOS input diff pair (`gm1 ~ 13.1 mS`) | `pch_25od33` (`pch_33`) | `10.0 um` | `54` | `1` | `540 um` | `0.55 um` | `-1.58 mA` | `sat` |
| `M3, M4` | Stage-1 NMOS active loads (self-biased CM) | `nch_25od33` (`nch_33`) | `9.0 um` | `24` | `1` | `216 um` | `1.00 um` | `+1.58 mA` | `sat` |
| `M5, M6` | Stage-2 NMOS CS output drivers (`gm2 ~ 43.5 mS`) | `nch_25od33` (`nch_33`) | `10.0 um` | `48` | `1` | `480 um` | `0.50 um` | `+6.0 mA` | `sat` |
| `M7, M8` | Stage-2 PMOS CMFB loads | `pch_25od33` (`pch_33`) | `10.0 um` | `66` | `2` | `1320 um` | `0.55 um` | `-6.0 mA` | `sat` |

*Verified DC Saturation Swing:* `0.323 V` to `2.977 V` = **`2.654 Vpp` SE (`5.308 Vpp,diff`)** (`> 2.50 V` spec!).

### 1.3 Verified Quiescent DC Operating Point (`vin_diff = 0 V`, `VCM = 1.65 V`, `TT 27 °C`, `step2_v3f_dc_op_table.csv`)
| Device | Block | `|I_D|` | `g_m` | `g_ds` | `|V_GS|` | `|V_DS|` | `|V_dsat|` | Region |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `Mb_p` | OTA Bias | `400.0 uA` | `2.166 mS` | `15.41 uS` | `0.944 V` | `0.944 V` | `0.296 V` | `sat` |
| `Mtail` | OTA Stage 1 | `3.157 mA` | `17.07 mS` | `198.7 uS` | `0.944 V` | `0.671 V` | `0.296 V` | `sat` |
| `M1, M2` | OTA Stage 1 | `1.579 mA` | **`13.18 mS`** | `57.22 uS` | `0.979 V` | `1.778 V` | `0.223 V` | `sat` |
| `M3, M4` | OTA Stage 1 | `1.579 mA` | `10.43 mS` | `76.30 uS` | `0.851 V` | `0.851 V` | `0.236 V` | `sat` |
| `M5, M6` | OTA Stage 2 | `6.023 mA` | **`43.50 mS`** | `216.2 uS` | `0.851 V` | `1.650 V` | `0.207 V` | `sat` |
| `M7, M8` | OTA Stage 2 | `6.023 mA` | `39.56 mS` | `212.7 uS` | `0.866 V` | `1.650 V` | `0.252 V` | `sat` |
| `Mb_cm` | CMFB Bias | `4.000 uA` | `28.05 uS` | `162.2 nS` | `0.812 V` | `0.812 V` | `0.226 V` | `sat` |
| `Mtail_c` | CMFB Tail | `3.981 uA` | `27.93 uS` | `206.8 nS` | `0.812 V` | `0.708 V` | `0.226 V` | `sat` |
| `Mcm1, Mcm2` | CMFB Diff Pair | `1.990 uA` | **`15.67 uS`** | `19.47 nS` | `0.942 V` | `1.726 V` | `0.214 V` | `sat` |

*Quiescent Power per Full OTA:* `(0.400 + 3.157 + 2×6.023 + 0.008) mA × 3.3 V = 15.61 mA × 3.3 V = 51.5 mW` (`103.0 mW` for the complete 2-stage `1.4 GHz` VGA chain).

### 1.2 OTA Kit Passives (`tsmcN65/rppolywo`, `tsmcN65/mimcap`)
| Element | Role | PDK Cell | Value | Exact Geometry | Mult (`mf`) | Notes |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| `Rcm1a, Rcm1b` | Stage-1 self-biased CM sensing resistors | `tsmcN65/rppolywo` | `150.0 kOhm` | `w = 1.0 um`, `l = 93.4 um` (`2` series segs, `sumL = 186.8 um`) | `1` | Locks `V(vo1,cm) = V_GS3 = 0.851 V` (PDK `l <= 100u`/seg) |
| `Cc_p, Cc_n` | Miller compensation capacitors | `tsmcN65/mimcap` | `~1.33 pF` | `lt = 25.5 um`, `wt = 25.5 um`, `mimflag=3` | `1` | Sets `GBW = 1414.5 MHz`, `UGF = 1349.3 MHz` |
| `Rz_p, Rz_n` | RHP-zero nulling resistors | `tsmcN65/rppolywo` | `~58.8 Ohm` | `w = 10.4 um`, `l = 0.80 um` (`l_min = 800n`) | `1` | Moves RHP zero to LHP -> `PM = 61.44° / 61.87°` |

---

## 2. Single-Stage CMFB OTA (`VGA_ECE412s/cmfb_ota_1stg` & `ota_2stg_full`, V3-Final)
*Verified closed-loop CMFB `stb PM = 86.50°` unloaded / `87.80°` loaded (`GM = 12.8–15.8 dB`), `Vout,cm = 1.650 V`.*

| Device / Element | Role | PDK Cell | Exact Geometry | Mult | Notes |
| :--- | :--- | :--- | :---: | :---: | :--- |
| `Mb_cm`, `Mtail_c` | CMFB bias mirror & tail (`Iref_cm = 4 uA`) | `tsmcN65/nch_25od33` | `w = 1.0 um`, `l = 1.50 um`, `nf = 1` | `1` | `sat` |
| `Mcm1`, `Mcm2` | CMFB diff pair (`vcm_sense`, `vcm_ref`) | `tsmcN65/nch_25od33` | `w = 0.80 um`, `l = 2.00 um`, `nf = 1` | `1` | `sat` |
| `Rload1a/b`, `Rload2a/b` | Symmetric CMFB load resistors (×2 series/side) | `tsmcN65/rppolywo` | `w = 1.0 um`, `l = 90.33 um` (`3` series segs, `sumL = 271 um`) | `1` | `217.6 kOhm` each (`435 kOhm`/side), `Av = 10.52 dB`, `Vout,cm = 1.650 V` |
| `Ccmfb` | CMFB dominant-pole cap (`vdd` to `vcmfb`) | `tsmcN65/mimcap` | `lt = 50 um`, `wt = 50 um`, `mimflag=3` | `6` | `30.4 pF` (`5.07 pF × 6`) -> standalone `GBW = 40.5 kHz < 1 MHz`, closed `PM = 86.5°` |
| `Rcms_p, Rcms_n` | Output CM sensing resistors | `tsmcN65/rppolywo` | `w = 1.0 um`, `l = 62.25 um` (`2` series segs, `sumL = 124.5 um`) | `1` | `100.0 kOhm` |
| `Ccms_p, Ccms_n` | CM sense feed-forward caps | `tsmcN65/mimcap` | `lt = 11.0 um`, `wt = 11.0 um`, `mimflag=3` | `1` | `250 fF` |

---

## 3. VGA Feedback Network (`VGA_ECE412s/vga_2stg_top`, V3-Final, `R2 = 150 kOhm`, `C2 = 3.61u × 3.61u`)

| Element | PDK Cell | Target Value | Exact Geometry (`w = 1.0 um`) | Mult (`mf`) | Notes |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `R2` (×2/stage) | `tsmcN65/rppolywo` | **`150.0 kOhm`** (`> 50 kOhm`) | `w = 1.0 um`, `l = 93.4 um` (`2` series segs, `sumL = 186.8 um`) | `1` | Worst-case Stage-2 load `R1_min = 4.743 kOhm` |
| `R1` (`10 dB/stg`) | `tsmcN65/rppolywo` | `47.434 kOhm` | `w = 1.0 um`, `l = 59.06 um` | `1` | `20 dB` (`10+10`) & `30 dB` (`20+10`) |
| `R1` (`20 dB/stg`) | `tsmcN65/rppolywo` | `15.000 kOhm` | `w = 1.0 um`, `l = 18.68 um` | `1` | `30 dB`, `40 dB` (`20+20`), `50 dB` (`30+20`) |
| `R1` (`30 dB/stg`) | `tsmcN65/rppolywo` | `4.743 kOhm` | `w = 1.0 um`, `l = 5.906 um` | `1` | `50 dB` (`30+20`) & `60 dB` (`30+30`) |
| `C2` (×2/stage) | `tsmcN65/mimcap` | **`~27.8 fF`** | `lt = 3.61 um`, `wt = 3.61 um`, `mimflag=3` | `1` | Sharp **`20.00 MHz`** at `60 dB` (`0.000 dB` peaking); kills `+35.5 dB` no-`C2` peaking! |
