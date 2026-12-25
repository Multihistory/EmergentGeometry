BeginTestSection[ "ProtoSceneObject" ]

ClearAll[ objectPoint, objectEnd, objectSegment, objectUnknown, objectVertex ]

objectScene = ProtoScene[
  PathGraph[ Range[ 5 ] ],
  { objectPoint, objectEnd, objectSegment },
  {
    ProtoSceneStep[ { objectPoint == ProtoPoint[ 1 ], objectEnd == ProtoPoint[ 5 ] }, "points" ],
    ProtoSceneStep[ { objectSegment == ProtoSegment[ objectPoint, objectEnd ] }, "segment" ]
  }
];

objectInstance = RandomProtoSceneInstance[ objectScene, RandomSeeding -> 7 ];

VerificationTest[
  { Head[ objectInstance ], objectInstance[ "Substrate" ] === objectScene[ "Substrate" ],
    objectInstance[ "Hypotheses" ] === objectScene[ "Hypotheses" ], objectInstance[ "Labels" ] },
  { ProtoScene, True, True, { "points", "segment" } },
  TestID -> "ProtoSceneObject-retains-head-substrate-hypotheses-and-steps"
]

VerificationTest[
  { objectScene[ "Parameters" ], objectInstance[ "Parameters" ] },
  { { objectPoint, objectEnd, objectSegment },
    { objectPoint -> 1, objectEnd -> 5, objectSegment -> { 1, 2, 3, 4, 5 } } },
  TestID -> "ProtoSceneObject-parameters-in-declaration-order"
]

VerificationTest[
  { MemberQ[ objectScene[ "Properties" ], "Graphics" ],
    ContainsAll[ objectInstance[ "Properties" ], { "Graphics", "Parameters", "Substrate", "Hypotheses", "Properties" } ],
    Head[ objectInstance[ "unknown" ] ] },
  { False, True, objectInstance },
  TestID -> "ProtoSceneObject-supported-and-unknown-properties"
]

VerificationTest[
  ProtoSceneInstance[ objectInstance, { objectPoint, objectSegment } ],
  { 1, { 1, 2, 3, 4, 5 } },
  TestID -> "ProtoSceneObject-compatibility-accessor"
]

VerificationTest[
  With[ { scene = ProtoScene[ CycleGraph[ 4 ], { objectPoint }, { objectPoint == ProtoPoint[] } ] },
    { RandomProtoSceneInstance[ scene, RandomSeeding -> 17 ][ "Parameters" ] ===
        RandomProtoSceneInstance[ scene, RandomSeeding -> 17 ][ "Parameters" ],
      Length[ RandomProtoSceneInstance[ scene, All ] ],
      Head /@ RandomProtoSceneInstance[ scene, 2 ],
      RandomProtoSceneInstance[ scene, 5 ],
      RandomProtoSceneInstance[ scene, 0 ],
      RandomProtoSceneInstance[ scene, UpTo[ 0 ] ],
      Length[ RandomProtoSceneInstance[ scene, UpTo[ 10 ] ] ] } ],
  { True, 4, { ProtoScene, ProtoScene }, {}, {}, {}, 4 },
  TestID -> "ProtoSceneObject-seeding-counts-shortage-and-zero"
]

VerificationTest[
  With[ { partial = RandomProtoSceneInstance[ objectScene, "Steps" -> 1 ] },
    { partial[ "Parameters" ], RandomProtoSceneInstance[ partial ][ "Parameters" ],
      RandomProtoSceneInstance[ objectScene, <| objectEnd -> 5 |> ][ "Parameters" ] } ],
  { { objectPoint -> 1, objectEnd -> 5 }, objectInstance[ "Parameters" ], objectInstance[ "Parameters" ] },
  TestID -> "ProtoSceneObject-partial-bindings-continuation-and-init"
]

VerificationTest[
  With[ { scene = ProtoScene[ PathGraph[ Range[ 3 ] ], { objectPoint },
      { objectPoint == ProtoPoint[], ProtoDistance[ objectPoint, 1 ] > 10 } ] },
    RandomProtoSceneInstance[ scene ] ],
  {},
  TestID -> "ProtoSceneObject-impossible-assertion"
]

