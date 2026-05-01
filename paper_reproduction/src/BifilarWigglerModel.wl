BeginPackage["BifilarWigglerModel`"]

CreatePaperParameters::usage = "CreatePaperParameters[lambdaCm, radiusCm] returns a parameter association in SI units suitable for the paper figures. Options include \"Periods\", \"Current\", \"PointsPerPeriod\", \"ObservationSamples\", and \"ObservationRangeMultiplier\"."
WaveNumber::usage = "WaveNumber[lambda] gives 2 Pi/lambda."
InfiniteWigglerOnAxisAmplitude::usage = "InfiniteWigglerOnAxisAmplitude[params] implements the paper's Eq. (26) approximation |B_inf| ~= mu0 i b k_x^2 K_1(k_x b)."
FlaredRadiusForReduction::usage = "FlaredRadiusForReduction[bCentral, reductionFactor, lambda] implements the paper's flare rule from Eq. (27)."
FlareReductionFactor::usage = "FlareReductionFactor[bCentral, bEntrance, lambda] returns the implied field-amplitude ratio from the flare relation."
SemiInfiniteUnterminatedByAtZeroFactor::usage = "SemiInfiniteUnterminatedByAtZeroFactor[x] returns the closed-form dimensionless factor for the Eq. (24)-style unterminated semi-infinite bifilar-helix By spike at z = 0, where x = k_x b."
SemiInfiniteUnterminatedByAtZeroExact::usage = "SemiInfiniteUnterminatedByAtZeroExact[params] returns the exact semi-infinite unterminated By spike at z = 0 derived from direct Biot-Savart integration and simplified to Bessel/Struve functions."
SemiInfiniteUnterminatedByAtZeroLargeXApprox::usage = "SemiInfiniteUnterminatedByAtZeroLargeXApprox[params] returns the large-k_x b asymptotic approximation to the Eq. (24)-style spike."
SemiInfiniteUnterminatedByNormalizedRatio::usage = "SemiInfiniteUnterminatedByNormalizedRatio[params] returns Abs[By(z=0)]/|B_inf| using the exact Eq. (24)-style spike and Eq. (26)."
Equation24SpikeScan::usage = "Equation24SpikeScan[lambdaCm, minRatio, maxRatio, samples] evaluates the exact Eq. (24)-style spike ratio over a range of b/lambda values."
RecoveredTerminationCtCoefficient::usage = "RecoveredTerminationCtCoefficient[params, m, n, supercellHalfPeriods, activeHalfPeriods] returns the recovered scalar C_t coefficient implied by Eq. (15), factoring out the unit-vector direction from the scanned paper notation."
RecoveredWindingGnmCoefficient::usage = "RecoveredWindingGnmCoefficient[params, m, n, supercellHalfPeriods, activeHalfPeriods] returns the recovered scalar G_nm coefficient implied by Eq. (17), factoring out the vector direction from the scanned paper notation."
RecoveredHnmCoefficient::usage = "RecoveredHnmCoefficient[params, m, n, supercellHalfPeriods, activeHalfPeriods] returns the recovered h_nm coefficient used in the Eq. (18) helical-phase decomposition."
RecoveredEnmCoefficient::usage = "RecoveredEnmCoefficient[params, m, n, supercellHalfPeriods, activeHalfPeriods] returns the recovered e_nm branch from Eq. (18)."
RecoveredFnmCoefficient::usage = "RecoveredFnmCoefficient[params, m, n, supercellHalfPeriods, activeHalfPeriods] returns the recovered f_nm branch from Eq. (18). The branch assignment is chosen to match the paper's Figure 5 caption, where f_n1 contains the infinite-wiggler peak."
RecoveredFigure5M1Coefficients::usage = "RecoveredFigure5M1Coefficients[params, supercellHalfPeriods, activeHalfPeriods, harmonicCount] returns the recovered m=1 e_n1/f_n1 coefficient table inspired by the Section 2 formulas."
PaperSection2Equations::usage = "PaperSection2Equations[] returns the manually transcribed equations from Section 2 that are safe enough to encode at this stage."
LoopTerminationFieldProfile::usage = "LoopTerminationFieldProfile[params] computes an on-axis field profile for a long bifilar helical wiggler with a loop termination at the entrance using a direct Biot-Savart polyline model."
LeadTerminationFieldProfile::usage = "LeadTerminationFieldProfile[params] computes an on-axis field profile for a bifilar helical wiggler with straight leads instead of the loop entrance termination."
FlaredFieldProfile::usage = "FlaredFieldProfile[params, reductionFactor] computes a first-pass flared entrance profile and the desired linear target profile."
StaggeredTerminationFieldProfile::usage = "StaggeredTerminationFieldProfile[params] computes a simplified stepped-current entrance profile inspired by the paper's staggered termination concept."
Figure5StyleSpectrum::usage = "Figure5StyleSpectrum[params, systemHalfPeriods, harmonicCount, sampleCount] computes a Figure 5-style harmonic decomposition of the on-axis complex transverse field over one periodic supercell."
FigureDatasets::usage = "FigureDatasets[] returns the data associations used by the build script for the first reproduced figures."
RunValidationSuite::usage = "RunValidationSuite[] runs paper-specific checks and returns an association of results."

Begin["`Private`"]

