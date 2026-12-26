# VGA — Cadence VM Environment & Tool Registry

> **Golden Rule:** Never modify original reference Cadence cells without copying them to a working cell first.  
> For VM execution syntax (`vmrun`, `dbAccess`, `ocean`, `spectre`), follow `GLOBAL_SKILLS\cadence-vm-workflow\SKILL.md`.

---

## 1. VM & Host Paths
- **VMware CLI (`vmrun.exe`):** `C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe`
- **VMX Path (Host):** `D:\centosVM\CentOS 7 64-bit.vmx`
- **VM Credentials:** `-T ws -gu centos -gp 123456`
- **Cadence Library Path (Guest):** `/home/centos/VGA_ECE412s` (registered in `/home/centos/cds.lib`; backup at `/home/centos/cds.lib.backup_before_VGA_ECE412s`)
- **Spectre CLI Working Dir (Guest):** `/home/centos/VGA_ECE412s_work/` (completely isolated from `WIFI7`)
- **Cadence Virtuoso Version:** `IC6.1.7` (`/opt/cadence/IC617`)
- **Spectre Version:** `20.1` (`/opt/cadence/SPECTRE20`)
- **PSF Format Rule:** Always use `-format psfbin` for ViVA (NEVER `psfxl`).

## 2. PDK & Model Files (`tsmcN65`, 3.3 V Thick-Oxide)
- **PDK Library:** `tsmcN65` (`/home/centos/tsmc65nm/tsmcN65`)
- **cds.lib Path:** `/home/centos/cds.lib`
- **Main Spectre Model File:** `/home/centos/tsmc65nm/models/spectre/crn65gplus_2d5_lk_v1d0.scs`
- **Required Corner Sections (Nominal TT):**
  - `tt_33` (active thick-oxide `nch_33` / `pch_33`, instantiated by `tsmcN65/nch_25od33` & `pch_25od33`)
  - `tt_res` (`tsmcN65/rppolywo`, `rppolywo_m`)
  - `tt_mim` (`tsmcN65/mimcap` -> `mimcap_sin`)
- **Device Cell Names:**
  - Thick-oxide 3.3 V NMOS: `tsmcN65/nch_25od33` (`L_min = 500n`, model `nch_33`)
  - Thick-oxide 3.3 V PMOS: `tsmcN65/pch_25od33` (`L_min = 400n`, model `pch_33`)
  - Kit Resistor: `tsmcN65/rppolywo` (`w`, `l`, `mf`)
  - Kit Capacitor: `tsmcN65/mimcap` (`lt`, `wt`, `mimflag=3`, `mf`)

## 3. Cadence Library / Cell / Testbench Registry (`VGA_ECE412s`)

| Library Name | Cell Name | View(s) | Purpose | Reference / Working | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `VGA_ECE412s` | *(Library Created)* | — | Dedicated project library bound to `tsmcN65` | Working | Done |
| `VGA_ECE412s` | `ota_2stg_diff` | `schematic`, `symbol` | Step 1–2: Two-stage fully differential OTA (`0 errors`, netlist verified) | Working | Done |
| `VGA_ECE412s` | `cmfb_ota_1stg` | `schematic`, `symbol` | Step 3: Single-stage CMFB OTA (`10.33 dB`, `80.9 kHz`, `PM=107.8°`, `0 err/0 warn`) | Working | Done |
| `VGA_ECE412s` | `ota_2stg_full` | `schematic`, `symbol` | Step 3: Hierarchical Two-Stage OTA + Real CMFB (`PM_cm=72.4°`, `Vout,cm=1.646 V`) | Working | Done |
| `VGA_ECE412s` | `vga_2stg_top` | `schematic`, `symbol` | Step 4–6: Complete 2-stage programmable VGA (`ota_2stg_full` ×2 + kit R1/R2/C2, V3-Final) | Working | Done |
| `VGA_ECE412s` | `tb_vga_2stg` | `schematic` | ADE XL Testbench: Complete 2-stage VGA (DC, AC Bode, Step 6 Transient via `vin_step`, `t_rise`) | Working | Done |
| `VGA_ECE412s` | `tb_ota_openloop` | `schematic` | ADE XL Testbench: Full OTA Open-Loop Bode + DC Swing (`vin_dc`, `R_load` = `1G` / `4.743k`) | Working | Done |
| `VGA_ECE412s` | `tb_cmfb_standalone` | `schematic` | ADE XL Testbench: Step 3 Single-Stage CMFB Standalone AC Bode (`Av0 = 10.52 dB`, `40.5 kHz`) | Working | Done |