VerificationTest[
  { MatchQ[ ProtoScene[ PathGraph[ Range[ 3 ] ], { objectPoint }, { ProtoObjectUnknownQ[ objectPoint ] } ],
      ProtoScene[ _Graph, _List, _List ] ],
    Head[ RandomProtoSceneInstance[ ProtoScene[ PathGraph[ Range[ 3 ] ], { objectPoint },
      { objectPoint == objectUnknown[ 1 ] } ] ] ] },
  { True, RandomProtoSceneInstance },
  TestID -> "ProtoSceneObject-unsupported-construction-stays-unevaluated"
]

VerificationTest[
  With[ { legacy = ProtoScene[ { objectPoint }, { objectPoint == ProtoPoint[ 1 ] } ] },
    { Head[ RandomProtoSceneInstance[ legacy, PathGraph[ Range[ 3 ] ] ] ],
      ProtoSceneInstance[ RandomProtoSceneInstance[ legacy, PathGraph[ Range[ 3 ] ] ], objectPoint ] } ],
  { ProtoSceneInstance, 1 },
  TestID -> "ProtoSceneObject-legacy-sampler-retains-return-type"
]

VerificationTest[
  { GraphQ[ objectInstance[ "Graphics" ] ], GraphQ[ ProtoScenePlot[ objectInstance, { objectSegment } ] ],
    ImageSize /. Options[ objectInstance[ "Graphics", ImageSize -> 321 ] ] },
  { True, True, 321 },
  TestID -> "ProtoSceneObject-graphics-and-display-selection-options"
]

VerificationTest[
  With[ { partial = RandomProtoSceneInstance[ objectScene, "Steps" -> 1 ] },
    GraphQ[ partial[ "Graphics" ] ] ],
  True,
  TestID -> "ProtoSceneObject-partial-instance-renders-bound-objects"
]

VerificationTest[
  Block[ { ProtoSubstrateHighlight },
    ProtoSubstrateHighlight[ _Graph, objects_, ___ ] := objects;
    ProtoScenePlot[ objectInstance, { objectSegment } ] ],
  { ProtoWalk[ { 1, 2, 3, 4, 5 } ] },
  TestID -> "ProtoSceneObject-graphics-draws-saved-path"
]

VerificationTest[
  With[ { scene = ProtoScene[ Graph[ { { 1, 2 }, objectVertex[ 1 ], 3 },
        { { 1, 2 } <-> objectVertex[ 1 ], objectVertex[ 1 ] <-> 3 } ],
      { objectPoint, objectEnd, objectSegment },
      { objectPoint == ProtoPoint[ { 1, 2 } ], objectEnd == ProtoPoint[ 3 ],
        objectSegment == ProtoSegment[ objectPoint, objectEnd ] } ] },
    { instance = RandomProtoSceneInstance[ scene ] },
    { ProtoSceneInstance[ instance, objectPoint ], GraphQ[ instance[ "Graphics" ] ] } ],
  { { 1, 2 }, True },
  TestID -> "ProtoSceneObject-structured-vertex-labels"
]

VerificationTest[
  Block[ { RandomProtoSceneInstance },
    RandomProtoSceneInstance[ ___ ] := Throw[ "resampled" ];
    Catch[ { GraphQ[ objectInstance[ "Graphics" ] ],
      MatchQ[ ToBoxes[ objectInstance, StandardForm ], _InterpretationBox ],
      MatchQ[ ToBoxes[ objectInstance, TraditionalForm ], FormBox[ _InterpretationBox, TraditionalForm ] ],
      FreeQ[ ToBoxes[ objectInstance, StandardForm ], _MakeBoxes ] } ] ],
  { True, True, True, True },
  TestID -> "ProtoSceneObject-rendering-and-boxing-do-not-sample"
]

VerificationTest[
  With[ { saved = objectInstance },
    Extract[ MakeBoxes[ saved, StandardForm ], { 2 }, HoldComplete ] === HoldComplete[ saved ] ],
  True,
  TestID -> "ProtoSceneObject-boxes-preserve-exact-interpretation"
]

