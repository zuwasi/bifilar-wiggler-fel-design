# Bifilar Wiggler Entrance Design Tool

Interactive parametric design tool for free-electron laser (FEL) bifilar helical wiggler entrance terminations.

## What This Does

An FEL engineer inputs wiggler geometry (period, radius, current) and the tool:

1. **Calculates** the central field, undulator K parameter, and entrance spike magnitude
2. **Designs** flared or staggered-current entrance terminations
3. **Compares** all three strategies (loop, flare, staggered) side by side
4. **Maps** the feasibility regime across b/λ
5. **Exports** design reports as JSON and field profiles as CSV for downstream particle-tracking codes (elegant, GPT, Genesis)

## Based On

J. Fajans, "End effects of a bifilar magnetic wiggler," *Journal of Applied Physics* 55(1):43–50 (1984), DOI: `10.1063/1.332846`.

## Project Layout

```
wiggler_design_tool/
├── WigglerDesignTool.nb          ← Interactive Mathematica notebook (main entry point)
├── run_design_sweep.wls          ← Batch-mode parameter sweep script
├── src/
│   └── WigglerDesignEngine.wl    ← Core computation package
├── exports/                      ← Generated CSV/JSON outputs
└── README.md
```

## Quick Start

### Interactive (recommended)

1. Open `WigglerDesignTool.nb` in Mathematica
2. Evaluate the Setup cell to load the package
3. Use the Manipulate sliders to explore designs interactively

### Batch Mode

```powershell
Set-Location 'C:\Amp_demos\partical_lab\wiggler_design_tool'
wolframscript -file run_design_sweep.wls
```

Outputs are written to `exports/`.

## Key Design Rules

| b/λ Range | Recommendation | Notes |
|-----------|---------------|-------|
| < 0.35 | Flare or staggered — both viable | Spike is moderate (~1.3× B∞) |
| 0.35 – 0.75 | Staggered preferred; flare marginal | Spike grows rapidly |
| 0.75 – 1.0 | Staggered only — flare infeasible | b_entrance/λ > 1 for flare |
| > 1.0 | Redesign geometry | Neither method fully effective |

## Workflow

```
Mathematica (fast design sweep)  →  3D EM code (validation)  →  Hardware
        minutes                        hours/days                weeks
```

## Physical Units

- **Input**: cm for lengths, Amperes for current
- **Output**: Tesla (and Gauss) for fields, cm for lengths, dimensionless for K parameter and normalised profiles
- **Internal**: SI throughout (metres, Tesla, Amperes)
