# ECE 412s (Fall 2026) — Fully Differential Variable Gain Amplifier (VGA) in 65 nm CMOS (`tsmcN65`, 3.3 V)

**Ain Shams University — Faculty of Engineering — Electronics & Communications Engineering Dept.**  
**Architecture:** Fully Differential 2-Stage Closed-Loop Inverting VGA with Real Single-Stage CMFB OTA (**25/20 Bonus Scope**)  
**PDK & Devices:** `tsmcN65` 65 nm CMOS, **100% 3.3 V Thick-Oxide MOSFETs** (`nch_25od33` / `pch_25od33` → models `nch_33` / `pch_33`) & **100% Kit Passives** (`rppolywo`, `mimcap`), `VDD = 3.3 V`, `VCM = 1.65 V`.

---

## For Teammates & Antigravity AI Agents — Start Here!

If you are opening this repository in **Antigravity** (or onboarding as a teammate), read these files in order to get 100% of the design context, exact equations, sizing, and verification history in one pass:

1. **Project Rules Skill (auto-loaded by Antigravity):** [`.agents/skills/vga-project-rules/SKILL.md`](.agents/skills/vga-project-rules/SKILL.md)
2. **Master Index & Directory Map:** [`INDEX.md`](INDEX.md)
3. **System Specs & Design Decisions:** [`00_CONTEXT/PROJECT_OVERVIEW.md`](00_CONTEXT/PROJECT_OVERVIEW.md) & [`00_CONTEXT/MASTER_DECISION_LOG.md`](00_CONTEXT/MASTER_DECISION_LOG.md)
4. **Live Project Status & Checklist:** [`01_PROGRESS/CURRENT_STATUS.md`](01_PROGRESS/CURRENT_STATUS.md) & [`01_PROGRESS/TODO_AND_BLOCKERS.md`](01_PROGRESS/TODO_AND_BLOCKERS.md)
5. **Exact Transistor/Passive Sizing & DC OP Table (`gm`, `Id`):** [`02_DESIGN/SIZING_TABLES.md`](02_DESIGN/SIZING_TABLES.md)
6. **Master Simulation Results (Target vs. Hand Calc vs. Spectre):** [`03_SIMULATION_DATA/SIM_RESULTS_SUMMARY.md`](03_SIMULATION_DATA/SIM_RESULTS_SUMMARY.md)
7. **Interactive Step-by-Step Visual Walkthroughs (open in any browser!):** [`00_CONTEXT/CHAT_BRAIN_ARCHIVE/`](00_CONTEXT/CHAT_BRAIN_ARCHIVE/)
   - `vga_design_map.html` — Full 6-step architecture roadmap
   - `step1_ota_walkthrough.html` & `step2_ota_results.html` — Two-stage OTA design & verification
   - `step3_cmfb_walkthrough.html` — Single-stage CMFB OTA & closed-loop `stb` stability
   - `step4_feedback_walkthrough.html` — Kit `R1`/`R2`/`C2` feedback network design
   - `step5_vga_bode.html` & `step6_final_verification.html` — Complete VGA Bode, step response & THD

---

## Verified Final Performance Summary (V3-Final, `TT`, `27 °C`, 100% Kit Devices)

| Specification | Project Requirement | V3-Final Verified Result | Status |
| :--- | :---: | :---: | :---: |
| **Gain Range (`10 dB` steps)** | `20 – 60 dB` | `19.995 / 29.986 / 39.976 / 49.953 / 59.922 dB` (Real Virtuoso netlist `60 dB`: **`59.9275 dB`**) | **PASS** |
| **Static Closed-Loop Error** | `< 1.0%` (even at `60 dB`) | `-0.059%` (`20 dB`) to **`-0.891%`** (`60 dB`; real Virtuoso netlist: **`-0.831%`**) | **PASS** |
| **-3 dB Bandwidth (`60 dB`)** | `20 MHz` | **`19.996 MHz`** (Real Virtuoso netlist: **`19.967 MHz`**, **`0.000 dB` peaking**) | **PASS** |
| **OTA Open-Loop Gain (`Av0`)** | `> 60 dB` | **`79.34 dB`** unloaded / **`75.93 dB`** loaded (`RL = 4.743 kΩ`) | **PASS** |
| **OTA `GBW` / `UGF` / `PM`** | `≥ 600 MHz` / `≥ 60°` | **`1414.5 MHz`** / **`1349.3 MHz`** / **`61.44°`** (`61.87°` loaded) | **PASS** |
| **DC Output Swing (All Sat.)** | `≥ 2.50 V` | **`2.654 Vpp` SE** (`0.323–2.977 V`) / **`5.308 Vpp,diff`** | **PASS** |
| **CMFB Standalone (`+5 pts`)** | `10 dB`, `< 1 MHz`, `PM > 60°` | **`10.52 dB`**, **`40.45 kHz`**, **`PM = 107.3°`** | **PASS** |
| **CMFB Closed-Loop (`stb`)** | `PM > 60°`, `Vcm = 1.65 V` | **`PM = 86.50°`** (`87.80°` loaded), **`Vout,cm = 1.650 V`** | **PASS** |
| **Slew Rate (OTA & Total VGA)** | `≥ 0.1 V/µs` | Standalone OTA: **`2463 V/µs` diff**; Total 2-Stage VGA: **`113.7–201.6 V/µs` diff** (BW-limited) | **PASS** |
| **Linearity (`THD`, `1 MHz`, `2 Vpp`)** | `< 1.0%` | **`0.00736%`** (`20 dB`), **`0.00783%`** (`40 dB`), **`0.01157%`** (`60 dB`, **86× margin**) | **PASS** |