VerificationTest[
  SeedRandom[ 345 ];
  With[ { expected = RandomInteger[ 10^6, 6 ] },
    SeedRandom[ 345 ];
    objectInstance[ "Graphics" ];
    ToBoxes[ objectInstance, StandardForm ];
    RandomInteger[ 10^6, 6 ] === expected ],
  True,
  TestID -> "ProtoSceneObject-rendering-preserves-random-state"
]

VerificationTest[
  FreeQ[ ProtoSceneViewer[ objectInstance ], $Failed ],
  True,
  TestID -> "ProtoSceneObject-bound-viewer-constructs"
]

VerificationTest[
  With[ { paired = ProtoSubstrate[ { "SquareGridGraph", { 4, 4 } }, "Default",
        "KeepCoordinates" -> True, ImageSize -> 210 ],
      legacy = ProtoSubstrate[ "SquareGridGraph", { 4, 4 }, "Default",
        "KeepCoordinates" -> True, ImageSize -> 210 ] },
    { VertexList[ paired ] === VertexList[ legacy ], EdgeList[ paired ] === EdgeList[ legacy ],
      GraphEmbedding[ paired ] === GraphEmbedding[ legacy ], ImageSize /. Options[ paired ] } ],
  { True, True, True, 210 },
  TestID -> "ProtoSubstrate-pair-syntax-forwards-size-style-and-options"
]

VerificationTest[
  With[ { graph = ProtoSubstrate[ "SquareGridGraph", "KeepCoordinates" -> True, ImageSize -> 211 ] },
    { GraphQ[ graph ], VertexCount[ graph ] === VertexCount[ ProtoSubstrate[ { "SquareGridGraph", "Medium" } ] ],
      ImageSize /. Options[ graph ] } ],
  { True, True, 211 },
  TestID -> "ProtoSubstrate-default-size-with-options"
]

VerificationTest[
  ProtoSubstrateCode[ { "SquareGridGraph", { 4, 4 } }, "KeepCoordinates" -> True ] ===
    ProtoSubstrateCode[ "SquareGridGraph", { 4, 4 }, "KeepCoordinates" -> True ],
  True,
  TestID -> "ProtoSubstrateCode-pair-syntax"
]

VerificationTest[
  With[ { scene = ProtoScene[ PathGraph[ Range[ 3 ] ], { objectPoint }, { objectPoint == ProtoPoint[ 1 ] } ] },
    { RandomProtoSceneInstance[ scene, <| objectPoint -> 3 |> ],
      RandomProtoSceneInstance[ scene, <| objectPoint -> 99 |> ],
      RandomProtoSceneInstance[ scene, <| objectPoint -> 1 |>, "NextVertexFunction" -> ({} &) ][ "Parameters" ] } ],
  { {}, {}, { objectPoint -> 1 } },
  TestID -> "ProtoSceneObject-prebound-point-must-satisfy-construction"
]

VerificationTest[
  With[ { scene = ProtoScene[ { objectPoint, objectEnd },
      { { objectPoint, objectEnd } == ProtoSegment[ { 1, 2 }, { 3, 4 } ] } ] },
    RandomProtoSceneInstance[ scene, CompleteGraph[ 4 ], All, <| objectPoint -> 1, objectEnd -> 2 |> ] ],
  {},
  TestID -> "ProtoSceneObject-fully-fixed-tuple-must-belong-to-family"
]

VerificationTest[
  With[ { scene = ProtoScene[ PathGraph[ Range[ 3 ] ], { objectPoint, objectEnd },
      { objectPoint == ProtoPoint[ 1 ] } ] },
    { RandomProtoSceneInstance[ scene ], RandomProtoSceneInstance[ scene, "Steps" -> 99 ],
      RandomProtoSceneInstance[ scene, <| objectEnd -> 2 |> ][ "Parameters" ] } ],
  { {}, {}, { objectPoint -> 1, objectEnd -> 2 } },
  TestID -> "ProtoSceneObject-full-search-requires-external-parameters"
]

