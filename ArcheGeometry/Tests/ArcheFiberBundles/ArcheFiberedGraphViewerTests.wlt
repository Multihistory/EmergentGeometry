BeginTestSection[ "ArcheFiberedGraphViewer" ]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 4 ], Identity ] },
    Head @ ArcheFiberedGraphViewer[ fib, { ArcheSection[ <| 1 -> 1 |> ],
      ArcheConnection[ { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ], UndirectedEdge[ 3, 4 ], UndirectedEdge[ 4, 1 ] } ] } ] ],
  DynamicModule,
  TestID -> "Fibered-viewer-interactive-total-and-base"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 4 ], Identity ] },
    Head /@ ( ArcheFiberedGraphViewer[ fib, Method -> # ] & /@ { "CircularFiber", "3DFiber", "HighlightFiber" } ) ],
  { DynamicModule, DynamicModule, DynamicModule },
  TestID -> "Fibered-viewer-all-three-views"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ PathGraph[ Range[ 3 ] ], Identity ] },
    { coordinates = <| 1 -> { 0, 0 }, 2 -> { 1, 0 }, 3 -> { 2, 0 } |> },
    SeedRandom[ 29 ];
    With[ { expected = RandomInteger[ 100000 ] },
      SeedRandom[ 29 ];
      ArcheFiberedGraphViewer[ fib, { ArcheWalk[ { 1, 2, 1, 2, 3 } ] },
        "BaseVertexCoordinates" -> coordinates ];
      RandomInteger[ 100000 ] === expected ] ],
  True,
  TestID -> "Fibered-viewer-never-resamples-fixed-input"
]

VerificationTest[
  Head @ ArcheFiberedGraphViewer[ ArcheFiberedGraph[ CycleGraph[ 4 ], Identity ], { }, Method -> "Unrecognized" ],
  ArcheFiberedGraphViewer,
  TestID -> "Fibered-viewer-unsupported-view-remains-unevaluated"
]


VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 4 ], Identity ],
      malformed = ArcheFiberedGraph[ CycleGraph[ 4 ], <| 1 -> "p" |> ] },
    { Head @ ArcheFiberedGraphViewer[ fib, { }, "UnknownOption" -> True ],
      Head @ ArcheFiberedGraphViewer[ malformed, { } ] } ],
  { ArcheFiberedGraphViewer, ArcheFiberedGraphViewer },
  TestID -> "InfraFiberedGraphViewer-unknown-option-and-malformed-projection-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ PathGraph[ Range[ 3 ] ], Identity ] },
    Map[ coordinates |-> Check[
      Head @ ArcheFiberedGraphViewer[ fib, { }, "BaseVertexCoordinates" -> coordinates ], "Message" ],
      { <| 1 -> { 0, 0 } |>, <| 1 -> { 0, 0 }, 2 -> { 1, 0, 1 }, 3 -> { 2, 0 } |> } ] ],
  { ArcheFiberedGraphViewer, ArcheFiberedGraphViewer },
  TestID -> "InfraFiberedGraphViewer-malformed-coordinate-associations-remain-unevaluated"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 4 ], Identity ] },
    Head @ ArcheFiberedGraphViewer[ fib, { }, { Method -> "3DFiber", ImageSize -> 200 } ] ],
  DynamicModule,
  TestID -> "Fibered-viewer-explicit-items-and-standard-option-list"
]

VerificationTest[
  With[ { vertices = { { "p", 1 }, { "q", 2 } }, coordinates = { { 0, 0 }, { 2, 0 } } },
    { fib = ArcheFiberedGraph[ PathGraph[ vertices ], Identity ],
      rules = MapThread[ Rule, { Reverse @ vertices, Reverse @ coordinates } ] },
    Table[ Check[ Head @ ArcheFiberedGraphViewer[ fib, { }, Method -> method,
        "BaseVertexCoordinates" -> specification, "BaseVertexCoordinates" -> <| |> ], "Message" ],
      { method, { "CircularFiber", "3DFiber", "HighlightFiber" } }, { specification, { coordinates, rules } } ] ],
  ConstantArray[ DynamicModule, { 3, 2 } ],
  TestID -> "Fibered-viewer-general-head-native-coordinate-forms-and-first-option"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ PathGraph[ Range[ 3 ] ], Identity ] },
    Map[ coordinates |-> Check[
      Head @ ArcheFiberedGraphViewer[ fib, { }, "BaseVertexCoordinates" -> coordinates ], "Message" ],
      { { { 0, 0 }, { 1, 0 } }, { 1 -> { 0, 0 }, 2 -> { 1, 0 } },
        { 1 -> { 0, 0 }, 2 -> { 1, 0 }, 3 -> { 2, 0, 1 } } } ] ],
  ConstantArray[ ArcheFiberedGraphViewer, 3 ],
  TestID -> "Fibered-viewer-incomplete-native-coordinate-forms-remain-unevaluated"
]

EndTestSection[ ]
