# Transcribed Equations

## Scope

These are the equations recovered cleanly enough from the scanned paper to encode now. They are manual transcriptions from the OCR plus context recovery, not blind OCR dumps.

## Safe Equations

1. Field from scalar potential:

   `B = -Grad[Phi]`

2. Boundary condition for the normal component at `r = b`:

   `rHat . Del[Phi_> - Phi_<] /. r -> b == 0`

3. Boundary condition for the tangential jump at `r = b`:

   `-rHat x Del[Phi_> - Phi_<] /. r -> b == mu0 K`

4. Periodic Fourier-Bessel basis for the scalar potential:

   `Phi = Sum[(A sin(m phi) sin(n k z) + B sin(m phi) cos(n k z) + C cos(m phi) sin(n k z) + D cos(m phi) cos(n k z)) R_m(n k r), {n, m}]`

5. Exterior/interior radial functions:

   `R_m^>(u r) = K_m(u r)`

   `R_m^<(u r) = I_m(u r)`

6. Coefficient matching implied by the normal boundary condition:

   `A_> = (I_m'(n k b) / K_m'(n k b)) A_<`

   with analogous relations for `B`, `C`, and `D`.

7. Total current decomposition:

   `K = K_t + K_w`

8. Exact Eq. (24)-style semi-infinite `B_y(z = 0)` spike derived from direct Biot-Savart integration:

   `B_y(0) = (mu0 i k_x / 4) [x I_0(x) - I_1(x) + L_1(x) - x L_0(x)]`

   with `x = k_x b`.

   A direct integral form used for verification is:

   `B_y(0) = (mu0 i b k_x^2 / (2 Pi)) Integrate[(Sin[u] - u Cos[u]) / (x^2 + u^2)^(3/2), {u, 0, Infinity}]`

9. Infinite-wiggler on-axis amplitude approximation from the paper's Eq. (26):

   `|B_inf| ~= mu0 i b k_x^2 K_1(k_x b)`

10. Flare design rule from Eq. (27):

   `b_entrance ~= b_central - Log[R] / k_x`

   with `k_x = 2 Pi / lambda`.

## Equations Still At Risk

- The explicit Section 2 coefficient formulas for the finite-length current sheet, especially the `K_t`, `K_w`, `E_nm`, and `F_nm` style terms near equations (13) through (18), are still too noisy in OCR to trust directly.
- Equation (24), the exact `B_y` spike expression involving a modified Struve function, is partially readable but not yet clean enough to encode without a manual image transcription pass.

## What Is Encoded

The package currently encodes the safe equations above, includes the derived exact Eq. (24)-style spike formula, and uses a direct Biot-Savart wire model to start reproducing the figure families that depend on end geometry.