VerificationTest[
  With[ { scene = ProtoScene[ PathGraph[ Range[ 3 ] ], { objectPoint, objectEnd, objectSegment },
      { objectPoint == ProtoPoint[ 1 ], ProtoSceneStep[ { objectEnd == ProtoPoint[ 3 ] }, "end" ],
        objectSegment == ProtoSegment[ objectPoint, objectEnd ] } ] },
    { scene[ "Labels" ], RandomProtoSceneInstance[ scene, "Steps" -> 1 ][ "Parameters" ],
      RandomProtoSceneInstance[ scene ][ "Parameters" ] } ],
  { { None, "end", None }, { objectPoint -> 1 },
    { objectPoint -> 1, objectEnd -> 3, objectSegment -> { 1, 2, 3 } } },
  TestID -> "ProtoSceneObject-mixed-constructions-follow-written-steps"
]

VerificationTest[
  { MatchQ[ ProtoScene[ { objectPoint }, { objectPoint == ProtoPoint[ 1 ], objectPoint == ProtoPoint[ 2 ] } ],
      ProtoScene[ _List, _List ] ],
    MatchQ[ ProtoScene[ { objectPoint, objectEnd },
      { ProtoSceneStep[ { { objectPoint, objectEnd } == ProtoSegment[ 1, 2 ] } ], objectEnd == ProtoPoint[ 3 ] } ],
      ProtoScene[ _List, _List ] ] },
  { True, True },
  TestID -> "ProtoSceneObject-duplicate-and-overlapping-targets-remain-unevaluated"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 3 ] ],
      scene = ProtoScene[ { objectPoint }, { objectPoint == ProtoBall[ 2, 1 ] } ] },
    Table[ ProtoSceneInstance[ #, objectPoint ] & /@
      RandomProtoSceneInstance[ scene, g, All, <| objectPoint -> value |> ],
      { value, { { 3, 2, 1 }, { 1, 2 } } } ] ],
  { { { 3, 2, 1 } }, { } },
  TestID -> "ProtoSceneObject-prebound-ball-preserves-representative"
]

VerificationTest[
  With[ { g = Graph[ Range[ 6 ], Join[ UndirectedEdge @@@ Subsets[ Range[ 2, 5 ], { 2 } ],
      UndirectedEdge[ 1, # ] & /@ Range[ 2, 5 ], UndirectedEdge[ 6, # ] & /@ Range[ 2, 5 ] ] ],
      scene = ProtoScene[ { objectPoint }, { objectPoint == ProtoCircle[ 1, 1 ] } ],
      w = { 2, 5, 4, 3 } },
    Table[ ProtoSceneInstance[ #, objectPoint ] & /@
      RandomProtoSceneInstance[ scene, g, All, <| objectPoint -> value |> ],
      { value, { w, RotateLeft[ w ], Reverse[ w ], Most[ w ] } } ] ],
  { { { 2, 5, 4, 3 } }, { { 5, 4, 3, 2 } }, { { 3, 4, 5, 2 } }, { } },
  TestID -> "ProtoSceneObject-prebound-circle-modulo-rotation-and-reversal"
]

VerificationTest[
  With[ { g = CycleGraph[ 4 ],
      scene = ProtoScene[ { objectSegment }, { objectSegment == ProtoSegment[ 1, 3 ] } ],
      limited = ProtoScene[ { objectSegment }, { objectSegment == ProtoSegment[ 1, 3, "Branches" -> 0 ] } ] },
    { Length @ RandomProtoSceneInstance[ scene, g, All, <| objectSegment -> { 1, 2, 3 } |> ],
      RandomProtoSceneInstance[ scene, g, All, <| objectSegment -> { 3, 2, 1 } |> ],
      RandomProtoSceneInstance[ limited, g, All, <| objectSegment -> { 1, 2, 3 } |> ] } ],
  { 1, { }, { } },
  TestID -> "ProtoSceneObject-prebound-path-respects-order-and-branch-cap"
]

EndTestSection[]
