(* ::Package:: *)
(* WigglerDesignEngine.wl
   Interactive bifilar wiggler entrance design tool for FEL engineers.
   Based on: J. Fajans, "End effects of a bifilar magnetic wiggler",
             J. Appl. Phys. 55(1):43-50, 1984.

   Units convention:
     Input  — cm for lengths, Amperes for current
     Internal — SI (metres, Tesla, Amperes)
     Output — both SI and practical (cm, Gauss, Tesla)
*)

BeginPackage["WigglerDesignEngine`"]

(* ===== Parameter Construction ===== *)
CreateDesignParameters::usage = "CreateDesignParameters[lambdaCm, radiusCm, currentAmps, periods] returns a design-parameter Association in SI units with derived quantities (kx, x, bOverLambda, etc.)."

(* ===== Core Physics ===== *)
WaveNumber::usage = "WaveNumber[lambda] returns 2 Pi / lambda."
InfiniteWigglerAmplitude::usage = "InfiniteWigglerAmplitude[params] returns the on-axis peak field |B_inf| in Tesla for an infinite bifilar helical wiggler."
WigglerKParameter::usage = "WigglerKParameter[params] returns the dimensionless undulator K parameter: K = e B_0 lambda / (2 pi m_e c)."
EntranceSpikeRatio::usage = "EntranceSpikeRatio[params] returns the ratio |By(z=0)| / |B_inf| for a semi-infinite unterminated wiggler."
EntranceSpikeAmplitude::usage = "EntranceSpikeAmplitude[params] returns the entrance spike field magnitude in Tesla."
SpikeFactorExact::usage = "SpikeFactorExact[x] returns the dimensionless spike factor F(x) where x = kx b, using BesselI and StruveL."

(* ===== Flare Design ===== *)
FlareEntranceRadius::usage = "FlareEntranceRadius[bCentral, reductionFactor, lambda] returns the required entrance radius in metres for the given field reduction."
FlareReductionFactor::usage = "FlareReductionFactor[bCentral, bEntrance, lambda] returns the field reduction factor for a given flare geometry."
FlareDesignReport::usage = "FlareDesignReport[params, targetReduction, flarePeriods] returns an Association with the complete flare design: entrance radius, flare length, feasibility, warnings."

(* ===== Staggered Current Design ===== *)
OptimalStaggerSchedule::usage = "OptimalStaggerSchedule[steps] returns a list of {halfPeriodIndex, currentFraction} pairs for a linear current ramp over the given number of half-periods."
StaggeredDesignReport::usage = "StaggeredDesignReport[params, steps] returns an Association with staggered-current design parameters, feasibility, and quality estimates."

(* ===== Design Space ===== *)
DesignSpaceScan::usage = "DesignSpaceScan[lambdaCm, currentAmps, periods, minBOverLambda, maxBOverLambda, samples] scans b/lambda and returns rows of design metrics."
RegimeMap::usage = "RegimeMap[lambdaCm, currentAmps, periods, samples] returns a classified regime map over b/lambda from 0.1 to 2.0."
RecommendStrategy::usage = "RecommendStrategy[bOverLambda] returns a string recommendation based on the b/lambda operating point."

(* ===== Wire Model (Biot-Savart) ===== *)
ComputeFieldProfile::usage = "ComputeFieldProfile[params, strategy] computes an on-axis field profile. strategy is \"Loop\", \"Flare\", or \"Staggered\". Returns an Association with z values, fields, normalised profile, metrics."

(* ===== Quality Metrics ===== *)
OvershootFactor::usage = "OvershootFactor[rows] returns the maximum normalised transverse field magnitude in the entrance region."
EntranceRMSDeviation::usage = "EntranceRMSDeviation[rows] returns the RMS deviation of the actual profile from the desired linear ramp in the entrance region."

(* ===== Export Helpers ===== *)
DesignSummaryAssociation::usage = "DesignSummaryAssociation[params, strategy] returns a JSON-exportable Association summarising the design."

Begin["`Private`"]

(* ===== Constants ===== *)
$Mu0 = 4 Pi * 10^-7;
$ElectronMass = 9.10938*^-31;  (* kg *)
$SpeedOfLight = 2.99792458*^8; (* m/s *)
$ElectronCharge = 1.60218*^-19; (* C *)

