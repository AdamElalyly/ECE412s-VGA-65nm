# VGA — Architecture Notes

**Source Specification:** [Project_ECE412s_Fall_2026_VGA_Design.pdf](../Project_ECE412s_Fall_2026_VGA_Design.pdf)  
*Status: Architecture mapped from specification; awaiting user confirmation of Fully Differential (+5 bonus) vs. Single-Ended and PDK characterization.*

---

## 1. System Topology (Two-Stage Cascaded Inverting Feedback VGA)
Each of the two cascaded stages is a closed-loop inverting amplifier around a two-stage OTA:
- **Forward Path:** Two-stage OTA (`Av > 60 dB`, `GBW = 600 MHz`, `PM = 60°`, `V_swing = 2.5 V`, `VCM = 1.65 V`).
- **Feedback Network:** Input resistor `R1` (programmable) and feedback impedance `R2 || C2` (`R2 > 50 kOhm`).
- **Ideal Closed-Loop Transfer Function (Single Stage):**
  $$H_{\text{stage}}(s) = -\frac{R_2}{R_1} \cdot \frac{1}{1 + s R_2 C_2}$$
- **Two-Stage Cascade Transfer Function:**
  $$H_{\text{total}}(s) = H_1(s) \cdot H_2(s) = \left(\frac{R_{2,1}}{R_{1,1}}\right)\left(\frac{R_{2,2}}{R_{1,2}}\right) \cdot \frac{1}{(1 + s R_2 C_2)^2}$$

### Architecture Choice: Fully Differential (Recommended) vs. Single-Ended
- **Fully Differential (+5 Extra Points -> 25/20 max):**
  - Requires CMFB single-stage OTA (`Av = 10 dB`, `GBW < 1 MHz`, `PM > 60°`, `VCM = 1.65 V`).
  - Better even-order harmonic suppression (directly helps the `< 1%` linearity spec!) and larger differential output swing (`2 × 2.5 V = 5.0 Vpp,diff`).
- **Single-Ended (20/20 max):**
  - Non-inverting input tied to `VCM = 1.65 V`; no CMFB loop required.
  - Lower complexity, but forfeits 5 bonus points and relies solely on loop gain for even-order distortion suppression.

---

## 2. Gain Distribution & Programmability (`20 dB` to `60 dB`, `10 dB/step`)
Maximum per-stage gain is `30 dB` (`31.623 V/V`). Five total gain states:

| Total Gain (dB) | Total Gain (V/V) | Stage 1 Gain (dB) | Stage 2 Gain (dB) | `R2 / R1` (Stg 1) | `R2 / R1` (Stg 2) | Example `R1` if `R2 = 60 kOhm` |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `20 dB` | `10.00` | `10 dB` | `10 dB` | `3.162` | `3.162` | `18.97 kOhm` / `18.97 kOhm` |
| `30 dB` | `31.62` | `20 dB` | `10 dB` | `10.00` | `3.162` | `6.00 kOhm` / `18.97 kOhm` |
| `40 dB` | `100.0` | `20 dB` | `20 dB` | `10.00` | `10.00` | `6.00 kOhm` / `6.00 kOhm` |
| `50 dB` | `316.2` | `30 dB` | `20 dB` | `31.62` | `10.00` | `1.90 kOhm` / `6.00 kOhm` |
| `60 dB` | `1000` | `30 dB` | `30 dB` | `31.62` | `31.62` | `1.90 kOhm` / `1.90 kOhm` |

