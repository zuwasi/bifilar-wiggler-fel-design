#!/usr/bin/env wolframscript

projectDir = DirectoryName[$InputFileName];
SetDirectory[projectDir];

exportsDir = FileNameJoin[{projectDir, "exports"}];
docsDir = FileNameJoin[{projectDir, "docs"}];

If[!DirectoryQ[exportsDir], CreateDirectory[exportsDir]];
If[!DirectoryQ[docsDir], CreateDirectory[docsDir]];

Get[FileNameJoin[{projectDir, "src", "BifilarWigglerModel.wl"}]];

validation = RunValidationSuite[];
datasets = FigureDatasets[];

rowsToDataset[rows_, keys_] :=
  Prepend[
    (Lookup[#, keys] & /@ rows),
    keys
  ];

listLineData[rows_, xKey_, yKey_] := ({#1, #2} & @@@ Transpose[{Lookup[rows, xKey], Lookup[rows, yKey]}]);

plotFigure4[label_, data_] :=
  Module[{rows = data["Rows"]},
    ListLinePlot[
      {
        listLineData[rows, "zCm", "BxNormalized"],
        listLineData[rows, "zCm", "ByNormalized"]
      },
      Frame -> True,
      PlotRange -> All,
      ImageSize -> 900,
      PlotStyle -> {RGBColor[0.15, 0.35, 0.8], RGBColor[0.8, 0.25, 0.2]},
      PlotLegends -> {"Bx / |Binf|", "By / |Binf|"},
      FrameLabel -> {"z (cm)", "normalized field"},
      PlotLabel -> label
    ]
  ];

plotFigure7[label_, loop_, lead_] :=
  Module[{loopRows = loop["Rows"], leadRows = lead["Rows"]},
    ListLinePlot[
      {
        listLineData[loopRows, "zCm", "BxyNormalized"],
        listLineData[leadRows, "zCm", "BxyNormalized"]
      },
      Frame -> True,
      PlotRange -> All,
      ImageSize -> 900,
      PlotStyle -> {RGBColor[0.1, 0.55, 0.2], RGBColor[0.7, 0.2, 0.1]},
      PlotLegends -> {"loop termination", "lead termination"},
      FrameLabel -> {"z (cm)", "|Bxy| / |Binf|"},
      PlotLabel -> label
    ]
  ];

plotDesiredComparison[label_, data_] :=
  Module[{rows = data["Rows"]},
    ListLinePlot[
      {
        listLineData[rows, "zCm", "BxyNormalized"],
        listLineData[rows, "zCm", "DesiredNormalized"]
      },
      Frame -> True,
      PlotRange -> All,
      ImageSize -> 900,
      PlotStyle -> {RGBColor[0.2, 0.3, 0.8], Directive[RGBColor[0.65, 0.2, 0.2], Dashed]},
      PlotLegends -> {"actual", "desired"},
      FrameLabel -> {"z (cm)", "normalized magnitude"},
      PlotLabel -> label
    ]
  ];

plotFigure5aSpectrum[label_, data_] :=
  Module[{rows = data["Rows"]},
    ListLinePlot[
      {
        listLineData[rows, "n", "RealNormalized"],
        listLineData[rows, "n", "ImagNormalized"],
        listLineData[rows, "n", "MagnitudeNormalized"]
      },
      Frame -> True,
      PlotRange -> All,
      ImageSize -> 900,
      PlotStyle -> {RGBColor[0.2, 0.35, 0.8], RGBColor[0.8, 0.35, 0.15], Directive[Black, Dashed]},
      PlotLegends -> {"real-like coefficient", "imag-like coefficient", "magnitude"},
      FrameLabel -> {"harmonic n", "normalized coefficient"},
      PlotLabel -> label
    ]
  ];

plotEquation24Ratio[label_, data_] :=
  Module[{rows = data["Rows"]},
    ListLinePlot[
      {
        listLineData[rows, "bOverLambda", "NormalizedRatio"],
        listLineData[rows, "bOverLambda", "LargeXApproxRatio"]
      },
      Frame -> True,
      PlotRange -> All,
      ImageSize -> 900,
      PlotStyle -> {RGBColor[0.15, 0.45, 0.2], Directive[RGBColor[0.6, 0.2, 0.2], Dashed]},
      PlotLegends -> {"exact Eq.24-style ratio", "large-x asymptotic ratio"},
      FrameLabel -> {"b / lambda", "spike / |Binf|"},
      PlotLabel -> label
    ]
  ];

plotRecoveredFnm[label_, data_] :=
  Module[{rows = data["Rows"]},
    ListLinePlot[
      {
        listLineData[Select[rows, NumericQ[#EnmMagnitude] &], "n", "EnmMagnitude"],
        listLineData[rows, "n", "FnmMagnitude"],
        listLineData[rows, "n", "GMagnitude"]
      },
      Frame -> True,
      PlotRange -> All,
      ImageSize -> 900,
      PlotStyle -> {RGBColor[0.35, 0.35, 0.85], RGBColor[0.85, 0.25, 0.2], Directive[Black, Dashed]},
      PlotLegends -> {"|e_n1| recovered", "|f_n1| recovered", "|G_n1| recovered"},
      FrameLabel -> {"harmonic n", "coefficient magnitude"},
      PlotLabel -> label
    ]
  ];

figureExports = <|
  "figure5a_spectrum.png" -> plotFigure5aSpectrum["Figure 5a style: harmonic spreading of finite wiggler field", datasets["Figure5aSpectrum"]["Data"]],
  "recovered_section2_m1_coefficients.png" -> plotRecoveredFnm["Recovered Section 2 m = 1 coefficient branches", datasets["RecoveredFigure5M1Coefficients"]["Data"]],
  "figure4a_loop.png" -> plotFigure4["Figure 4a style: loop termination, b/lambda = 0.5", datasets["Figure4aLoop"]["Data"]],
  "figure4b_loop.png" -> plotFigure4["Figure 4b style: loop termination, b/lambda = 1.0", datasets["Figure4bLoop"]["Data"]],
  "figure7_termination_compare.png" -> plotFigure7["Figure 7 style: loop vs lead termination", datasets["Figure7TerminationCompare"]["Loop"], datasets["Figure7TerminationCompare"]["Lead"]],
  "figure9a_flared_profile.png" -> plotDesiredComparison["Figure 9a style: flared entrance, b_final = 0.55 cm", datasets["Figure9aFlare"]["Data"]],
  "figure9b_flared_profile.png" -> plotDesiredComparison["Figure 9b style: flared entrance, b_final = 1.65 cm", datasets["Figure9bFlare"]["Data"]],
  "figure11a_staggered_profile.png" -> plotDesiredComparison["Figure 11a style: simplified staggered-current entrance, b = 0.55 cm", datasets["Figure11aStaggered"]["Data"]],
  "figure11b_staggered_profile.png" -> plotDesiredComparison["Figure 11b style: simplified staggered-current entrance, b = 1.65 cm", datasets["Figure11bStaggered"]["Data"]],
  "eq24_spike_ratio.png" -> plotEquation24Ratio["Eq. (24) style semi-infinite By spike normalized by Eq. (26)", datasets["Equation24SpikeScan"]]
|>;

Do[
  Export[FileNameJoin[{exportsDir, name}], figureExports[name]],
  {name, Keys[figureExports]}
];

Export[
  FileNameJoin[{exportsDir, "figure5a_spectrum.csv"}],
  rowsToDataset[datasets["Figure5aSpectrum"]["Data"]["Rows"], {"n", "kOverKx", "RealNormalized", "ImagNormalized", "MagnitudeNormalized"}],
  "CSV"
];

Export[
  FileNameJoin[{exportsDir, "recovered_section2_m1_coefficients.csv"}],
  rowsToDataset[datasets["RecoveredFigure5M1Coefficients"]["Data"]["Rows"], {"n", "kOverKx", "CtMagnitude", "GMagnitude", "EnmMagnitude", "FnmMagnitude"}],
  "CSV"
];

Export[
  FileNameJoin[{exportsDir, "figure4a_loop.csv"}],
  rowsToDataset[datasets["Figure4aLoop"]["Data"]["Rows"], {"zCm", "BxNormalized", "ByNormalized", "BxyNormalized"}],
  "CSV"
];

Export[
  FileNameJoin[{exportsDir, "figure4b_loop.csv"}],
  rowsToDataset[datasets["Figure4bLoop"]["Data"]["Rows"], {"zCm", "BxNormalized", "ByNormalized", "BxyNormalized"}],
  "CSV"
];

Export[
  FileNameJoin[{exportsDir, "figure7_termination_compare.csv"}],
  Prepend[
    MapThread[
      Function[{loopRow, leadRow}, {loopRow["zCm"], loopRow["BxyNormalized"], leadRow["BxyNormalized"]}],
      {datasets["Figure7TerminationCompare"]["Loop"]["Rows"], datasets["Figure7TerminationCompare"]["Lead"]["Rows"]}
    ],
    {"zCm", "loopBxyNormalized", "leadBxyNormalized"}
  ],
  "CSV"
];

Export[
  FileNameJoin[{exportsDir, "figure9a_flared_profile.csv"}],
  rowsToDataset[datasets["Figure9aFlare"]["Data"]["Rows"], {"zCm", "BxyNormalized", "DesiredNormalized"}],
  "CSV"
];

Export[
  FileNameJoin[{exportsDir, "figure9b_flared_profile.csv"}],
  rowsToDataset[datasets["Figure9bFlare"]["Data"]["Rows"], {"zCm", "BxyNormalized", "DesiredNormalized"}],
  "CSV"
];

Export[
  FileNameJoin[{exportsDir, "figure11b_staggered_profile.csv"}],
  rowsToDataset[datasets["Figure11bStaggered"]["Data"]["Rows"], {"zCm", "BxyNormalized", "DesiredNormalized"}],
  "CSV"
];

Export[
  FileNameJoin[{exportsDir, "eq24_spike_ratio.csv"}],
  rowsToDataset[datasets["Equation24SpikeScan"]["Rows"], {"bOverLambda", "x", "NormalizedRatio", "LargeXApproxRatio"}],
  "CSV"
];

summaryRows = {
  <|"Metric" -> "Figure5PeakHarmonic", "Value" -> datasets["Figure5aSpectrum"]["Data"]["PeakHarmonic"]|>,
  <|"Metric" -> "RecoveredFnmPeakHarmonic", "Value" -> datasets["RecoveredFigure5M1Coefficients"]["Data"]["PeakFnmHarmonic"]|>,
  <|"Metric" -> "Figure9aEntranceRadiusCm", "Value" -> datasets["Figure9aFlare"]["Data"]["EntranceRadiusCm"]|>,
  <|"Metric" -> "Figure9bEntranceRadiusCm", "Value" -> datasets["Figure9bFlare"]["Data"]["EntranceRadiusCm"]|>,
  <|"Metric" -> "Eq24RatioAtBOverLambda1", "Value" -> FirstCase[datasets["Equation24SpikeScan"]["Rows"], row_ /; Abs[row["bOverLambda"] - 1.] < 0.03 :> row["NormalizedRatio"]]|>,
  <|"Metric" -> "ValidationPassed", "Value" -> validation["Passed"]|>,
  <|"Metric" -> "ValidationFailed", "Value" -> validation["Failed"]|>
};

Export[
  FileNameJoin[{exportsDir, "results.csv"}],
  Prepend[(Values /@ summaryRows), {"Metric", "Value"}],
  "CSV"
];

Export[FileNameJoin[{exportsDir, "validation_results.json"}], validation, "JSON"];

validationReport = StringRiffle[
  Join[
    {
      "# Validation Report",
      "",
      "Paper: End effects of a bifilar magnetic wiggler",
      "",
      "## Summary",
      "",
      "Passed: " <> ToString[validation["Passed"]],
      "Failed: " <> ToString[validation["Failed"]],
      ""
    },
    Flatten[
      Table[
        {
          "## " <> record["Name"],
          "",
          "Passed: " <> ToString[record["Passed"]],
          "Detail: `" <> ExportString[record["Detail"], "JSON"] <> "`",
          ""
        },
        {record, validation["Records"]}
      ],
      1
    ]
  ],
  "\n"
];

Export[FileNameJoin[{exportsDir, "validation_report.md"}], validationReport, "String"];

auditText = StringRiffle[
  Join[
    {
      "Audit Report: End effects of a bifilar magnetic wiggler",
      "",
      "Checks:",
      ""
    },
    ((If[# ["Passed"], "PASS", "FAIL"] <> ": " <> # ["Name"] <> " -- " <> ExportString[# ["Detail"], "JSON"]) & /@ validation["Records"])
  ],
  "\n"
];

Export[FileNameJoin[{exportsDir, "audit_report.txt"}], auditText, "String"];

requiredFiles = {
  "audit_report.txt",
  "validation_report.md",
  "validation_results.json",
  "results.csv",
  "figure5a_spectrum.png",
  "recovered_section2_m1_coefficients.png",
  "figure4a_loop.png",
  "figure7_termination_compare.png",
  "figure9a_flared_profile.png",
  "figure11b_staggered_profile.png",
  "eq24_spike_ratio.png"
};

missingFiles = Select[requiredFiles, !FileExistsQ[FileNameJoin[{exportsDir, #}]] &];

If[missingFiles =!= {},
  Print["Build failed, missing exports: " <> ToString[missingFiles]];
  Exit[1]
];

Print["Build completed successfully."];