(* ===== Parameters ===== *)
CreateDesignParameters[lambdaCm_?NumericQ, radiusCm_?NumericQ, currentAmps_?NumericQ, periods_Integer?Positive] :=
  Module[{lambda, radius, kx, x},
    lambda = N[lambdaCm] / 100.;
    radius = N[radiusCm] / 100.;
    kx = 2 Pi / lambda;
    x = kx radius;
    <|
      "Lambda" -> lambda,
      "LambdaCm" -> N[lambdaCm],
      "Radius" -> radius,
      "RadiusCm" -> N[radiusCm],
      "Current" -> N[currentAmps],
      "Periods" -> periods,
      "TotalLength" -> periods lambda,
      "TotalLengthCm" -> periods N[lambdaCm],
      "kx" -> kx,
      "x" -> x,
      "bOverLambda" -> radius / lambda,
      "PointsPerPeriod" -> 20,
      "ObservationSamples" -> 150,
      "ObservationRange" -> {-0.5 lambda, 5. lambda}
    |>
  ];

(* ===== Core Physics ===== *)
WaveNumber[lambda_?NumericQ] := 2 Pi / lambda;

InfiniteWigglerAmplitude[params_Association] :=
  $Mu0 params["Current"] params["Radius"] params["kx"]^2 BesselK[1, params["x"]];

WigglerKParameter[params_Association] :=
  Module[{b0 = InfiniteWigglerAmplitude[params]},
    (* K = e B0 lambda / (2 pi me c) *)
    $ElectronCharge b0 params["Lambda"] / (2 Pi $ElectronMass $SpeedOfLight)
  ];

SpikeFactorExact[x_?NumericQ] :=
  (x BesselI[0, x] - BesselI[1, x] + StruveL[1, x] - x StruveL[0, x]) / 4.;

EntranceSpikeRatio[params_Association] :=
  Module[{spikeTesla, infTesla},
    spikeTesla = Abs[$Mu0 params["Current"] params["kx"] SpikeFactorExact[params["x"]]];
    infTesla = InfiniteWigglerAmplitude[params];
    If[infTesla < 1.*^-30, Infinity, spikeTesla / infTesla]
  ];

EntranceSpikeAmplitude[params_Association] :=
  Abs[$Mu0 params["Current"] params["kx"] SpikeFactorExact[params["x"]]];

(* ===== Flare Design ===== *)
FlareEntranceRadius[bCentral_?NumericQ, reductionFactor_?NumericQ, lambda_?NumericQ] :=
  bCentral - Log[reductionFactor] / WaveNumber[lambda];

FlareReductionFactor[bCentral_?NumericQ, bEntrance_?NumericQ, lambda_?NumericQ] :=
  Exp[-WaveNumber[lambda] (bEntrance - bCentral)];

FlareDesignReport[params_Association, targetReduction_?NumericQ, flarePeriods_Integer?Positive] :=
  Module[{bEntrance, flareLength, bEntOverLambda, feasible, warnings = {}},
    bEntrance = FlareEntranceRadius[params["Radius"], targetReduction, params["Lambda"]];
    flareLength = flarePeriods params["Lambda"];
    bEntOverLambda = bEntrance / params["Lambda"];
    feasible = bEntOverLambda < 1.0;
    If[!feasible, AppendTo[warnings, "b_entrance/lambda = " <> ToString[NumberForm[bEntOverLambda, 3]] <> " > 1: entrance spike will dominate the flare suppression."]];
    If[bEntrance < params["Radius"], AppendTo[warnings, "Entrance radius smaller than central radius — flare inverted (not physical)."]];
    If[targetReduction > 0.5, AppendTo[warnings, "Target reduction > 0.5 — flare provides little benefit."]];
    <|
      "EntranceRadius" -> bEntrance,
      "EntranceRadiusCm" -> 100. bEntrance,
      "CentralRadiusCm" -> params["RadiusCm"],
      "FlareLength" -> flareLength,
      "FlareLengthCm" -> 100. flareLength,
      "FlarePeriods" -> flarePeriods,
      "TargetReduction" -> targetReduction,
      "EntranceBOverLambda" -> bEntOverLambda,
      "IsFeasible" -> feasible,
      "Warnings" -> warnings
    |>
  ];

(* ===== Staggered Current Design ===== *)
OptimalStaggerSchedule[steps_Integer?Positive] :=
  Table[{k, N[k / steps]}, {k, 1, steps}];

StaggeredDesignReport[params_Association, steps_Integer?Positive] :=
  Module[{rampLength, feasible, schedule},
    rampLength = steps params["Lambda"] / 2.;
    feasible = params["bOverLambda"] < 1.0;
    schedule = OptimalStaggerSchedule[steps];
    <|
      "Steps" -> steps,
      "RampLength" -> rampLength,
      "RampLengthCm" -> 100. rampLength,
      "Schedule" -> schedule,
      "BOverLambda" -> params["bOverLambda"],
      "IsFeasible" -> feasible,
      "Recommendation" -> If[feasible,
        "Staggered current viable: b/lambda = " <> ToString[NumberForm[params["bOverLambda"], 3]] <> " < 1.",
        "Warning: b/lambda = " <> ToString[NumberForm[params["bOverLambda"], 3]] <> " >= 1. Staggered method loses effectiveness."
      ]
    |>
  ];

