# Claim Ledger

## Source Status

- The local PDF is scan-only and does not contain extractable text.
- OCR quality is good enough for the abstract, section headings, and most figure captions.
- Several equations are partially garbled by OCR, especially symbols involving `lambda`, `phi`, derivatives of Bessel functions, and vector-component labels.
- The safest path is to treat this ledger as implementation guidance and to manually transcribe the important equations before coding them into Mathematica.

## Problem Statement

The paper studies how the entrance and termination geometry of a finite bifilar helical wiggler changes the magnetic field seen by electrons in a free-electron laser. The main engineering objective is to obtain an adiabatic entrance field that preserves beam quality.

## Variable Ledger

- `lambda`: wiggler period.
- `k_x = 2 Pi / lambda`: nominal wiggler spatial frequency.
- `b`: helix radius.
- `i`: current in each helical winding.
- `M`: half-length parameter measured in periods for the finite wiggler construction.
- `N`: spacing parameter used to create a periodic array of finite wigglers for the Fourier-Bessel derivation.
- `R`: desired ratio of entrance field magnitude to central wiggler field magnitude in the flare analysis.
- `Z_Ln`: external load on termination branch `n` in the staggered-current design.

## Claims And Reproduction Targets

### 1. Infinite-wiggler formulas fail near the ends

- Where: introduction and Section 3.
- Paper claim: the standard infinite-wiggler field expression cannot predict the large spikes that appear at the ends of finite wigglers.
- Wolfram target: compare the infinite closed-form field against the finite-length field on-axis near the entrance.
- Expected output: a plot showing strong discrepancy near `z = 0` and agreement only away from the ends.

### 2. Finite-length field can be written as a Fourier-Bessel scalar-potential expansion

- Where: Section 2, equations (2) through (18).
- Paper claim: by treating the helical windings as a current sheet on `r = b` and applying cylindrical boundary conditions, the finite field can be represented by a scalar potential expanded in Fourier modes and modified Bessel functions.
- Wolfram target: encode the scalar potential coefficients as functions of `m`, `n`, `b`, `lambda`, `M`, and `N`, then reconstruct `B = -Grad[Phi]` or the equivalent field relation used in the paper.
- Audit requirement: compare numerical values against a Biot-Savart calculation for the same geometry.
- Risk: the coefficient formulas are not safe to transcribe directly from OCR and need a manual equation pass.

### 3. The end spike has two distinct physical sources

- Where: Section 3.
- Paper claim: the entrance spike comes from both the loop termination and the loss of helical symmetry at the end of the wiggler.
- Wolfram target: represent both contributions separately and show their combined on-axis behavior.
- Key qualitative result: with loop termination, one component partially cancels at large `z`; with simple lead extension, the bias decays too slowly and the spike is worse.

### 4. Spike severity grows rapidly with `b/lambda`

- Where: Section 3 and Figure 8.
- Paper claim: for `b/lambda = 0.5`, the end spike is only about 30% larger than the central wiggler amplitude; for `b/lambda = 1`, it is about 5 times larger.
- Wolfram target: reproduce the normalized spike-amplitude curve versus `b/lambda`.
- Audit requirement: include the two caption values above as explicit regression checks.

### 5. Flared ends can reduce the entrance field, but only in a limited regime

- Where: Section 4 and Figure 9.
- Paper claim: because the central wiggler magnitude scales approximately like `Exp[-k_x b]`, a flare that changes radius from `b_central` to `b_entrance` produces an amplitude ratio `R` when `b_entrance ~= b_central - Log[R]/k_x`.
- Wolfram target: implement a helper like `FlaredRadiusForReduction[bCentral_, r_, lambda_]` and validate it against Figure 9.
- Verified now: the figure-caption numbers for Figure 9a and Figure 9b match this relation.
- Important limitation: even if the geometric criterion is met, the field still shows a significant perturbation at the start of the flare.
- Stronger limitation: if `b_entrance/lambda > 1`, the end spike masks the intended weak entrance field.

### 6. Staggered current termination gives a better adiabatic entrance

- Where: Section 5 and Figure 11.
- Paper claim: inserting loop terminators every half period and controlling their branch currents with external loads lets the entrance field follow a desired profile more smoothly than a flare.
- Wolfram target: model the field as a sum of half-period segments with stepped current amplitudes.
- Explicit paper condition: the method works so long as `b/lambda < 1`.
- Caption-level evidence: in Figure 11b (`lambda = 3.3 cm`, `b = 1.65 cm`), the ripple is reported to be about 3% of the final wiggler magnitude.

### 7. Design recommendation hierarchy

- Where: abstract and conclusions.
- Paper claim: flaring is useful only for a limited parameter range; gradually terminating the current works over a larger range of parameters.
- Wolfram target: build a regime map over `b/lambda` and target reduction factor `R` showing where each entrance strategy remains practical.

## Figures To Reproduce

- Figure 4a and 4b: on-axis end fields for two `b/lambda` values.
- Figure 5a and 5b: Fourier-coefficient distributions showing finite-length spectral spreading.
- Figure 7: comparison of loop termination versus lead termination.
- Figure 8: normalized end spike versus `b/lambda`.
- Figure 9a and 9b: actual versus desired field for flared wigglers.
- Figure 11a and 11b: actual versus desired field for staggered termination wigglers.

## Issues And Transcription Risks

- No definite author typo was confirmed from the available text.
- OCR likely confuses `lambda` with `?`, `phi` with `$`, and component labels such as `B_x` and `B_y`.
- Equation (24) appears to involve a modified Struve function and is a high-risk transcription point.
- The exact coefficient formulas in Section 2 should be copied manually from the PDF images before any serious Mathematica implementation.

## Suggested Wolfram Architecture

- `InfiniteWigglerField[params_Association, z_]`
- `FiniteLengthCurrentCoefficients[params_Association]`
- `FiniteLengthOnAxisField[params_Association, z_]`
- `LoopTerminationField[params_Association, z_]`
- `LeadTerminationField[params_Association, z_]`
- `FlaredRadiusForReduction[bCentral_, r_, lambda_]`
- `StaggeredTerminationProfile[params_Association]`
- `RunValidationSuite[]`

## First Validation Suite

- Check that the Figure 9 flare-radius numbers match the paper captions.
- Reproduce the two Figure 4 overshoot ratios at `b/lambda = 0.5` and `1.0`.
- Confirm that the lead-termination field decays more slowly than the loop-termination field.
- Confirm that the staggered-current design obeys the `b/lambda < 1` operating condition.
- Export a short report listing which equations were manually transcribed and which still depend on OCR.
