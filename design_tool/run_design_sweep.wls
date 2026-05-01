#!/usr/bin/env wolframscript
(* run_design_sweep.wls
   Batch-mode design space sweep for bifilar wiggler entrance optimisation.
   Exports a CSV table and a JSON summary for downstream use.

   Usage:
     wolframscript -file run_design_sweep.wls
*)

projectDir = DirectoryName[$InputFileName];
SetDirectory[projectDir];

exportsDir = FileNameJoin[{projectDir, "exports"}];
If[!DirectoryQ[exportsDir], CreateDirectory[exportsDir]];

Get[FileNameJoin[{projectDir, "src", "WigglerDesignEngine.wl"}]];

(* ===== Configuration ===== *)
lambdaCm = 3.3;
currentAmps = 100;
periods = 16;

Print["Bifilar Wiggler Design Space Sweep"];
Print["  lambda = " <> ToString[lambdaCm] <> " cm"];
Print["  current = " <> ToString[currentAmps] <> " A"];
Print["  periods = " <> ToString[periods]];
Print[""];

(* ===== Run the scan ===== *)
scan = DesignSpaceScan[lambdaCm, currentAmps, periods, 0.1, 2.0, 40];

(* ===== Export CSV ===== *)
csvHeader = {"bOverLambda", "bCm", "InfiniteFieldTesla", "InfiniteFieldGauss",
             "KParameter", "SpikeRatio", "SpikeFieldTesla",
             "FlareEntranceRadiusCm", "FlareFeasible", "StaggerFeasible", "Recommendation"};

csvRows = Map[
  Function[row,
    {row["bOverLambda"], row["bCm"], row["InfiniteFieldTesla"], row["InfiniteFieldGauss"],
     row["KParameter"], row["SpikeRatio"], row["SpikeFieldTesla"],
     row["FlareEntranceRadiusCm"], row["FlareFeasible"], row["StaggerFeasible"],
     row["Recommendation"]}
  ],
  scan["Rows"]
];

Export[
  FileNameJoin[{exportsDir, "design_space_sweep.csv"}],
  Prepend[csvRows, csvHeader],
  "CSV"
];
Print["Exported: exports/design_space_sweep.csv"];

(* ===== Run three strategy profiles for reference geometry ===== *)
refParams = CreateDesignParameters[lambdaCm, 1.65, currentAmps, periods];

strategies = {"Loop", "Flare", "Staggered"};
Do[
  Module[{profile, profileCSV, header},
    Print["Computing " <> strat <> " profile..."];
    profile = ComputeFieldProfile[refParams, strat];
    header = {"zCm", "Bx_T", "By_T", "BxyNorm_T", "BxyNormalized", "DesiredNormalized"};
    profileCSV = Map[
      {#["zCm"], #["Bx"], #["By"], #["BxyNorm"], #["BxyNormalized"], #["DesiredNormalized"]} &,
      profile["Rows"]
    ];
    Export[
      FileNameJoin[{exportsDir, "profile_" <> ToLowerCase[strat] <> ".csv"}],
      Prepend[profileCSV, header],
      "CSV"
    ];
    Print["  Exported: exports/profile_" <> ToLowerCase[strat] <> ".csv"];
    Print["  Overshoot = " <> ToString[profile["OvershootFactor"]]];
    Print["  RMS dev   = " <> ToString[profile["EntranceRMSDeviation"]]];
  ],
  {strat, strategies}
];

(* ===== Export design summary JSON ===== *)
(* Force all values to numeric/string for clean JSON export *)
summary = DesignSummaryAssociation[refParams, "Staggered"];
cleanSummary = Association[
  KeyValueMap[
    Function[{k, v}, k -> If[NumericQ[N[v]], N[v], If[StringQ[v], v, ToString[v]]]],
    summary
  ]
];
Export[FileNameJoin[{exportsDir, "design_summary.json"}], cleanSummary, "JSON"];
Print[""];
Print["Exported: exports/design_summary.json"];

Print[""];
Print["Design sweep completed successfully."];
