# Bifilar Wiggler FEL Design

Computational reproduction of J. Fajans, *"End effects of a bifilar magnetic wiggler,"* J. Appl. Phys. 55(1):43–50, 1984 ([DOI: 10.1063/1.332846](https://doi.org/10.1063/1.332846)) — plus an interactive parametric design tool for FEL wiggler entrance terminations.

## Projects

### 1. [Paper Reproduction](paper_reproduction/)

Executable Wolfram Language project that reproduces the paper's key results:

- **640-line package** ([`BifilarWigglerModel.wl`](paper_reproduction/src/BifilarWigglerModel.wl)) with analytical Fourier-Bessel coefficients + direct Biot-Savart wire model
- **8/8 automated validation checks** — flare radii, Eq. (24) spike (10⁻¹⁹ precision), spectral peaks, termination bias
- **15 equations encoded** with trust-status metadata (manual / OCR-recovered / derived)
- **10 figure families** reproduced (Figs. 4, 5, 7, 8, 9, 11)
- **[Technical presentation](paper_reproduction/bifilar_wiggler_reproduction_presentation.html)** — 24-slide deep dive

### 2. [Design Tool](design_tool/)

Interactive parametric design tool for FEL engineers:

- **6 Manipulate panels** — quick calculator, flare design, staggered current, strategy comparison, design space map, export
- **420-line engine** ([`WigglerDesignEngine.wl`](design_tool/src/WigglerDesignEngine.wl)) with exact Bessel/Struve physics + Biot-Savart wire model
- **Automatic regime classification** — recommends flare, staggered, or geometry redesign based on b/λ
- **JSON + CSV export** for downstream particle-tracking codes (elegant, Genesis, GPT, OPAL)
- **Batch parameter sweep** script for systematic studies
- **[Tool presentation](design_tool/wiggler_design_tool_presentation.html)** — 15-slide overview

## Quick Start

### Paper Reproduction
```powershell
cd paper_reproduction
wolframscript -file proof_audit.wls      # Run 8-check validation → expect 8/8 PASS
wolframscript -file build_project.wls    # Full build → exports/ (10 PNGs + 8 CSVs + reports)
```

### Design Tool
```powershell
cd design_tool
wolframscript -file run_design_sweep.wls  # Batch sweep → exports/ (CSVs + JSON)
# Or open WigglerDesignTool.nb in Mathematica for interactive sliders
```

## Key Design Rules

| b/λ Range | Recommendation | Spike ratio |
|-----------|---------------|-------------|
| < 0.35 | Flare or staggered — both viable | ~6–15% |
| 0.35 – 0.75 | Staggered preferred; flare marginal | 15–100% |
| 0.75 – 1.0 | Staggered only — flare infeasible | 1–5× |
| > 1.0 | Redesign geometry | 5–132× |

## Design Workflow

```
Mathematica Design Tool (seconds)  →  3D EM Code (hours)  →  Hardware (weeks)
```

## Scientific Discipline

Computational accelerator physics — parametric design and verification of bifilar helical undulator entrance terminations for free-electron laser beam-quality preservation.

## Based On

- J. Fajans, *"End effects of a bifilar magnetic wiggler,"* Journal of Applied Physics 55(1):43–50, 1984
- DOI: [10.1063/1.332846](https://doi.org/10.1063/1.332846)
- MIT record: [hdl.handle.net/1721.1/94767](http://hdl.handle.net/1721.1/94767)

## License

[MIT](LICENSE)