$Mu0 = 4 Pi*10^-7;

Options[CreatePaperParameters] = {
  "Periods" -> 16,
  "Current" -> 1.,
  "PointsPerPeriod" -> 18,
  "ObservationSamples" -> 120,
  "ObservationRangeMultiplier" -> 4.5
};

CreatePaperParameters[lambdaCm_?NumericQ, radiusCm_?NumericQ, opts : OptionsPattern[]] :=
  Module[
    {
      lambda = N[lambdaCm]/100.,
      radius = N[radiusCm]/100.,
      periods = OptionValue["Periods"],
      current = N[OptionValue["Current"]],
      pointsPerPeriod = OptionValue["PointsPerPeriod"],
      observationSamples = OptionValue["ObservationSamples"],
      rangeMultiplier = N[OptionValue["ObservationRangeMultiplier"]]
    },
    <|
      "Lambda" -> lambda,
      "LambdaCm" -> N[lambdaCm],
      "Radius" -> radius,
      "RadiusCm" -> N[radiusCm],
      "Current" -> current,
      "Periods" -> periods,
      "TotalLength" -> periods lambda,
      "PointsPerPeriod" -> pointsPerPeriod,
      "ObservationSamples" -> observationSamples,
      "ObservationRange" -> {-0.4 lambda, rangeMultiplier lambda}
    |>
  ];

WaveNumber[lambda_?NumericQ] := 2 Pi/lambda;

InfiniteWigglerOnAxisAmplitude[params_Association] :=
  Module[{kx = WaveNumber[params["Lambda"]]},
    $Mu0 params["Current"] params["Radius"] kx^2 BesselK[1, kx params["Radius"]]
  ];

FlaredRadiusForReduction[bCentral_?NumericQ, reductionFactor_?NumericQ, lambda_?NumericQ] :=
  bCentral - Log[reductionFactor]/WaveNumber[lambda];

FlareReductionFactor[bCentral_?NumericQ, bEntrance_?NumericQ, lambda_?NumericQ] :=
  Exp[-WaveNumber[lambda] (bEntrance - bCentral)];

SemiInfiniteUnterminatedByAtZeroFactor[x_?NumericQ] :=
  (x BesselI[0, x] - BesselI[1, x] + StruveL[1, x] - x StruveL[0, x])/4.;

SemiInfiniteUnterminatedByAtZeroExact[params_Association] :=
  Module[{kx = WaveNumber[params["Lambda"]], x},
    x = kx params["Radius"];
    $Mu0 params["Current"] kx SemiInfiniteUnterminatedByAtZeroFactor[x]
  ];

SemiInfiniteUnterminatedByAtZeroLargeXApprox[params_Association] :=
  Module[{kx = WaveNumber[params["Lambda"]], b = params["Radius"]},
    $Mu0 params["Current"]/(Pi kx b^2)
  ];

SemiInfiniteUnterminatedByNormalizedRatio[params_Association] :=
  Abs[SemiInfiniteUnterminatedByAtZeroExact[params]]/InfiniteWigglerOnAxisAmplitude[params];

Equation24SpikeScan[lambdaCm_:3.3, minRatio_:0.25, maxRatio_:1.75, samples_:40] /; NumericQ[lambdaCm] && NumericQ[minRatio] && NumericQ[maxRatio] && IntegerQ[samples] && Positive[samples] :=
  Module[{ratios, rows, params},
    ratios = Subdivide[minRatio, maxRatio, samples];
    rows = Map[
      Function[ratio,
        params = CreatePaperParameters[lambdaCm, lambdaCm ratio];
        <|
          "bOverLambda" -> ratio,
          "x" -> WaveNumber[params["Lambda"]] params["Radius"],
          "ExactSpike" -> SemiInfiniteUnterminatedByAtZeroExact[params],
          "LargeXApprox" -> SemiInfiniteUnterminatedByAtZeroLargeXApprox[params],
          "InfiniteAmplitude" -> InfiniteWigglerOnAxisAmplitude[params],
          "NormalizedRatio" -> SemiInfiniteUnterminatedByNormalizedRatio[params],
          "LargeXApproxRatio" -> Abs[SemiInfiniteUnterminatedByAtZeroLargeXApprox[params]]/InfiniteWigglerOnAxisAmplitude[params]
        |>
      ],
      ratios
    ];
    <|"LambdaCm" -> lambdaCm, "Rows" -> rows|>
  ];

RecoveredWindowOverDifference[m_Integer?Positive, n_Integer?Positive, supercellHalfPeriods_Integer?Positive, activeHalfPeriods_Integer?Positive] :=
  Module[{nu = N[n/(2. supercellHalfPeriods)], numer, denom},
    numer = Sin[n Pi activeHalfPeriods/supercellHalfPeriods];
    denom = m^2 - nu^2;
    If[Abs[denom] < 10^-12, -Pi activeHalfPeriods/m, numer/denom]
  ];

ModifiedBesselKPrime[nu_Integer?NonNegative, x_?NumericQ] := -(BesselK[nu - 1, x] + BesselK[nu + 1, x])/2.;

