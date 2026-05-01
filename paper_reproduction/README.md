# End effects of a bifilar magnetic wiggler

Executable Wolfram project for J. Fajans, "End effects of a bifilar magnetic wiggler," *Journal of Applied Physics* 55(1):43-50 (1984), DOI `10.1063/1.332846`.

## Scope

This project now includes a reusable Wolfram Language package, a notebook, a build script, and an audit script. The implementation combines two layers:

- manually transcribed safe equations from the paper, especially the infinite-wiggler scaling and flare relation
- a direct Biot-Savart polyline model of the bifilar helical wires to start reproducing the paper's end-field figures without waiting for a perfect OCR recovery of every Fourier-Bessel coefficient in Section 2

The current state is a partial reproduction rather than a complete one. It reproduces the design logic and several figure families, while clearly marking the remaining derivation terms that still require manual transcription.

## Project Layout

- [src/BifilarWigglerModel.wl](src/BifilarWigglerModel.wl) - reusable Wolfram package and validation suite.
- [PaperNotebook.nb](PaperNotebook.nb) - plain-text Wolfram notebook companion.
- [build_project.wls](build_project.wls) - end-to-end build that exports figures, CSVs, and validation reports.
- [proof_audit.wls](proof_audit.wls) - paper-specific audit and validation entry point.
- [docs/claim_ledger.md](docs/claim_ledger.md) - structured ledger of claims, figures, variables, and Wolfram targets.
- [docs/transcribed_equations.md](docs/transcribed_equations.md) - manually transcribed equations safe enough to encode now.
- [docs/plain_english_proof.md](docs/plain_english_proof.md) - derivation and modeling notes in prose.
- [docs/83ja020_ocr.txt](docs/83ja020_ocr.txt) - OCR transcript extracted from the scanned PDF.
- [data_manifest.json](data_manifest.json) - machine-readable metadata for the project.

## Sources

- Local PDF: `C:\Amp_demos\partical_lab\83ja020_full.pdf`
- MIT record: `http://hdl.handle.net/1721.1/94767`
- DOI landing page: `https://doi.org/10.1063/1.332846`
- OCR transcript used for this analysis: [docs/83ja020_ocr.txt](docs/83ja020_ocr.txt)

## Manual Equation Recovery

The most reliable equations recovered so far are documented in [docs/transcribed_equations.md](docs/transcribed_equations.md). These include:

- the scalar-potential field relation `B = -Grad[Phi]`
- the boundary conditions at `r = b`
- the periodic Fourier-Bessel basis construction
- the coefficient ratio implied by continuity of the normal component
- the exact Eq. (24)-style semi-infinite `B_y(z=0)` spike in closed Bessel/Struve form
- the infinite-wiggler amplitude approximation `|B_inf| ~= mu0 i b k_x^2 K_1(k_x b)`
- the flare relation `b_entrance ~= b_central - Log[R]/k_x`

The Section 2 coefficient formulas that remain too noisy to trust directly from OCR are still flagged as transcription work rather than executable truth.

## What Was Verified

The Figure 9 flare relation was verified directly with WolframScript.

- `lambda = 3.3 cm`, `R = 1/100`, `b_central = 0.55 cm` gives `b_entrance = 2.9686874763 cm`, matching the Figure 9a caption value `2.97 cm`.
- `lambda = 3.3 cm`, `R = 1/100`, `b_central = 1.65 cm` gives `b_entrance = 4.0686874763 cm`, matching the Figure 9b caption value `4.06 cm`.

The build also exports first-pass figure reconstructions based on the Biot-Savart model for:

- Figure 5a style harmonic spreading of the finite wiggler field
- loop-termination end fields
- lead-termination comparison
- flared entrance profiles
- a simplified staggered-current entrance profile
- an Eq. (24)-style exact semi-infinite spike ratio scan versus `b/lambda`

## Main Takeaways

- The infinite bifilar helical wiggler formula is not enough near the ends; finite-length termination effects create large entrance spikes.
- End spikes grow rapidly with `b/lambda`.
- Flaring the winding radius can create an adiabatic entrance only in a limited regime and still leaves non-trivial perturbations.
- Gradually reducing current with staggered loop terminations appears to be the stronger design, provided `b/lambda < 1`.

## How To Run

Run the build:

```powershell
Set-Location 'c:\Users\danie\paper_analysis\83ja020_end_effects_of_a_bifilar_magnetic_wiggler'
wolframscript -file .\build_project.wls
```

Run the audit only:

```powershell
Set-Location 'c:\Users\danie\paper_analysis\83ja020_end_effects_of_a_bifilar_magnetic_wiggler'
wolframscript -file .\proof_audit.wls
```

Build outputs are written to `exports/`.

## Current Limitations

- The finite-length Fourier-Bessel coefficient formulas from Section 2 are only partially transcribed.
- The current staggered-termination reproduction uses a simplified current-ramp model rather than a full circuit solve.
- Figure 5 is currently a figure-style spectral decomposition of the modeled field rather than a literal transcription of every printed `e_nm` and `f_nm` coefficient formula from Section 2.
- The figures are evidence-bearing first reproductions, not yet a complete line-by-line duplication of every published plot.
