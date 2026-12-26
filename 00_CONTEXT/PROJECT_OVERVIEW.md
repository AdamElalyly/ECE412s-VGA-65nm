# VGA Project Overview

**Source Specification:** [Project_ECE412s_Fall_2026_VGA_Design.pdf](../Project_ECE412s_Fall_2026_VGA_Design.pdf)

## 1. Project Identity
- **Course:** Ain Shams University, Faculty of Engineering, ECE 412s — Analog Integrated Circuit Design (Fall 2026)
- **Project Name:** Variable Gain Amplifier (VGA) Design
- **Due Date:** 2026-12-31 (11:59 PM)
- **Grading:** 20 points base + **5 extra bonus points** for Fully Differential version with CMFB (total 25/20 possible)
- **Submission Deliverables:** Single PDF report (with Arabic & English cover page, student names, codes, and team number) + Cadence library in a single `.rar`/`.zip` archive (submitted on LMS and Google Classroom).
- **Workspace:** `C:\Users\Adam Elalyly\Desktop\Antigravity\PROJECTS\VGA\`

## 2. Technology / PDK / Supply
- **Process / PDK:** 65 nm CMOS PDK *(exact PDK library/model names `[TBD]` — to be verified in CentOS 7 Cadence VM)*
- **Active Devices:** Thick-oxide (3.3 V I/O) MOSFETs **mandatory**
- **Passive Devices:** PDK kit resistors and capacitors **mandatory** (all devices from kit)
- **Nominal Supply (`VDD`):** `3.3 V`
- **Common-Mode DC Level (`VCM`):** `VDD / 2 = 1.65 V` (input and output)
- **Nominal Temperature / Corners:** `27 °C`, `TT` nominal *(PVT corners `[TBD]` — verify TT first, then check SS/FF if time permits)*

## 3. Target System Specifications

### 3.1 Top-Level VGA Chain (2 Cascaded Inverting Stages)
| Parameter | Target Spec | Condition / Notes | Verification Status |
| :--- | :--- | :--- | :--- |
| Voltage Gain Range | `20 dB` to `60 dB` | 2 cascaded stages, max `30 dB/stage` | `[Not Yet Verified]` |
| Gain Programmability Step | `10 dB/step` | 5 settings: `20, 30, 40, 50, 60 dB` via programmable `R1` | `[Not Yet Verified]` |
| 3-dB Bandwidth (`f_-3dB`) | `20 MHz` | Defined by `R2 || C2` (check both 1-stage and 2-stage cascade) | `[Not Yet Verified]` |
| Linearity | `< 1%` | THD `< 1%` (`< -40 dB`) and closed-loop gain error `< 1%` | `[Not Yet Verified]` |
| Feedback Resistor (`R2`) | `> 50 kOhm` | PDK kit resistor | `[Not Yet Verified]` |
| Feedback Capacitor (`C2`) | For `20 MHz` cut-off | PDK kit capacitor; simulate chain **with and without `C2`** | `[Not Yet Verified]` |
| Step Response Test | `0.1 V` step, `t_r = 1 us` | Show output time response (verify unclipped gain setting) | `[Not Yet Verified]` |

### 3.2 Two-Stage OTA Specifications (Step 1 & 2 — 10 pts)
| Parameter | Target Spec | Condition / Notes | Verification Status |
| :--- | :--- | :--- | :--- |
| Open-Loop DC Gain (`Av`) | `> 60 dB` | Recommend `>= 75 dB` for `< 1%` closed-loop gain error at `30 dB/stage` | `[Not Yet Verified]` |
| Gain-Bandwidth Product (`GBW`) | `600 MHz` | Verify under resistive feedback & Stage-2 input load (`R1`) | `[Not Yet Verified]` |
| Output Swing | `2.5 V` | `0.4 V` to `2.9 V` single-ended (`5.0 Vpp,diff` differential) | `[Not Yet Verified]` |
| Phase Margin (`PM`) | `60°` (`>= 60°`) | Open-loop unity-gain stability | `[Not Yet Verified]` |
| Slew Rate (`SR`) | `>= 0.1 V/us` | Easily exceeded at `GBW = 600 MHz` | `[Not Yet Verified]` |
| Input / Output CM DC Level | `VDD/2 = 1.65 V` | Both input and output | `[Not Yet Verified]` |

### 3.3 CMFB Single-Stage OTA Specifications (Step 3 — Extra 5 pts, Fully Differential)
| Parameter | Target Spec | Condition / Notes | Verification Status |
| :--- | :--- | :--- | :--- |
| CMFB Open-Loop Gain (`Av,cmfb`) | `10 dB` (`3.16 V/V`) | Single-stage OTA | `[Not Yet Verified]` |
| CMFB Unity-Gain Bandwidth (`GBW_cmfb`) | `< 1 MHz` | Low-BW CM regulation loop | `[Not Yet Verified]` |
| CMFB Phase Margin (`PM_cmfb`) | `> 60°` | Verify standalone + in-loop CM stability | `[Not Yet Verified]` |
| Regulated Output CM Level | `VDD/2 = 1.65 V` | Maintained across gain settings | `[Not Yet Verified]` |

## 4. Grading & Milestone Map (20 + 5 Extra Points)
1. **Step 1 [5 pts]:** Design two-stage OTA (`Av > 60 dB`, `GBW = 600 MHz`, swing `2.5 V`, `PM = 60°`, `SR >= 0.1 V/us`, `VCM = 1.65 V`).
2. **Step 2 [5 pts]:** Simulate open-loop AC response (`Av`, `PM`, `GBW`), document `g_m` and `I_D` of all main devices, and compare hand calculations vs. simulation.
3. **Step 3 [+5 extra pts]:** Design single-stage CMFB OTA (`Av = 10 dB`, `GBW < 1 MHz`, `PM > 60°`, `VCM = 1.65 V`) and simulate fully differential OTA with CMFB.
4. **Step 4 [5 pts]:** Size `R1`, `R2 (> 50 kOhm)`, and `C2` (`20 MHz` cut-off) for `30 dB/stage` max and `10 dB/step` programmability.
5. **Step 5 [2.5 pts]:** Simulate complete 2-stage VGA chain **with and without `C2`**; report full frequency response.
6. **Step 6 [2.5 pts]:** Apply `0.1 V` input step (`t_r = 1 us`) and show output time response (+ verify `< 1%` linearity).

## 5. Immediate First Task
1. Confirm **Fully Differential (+5 bonus pts)** vs. **Single-Ended** choice.
2. Inspect the CentOS 7 Cadence VM to identify the exact 65 nm PDK library name, thick-oxide 3.3 V NMOS/PMOS models, and kit resistor/capacitor cells.
3. Characterize thick-oxide 65 nm devices ($g_m/I_D$, $f_T$, $g_m r_o$, $V_{th}$, $V_{dsat}$) and complete hand calculations for Step 1.