RecoveredTerminationCtCoefficient[params_Association, m_Integer?Positive, n_Integer?Positive, supercellHalfPeriods_:16, activeHalfPeriods_:8] /; IntegerQ[supercellHalfPeriods] && Positive[supercellHalfPeriods] && IntegerQ[activeHalfPeriods] && Positive[activeHalfPeriods] :=
  Module[{L = supercellHalfPeriods params["Lambda"]},
    (4 I params["Current"]/(m Pi L)) Sin[n Pi activeHalfPeriods/supercellHalfPeriods] Sin[m Pi/2]
  ];

RecoveredWindingGnmCoefficient[params_Association, m_Integer?Positive, n_Integer?Positive, supercellHalfPeriods_:16, activeHalfPeriods_:8] /; IntegerQ[supercellHalfPeriods] && Positive[supercellHalfPeriods] && IntegerQ[activeHalfPeriods] && Positive[activeHalfPeriods] :=
  Module[{L = supercellHalfPeriods params["Lambda"]},
    (4 I params["Current"]/(Pi L)) Sin[m Pi/2] RecoveredWindowOverDifference[m, n, supercellHalfPeriods, activeHalfPeriods]
  ];

RecoveredHnmCoefficient[params_Association, m_Integer?Positive, n_Integer?Positive, supercellHalfPeriods_:16, activeHalfPeriods_:8] /; IntegerQ[supercellHalfPeriods] && Positive[supercellHalfPeriods] && IntegerQ[activeHalfPeriods] && Positive[activeHalfPeriods] :=
  Module[{nu, arg, kmprime},
    nu = n/(2. supercellHalfPeriods);
    arg = nu WaveNumber[params["Lambda"]] params["Radius"];
    kmprime = ModifiedBesselKPrime[m, arg];
    (* K_m' appears in the denominator from the Wronskian-based boundary matching
       (Eqs. 3-4 + 8), not the numerator.  The sign convention -b K_m' > 0
       follows from K_m' < 0 for real positive argument. *)
    (2 I $Mu0 params["Current"] nu Sin[m Pi/2]) /
    (Pi supercellHalfPeriods (-params["Radius"] kmprime)) RecoveredWindowOverDifference[m, n, supercellHalfPeriods, activeHalfPeriods]
  ];

(* Partial-fraction decomposition of h_nm which already contains 1/(m^2-nu^2).
   Multiplying by (m+nu) cancels that factor, leaving 1/(m-nu) — the resonant branch.
   Multiplying by (m-nu) cancels the other factor, leaving 1/(m+nu) — the smooth branch.
   At the resonance nu=m, h_nm is already regularised by RecoveredWindowOverDifference,
   so f_nm = 2m h_nm (finite peak) and e_nm = 0. *)

RecoveredEnmCoefficient[params_Association, m_Integer?Positive, n_Integer?Positive, supercellHalfPeriods_:16, activeHalfPeriods_:8] /; IntegerQ[supercellHalfPeriods] && Positive[supercellHalfPeriods] && IntegerQ[activeHalfPeriods] && Positive[activeHalfPeriods] :=
  Module[{nu = n/(2. supercellHalfPeriods)},
    -RecoveredHnmCoefficient[params, m, n, supercellHalfPeriods, activeHalfPeriods] (m - nu)
  ];

RecoveredFnmCoefficient[params_Association, m_Integer?Positive, n_Integer?Positive, supercellHalfPeriods_:16, activeHalfPeriods_:8] /; IntegerQ[supercellHalfPeriods] && Positive[supercellHalfPeriods] && IntegerQ[activeHalfPeriods] && Positive[activeHalfPeriods] :=
  Module[{nu = n/(2. supercellHalfPeriods)},
    RecoveredHnmCoefficient[params, m, n, supercellHalfPeriods, activeHalfPeriods] (m + nu)
  ];

RecoveredFigure5M1Coefficients[params_Association, supercellHalfPeriods_:16, activeHalfPeriods_:8, harmonicCount_:48] /; IntegerQ[supercellHalfPeriods] && Positive[supercellHalfPeriods] && IntegerQ[activeHalfPeriods] && Positive[activeHalfPeriods] && IntegerQ[harmonicCount] && Positive[harmonicCount] :=
  Module[{rows, peakFnmHarmonic},
    rows = Table[
      <|
        "n" -> n,
        "kOverKx" -> N[n/(2. supercellHalfPeriods)],
        "CtMagnitude" -> Abs[RecoveredTerminationCtCoefficient[params, 1, n, supercellHalfPeriods, activeHalfPeriods]],
        "GMagnitude" -> Abs[RecoveredWindingGnmCoefficient[params, 1, n, supercellHalfPeriods, activeHalfPeriods]],
        "EnmMagnitude" -> Abs[RecoveredEnmCoefficient[params, 1, n, supercellHalfPeriods, activeHalfPeriods]],
        "FnmMagnitude" -> Abs[RecoveredFnmCoefficient[params, 1, n, supercellHalfPeriods, activeHalfPeriods]]
      |>,
      {n, 1, harmonicCount}
    ];
    peakFnmHarmonic = First[Ordering[Replace[Lookup[rows, "FnmMagnitude"], _Indeterminate -> -Infinity, {1}], -1]];
    <|
      "Rows" -> rows,
      "PeakFnmHarmonic" -> peakFnmHarmonic,
      "ExpectedInfiniteWigglerHarmonic" -> 2 supercellHalfPeriods,
      "SupercellHalfPeriods" -> supercellHalfPeriods,
      "ActiveHalfPeriods" -> activeHalfPeriods,
      "HarmonicCount" -> harmonicCount
    |>
  ];

PaperSection2Equations[] := {
  <|"Equation" -> "(13)", "Expression" -> "K_t = i phihat delta(r-b) [u(phi+pi/2)-u(phi-pi/2)-1/2] Sum_h [delta(z-(l+2Lh)) - delta(z-(-l+2Lh))]", "Status" -> "recovered from scan"|>,
  <|"Equation" -> "(14)", "Expression" -> "K_w = i k_lambda (phihat + zhat/(k_lambda b)) delta(r-b) Sum_h [u(z-(-l+2Lh)) - u(z-(l+2Lh))] Sum_j [delta(phi-k_lambda z+pi/2+2 pi j) - delta(phi-k_lambda z-pi/2+2 pi j)]", "Status" -> "recovered from scan"|>,
  <|"Equation" -> "(2)", "Expression" -> "B = -Grad[Phi]", "Status" -> "manual transcription"|>,
  <|"Equation" -> "(3)", "Expression" -> "rHat . Del[Phi_> - Phi_<] /. r -> b == 0", "Status" -> "manual transcription"|>,
  <|"Equation" -> "(4)", "Expression" -> "-rHat x Del[Phi_> - Phi_<] /. r -> b == mu0 K", "Status" -> "manual transcription"|>,
  <|"Equation" -> "(5)", "Expression" -> "Phi is expanded in sin/cos azimuthal modes times modified Bessel radial functions.", "Status" -> "manual transcription"|>,
  <|"Equation" -> "(6)", "Expression" -> "Phi = Sum[(A sin(m phi) sin(n k z) + B sin(m phi) cos(n k z) + C cos(m phi) sin(n k z) + D cos(m phi) cos(n k z)) R_m(n k r), {n, m}]", "Status" -> "manual transcription"|>,
  <|"Equation" -> "(8)", "Expression" -> "A_> = (I_m'(n k b)/K_m'(n k b)) A_<, with analogous relations for B, C, and D.", "Status" -> "manual transcription"|>,
  <|"Equation" -> "(12)", "Expression" -> "K = K_t + K_w", "Status" -> "manual transcription"|>,
  <|"Equation" -> "(15)", "Expression" -> "A_t = B_t = D_t = 0 and C_t,mn is proportional to sin(n pi M/N) sin(m pi/2).", "Status" -> "recovered from scan and encoded as scalar coefficient model"|>,
  <|"Equation" -> "(17)", "Expression" -> "A_w = D_w = 0, B_w = (n/2N) G_nm, C_w = -m G_nm, with G_nm proportional to sin(n pi M/N) sin(m pi/2)/(m^2-(n/2N)^2).", "Status" -> "recovered from scan and encoded as scalar coefficient model"|>,
  <|"Equation" -> "(18)", "Expression" -> "Partial-fraction decomposition of h_nm (which contains 1/(m^2-nu^2)): f_nm = h_nm (m+nu) and e_nm = -h_nm (m-nu). f_nm carries the 1/(m-nu) resonance and the infinite-wiggler peak per Figure 5 caption.", "Status" -> "recovered branch structure with caption-guided naming"|>,
  <|"Equation" -> "(24)", "Expression" -> "By(0) = (mu0 i k_x / 4) [x I_0(x) - I_1(x) + L_1(x) - x L_0(x)], with x = k_x b, derived from the semi-infinite Biot-Savart integral.", "Status" -> "derived and encoded"|>,
  <|"Equation" -> "(26)", "Expression" -> "|B_inf| ~= mu0 i b k_x^2 K_1(k_x b)", "Status" -> "encoded"|>,
  <|"Equation" -> "(27)", "Expression" -> "b_entrance ~= b_central - Log[R]/k_x", "Status" -> "encoded"|>
};

AppendEndpoint[values_List, endpoint_?NumericQ] :=
  If[values === {} || Abs[Last[values] - endpoint] > 10^-12, Append[values, endpoint], values];

PolylineSegments[points_List] := Transpose[{Most[points], Rest[points]}];

WireAssociation[points_List, currents_List] := <|"Segments" -> PolylineSegments[points], "Currents" -> currents|>;

LinePoints[start_List, finish_List, samples_Integer?Positive] :=
  Table[start + t (finish - start), {t, 0., 1., 1./samples}];

ArcPoints[radius_?NumericQ, z_?NumericQ, phiStart_?NumericQ, phiEnd_?NumericQ, samples_Integer?Positive] :=
  Table[{radius Cos[phi], radius Sin[phi], z}, {phi, phiStart, phiEnd, (phiEnd - phiStart)/samples}];

HelixPoints[lambda_?NumericQ, radiusFunction_, {zMin_?NumericQ, zMax_?NumericQ}, phase_?NumericQ, pointsPerPeriod_Integer?Positive] :=
  Module[{step = lambda/pointsPerPeriod, zValues, kx = WaveNumber[lambda]},
    zValues = AppendEndpoint[Range[zMin, zMax, step], zMax];
    Table[
      With[{radius = radiusFunction[z]}, {radius Cos[kx z + phase], radius Sin[kx z + phase], z}],
      {z, zValues}
    ]
  ];

SegmentField[segments_List, currents_List, point_List] :=
  Module[{starts, ends, dl, midpoints, delta, distances, crosses},
    starts = segments[[All, 1]];
    ends = segments[[All, 2]];
    dl = ends - starts;
    midpoints = (starts + ends)/2.;
    delta = ConstantArray[point, Length[midpoints]] - midpoints;
    distances = Norm /@ delta;
    crosses = MapThread[Cross, {dl, delta}];
    ($Mu0/(4 Pi)) Total[MapThread[#1 #2/#3^3 &, {currents, crosses, distances}]]
  ];

FieldFromWires[wires_List, point_List] := Total[SegmentField[#["Segments"], #["Currents"], point] & /@ wires];

ObservationGrid[params_Association] := Subdivide[params["ObservationRange"][[1]], params["ObservationRange"][[2]], params["ObservationSamples"] - 1];

NormalizedProfileRows[zValues_List, vectors_List, referenceAmplitude_?NumericQ] :=
  MapThread[
    Function[{z, vector},
      <|
        "z" -> z,
        "zCm" -> 100. z,
        "Bx" -> vector[[1]],
        "By" -> vector[[2]],
        "Bz" -> vector[[3]],
        "BxyNorm" -> Norm[vector[[;; 2]]],
        "BxNormalized" -> vector[[1]]/referenceAmplitude,
        "ByNormalized" -> vector[[2]]/referenceAmplitude,
        "BxyNormalized" -> Norm[vector[[;; 2]]]/referenceAmplitude
      |>
    ],
    {zValues, vectors}
  ];

ConstantRadiusFunction[radius_?NumericQ] := Function[{z}, radius];

LinearFlareRadiusFunction[bEntrance_?NumericQ, bFinal_?NumericQ, flareLength_?NumericQ] :=
  Function[{z}, If[z <= flareLength, bEntrance + (bFinal - bEntrance) z/flareLength, bFinal]];

StepCurrentWeight[z_?NumericQ, halfPeriod_?NumericQ, steps_Integer?Positive] :=
  Module[{index},
    index = Floor[z/halfPeriod];
    If[index < 0, 0., If[index >= steps, 1., (index + 1.)/steps]]
  ];

SemiInfiniteUnterminatedByAtZeroIntegral[params_Association] :=
  Module[{x = SetPrecision[WaveNumber[params["Lambda"]] params["Radius"], 30], kx = SetPrecision[WaveNumber[params["Lambda"]], 30], b = SetPrecision[params["Radius"], 30], u},
    ($Mu0 params["Current"] b kx^2)/(2 Pi)
      NIntegrate[
        (Sin[u] - u Cos[u])/(x^2 + u^2)^(3/2),
        {u, 0, Infinity},
        Method -> {"GlobalAdaptive", "MaxErrorIncreases" -> 200},
        WorkingPrecision -> 30,
        AccuracyGoal -> 12,
        PrecisionGoal -> 10
      ]
  ];

UniformWireSet[params_Association, termination_String] :=
  Module[
    {
      lambda = params["Lambda"],
      totalLength = params["TotalLength"],
      current = params["Current"],
      pointsPerPeriod = params["PointsPerPeriod"],
      radius = params["Radius"],
      radiusFunction,
      wire1Points,
      wire2Points,
      wire1,
      wire2,
      start1,
      start2,
      loop,
      lead1,
      lead2,
      leadLength
    },
    radiusFunction = ConstantRadiusFunction[radius];
    wire1Points = HelixPoints[lambda, radiusFunction, {0., totalLength}, Pi/2, pointsPerPeriod];
    wire2Points = HelixPoints[lambda, radiusFunction, {0., totalLength}, -Pi/2, pointsPerPeriod];
    wire1 = WireAssociation[wire1Points, ConstantArray[current, Length[wire1Points] - 1]];
    wire2 = WireAssociation[wire2Points, ConstantArray[-current, Length[wire2Points] - 1]];
    start1 = First[wire1Points];
    start2 = First[wire2Points];
    Switch[
      termination,
      "Loop",
        loop = WireAssociation[
          ArcPoints[radius, 0., -Pi/2, Pi/2, Max[12, Ceiling[pointsPerPeriod/2]]],
          ConstantArray[current, Max[12, Ceiling[pointsPerPeriod/2]]]
        ];
        {wire1, wire2, loop},
      "Lead",
        leadLength = 3 lambda;
        lead1 = WireAssociation[
          LinePoints[{start1[[1]], start1[[2]], -leadLength}, start1, Max[12, pointsPerPeriod]],
          ConstantArray[current, Max[12, pointsPerPeriod]]
        ];
        lead2 = WireAssociation[
          LinePoints[start2, {start2[[1]], start2[[2]], -leadLength}, Max[12, pointsPerPeriod]],
          ConstantArray[current, Max[12, pointsPerPeriod]]
        ];
        {wire1, wire2, lead1, lead2},
      _,
        {wire1, wire2}
    ]
  ];

FlaredWireSet[params_Association, reductionFactor_, flarePeriods_] /; NumericQ[reductionFactor] && IntegerQ[flarePeriods] && Positive[flarePeriods] :=
  Module[
    {
      lambda = params["Lambda"],
      totalLength = params["TotalLength"],
      current = params["Current"],
      pointsPerPeriod = params["PointsPerPeriod"],
      bFinal = params["Radius"],
      bEntrance,
      flareLength,
      radiusFunction,
      wire1Points,
      wire2Points,
      loop
    },
    bEntrance = FlaredRadiusForReduction[bFinal, reductionFactor, lambda];
    flareLength = flarePeriods lambda;
    radiusFunction = LinearFlareRadiusFunction[bEntrance, bFinal, flareLength];
    wire1Points = HelixPoints[lambda, radiusFunction, {0., totalLength}, Pi/2, pointsPerPeriod];
    wire2Points = HelixPoints[lambda, radiusFunction, {0., totalLength}, -Pi/2, pointsPerPeriod];
    loop = WireAssociation[
      ArcPoints[bEntrance, 0., -Pi/2, Pi/2, Max[12, Ceiling[pointsPerPeriod/2]]],
      ConstantArray[current, Max[12, Ceiling[pointsPerPeriod/2]]]
    ];
    <|
      "Wires" -> {
        WireAssociation[wire1Points, ConstantArray[current, Length[wire1Points] - 1]],
        WireAssociation[wire2Points, ConstantArray[-current, Length[wire2Points] - 1]],
        loop
      },
      "EntranceRadius" -> bEntrance,
      "FlareLength" -> flareLength,
      "ReductionFactor" -> reductionFactor
    |>
  ];

StaggeredWireSet[params_Association, steps_] /; IntegerQ[steps] && Positive[steps] :=
  Module[
    {
      lambda = params["Lambda"],
      totalLength = params["TotalLength"],
      current = params["Current"],
      pointsPerPeriod = params["PointsPerPeriod"],
      radius = params["Radius"],
      radiusFunction,
      wire1Points,
      wire2Points,
      halfPeriod,
      wire1Segments,
      wire2Segments,
      zMid1,
      zMid2,
      weights1,
      weights2
    },
    radiusFunction = ConstantRadiusFunction[radius];
    wire1Points = HelixPoints[lambda, radiusFunction, {0., totalLength}, Pi/2, pointsPerPeriod];
    wire2Points = HelixPoints[lambda, radiusFunction, {0., totalLength}, -Pi/2, pointsPerPeriod];
    wire1Segments = PolylineSegments[wire1Points];
    wire2Segments = PolylineSegments[wire2Points];
    halfPeriod = lambda/2.;
    zMid1 = Mean /@ wire1Segments[[All, All, 3]];
    zMid2 = Mean /@ wire2Segments[[All, All, 3]];
    weights1 = StepCurrentWeight[#, halfPeriod, steps] & /@ zMid1;
    weights2 = StepCurrentWeight[#, halfPeriod, steps] & /@ zMid2;
    {
      <|"Segments" -> wire1Segments, "Currents" -> current*weights1|>,
      <|"Segments" -> wire2Segments, "Currents" -> -current*weights2|>
    }
  ];

ProfileFromWireSet[wires_List, params_Association] :=
  Module[{zValues, fields, referenceAmplitude},
    zValues = ObservationGrid[params];
    fields = FieldFromWires[wires, {0., 0., #}] & /@ zValues;
    referenceAmplitude = InfiniteWigglerOnAxisAmplitude[params];
    <|
      "ReferenceAmplitude" -> referenceAmplitude,
      "Rows" -> NormalizedProfileRows[zValues, fields, referenceAmplitude]
    |>
  ];

LoopTerminationFieldProfile[params_Association] := ProfileFromWireSet[UniformWireSet[params, "Loop"], params];

LeadTerminationFieldProfile[params_Association] := ProfileFromWireSet[UniformWireSet[params, "Lead"], params];

Figure5StyleSpectrum[params_Association, systemHalfPeriods_:16, harmonicCount_:48, sampleCount_:256] /; IntegerQ[systemHalfPeriods] && Positive[systemHalfPeriods] && IntegerQ[harmonicCount] && Positive[harmonicCount] && IntegerQ[sampleCount] && Positive[sampleCount] :=
  Module[
    {
      wires,
      periodLength,
      zValues,
      indices,
      complexField,
      coeffs,
      magnitudes,
      normalization,
      expectedHarmonic,
      peakHarmonic,
      rows
    },
    wires = UniformWireSet[params, "Loop"];
    periodLength = 2 systemHalfPeriods params["Lambda"];
    zValues = Most@Subdivide[0., periodLength, sampleCount];
    indices = Range[0, sampleCount - 1];
    complexField = Map[
      Function[z, With[{field = FieldFromWires[wires, {0., 0., z}]}, field[[1]] + I field[[2]]]],
      zValues
    ];
    coeffs = Table[
      Total[complexField Exp[-2 Pi I n indices/sampleCount]]/sampleCount,
      {n, 0, harmonicCount}
    ];
    magnitudes = Abs[coeffs];
    normalization = Max[1.*^-20, Max[Rest[magnitudes]]];
    expectedHarmonic = 2 systemHalfPeriods;
    peakHarmonic = First[Ordering[Rest[magnitudes], -1]];
    rows = Table[
      <|
        "n" -> n,
        "kOverKx" -> N[n/expectedHarmonic],
        "RealNormalized" -> Re[coeffs[[n + 1]]]/normalization,
        "ImagNormalized" -> Im[coeffs[[n + 1]]]/normalization,
        "MagnitudeNormalized" -> magnitudes[[n + 1]]/normalization
      |>,
      {n, 0, harmonicCount}
    ];
    <|
      "Rows" -> rows,
      "ExpectedPeakHarmonic" -> expectedHarmonic,
      "PeakHarmonic" -> peakHarmonic,
      "SystemHalfPeriods" -> systemHalfPeriods,
      "HarmonicCount" -> harmonicCount,
      "SampleCount" -> sampleCount
    |>
  ];

FlaredFieldProfile[params_Association, reductionFactor_:0.01, flarePeriods_:5] /; NumericQ[reductionFactor] && IntegerQ[flarePeriods] && Positive[flarePeriods] :=
  Module[{wireSetData, profile, rows, flareLength, desiredNormalized, entranceRadius, referenceAmplitude},
    wireSetData = FlaredWireSet[params, reductionFactor, flarePeriods];
    profile = ProfileFromWireSet[wireSetData["Wires"], params];
    rows = profile["Rows"];
    flareLength = wireSetData["FlareLength"];
    entranceRadius = wireSetData["EntranceRadius"];
    referenceAmplitude = profile["ReferenceAmplitude"];
    desiredNormalized = Map[
      Function[row,
        Append[
          row,
          "DesiredNormalized" -> If[row["z"] <= 0., reductionFactor, If[row["z"] >= flareLength, 1., reductionFactor + (1. - reductionFactor) row["z"]/flareLength]]
        ]
      ],
      rows
    ];
    <|
      "EntranceRadius" -> entranceRadius,
      "EntranceRadiusCm" -> 100. entranceRadius,
      "FlareLength" -> flareLength,
      "ReductionFactor" -> reductionFactor,
      "ReferenceAmplitude" -> referenceAmplitude,
      "Rows" -> desiredNormalized
    |>
  ];

StaggeredTerminationFieldProfile[params_Association, steps_:12] /; IntegerQ[steps] && Positive[steps] :=
  Module[{profile, rows, rampLength},
    profile = ProfileFromWireSet[StaggeredWireSet[params, steps], params];
    rampLength = steps params["Lambda"]/2.;
    rows = Map[
      Function[row,
        Append[
          row,
          "DesiredNormalized" -> If[row["z"] <= 0., 0., If[row["z"] >= rampLength, 1., row["z"]/rampLength]]
        ]
      ],
      profile["Rows"]
    ];
    <|
      "RampLength" -> rampLength,
      "RampLengthCm" -> 100. rampLength,
      "ReferenceAmplitude" -> profile["ReferenceAmplitude"],
      "Rows" -> rows
    |>
  ];

FigureDatasets[] :=
  Module[
    {
      figure5Params,
      recoveredFigure5Params,
      figure4aParams,
      figure4bParams,
      figure9aParams,
      figure9bParams,
      figure11aParams,
      figure11bParams,
      eq24Scan
    },
    figure5Params = CreatePaperParameters[3.3, 2.0, "Periods" -> 16, "ObservationRangeMultiplier" -> 8.];
    recoveredFigure5Params = CreatePaperParameters[3.3, 2.0, "Periods" -> 16];
    figure4aParams = CreatePaperParameters[3.3, 1.65];
    figure4bParams = CreatePaperParameters[3.3, 3.3];
    figure9aParams = CreatePaperParameters[3.3, 0.55, "Periods" -> 18, "ObservationRangeMultiplier" -> 6.];
    figure9bParams = CreatePaperParameters[3.3, 1.65, "Periods" -> 18, "ObservationRangeMultiplier" -> 6.];
    figure11aParams = CreatePaperParameters[3.3, 0.55, "Periods" -> 18, "ObservationRangeMultiplier" -> 6.];
    figure11bParams = CreatePaperParameters[3.3, 1.65, "Periods" -> 18, "ObservationRangeMultiplier" -> 6.];
    eq24Scan = Equation24SpikeScan[3.3, 0.25, 1.75, 36];
    <|
      "Figure5aSpectrum" -> <|"Parameters" -> figure5Params, "Data" -> Figure5StyleSpectrum[figure5Params, 16, 48, 256]|>,
      "RecoveredFigure5M1Coefficients" -> <|"Parameters" -> recoveredFigure5Params, "Data" -> RecoveredFigure5M1Coefficients[recoveredFigure5Params, 16, 8, 48]|>,
      "Figure4aLoop" -> <|"Parameters" -> figure4aParams, "Data" -> LoopTerminationFieldProfile[figure4aParams]|>,
      "Figure4bLoop" -> <|"Parameters" -> figure4bParams, "Data" -> LoopTerminationFieldProfile[figure4bParams]|>,
      "Figure7TerminationCompare" -> <|"Parameters" -> figure4aParams, "Loop" -> LoopTerminationFieldProfile[figure4aParams], "Lead" -> LeadTerminationFieldProfile[figure4aParams]|>,
      "Figure9aFlare" -> <|"Parameters" -> figure9aParams, "Data" -> FlaredFieldProfile[figure9aParams, 0.01, 5]|>,
      "Figure9bFlare" -> <|"Parameters" -> figure9bParams, "Data" -> FlaredFieldProfile[figure9bParams, 0.01, 5]|>,
      "Figure11aStaggered" -> <|"Parameters" -> figure11aParams, "Data" -> StaggeredTerminationFieldProfile[figure11aParams, 12]|>,
      "Figure11bStaggered" -> <|"Parameters" -> figure11bParams, "Data" -> StaggeredTerminationFieldProfile[figure11bParams, 12]|>,
      "Equation24SpikeScan" -> eq24Scan
    |>
  ];

ValidationRecord[name_String, passed_, detail_] := <|"Name" -> name, "Passed" -> TrueQ[passed], "Detail" -> detail|>;

RunValidationSuite[] :=
  Module[
    {
      figure9aRadius,
      figure9bRadius,
      eq24Params,
      eq24Exact,
      eq24Integral,
      figure5Spectrum,
      recoveredFigure5,
      paramsSmall,
      paramsLarge,
      leadRows,
      loopRows,
      records,
      summary
    },
    figure9aRadius = FlaredRadiusForReduction[0.55/100., 0.01, 3.3/100.];
    figure9bRadius = FlaredRadiusForReduction[1.65/100., 0.01, 3.3/100.];
    eq24Params = CreatePaperParameters[3.3, 1.65];
    eq24Exact = SemiInfiniteUnterminatedByAtZeroExact[eq24Params];
    eq24Integral = SemiInfiniteUnterminatedByAtZeroIntegral[eq24Params];
    figure5Spectrum = Figure5StyleSpectrum[CreatePaperParameters[3.3, 2.0, "Periods" -> 16], 16, 48, 128];
    recoveredFigure5 = RecoveredFigure5M1Coefficients[CreatePaperParameters[3.3, 2.0, "Periods" -> 16], 16, 8, 48];
    paramsSmall = CreatePaperParameters[3.3, 1.65, "ObservationSamples" -> 70, "PointsPerPeriod" -> 14, "Periods" -> 12];
    paramsLarge = CreatePaperParameters[3.3, 3.3, "ObservationSamples" -> 70, "PointsPerPeriod" -> 14, "Periods" -> 12];
    loopRows = LoopTerminationFieldProfile[paramsSmall]["Rows"];
    leadRows = LeadTerminationFieldProfile[paramsSmall]["Rows"];
    records = {
      ValidationRecord[
        "Figure 9a flare radius",
        Abs[100. figure9aRadius - 2.97] < 0.02,
        <|"computed_cm" -> 100. figure9aRadius, "caption_cm" -> 2.97|>
      ],
      ValidationRecord[
        "Figure 9b flare radius",
        Abs[100. figure9bRadius - 4.06] < 0.02,
        <|"computed_cm" -> 100. figure9bRadius, "caption_cm" -> 4.06|>
      ],
      ValidationRecord[
        "Infinite field shrinks with radius",
        InfiniteWigglerOnAxisAmplitude[paramsSmall] > InfiniteWigglerOnAxisAmplitude[paramsLarge],
        <|"bOverLambdaSmall" -> paramsSmall["Radius"]/paramsSmall["Lambda"], "bOverLambdaLarge" -> paramsLarge["Radius"]/paramsLarge["Lambda"]|>
      ],
      ValidationRecord[
        "Lead termination carries more downstream bias than loop termination",
        Mean[Abs[Lookup[leadRows, "BxNormalized"]]] > Mean[Abs[Lookup[loopRows, "BxNormalized"]]],
        <|"leadMeanAbsBx" -> Mean[Abs[Lookup[leadRows, "BxNormalized"]]], "loopMeanAbsBx" -> Mean[Abs[Lookup[loopRows, "BxNormalized"]]]|>
      ],
      ValidationRecord[
        "Equation 24 exact form matches direct integral",
        Abs[eq24Exact - eq24Integral] < 10^-10,
        <|"exact" -> eq24Exact, "integral" -> eq24Integral, "difference" -> Abs[eq24Exact - eq24Integral]|>
      ],
      ValidationRecord[
        "Figure 5 style spectrum peaks near expected infinite-wiggler harmonic",
        Abs[figure5Spectrum["PeakHarmonic"] - figure5Spectrum["ExpectedPeakHarmonic"]] <= 2,
        <|"peakHarmonic" -> figure5Spectrum["PeakHarmonic"], "expectedHarmonic" -> figure5Spectrum["ExpectedPeakHarmonic"]|>
      ],
      ValidationRecord[
        "Recovered f_n1 branch peaks near expected infinite-wiggler harmonic",
        Abs[recoveredFigure5["PeakFnmHarmonic"] - recoveredFigure5["ExpectedInfiniteWigglerHarmonic"]] <= 2,
        <|"peakFnmHarmonic" -> recoveredFigure5["PeakFnmHarmonic"], "expectedHarmonic" -> recoveredFigure5["ExpectedInfiniteWigglerHarmonic"]|>
      ],
      ValidationRecord[
        "Paper equation ledger is non-empty",
        Length[PaperSection2Equations[]] >= 12,
        <|"equationCount" -> Length[PaperSection2Equations[]]|>
      ]
    };
    summary = <|
      "Passed" -> Count[records[[All, "Passed"]], True],
      "Failed" -> Count[records[[All, "Passed"]], False],
      "Records" -> records
    |>
  ]

End[]

EndPackage[]
