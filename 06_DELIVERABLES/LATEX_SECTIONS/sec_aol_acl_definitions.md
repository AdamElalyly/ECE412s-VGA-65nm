# Report Section: Definitions of Open-Loop Gain ($A_{OL}$) and Closed-Loop Gain ($A_{CL}$)

*(Ready to include in the ECE 412s VGA Design Report — Theory & Verification Sections)*

---

## 1. Open-Loop Voltage Gain — $A_{OL}(s)$

**Definition:**  
The **open-loop voltage gain** $A_{OL}(s)$ is the small-signal differential voltage gain of the standalone two-stage OTA **without** any external feedback network ($R_1, R_2, C_2$) connected around it:

$$A_{OL}(s) = \left.\frac{V_{\text{out,diff}}(s)}{V_{\text{in,diff}}(s)}\right|_{\text{open loop}} = \frac{V_{\text{out}+}(s) - V_{\text{out}-}(s)}{V_{\text{in}+}(s) - V_{\text{in}-}(s)}$$

For our Miller-compensated two-stage fully differential OTA (`VGA_ECE412s/ota_2stg_diff`), the open-loop transfer function is modeled by:

$$A_{OL}(s) = \frac{A_{OL,0}\left(1 - \dfrac{s}{\omega_z}\right)}{\left(1 + \dfrac{s}{\omega_{p1}}\right)\left(1 + \dfrac{s}{\omega_{p2}}\right)}$$

where:
- **DC Open-Loop Gain ($A_{OL,0}$):**
  $$A_{OL,0} = A_{v1} \cdot A_{v2} = \Big[g_{m1}\big(r_{o1} \parallel r_{o3} \parallel R_{\text{cm1}}\big)\Big]\cdot\Big[g_{m2}\big(r_{o5} \parallel r_{o7} \parallel R_L\big)\Big]$$
- **Dominant Pole ($\omega_{p1}$) & Gain-Bandwidth Product ($\text{GBW}$):**
  $$\omega_{p1} \approx \frac{1}{R_{o1}\,C_c\,A_{v2}}, \qquad \text{GBW} = A_{OL,0}\cdot f_{p1} = \frac{g_{m1}}{2\pi C_c}$$
- **Non-Dominant Output Pole ($\omega_{p2}$):**
  $$\omega_{p2} \approx \frac{g_{m2}}{C_{L,\text{eff}}}$$
- **Miller Nulling Zero ($\omega_z$):**
  $$\omega_z = \frac{1}{C_c\left(\dfrac{1}{g_{m2}} - R_z\right)}$$
  *(Choosing $R_z = 64\ \Omega > 1/g_{m2} = 43\ \Omega$ moves $\omega_z$ from the RHP into the LHP, boosting Phase Margin to $\approx 80^\circ$.)*

### Verified $A_{OL}$ Summary (`VGA_ECE412s/ota_2stg_diff`, TT 27 °C)
| Condition | $A_{OL,0}$ (dB) | $A_{OL,0}$ (V/V) | $f_{p1}$ (`f_-3dB`) | $\text{GBW} = A_{OL,0}\cdot f_{p1}$ | `UGF` (0 dB) | Phase Margin (`PM`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Unloaded (`CL = 200 fF`) | `76.87 dB` | `6974` | `85.61 kHz` | `596.92 MHz` | `595.64 MHz` | `79.70°` |
| Loaded (`RL = 3.16 kOhm`) | `69.91 dB` | `3130` | `187.16 kHz` | `585.72 MHz` | `584.62 MHz` | `80.03°` |

---

## 2. Closed-Loop Voltage Gain — $A_{CL}(s)$

**Definition:**  
The **closed-loop voltage gain** $A_{CL}(s)$ is the voltage gain of the amplifier **with** the external programmable resistive-capacitive feedback network ($R_1$ at the input, $Z_2(s) = R_2 \parallel \frac{1}{sC_2}$ in negative feedback) connected around the OTA:

$$A_{CL,\text{stage}}(s) = \left.\frac{V_{\text{out,diff}}(s)}{V_{\text{in,diff}}(s)}\right|_{\text{closed loop}}$$

### 2.1 Ideal Closed-Loop Gain ($A_{OL} \to \infty$)
Assuming infinite open-loop gain (ideal virtual ground at the OTA inverting input):

$$A_{CL,\text{ideal}}(s) = -\frac{Z_2(s)}{R_1} = -\frac{R_2}{R_1}\cdot\frac{1}{1 + s R_2 C_2}$$

- **DC Ideal Per-Stage Gain:** $|A_{CL,0,\text{ideal}}| = \dfrac{R_2}{R_1}$ (`10, 20, 30 dB` per stage via programmable $R_1$).
- **Feedback RC Cut-off Pole:** $f_{p,\text{fb}} = \dfrac{1}{2\pi R_2 C_2}$.

### 2.2 Exact Closed-Loop Gain (Relationship Between $A_{OL}$ and $A_{CL}$)
Defining the **feedback factor** $\beta(s)$ and **loop gain** $T(s)$:

$$\beta(s) = \frac{R_1}{R_1 + Z_2(s)}, \qquad T(s) = A_{OL}(s)\,\beta(s)$$

the exact closed-loop gain of one VGA stage is:

$$A_{CL,\text{stage}}(s) = A_{CL,\text{ideal}}(s)\cdot\frac{T(s)}{1 + T(s)} = -\frac{Z_2(s)}{R_1}\cdot\frac{1}{1 + \dfrac{1}{A_{OL}(s)\,\beta(s)}}$$

For the complete **two-stage cascaded VGA**, the total closed-loop gain is the product of both stages:

$$A_{CL,\text{total}}(s) = A_{CL,1}(s)\cdot A_{CL,2}(s) \approx \left(\frac{R_{2,1}}{R_{1,1}}\right)\left(\frac{R_{2,2}}{R_{1,2}}\right)\cdot\frac{1}{\left(1 + s R_2 C_2\right)^2}$$

---

## 3. Why the $A_{OL} \leftrightarrow A_{CL}$ Relationship Drives Our Entire VGA Design

1. **Gain Accuracy & Linearity (`< 1%` Spec):**  
   At DC, the fractional gain error due to finite $A_{OL,0}$ is:
   $$\varepsilon = \frac{|A_{CL,\text{ideal}}| - |A_{CL}|}{|A_{CL,\text{ideal}}|} = \frac{1}{1 + T_0} = \frac{1}{1 + \dfrac{A_{OL,0}}{1 + R_2/R_1}}$$
   At the highest per-stage gain (`30 dB` $\Rightarrow R_2/R_1 = 31.62$), $\beta_0 = 1/32.62 = -30.27\text{ dB}$. High $A_{OL,0}$ (`70–77 dB`) ensures large loop gain $T_0 \approx 40\text{--}46.6\text{ dB}$, keeping closed-loop gain error and nonlinear distortion below `1%`.

2. **Bandwidth Behavior With vs. Without $C_2$ (Step 5):**
   - **Without $C_2$ ($C_2 = 0$):** Bandwidth is set solely by the OTA's finite $\text{GBW}$:
     $$f_{-3\text{dB,no-}C_2} \approx \beta_0 \cdot \text{GBW} = \frac{\text{GBW}}{1 + R_2/R_1}$$
     so bandwidth varies strongly with gain setting (`~144 MHz` at `10 dB/stage` down to `~18 MHz` at `30 dB/stage`).
   - **With $C_2$:** The dominant feedback pole $1/(2\pi R_2 C_2)$ clamps the closed-loop bandwidth uniformly to **`20 MHz`** across all gain settings (`20–60 dB`).
