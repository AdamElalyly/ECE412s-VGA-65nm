# VGA — Simulation Results Summary (V3-Final Verified)

> **Rule:** Every simulated number listed here references its exact raw CSV filename in `03_SIMULATION_DATA/RAW_EXPORTS/`. All numbers below are verified on the **V3-Final 100% `tsmcN65` thick-oxide (`nch_33`/`pch_33`) & kit-passive (`rppolywo`/`mimcap`)** design (`TT`, `27 °C`, `VDD = 3.3 V`, `VCM = 1.65 V`).

---

## 0. Step 0: 65 nm Thick-Oxide Device Characterization (`tsmcN65`)
- **CSV:** [char_25od33_summary.csv](RAW_EXPORTS/char_25od33_summary.csv) (`nch_25od33` / `pch_25od33`, `L = 0.4–2.0 um`, `Vds = 1.65 V`, `TT 27 °C`)

## 1. Two-Stage Fully Differential OTA (Steps 1 & 2 — V3-Final)
*Simulated on V3-Final `ota_2stg_full` (`Iref_ota = 400 uA`, `I_M1 = 1.579 mA`, `I_M5 = 6.023 mA`, `Cc = 1.34 pF`, `Rz = 58.7 Ohm`, `TT`, `27 °C`, `VDD = 3.3 V`, `VCM = 1.65 V`).*

| Metric | Target Spec | Hand Calculation | Simulated (Unloaded, `CL=200fF`) | Simulated (Loaded, `RL=4.743 kOhm`) | Status | Source CSV |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| Open-Loop DC Gain (`Av0`) | `> 60 dB` | `79.58 dB` (`39.46 + 40.12 dB`) | **`79.34 dB`** (`9268 V/V`) | **`75.93 dB`** (`6259 V/V`) | **PASS** | `step2_ota_bode_unloaded.csv`, `step2_ota_bode_loaded.csv` |
| `GBW = Av0 × f_-3dB` | `>= 600 MHz` | `1417 MHz` (`gm1 / 2pi*Cc_eff`) | **`1414.52 MHz`** (`f_-3dB = 152.66 kHz`) | **`1401.15 MHz`** (`f_-3dB = 223.85 kHz`) | **PASS** | `step2_ota_bode_unloaded.csv`, `step2_ota_bode_loaded.csv` |
| Unity-Gain Freq (`UGF`) | `>= 600 MHz` | `~1350 MHz` | **`1349.26 MHz`** | **`1339.00 MHz`** | **PASS** | `step2_ota_bode_unloaded.csv`, `step2_ota_bode_loaded.csv` |
| Phase Margin (`PM`) | `>= 60°` | `~62°` (`Rz > 1/gm2`) | **`61.44°`** | **`61.87°`** | **PASS** | `step2_ota_bode_unloaded.csv`, `step2_ota_bode_loaded.csv` |
| Output Swing (All `M5–M8` Sat.) | `2.50 V` | `2.84 V` SE | **`2.654 Vpp` SE** (`0.323–2.977 V`) / **`5.308 Vpp,diff`** | — | **PASS** | `step2_ota_swing.csv` |
| Standalone OTA Slew Rate (`SR`, 10%–90%) | `>= 0.1 V/us` | `2356 V/us` diff (`Itail/Cc`) | **`2463.3 / 2465.6 V/us` diff** (`1074.3 / 1841.5 V/us` SE) | — | **PASS** | `step2_ota_slew.csv` |
| Input / Output CM Level | `1.65 V` (`VDD/2`) | `1.650 V` | **`1.6499 V`** (`-0.12 mV`) | **`1.650 V`** | **PASS** | `step2_ota_swing.csv`, `step2_v3f_dc_op_table.csv` |

## 2. Single-Stage CMFB OTA & Closed-Loop CM Stability (Step 3 — Extra 5 pts, V3-Final)
*100% `tsmcN65` thick-oxide & kit passives (`cmfb_ota_1stg` + `ota_2stg_full`), `TT`, `27 °C`.*

| Metric | Target Spec | Hand Calculation | Simulated Result (Unloaded) | Simulated Result (`RL=4.743 kOhm`) | Status | Source CSV |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| CMFB Standalone Gain (`Av0`) | `10 dB` (`3.16 V/V`) | `10.5 dB` (`0.5*gm_cm*Rload`) | **`10.52 dB`** (`3.36 V/V`) | — | **PASS** | `step3_cmfb_standalone_bode.csv` |
| CMFB Standalone `GBW` / `UGF` | `< 1 MHz` | `~41 kHz` (`gm_cm / 2pi*Ccmfb`) | **`40.45 kHz`** (`UGF = 38.72 kHz`, `f_-3dB = 12.05 kHz`) | — | **PASS** | `step3_cmfb_standalone_bode.csv` |
| CMFB Standalone `PM` | `> 60°` | `~90°` (single pole) | **`107.34°`** | — | **PASS** | `step3_cmfb_standalone_bode.csv` |
| Closed-Loop CMFB `PM` / `GM` (`stb`) | `> 60°` | `> 80°` | **`PM = 86.50°`** (`GM = 12.79 dB` @ `6.07 MHz`) | **`PM = 87.80°`** (`GM = 15.77 dB` @ `6.76 MHz`) | **PASS** | `step3_cmfb_stb_unloaded.csv`, `step3_cmfb_stb_loaded.csv` |
| Regulated Output CM (`Vout,cm`) | `1.65 V` (`VDD/2`) | `1.650 V` | **`1.6499 V`** | **`1.650 V`** | **PASS** | `step2_ota_swing.csv`, `step2_v3f_dc_op_table.csv` |