(* ===== Design Space ===== *)
RecommendStrategy[bOverLambda_?NumericQ] :=
  Which[
    bOverLambda < 0.35, "Flare or staggered — both viable",
    bOverLambda < 0.75, "Staggered preferred; flare marginal",
    bOverLambda < 1.0,  "Staggered only — flare infeasible",
    True,               "Neither method fully effective — redesign geometry"
  ];

DesignSpaceScan[lambdaCm_?NumericQ, currentAmps_?NumericQ, periods_Integer?Positive,
                minBOverLambda_:0.1, maxBOverLambda_:2.0, samples_:30] :=
  Module[{ratios, rows},
    ratios = Subdivide[N[minBOverLambda], N[maxBOverLambda], samples];
    rows = Map[
      Function[ratio,
        Module[{params, flareReport},
          params = CreateDesignParameters[lambdaCm, lambdaCm ratio, currentAmps, periods];
          flareReport = FlareDesignReport[params, 0.01, 5];
          <|
            "bOverLambda" -> ratio,
            "bCm" -> params["RadiusCm"],
            "InfiniteFieldTesla" -> InfiniteWigglerAmplitude[params],
            "InfiniteFieldGauss" -> 10000. InfiniteWigglerAmplitude[params],
            "KParameter" -> WigglerKParameter[params],
            "SpikeRatio" -> EntranceSpikeRatio[params],
            "SpikeFieldTesla" -> EntranceSpikeAmplitude[params],
            "FlareEntranceRadiusCm" -> flareReport["EntranceRadiusCm"],
            "FlareFeasible" -> flareReport["IsFeasible"],
            "StaggerFeasible" -> ratio < 1.0,
            "Recommendation" -> RecommendStrategy[ratio]
          |>
        ]
      ],
      ratios
    ];
    <|"LambdaCm" -> lambdaCm, "CurrentAmps" -> currentAmps, "Periods" -> periods, "Rows" -> rows|>
  ];

RegimeMap[lambdaCm_?NumericQ, currentAmps_?NumericQ, periods_Integer?Positive, samples_:40] :=
  DesignSpaceScan[lambdaCm, currentAmps, periods, 0.1, 2.0, samples];

(* ===== Biot-Savart Wire Model ===== *)

(* Utility: append endpoint if not already present *)
AppendEndpoint[values_List, endpoint_?NumericQ] :=
  If[values === {} || Abs[Last[values] - endpoint] > 10^-12, Append[values, endpoint], values];

PolylineSegments[points_List] := Transpose[{Most[points], Rest[points]}];

WireAssociation[points_List, currents_List] :=
  <|"Segments" -> PolylineSegments[points], "Currents" -> currents|>;

HelixPoints[lambda_?NumericQ, radiusFunction_, {zMin_?NumericQ, zMax_?NumericQ}, phase_?NumericQ, pointsPerPeriod_Integer?Positive] :=
  Module[{step = lambda / pointsPerPeriod, zValues, kx = WaveNumber[lambda]},
    zValues = AppendEndpoint[Range[zMin, zMax, step], zMax];
    Table[
      With[{r = radiusFunction[z]}, {r Cos[kx z + phase], r Sin[kx z + phase], z}],
      {z, zValues}
    ]
  ];

ArcPoints[radius_?NumericQ, z_?NumericQ, phiStart_?NumericQ, phiEnd_?NumericQ, samples_Integer?Positive] :=
  Table[{radius Cos[phi], radius Sin[phi], z}, {phi, phiStart, phiEnd, (phiEnd - phiStart) / samples}];

LinePoints[start_List, finish_List, samples_Integer?Positive] :=
  Table[start + t (finish - start), {t, 0., 1., 1. / samples}];

