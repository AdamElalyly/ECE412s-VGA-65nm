# VGA — TODOs, Blockers & Known Gotchas

---

## Active Blockers
*(None — `Ccmfb` restored in `cmfb_ota_1stg`, all 4 Virtuoso schematics synced to V3-Final with 0 errors, real Virtuoso netlist verified in Spectre, and `VGA_ECE412s_Cadence_Library.zip` re-exported!)*

## Complete Report & Submission Checklist (Due `2026-12-31 11:59 PM`)
- [x] **Step 0:** 65 nm thick-oxide (`nch_25od33`, `pch_25od33`) characterization & `VGA_ECE412s` library creation
- [x] **Step 1 [5 pts]:** Two-Stage Fully Differential OTA (V3-Final: `Av0 = 79.34 dB`, `GBW = 1414.5 MHz`, `PM = 61.44°`, `Swing = 2.654 Vpp SE / 5.308 Vpp,diff`, `SR = 2463 V/us diff`, `Vcm = 1.650 V`)
- [x] **Step 2 [5 pts]:** Open-loop Bode, DC Swing, Slew Rate, full device `gm` & `Id` OP table (`step2_v3f_dc_op_table.csv`), and hand-calc vs. sim comparison
- [x] **Step 3 [+5 pts]:** Single-Stage CMFB OTA (`Av0 = 10.52 dB`, `GBW = 40.45 kHz < 1 MHz`, `PM = 107.3°`) + closed-loop CM `stb` (`PM = 86.50° / 87.80°`, `Vout,cm = 1.650 V`)
- [x] **Step 4 [5 pts]:** Kit `R2 = 150 kOhm (> 50 kOhm)`, programmable `R1 = 47.43k / 15.0k / 4.743k` (`10 dB/step`), and `C2 = 3.61u × 3.61u (~27.8 fF)` for sharp `20.00 MHz` cut-off
- [x] **Step 5 [2.5 pts]:** Complete 2-stage VGA AC response across `20–60 dB` WITH and WITHOUT `C2` (`60 dB`: `59.9275 dB` real Virtuoso netlist, `-0.831% < 1%`, `19.967 MHz`, `0.000 dB` peaking)
- [x] **Step 6 [2.5 pts]:** `0.1 V` (`t_r = 1 us`) input step output time response (`20 dB`, `30 dB`, `40 dB` saturation, `60 dB 2 mV`) + **Total 2-Stage VGA Slew Rate** (`201.6 V/us` @ `20 dB`, `113.7 V/us` @ `60 dB`) + **Linearity (`THD = 0.0074%–0.0116% << 1%`)**
- [x] **All 8 MATLAB 300-DPI Report Figures:** `plot_all_vga_report_figures.m` -> `06_DELIVERABLES/FIGURES/Fig1..Fig8 (.png + .fig)`
- [x] **All 4 Virtuoso Schematics Synced & Re-Zipped:** `06_DELIVERABLES/VGA_ECE412s_Cadence_Library.zip` (`53 KB`, verified on real Virtuoso netlist, zero `.cdslck` files)
- [ ] Compile single PDF report (with cover page showing Arabic & English names, student codes, and team number for 4 team members)
- [ ] Bundle PDF + `VGA_ECE412s` library into single `.zip`/`.rar` and submit on BOTH LMS (1 student/team) & Google Classroom (all students) before `31/12/2026 11:59 PM`

## Known Gotchas Documented & Solved
- `tsmcN65/nch_25od33` `Lmin = 500 nm` (model `nch_33`), `pch_25od33` `Lmin = 400 nm` (model `pch_33`) -> include `tt_33`, `tt_res`, `tt_mim`.
- `tsmcN65` CDF: `w` = finger width, `fingers` = `nf`, `wf` = total width (cap `<= 900 um`; use `simM` for wider devices like `M7/M8`).
- Never set `mf = 0` on `mimcap_sin` (divide-by-zero in `geo_fac`); omit instance for without-`C2` runs.
- Two-stage CMFB has a `~4.7 MHz` common-mode Miller pole -> keep CMFB OTA standalone `GBW ~ 40 kHz` (`Ccmfb mf=6`) + `250 fF` CM sense bypass caps for `PM = 86.5° / 87.8°` closed-loop.
- Without `C2`, OTA input capacitance + `R1 || R2` creates a feedback pole causing up to `+35.5 dB` peaking; `C2 = 27.8 fF` adds a lead-compensation zero eliminating peaking at `60 dB` (`0.000 dB`) and locking exact `19.996 MHz` bandwidth.
