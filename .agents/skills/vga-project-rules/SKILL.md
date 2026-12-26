---
name: vga-project-rules
description: >-
  Project-specific PDK, specification, testbench, and documentation rules for the VGA
  (Variable Gain Amplifier) project. Load whenever working inside PROJECTS/VGA/.
---

# VGA Project Rules (ECE 412s — Fall 2026)

> **Scope:** Project-specific rules for `PROJECTS\VGA\` only. Keep completely isolated from other projects (e.g., `WIFI7`). Never place VGA-specific rules into `GLOBAL_SKILLS\`.

## 1. Technology & PDK Constraints (from `Project_ECE412s_Fall_2026_VGA_Design.pdf`)
- **Process / PDK:** 65 nm CMOS PDK (exact PDK library/cell names to be verified inside CentOS 7 VM)
- **Nominal Supply (`VDD`):** `3.3 V`
- **Common-Mode DC Level (`VCM`):** `VDD / 2 = 1.65 V` (both input and output)
- **Active Devices:** **Thick-oxide (3.3 V) MOSFETs MUST be used** (never thin-oxide 1.0 V/1.2 V core devices on 3.3 V supply).
- **Passive Devices:** **All resistors and capacitors MUST be from the PDK kit** (no `analogLib` ideal R/C in final schematics; ideal components allowed only for initial architectural sanity checks before replacing with PDK kit devices).

## 2. Target Specifications Summary
- **System VGA:**
  - Architecture: Two cascaded inverting resistive-feedback OTA stages (Fully Differential chosen for **+5 bonus points** = 25/20 max, unless user switches to Single-Ended)
  - Voltage Gain: `20 dB` to `60 dB` in `10 dB` steps (`20, 30, 40, 50, 60 dB`; max `30 dB/stage`)
  - 3-dB Bandwidth (`f_-3dB`): `20 MHz`
  - Linearity: `< 1%` (`THD < 1%` / `< -40 dB`, and closed-loop gain error `< 1%`)
- **Two-Stage OTA (Step 1 & 2):**
  - Open-loop DC Gain (`Av`): `> 60 dB` (target `>= 75 dB` for `< 1%` closed-loop accuracy under resistive load)
  - Unity-Gain Bandwidth (`GBW`): `600 MHz` (check carefully under feedback + Stage-2 loading)
  - Output Swing: `2.5 V` (`2.5 Vpp` per single-ended output -> `0.4 V` to `2.9 V`; `5.0 Vpp,diff` differential)
  - Phase Margin (`PM`): `>= 60 deg`
  - Slew Rate (`SR`): `>= 0.1 V/us`
  - Input/Output CM DC level: `VDD/2 = 1.65 V`
- **CMFB Single-Stage OTA (Step 3 — Extra 5 pts):**
  - Open-loop DC Gain: `10 dB` (`3.16 V/V`)
  - `GBW < 1 MHz`
  - `PM > 60 deg`
  - Regulated output CM: `VDD/2 = 1.65 V`
- **Feedback Network (Step 4):**
  - `R2 > 50 kOhm`
  - `C2` sized for `20 MHz` cut-off (verify both single-stage pole and 2-stage cascaded `-3 dB` cut-off)
  - `R1` programmable for `10 dB/step` from `20 dB` to `60 dB` total gain
- **Complete Chain & Transient (Steps 5 & 6):**
  - Full chain AC frequency response **with `C2`** and **without `C2`**
  - Input step of `0.1 V` with rise time `1 us` -> show output time response

## 3. Cadence & Testbench Rules
- **Never modify original reference Cadence cells** without copying them first.
- Follow `GLOBAL_SKILLS\cadence-vm-workflow\SKILL.md` for all VMware `vmrun`, `dbAccess`, `ocean`, and `spectre` CLI work (`-format psfbin`, Unix `\n` line endings).
- Store raw exported simulation CSVs in `03_SIMULATION_DATA/RAW_EXPORTS/` and reference exact filenames in `03_SIMULATION_DATA/SIM_RESULTS_SUMMARY.md`.
- Keep each major sub-study in its own self-contained subfolder with `data/`, `plots/`, and self-contained 300-DPI MATLAB scripts.

## 4. Reporting, Learning & Context Hygiene
- **Step-by-Step Teaching Mode (User Preference):** Implement ONE design step at a time, then **STOP** and clearly explain and illustrate *why* the topology, currents, transistor sizes (`W/L`), and compensation values were chosen (connecting hand calculations directly to Spectre results) before moving to the next step.
- **Never summarize away exact numbers:** always preserve exact `W`, `L`, fingers, multipliers, `R`/`C` values, bias currents, `g_m`, frequencies, dB, PM, and file paths.
- Mark anything not yet simulated explicitly as `[Not Yet Verified]` or `[TBD]`.
- At the end of every completed milestone, update:
  1. `01_PROGRESS/CURRENT_STATUS.md`
  2. `01_PROGRESS/CHANGELOG.md`
  3. `00_CONTEXT/MASTER_DECISION_LOG.md`
  4. `02_DESIGN/SIZING_TABLES.md`
  5. `03_SIMULATION_DATA/SIM_RESULTS_SUMMARY.md`