SegmentField[segments_List, currents_List, point_List] :=
  Module[{starts, ends, dl, midpoints, delta, distances, crosses},
    starts = segments[[All, 1]];
    ends = segments[[All, 2]];
    dl = ends - starts;
    midpoints = (starts + ends) / 2.;
    delta = ConstantArray[point, Length[midpoints]] - midpoints;
    distances = Norm /@ delta;
    crosses = MapThread[Cross, {dl, delta}];
    ($Mu0 / (4 Pi)) Total[MapThread[#1 #2 / #3^3 &, {currents, crosses, distances}]]
  ];

FieldFromWires[wires_List, point_List] :=
  Total[SegmentField[#["Segments"], #["Currents"], point] & /@ wires];

(* Wire set constructors *)
ConstantRadiusFunction[r_?NumericQ] := Function[{z}, r];

LinearFlareRadiusFunction[bEntrance_?NumericQ, bFinal_?NumericQ, flareLength_?NumericQ] :=
  Function[{z}, If[z <= flareLength, bEntrance + (bFinal - bEntrance) z / flareLength, bFinal]];

StepCurrentWeight[z_?NumericQ, halfPeriod_?NumericQ, steps_Integer?Positive] :=
  Module[{index = Floor[z / halfPeriod]},
    If[index < 0, 0., If[index >= steps, 1., (index + 1.) / steps]]
  ];

BuildLoopWireSet[params_Association] :=
  Module[{lambda, totalLength, current, ppd, radius, rf, w1, w2, loop},
    lambda = params["Lambda"]; totalLength = params["TotalLength"];
    current = params["Current"]; ppd = params["PointsPerPeriod"];
    radius = params["Radius"];
    rf = ConstantRadiusFunction[radius];
    w1 = WireAssociation[HelixPoints[lambda, rf, {0., totalLength}, Pi/2, ppd],
           ConstantArray[current, Length[HelixPoints[lambda, rf, {0., totalLength}, Pi/2, ppd]] - 1]];
    w2 = WireAssociation[HelixPoints[lambda, rf, {0., totalLength}, -Pi/2, ppd],
           ConstantArray[-current, Length[HelixPoints[lambda, rf, {0., totalLength}, -Pi/2, ppd]] - 1]];
    loop = WireAssociation[
      ArcPoints[radius, 0., -Pi/2, Pi/2, Max[12, Ceiling[ppd/2]]],
      ConstantArray[current, Max[12, Ceiling[ppd/2]]]
    ];
    {w1, w2, loop}
  ];

BuildFlaredWireSet[params_Association, reductionFactor_?NumericQ, flarePeriods_Integer?Positive] :=
  Module[{lambda, totalLength, current, ppd, bFinal, bEntrance, flareLength, rf, w1pts, w2pts, loop},
    lambda = params["Lambda"]; totalLength = params["TotalLength"];
    current = params["Current"]; ppd = params["PointsPerPeriod"];
    bFinal = params["Radius"];
    bEntrance = FlareEntranceRadius[bFinal, reductionFactor, lambda];
    flareLength = flarePeriods lambda;
    rf = LinearFlareRadiusFunction[bEntrance, bFinal, flareLength];
    w1pts = HelixPoints[lambda, rf, {0., totalLength}, Pi/2, ppd];
    w2pts = HelixPoints[lambda, rf, {0., totalLength}, -Pi/2, ppd];
    loop = WireAssociation[
      ArcPoints[bEntrance, 0., -Pi/2, Pi/2, Max[12, Ceiling[ppd/2]]],
      ConstantArray[current, Max[12, Ceiling[ppd/2]]]
    ];
    <|
      "Wires" -> {
        WireAssociation[w1pts, ConstantArray[current, Length[w1pts] - 1]],
        WireAssociation[w2pts, ConstantArray[-current, Length[w2pts] - 1]],
        loop
      },
      "EntranceRadius" -> bEntrance,
      "FlareLength" -> flareLength
    |>
  ];

BuildStaggeredWireSet[params_Association, steps_Integer?Positive] :=
  Module[{lambda, totalLength, current, ppd, radius, rf, w1pts, w2pts, w1segs, w2segs,
          halfPeriod, zMid1, zMid2, weights1, weights2},
    lambda = params["Lambda"]; totalLength = params["TotalLength"];
    current = params["Current"]; ppd = params["PointsPerPeriod"];
    radius = params["Radius"];
    rf = ConstantRadiusFunction[radius];
    w1pts = HelixPoints[lambda, rf, {0., totalLength}, Pi/2, ppd];
    w2pts = HelixPoints[lambda, rf, {0., totalLength}, -Pi/2, ppd];
    w1segs = PolylineSegments[w1pts];
    w2segs = PolylineSegments[w2pts];
    halfPeriod = lambda / 2.;
    zMid1 = Mean /@ w1segs[[All, All, 3]];
    zMid2 = Mean /@ w2segs[[All, All, 3]];
    weights1 = StepCurrentWeight[#, halfPeriod, steps] & /@ zMid1;
    weights2 = StepCurrentWeight[#, halfPeriod, steps] & /@ zMid2;
    {
      <|"Segments" -> w1segs, "Currents" -> current * weights1|>,
      <|"Segments" -> w2segs, "Currents" -> -current * weights2|>
    }
  ];

(* ===== Profile Computation ===== *)
ComputeFieldProfile[params_Association, strategy_String] :=
  Module[{wires, wireData, zValues, fields, bInf, rows, rampLength, flareLength,
          reductionFactor = 0.01, flarePeriods = 5, steps = 12},

    (* Build wire set based on strategy *)
    Switch[strategy,
      "Loop",
        wires = BuildLoopWireSet[params],
      "Flare",
        wireData = BuildFlaredWireSet[params, reductionFactor, flarePeriods];
        wires = wireData["Wires"];
        flareLength = wireData["FlareLength"],
      "Staggered",
        wires = BuildStaggeredWireSet[params, steps],
      _,
        wires = BuildLoopWireSet[params]
    ];

    (* Evaluate field on axis *)
    zValues = Subdivide[params["ObservationRange"][[1]], params["ObservationRange"][[2]],
                        params["ObservationSamples"] - 1];
    fields = FieldFromWires[wires, {0., 0., #}] & /@ zValues;
    bInf = InfiniteWigglerAmplitude[params];

    (* Build result rows *)
    rows = MapThread[
      Function[{z, vec},
        Module[{desired},
          desired = Switch[strategy,
            "Flare",
              If[z <= 0., reductionFactor,
                If[z >= flareLength, 1., reductionFactor + (1. - reductionFactor) z / flareLength]],
            "Staggered",
              Module[{rL = steps params["Lambda"] / 2.},
                If[z <= 0., 0., If[z >= rL, 1., z / rL]]],
            _,
              If[z <= 0., 0., 1.]
          ];
          <|
            "z" -> z,
            "zCm" -> 100. z,
            "Bx" -> vec[[1]], "By" -> vec[[2]], "Bz" -> vec[[3]],
            "BxyNorm" -> Norm[vec[[;; 2]]],
            "BxyNormalized" -> If[bInf > 1.*^-30, Norm[vec[[;; 2]]] / bInf, 0.],
            "DesiredNormalized" -> desired
          |>
        ]
      ],
      {zValues, fields}
    ];

    <|
      "Strategy" -> strategy,
      "Rows" -> rows,
      "InfiniteFieldTesla" -> bInf,
      "InfiniteFieldGauss" -> 10000. bInf,
      "OvershootFactor" -> OvershootFactor[rows],
      "EntranceRMSDeviation" -> EntranceRMSDeviation[rows],
      "Parameters" -> params
    |>
  ];

(* ===== Quality Metrics ===== *)
OvershootFactor[rows_List] :=
  Module[{entranceRows},
    entranceRows = Select[rows, #["zCm"] < 2. &];
    If[entranceRows === {}, 0., Max[Lookup[entranceRows, "BxyNormalized"]]]
  ];

EntranceRMSDeviation[rows_List] :=
  Module[{entranceRows, deviations},
    entranceRows = Select[rows, 0. < #["zCm"] && #["DesiredNormalized"] < 0.99 &];
    If[Length[entranceRows] < 2, 0.,
      deviations = Lookup[entranceRows, "BxyNormalized"] - Lookup[entranceRows, "DesiredNormalized"];
      RootMeanSquare[deviations]
    ]
  ];

(* ===== Export ===== *)
DesignSummaryAssociation[params_Association, strategy_String] :=
  Module[{profile},
    profile = ComputeFieldProfile[params, strategy];
    <|
      "WigglerPeriodCm" -> N[params["LambdaCm"]],
      "HelixRadiusCm" -> N[params["RadiusCm"]],
      "CurrentAmps" -> N[params["Current"]],
      "Periods" -> params["Periods"],
      "BOverLambda" -> N[params["bOverLambda"]],
      "Strategy" -> strategy,
      "InfiniteFieldTesla" -> N[profile["InfiniteFieldTesla"]],
      "InfiniteFieldGauss" -> N[profile["InfiniteFieldGauss"]],
      "KParameter" -> N[WigglerKParameter[params]],
      "EntranceSpikeRatio" -> N[EntranceSpikeRatio[params]],
      "OvershootFactor" -> N[profile["OvershootFactor"]],
      "EntranceRMSDeviation" -> N[profile["EntranceRMSDeviation"]],
      "Recommendation" -> RecommendStrategy[params["bOverLambda"]]
    |>
  ];

End[]

EndPackage[]
