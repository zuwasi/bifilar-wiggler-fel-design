# Plain-English Proof Companion

## Goal

The paper's central engineering problem is to create an adiabatic entrance to a bifilar helical wiggler. The entrance field matters because it changes electron orbits and therefore the gain behavior of the free-electron laser.

## Why The Infinite Formula Is Not Enough

The familiar infinite-wiggler expression assumes the helix extends forever and preserves helical symmetry. A real device ends. Once the helix ends, two things happen:

1. some of the field contribution that would have been cancelled by the missing upstream turns is no longer cancelled
2. the current must be completed somehow, and the termination geometry itself generates extra field

That is why the paper spends so much effort on the end structure rather than only on the body of the wiggler.

## The Safe Derivation Chain

The portion of Section 2 that is safe to encode right now is the basis construction:

1. write the field as `B = -Grad[Phi]`
2. solve Laplace's equation for `Phi` inside and outside the current sheet in cylindrical coordinates
3. use a Fourier expansion in azimuth and axial phase because the geometry is periodic
4. use modified Bessel functions for the radial part
5. match normal and tangential boundary conditions at `r = b`

This gives the Fourier-Bessel representation used by the rest of the paper.

## Why Flaring Works Only Sometimes

The paper's most recoverable design rule is the amplitude estimate for the body field:

`|B_inf| ~= mu0 i b k_x^2 K_1(k_x b)`

For the parameter range of interest, this behaves approximately like `Exp[-k_x b]`. If the radius increases near the entrance, the entrance field gets weaker. Solving the exponential scaling for a desired reduction factor `R` gives:

`b_entrance ~= b_central - Log[R] / k_x`

That is exactly the rule used for the Figure 9 caption values, and it checks numerically.

The limitation follows immediately. If the entrance radius must become too large in order to suppress the field, then `b/lambda` becomes large and the end spike becomes dominant. In that regime the flare no longer produces the clean adiabatic ramp one wanted.

## Why Staggered Current Termination Is Better

The staggered-current design changes the entrance field by directly controlling current rather than by forcing a large geometric flare. That means the method avoids the same large-radius penalty. The paper therefore argues that current tapering works over a broader parameter range.

## What The Package Proves Now

- the flare formula reproduces the captioned Figure 9 radii
- the infinite-field scale decreases with larger radius
- the semi-infinite `B_y(z=0)` spike can be evaluated exactly in a Bessel/Struve closed form and matches direct Biot-Savart integration numerically
- the end-geometry model produces visibly different loop and lead termination behavior
- the modeled finite field shows the expected spectral spreading around the infinite-wiggler harmonic in a Figure 5-style decomposition
- a stepped current ramp produces a smoother entrance profile than a flare for the larger-radius case

## What Still Needs A Manual Pass

- the exact finite-length Fourier-Bessel coefficient formulas in Section 2
- the exact printed paper notation around the spike expression involving the modified Struve function, even though an equivalent exact formula is now encoded and verified
- full reproduction of the published Figure 5 coefficient notation from the paper rather than only the current figure-style harmonic decomposition

This project is therefore a verified first executable layer, not the final definitive transcription of every printed equation.