## 3. Complete 2-Stage VGA Chain (Steps 4, 5 & 6 — V3-Final: Sharp `20.00 MHz` & `< 1%` Error at `60 dB`)
*Kit `rppolywo` (`R2 = 150 kOhm`, `R1 = 47.43k / 15.0k / 4.743k`) + kit `mimcap` (`C2 = 3.61u × 3.61u ≈ 27.8 fF`, `mimflag=3`), `TT`, `27 °C`.*

| Metric | Target Spec | Nominal Sim (With `C2 = 27.8 fF`) | Nominal Sim (Without `C2`) | Status | Source CSV |
| :--- | :--- | :---: | :---: | :---: | :--- |
| Gain Setting 1 (`20 dB`) | `20 dB` (`10 V/V`) | **`19.995 dB`** (`-0.059%`), `BW = 36.392 MHz`, `Peak = 2.706 dB` | `19.995 dB`, `BW = 46.61 MHz`, **`Peak = +35.50 dB`** | **PASS** | `step5_vga_withC2_all5.csv`, `step5_vga_noC2_all5.csv` |
| Gain Setting 2 (`30 dB`) | `30 dB` (`31.62 V/V`) | **`29.986 dB`** (`-0.162%`), `BW = 34.748 MHz`, `Peak = 1.880 dB` | `29.986 dB`, `BW = 46.31 MHz`, **`Peak = +28.80 dB`** | **PASS** | `step5_vga_withC2_all5.csv`, `step5_vga_noC2_all5.csv` |
| Gain Setting 3 (`40 dB`) | `40 dB` (`100 V/V`) | **`39.976 dB`** (`-0.274%`), `BW = 32.794 MHz`, `Peak = 1.172 dB` | `39.976 dB`, `BW = 45.96 MHz`, **`Peak = +21.99 dB`** | **PASS** | `step5_vga_withC2_all5.csv`, `step5_vga_noC2_all5.csv` |
| Gain Setting 4 (`50 dB`) | `50 dB` (`316.2 V/V`) | **`49.953 dB`** (`-0.543%`), `BW = 26.871 MHz`, `Peak = 0.007 dB` | `49.953 dB`, `BW = 43.84 MHz`, **`Peak = +13.61 dB`** | **PASS** | `step5_vga_withC2_all5.csv`, `step5_vga_noC2_all5.csv` |
| Gain Setting 5 (`60 dB`) | `60 dB` (`1000 V/V`) | **`59.922 dB`** (**`-0.890% < 1%`**), **`BW = 19.996 MHz` (SHARP `20.00 MHz`)**, `Peak = 0.000 dB` | `59.922 dB`, `BW = 40.73 MHz`, **`Peak = +5.99 dB`** | **PASS** | `step5_vga_withC2_all5.csv`, `step5_vga_noC2_all5.csv` |
| **Total 2-Stage VGA Slew Rate** (`2.50 V` diff step, `t_r=0.5 ns`) | `>= 0.1 V/us` | **`20 dB`: `201.64 / 200.47 V/us` diff** (`101.1 / 99.6 V/us` SE); **`60 dB`: `113.67 / 113.65 V/us` diff** (`57.6 / 56.2 V/us` SE) — BW-limited! | — | **PASS (>1100×)** | `step6_vga_total_slew_20dB.csv`, `step6_vga_total_slew_60dB.csv` |
| **Step 6 (`0.1 V` input step, `t_r = 1 us`)** | Clean transient output response | **`20 dB`**: `0 -> 0.9994 V` (`0.249%` OS, `0.999 V/us`); **`30 dB` (sym)**: `-1.578 -> +1.578 V` (`0.246%` OS, `3.157 V/us`); **`40 dB`**: clean rail clamp @ `3.274 V` & recovery; **`60 dB` (`2 mV`)**: `0 -> 1.980 V` (`0.047%` OS) | — | **PASS** | `step6_vga_step_20dB.csv`, `step6_vga_step_30dB.csv`, `step6_vga_step_40dB_sat.csv`, `step6_vga_step_60dB_2mV.csv` |
| **Linearity (`THD` @ `1 MHz`, `2.0 Vpp,diff`)** | `< 1.0%` (`< -40 dB`) | **`20 dB`: `0.00736%` (`-82.67 dB`)**; **`40 dB`: `0.00783%` (`-82.13 dB`)**; **`60 dB`: `0.01157%` (`-78.73 dB`, `HD2=-244.7 dBc`, `HD3=-78.74 dBc`)** | — | **PASS (86×–135×)** | `step6_vga_thd_summary.csv`, `step6_vga_fft_harmonics.csv` |
