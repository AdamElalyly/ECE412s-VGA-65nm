# VGA Project — Master Index

**Workspace Root:** `C:\Users\Adam Elalyly\Desktop\Antigravity\PROJECTS\VGA\`  
**Project Status:** V3-Final Complete & Verified on Real Virtuoso Netlist (`60 dB`: `59.9275 dB`, `-0.831% < 1%`, `19.967 MHz`, `0.000 dB` pk; `THD ≤ 0.0116%`; 8 MATLAB 300-DPI Figures + 3 ADE XL Testbenches + `VGA_ECE412s` Library Ready)

---

## 3 Must-Read Files to Resume Any Session Seamlessly
1. [00_CONTEXT/PROJECT_OVERVIEW.md](00_CONTEXT/PROJECT_OVERVIEW.md) — System specs, PDK/supply, power/noise/linearity/area budgets.
2. [01_PROGRESS/CURRENT_STATUS.md](01_PROGRESS/CURRENT_STATUS.md) — Live block-by-block status table and immediate next step.
3. [00_CONTEXT/CADENCE_VM_ENV.md](00_CONTEXT/CADENCE_VM_ENV.md) — VM paths, Cadence library/cell/testbench names, and simulator workflow.

*(Also check [01_PROGRESS/TODO_AND_BLOCKERS.md](01_PROGRESS/TODO_AND_BLOCKERS.md) before proposing changes so failed experiments are not repeated.)*

---

## Master Directory Map

| Path | Purpose |
| :--- | :--- |
| `.agents/skills/vga-project-rules/SKILL.md` | Project-specific PDK, spec, and testbench rules (isolated from `GLOBAL_SKILLS`). |
| `00_CONTEXT/PROJECT_OVERVIEW.md` | System specifications, PDK details, and budgets. |
| `00_CONTEXT/MASTER_DECISION_LOG.md` | Chronological log of architecture/topology decisions, trade-offs, and rejected options. |
| `00_CONTEXT/CADENCE_VM_ENV.md` | Cadence VM setup, library/cell/testbench registry, and model paths. |
| `00_CONTEXT/CHAT_BRAIN_ARCHIVE/` | Archived conversation artifacts, plans, and deep-dive notes. |
| `01_PROGRESS/CURRENT_STATUS.md` | Block-by-block status table (`Done` / `In Progress` / `Blocked`) and immediate next step. |
| `01_PROGRESS/CHANGELOG.md` | Chronological dated log of completed milestones. |
| `01_PROGRESS/TODO_AND_BLOCKERS.md` | Open issues, pending PVT/Monte Carlo/layout checks, and known gotchas. |
| `02_DESIGN/ARCHITECTURE_NOTES.md` | Block partitioning, gain distribution, swing/loading budgets, and interface specs. |
| `02_DESIGN/SIZING_TABLES.md` | Exact transistor/passive sizing (`W`, `L`, fingers, multipliers, `R`/`C`, bias currents, DC operating points). |
| `02_DESIGN/VERILOGA_MODELS/` | Behavioral Verilog-A models for top-level or sub-block verification. |
| `03_SIMULATION_DATA/SIM_RESULTS_SUMMARY.md` | Master Target Spec vs. Simulated Result vs. Status table with exact CSV references. |
| `03_SIMULATION_DATA/RAW_EXPORTS/` | Raw CSV/ASCII exports from Cadence Spectre / ADE / OCEAN. |
| `03_SIMULATION_DATA/PVT_AND_MONTE_CARLO/` | PVT corner sweeps and Monte Carlo mismatch/process runs. |
| `03_SIMULATION_DATA/TESTBENCHES_AND_SCRIPTS/` | OCEAN scripts, Spectre netlists, and testbench automation. |
| `04_MATLAB_AND_SCRIPTS/MATLAB/` | Self-contained 300-DPI MATLAB analysis and thesis plotting scripts. |
| `04_MATLAB_AND_SCRIPTS/PYTHON/` | Python post-processing, parsing, and automation utilities. |
| `05_REFERENCES/PDK_NOTES.md` | PDK quirks, device rules, and tool workarounds. |
| `05_REFERENCES/PAPERS_NOTES.md` | Literature equations, benchmark architectures, and design derivations. |
| `06_DELIVERABLES/FIGURES/` | Final publication/report figures (300-DPI PNG/PDF/EPS). |
| `06_DELIVERABLES/LATEX_SECTIONS/` | LaTeX report sections and tables. |
| `06_DELIVERABLES/PRESENTATION/` | Slides and presentation graphics. |

---

## Global Skills Reference
Reusable global skills are maintained outside this project at `C:\Users\Adam Elalyly\Desktop\Antigravity\GLOBAL_SKILLS\`:
- `cadence-vm-workflow`
- `matlab-thesis-plots`
- `latex-report-style`
- `session-handoff`
