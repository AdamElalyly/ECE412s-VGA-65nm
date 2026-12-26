# VGA — PDK Notes & Tool Fixes (`tsmcN65`, 3.3 V Thick-Oxide)

**Source Data:** [char_25od33_summary.csv](../03_SIMULATION_DATA/RAW_EXPORTS/char_25od33_summary.csv) (`W = 10 um`, `V_DS = 1.65 V`, `TT`, `27 °C`)

---

## 1. PDK Device Models & Sizing Rules (`tsmcN65`)
- **PDK Library:** `tsmcN65` (`/home/centos/tsmc65nm/tsmcN65`)
- **Main Spectre Model File:** `/home/centos/tsmc65nm/models/spectre/crn65gplus_2d5_lk_v1d0.scs`
- **Required Nominal Corner Sections:**
  - `tt_33` (used by Cadence schematic cells `nch_25od33` / `pch_25od33`, whose CDF default model names are `nch_33` and `pch_33`)
  - `tt_25od33` (defines `nch_25od33` / `pch_25od33` — verified bit-for-bit identical to `nch_33` / `pch_33`!)
  - `tt_res` (for `rppolywo`, `rppolywo_m`)
  - `tt_mim` (for `mimcap` -> `mimcap_sin`)
  - `tt_rtmom` (for `crtmom`, if needed)

### Active 3.3 V Thick-Oxide MOSFET Limits (Verified from PDK Model Bins & CDF)
| Cadence Cell | Default Spectre Model | `L_min` | `W_min` | `termOrder` | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `tsmcN65/nch_25od33` | `nch_33` | **`500 nm` (`0.50 um`)** | `400 nm` | `(D G S B)` | `L < 500 nm` causes Spectre error! |
| `tsmcN65/pch_25od33` | `pch_33` | **`400 nm` (`0.40 um`)** | `400 nm` | `(D G S B)` | `L < 400 nm` causes Spectre error! |

### Kit Passive Devices (Verified from CDF & Spectre)
| Cadence Cell | Spectre Subckt | Key Parameters | Measured / Formula Values |
| :--- | :--- | :--- | :--- |
| `tsmcN65/rppolywo` | `rppolywo` | `w`, `l`, `mf` (`prl`) | `R_sh = 756.21 Ohm/sq`, `dw = 0.0583 um`, `R_end = 6.34e-7 Ohm*m`. Verified `w=2u, l=250u, mf=1` -> **`97.295 kOhm`** (`100 kOhm` at `w=2u, l=256.85u`). |
| `tsmcN65/rppolywo_m` | `rppolywo_m` | `wr`, `lr`, `mf`, `BULK` | Same sheet R as `rppolywo` + 5-segment distributed substrate RC cap. |
| `tsmcN65/mimcap` | `mimcap_sin` | `lt`, `wt`, `mimflag=3`, `mf` (`total_m`) | `~2.014 fF/um^2` + perimeter `0.218 fF/um`. Default `10u x 10u` = **`208.6 fF`**. |

---

## 2. Thick-Oxide 3.3 V `gm/Id` Characterization Lookup (`V_DS = 1.65 V`, `W = 10 um`, `TT 27°C`)

| Device | `L (um)` | `V_GS (V)` | `V_th (V)` | `V_ov (V)` | `V_dsat (V)` | `I_D/W (uA/um)` | `gm/Id (1/V)` | `gm*ro` | `f_T (GHz)` | `Cgg/W (fF/um)` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `nch_25od33` | `0.50` | `0.750` | `0.6234` | `0.1266` | `0.1416` | `5.171` | `10.77` | `251.3` | `3.326` | `2.664` |
| `nch_25od33` | `0.50` | `0.850` | `0.6235` | `0.2265` | `0.2062` | `12.454` | `7.25` | `201.7` | `5.137` | `2.797` |
| `nch_25od33` | `0.50` | `0.950` | `0.6236` | `0.3264` | `0.2713` | `22.984` | `5.27` | `162.2` | `6.719` | `2.867` |
| `nch_25od33` | `0.80` | `0.850` | `0.5974` | `0.2526` | `0.2265` | `8.648` | `6.81` | `317.5` | `2.257` | `4.151` |
| `nch_25od33` | `1.00` | `0.850` | `0.5863` | `0.2637` | `0.2359` | `7.419` | `6.61` | `357.3` | `1.548` | `5.045` |
| `pch_25od33` | `0.40` | `0.750` | `0.5401` | `0.2099` | `0.2001` | `4.126` | `9.14` | `94.9` | `2.776` | `2.161` |
| `pch_25od33` | `0.40` | `0.850` | `0.5402` | `0.3098` | `0.2809` | `8.604` | `5.97` | `77.9` | `3.573` | `2.287` |
| `pch_25od33` | `0.50` | `0.750` | `0.5820` | `0.1680` | `0.1698` | `2.153` | `10.35` | `195.0` | `1.441` | `2.461` |
| `pch_25od33` | `0.50` | `0.850` | `0.5821` | `0.2679` | `0.2484` | `4.957` | `6.75` | `151.7` | `2.012` | `2.648` |
| `pch_25od33` | `0.80` | `0.850` | `0.6126` | `0.2374` | `0.2233` | `2.253` | `7.38` | `392.0` | `0.700` | `3.776` |
| `pch_25od33` | `0.80` | `0.950` | `0.6126` | `0.3374` | `0.3007` | `4.208` | `5.32` | `292.2` | `0.893` | `3.992` |

---

## 3. Simulator & Tool Workarounds
- **Never Set `mf = 0` on `mimcap_sin`:** `mimcap_sin` computes `geo_fac = 1/sqrt(mf*lt*wt*1e12)`, so `mf = 0` causes a divide-by-zero Spectre error. To simulate "without `C2`" (Step 5), physically disconnect/omit `C2` rather than setting `mf = 0`.
- **CDF `w` vs. `wf` Naming Trap (`tsmcN65`):** On `nch_25od33`/`pch_25od33`, CDF parameter `w` is **Finger Width**, `fingers` is **Number of Fingers**, and `wf` is **Total Width (`w × fingers`)**. The Spectre netlister automatically emits `w = wf` (total width) and `nf = fingers` with full `ad/as/pd/ps` diffusion parasitics!
- **CDF Model Mapping Gotcha:** Placing `tsmcN65/nch_25od33` in Virtuoso netlists model `nch_33` (section `tt_33`), NOT `nch_25od33` (section `tt_25od33`). Always include `tt_33` (and `tt_res`, `tt_mim`) in ADE Model Libraries!
- **Bash `.bashrc` Guard:** `/home/centos/.bashrc` contains `if (! $prompt); then exit; fi`. Non-interactive VM scripts must export `CADHOME`, `CDS_LIC_FILE`, `CDS`, `SPECTRE_HOME`, and `PATH` directly instead of sourcing `.bashrc`.
