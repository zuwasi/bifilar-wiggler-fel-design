#!/usr/bin/env wolframscript

projectDir = DirectoryName[$InputFileName];
SetDirectory[projectDir];

exportsDir = FileNameJoin[{projectDir, "exports"}];
If[!DirectoryQ[exportsDir], CreateDirectory[exportsDir]];

Get[FileNameJoin[{projectDir, "src", "BifilarWigglerModel.wl"}]];

validation = RunValidationSuite[];

lines = Join[
  {
    "Proof Audit: End effects of a bifilar magnetic wiggler",
    "",
    "Summary:",
    "Passed = " <> ToString[validation["Passed"]],
    "Failed = " <> ToString[validation["Failed"]],
    ""
  },
  Flatten[
    Table[
      {
        If[record["Passed"], "PASS", "FAIL"] <> ": " <> record["Name"],
        "  detail = " <> ExportString[record["Detail"], "JSON"],
        ""
      },
      {record, validation["Records"]}
    ],
    1
  ],
  {
    "Manual-transcription coverage:",
    "  safe equations recovered = " <> ToString[Length[PaperSection2Equations[]]],
    "  remaining risk = full Section 2 coefficient set still needs manual image transcription",
    "",
    "Adversarial self-review: all implemented checks passed unless listed as FAIL above."
  }
];

report = StringRiffle[lines, "\n"];
Print[report];
Export[FileNameJoin[{exportsDir, "audit_report.txt"}], report, "String"];

If[validation["Failed"] > 0, Exit[1]];