*(Putting higher gain in Stage 1 on asymmetric settings `30 dB` and `50 dB` keeps `R1,stg2` larger — reducing resistive loading on Stage 1's output — and improves input-referred noise!)*

---

## 3. Critical Analog Design Constraints & Traps to Solve Upfront

1. **Stage-1 Output Resistive Loading by Stage-2 (`R1,stg2`):**
   - At `60 dB` total gain (`30 dB/stage`), Stage 2's inverting node is a virtual ground, so Stage 1's output drives **`R1,stg2` in parallel with `R2`**!
   - If `R2 = 60 kOhm`, `R1,stg2 ≈ 1.90 kOhm`. A standard Class-A high-impedance OTA output (`r_o >> 2 kOhm`) will suffer **severe open-loop gain collapse** when loaded by `1.9 kOhm`!
   - **Mitigation:** Choose larger `R2` (e.g., `100 kOhm`–`200 kOhm` so `R1,stg2 ≈ 3.16–6.32 kOhm`, balancing against `C2` size & parasitic capacitance) AND give Stage 2 of the OTA strong output drive (large `g_m2` / low closed-loop `R_out` or Class-AB / buffer considerations while respecting the two-stage OTA spec).

2. **Open-Loop Gain vs. `< 1%` Linearity / Gain Accuracy:**
   - At `30 dB/stage`, feedback factor is $\beta = \frac{R_1}{R_1 + R_2} = \frac{1}{32.62} \approx -30.27\text{ dB}$.
   - With bare minimum `Av = 60 dB` (`1000 V/V`), DC loop gain is only `T_0 = 30.65` (`29.7 dB`), giving `3.16%` closed-loop gain error!
   - **Target:** Design loaded open-loop gain `Av >= 75–80 dB` (or `>= 70 dB` loaded by `R1,stg2`) so loop gain `T_0 >= 100` (`>= 40 dB`), ensuring `< 1%` gain error and `< 1%` THD.

3. **`GBW = 600 MHz` vs. `30 dB/stage` @ `20 MHz` Interaction:**
   - Required gain-bandwidth product per stage at `30 dB` (`31.62 V/V`) and `20 MHz` is $31.62 \times 20\text{ MHz} = 632.5\text{ MHz}$!
   - Because the OTA's unity-gain frequency is right near `600 MHz`, the finite OTA pole at `GBW / A_CL ≈ 19 MHz` interacts directly with the `R2 || C2` feedback pole!
   - Without `C2`, the OTA's own `GBW` limits the `60 dB` bandwidth to `~12–19 MHz` (depending on `GBW` margin), whereas at `20 dB` (`10 dB/stage`), without `C2` the bandwidth jumps to `~190 MHz` (and with `C2`, it is clamped cleanly to `20 MHz` across all gain settings!). This is **exactly why Step 5 asks to simulate with and without `C2`**.

4. **Two-Stage Cascaded Pole Shrinkage:**
   - Two identical first-order poles at $f_p$ yield an overall `-3 dB` bandwidth of:
     $$f_{-3\text{dB,total}} = f_p \sqrt{\sqrt{2} - 1} \approx 0.6436\,f_p$$
   - For overall `f_-3dB = 20 MHz` (ignoring OTA roll-off), each RC pole needs $f_p \approx 31.08\text{ MHz}$; accounting for finite `GBW = 600 MHz`, `C2` should be tuned carefully in Spectre AC simulation and both analytical formulas documented in Step 4.

5. **Two-Stage Fully Differential CMFB Stability (Step 3):**
   - A two-stage fully differential OTA has **two** high-impedance CM nodes (Stage 1 outputs and Stage 2 outputs).
   - Must ensure Stage 1 CM is well-defined (e.g., via local CMFB or diode/triode load or Stage-1 CMFB) AND Stage 2 CM is regulated by the `10 dB`, `< 1 MHz` single-stage CMFB OTA with `PM > 60°` **both standalone and inside the closed CMFB loop** (including the resistive `R2` feedback path).

6. **Transient `0.1 V` Step Clipping Check (Step 6):**
   - `0.1 V` input step × `20 dB` (`10 V/V`) = `1.0 V` output step (fits cleanly inside `2.5 V` swing).
   - At `30 dB` (`31.62 V/V`), `0.1 V × 31.62 = 3.16 V` (exceeds `2.5 V` single-ended swing, though differential `3.16 Vpp,diff` still fits inside `5.0 Vpp,diff` if fully differential!). At `40–60 dB`, `0.1 V` input step saturates the rails. We will test `20 dB` (and differential `30 dB`) cleanly and document the saturation boundary.

---

## 4. Swing, Headroom & Loading Budgets
- **Supply (`VDD`):** `3.3 V`
- **Input / Output Common-Mode (`V_CM`):** `1.65 V`
- **Output Swing Target:** `2.5 V` (`0.40 V` to `2.90 V` per output node -> `V_ov,max <= 0.30 V` on output PMOS/NMOS)
- **Capacitive Load (`C_L`):** `[TBD]` *(check internal loading + Stage-2 input parasitics + `C2`)*