---

## Repository Contents

- **Cadence Virtuoso Library (`VGA_ECE412s` — latest synced from VM):**
  - Unpacked library: [`02_DESIGN/CADENCE_LIB/VGA_ECE412s/`](02_DESIGN/CADENCE_LIB/VGA_ECE412s/)
  - Submission archive: [`06_DELIVERABLES/VGA_ECE412s_Cadence_Library.zip`](06_DELIVERABLES/VGA_ECE412s_Cadence_Library.zip)
  - Cells included (`0 errors` in `schCheck`): `ota_2stg_diff`, `cmfb_ota_1stg`, `ota_2stg_full`, `vga_2stg_top` (all with schematics & symbols) + 3 ready-to-run ADE XL testbenches with saved `adexl` views (`tb_vga_2stg`, `tb_ota_openloop`, `tb_cmfb_standalone`).
  - **ADE XL Outputs Import CSVs:** [`03_SIMULATION_DATA/TESTBENCHES_AND_SCRIPTS/`](03_SIMULATION_DATA/TESTBENCHES_AND_SCRIPTS/) (`tb_vga_2stg_adexl_outputs.csv`, `tb_ota_openloop_adexl_outputs.csv`, `tb_cmfb_standalone_adexl_outputs.csv`).
  - **ADE XL Model Sections Required:** `/home/centos/tsmc65nm/models/spectre/crn65gplus_2d5_lk_v1d0.scs` with sections `tt_33`, `tt_res`, `tt_mim`.
- **LaTeX Reports (`.tex` + MiKTeX XeLaTeX `.pdf`):**
  - Formal Submission Report (11 pages): [`06_DELIVERABLES/LATEX_SECTIONS/VGA_ECE412s_Formal_Report.pdf`](06_DELIVERABLES/LATEX_SECTIONS/VGA_ECE412s_Formal_Report.pdf) ([`.tex`](06_DELIVERABLES/LATEX_SECTIONS/VGA_ECE412s_Formal_Report.tex))
  - Detailed Design Calculations & Root-Cause Guide (13 pages): [`06_DELIVERABLES/LATEX_SECTIONS/VGA_ECE412s_Detailed_Design_Guide.pdf`](06_DELIVERABLES/LATEX_SECTIONS/VGA_ECE412s_Detailed_Design_Guide.pdf) ([`.tex`](06_DELIVERABLES/LATEX_SECTIONS/VGA_ECE412s_Detailed_Design_Guide.tex))
- **Cadence Virtuoso / ADE XL / ViVA Screenshots:** [`screens/`](screens/) (all 23 captures including annotated DCOP schematics & all-green ADE XL tables)
- **Raw Spectre CSV Data:** [`03_SIMULATION_DATA/RAW_EXPORTS/`](03_SIMULATION_DATA/RAW_EXPORTS/)
- **MATLAB 300-DPI Plotting Scripts & Figures:** [`04_MATLAB_AND_SCRIPTS/MATLAB/`](04_MATLAB_AND_SCRIPTS/MATLAB/) & [`06_DELIVERABLES/FIGURES/`](06_DELIVERABLES/FIGURES/) (`Fig1`–`Fig8`, `Fig6B`, `Fig6C`)
- **Course Specification PDF:** [`Project_ECE412s_Fall_2026_VGA_Design.pdf`](Project_ECE412s_Fall_2026_VGA_Design.pdf)
