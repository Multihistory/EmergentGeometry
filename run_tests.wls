#!/usr/bin/env wolframscript

$pacletDir = DirectoryName[ExpandFileName[$InputFileName]];

(* No sister paclet is loaded: since the PacletSplit this paclet depends on
   WolframInstitute`DiscreteGeometry` not at all, and loading it here would only
   let a pre-split copy shadow the symbols that moved in. *)

$sourceDir = FileNameJoin[{$pacletDir, "ProtoGeometry"}];
PacletDirectoryLoad[$sourceDir];
$context = "ProtoGeometry`";
$entryPoint = FindFile[$context];
Print["Resolved kernel source: ", $entryPoint];

If[$entryPoint =!= FileNameJoin[{$sourceDir, "Kernel", "ProtoGeometry.wl"}],
    Print["Test run requires the checkout's kernel source."];
    Exit[1]
];
If[Needs[$context] === $Failed || ! MemberQ[$Packages, $context],
    Print["Failed to load the checkout's package."];
    Exit[1]
];

$testFiles = FileNames["*.wlt", FileNameJoin[{$sourceDir, "Tests"}], Infinity];
If[$testFiles === {},
    Print["No test files found."];
    Exit[1]
];

Print["Running ", Length[$testFiles], " test files..."];
Print[""];

$totalPassed = 0;
$totalFailed = 0;
$totalErrored = 0;
$totalTests = 0;

Scan[
    Function[testFile,
        Print["Running: ", FileNameTake[testFile]];
        With[{report = TestReport[testFile]},
            If[Head[report] =!= TestReportObject || Length[report["TestResults"]] == 0,
                Print["  No test results."];
                $totalErrored++;
                Return[]
            ];
            With[{
                passed = Length[report["TestsSucceededIndices"]],
                failed = Length[report["TestsFailedIndices"]],
                errored = Length[report["TestsFailedWithErrorsIndices"]],
                total = Length[report["TestResults"]]
            },
                $totalPassed += passed;
                $totalFailed += failed;
                $totalErrored += errored;
                $totalTests += total;
                Print["  ", passed, "/", total, " passed"];
                If[failed > 0 || errored > 0,
                    Scan[
                        Function[idx,
                            With[{tr = report["TestResults"][idx]},
                                Print["  FAIL: ", tr["TestID"], " -- ", tr["Outcome"]];
                                If[tr["Outcome"] === "MessagesFailure",
                                    Print["    messages: ", Short[tr["ActualMessages"], 5]]
                                ];
                            ]
                        ],
                        Join[report["TestsFailedIndices"], report["TestsFailedWithErrorsIndices"]]
                    ];
                ];
            ]
        ];
        Print[""];
    ],
    $testFiles
];

Print["===== Test Summary ====="];
Print["Total:   ", $totalTests];
Print["Passed:  ", $totalPassed];
Print["Failed:  ", $totalFailed];
Print["Errors:  ", $totalErrored];
Print[""];

If[$totalTests == 0 || $totalPassed != $totalTests || $totalFailed > 0 || $totalErrored > 0,
    Print["Some tests failed."];
    Exit[1],
    Print["All tests passed!"];
    Exit[0]
]
