BeginTestSection[ "ArcheSceneObject" ]

ClearAll[ objectPoint, objectEnd, objectSegment, objectUnknown, objectVertex ]

objectScene = ArcheScene[
  PathGraph[ Range[ 5 ] ],
  { objectPoint, objectEnd, objectSegment },
  {
    ArcheSceneStep[ { objectPoint == ArchePoint[ 1 ], objectEnd == ArchePoint[ 5 ] }, "points" ],
    ArcheSceneStep[ { objectSegment == ArcheSegment[ objectPoint, objectEnd ] }, "segment" ]
  }
];

objectInstance = RandomArcheSceneInstance[ objectScene, RandomSeeding -> 7 ];

VerificationTest[
  { Head[ objectInstance ], objectInstance[ "Substrate" ] === objectScene[ "Substrate" ],
    objectInstance[ "Hypotheses" ] === objectScene[ "Hypotheses" ], objectInstance[ "Labels" ] },
  { ArcheScene, True, True, { "points", "segment" } },
  TestID -> "ArcheSceneObject-retains-head-substrate-hypotheses-and-steps"
]

VerificationTest[
  { objectScene[ "Parameters" ], objectInstance[ "Parameters" ] },
  { { objectPoint, objectEnd, objectSegment },
    { objectPoint -> 1, objectEnd -> 5, objectSegment -> { 1, 2, 3, 4, 5 } } },
  TestID -> "ArcheSceneObject-parameters-in-declaration-order"
]

VerificationTest[
  { MemberQ[ objectScene[ "Properties" ], "Graphics" ],
    ContainsAll[ objectInstance[ "Properties" ], { "Graphics", "Parameters", "Substrate", "Hypotheses", "Properties" } ],
    Head[ objectInstance[ "unknown" ] ] },
  { False, True, objectInstance },
  TestID -> "ArcheSceneObject-supported-and-unknown-properties"
]

VerificationTest[
  ArcheSceneInstance[ objectInstance, { objectPoint, objectSegment } ],
  { 1, { 1, 2, 3, 4, 5 } },
  TestID -> "ArcheSceneObject-compatibility-accessor"
]

VerificationTest[
  With[ { scene = ArcheScene[ CycleGraph[ 4 ], { objectPoint }, { objectPoint == ArchePoint[] } ] },
    { RandomArcheSceneInstance[ scene, RandomSeeding -> 17 ][ "Parameters" ] ===
        RandomArcheSceneInstance[ scene, RandomSeeding -> 17 ][ "Parameters" ],
      Length[ RandomArcheSceneInstance[ scene, All ] ],
      Head /@ RandomArcheSceneInstance[ scene, 2 ],
      RandomArcheSceneInstance[ scene, 5 ],
      RandomArcheSceneInstance[ scene, 0 ],
      RandomArcheSceneInstance[ scene, UpTo[ 0 ] ],
      Length[ RandomArcheSceneInstance[ scene, UpTo[ 10 ] ] ] } ],
  { True, 4, { ArcheScene, ArcheScene }, {}, {}, {}, 4 },
  TestID -> "ArcheSceneObject-seeding-counts-shortage-and-zero"
]

VerificationTest[
  With[ { partial = RandomArcheSceneInstance[ objectScene, "Steps" -> 1 ] },
    { partial[ "Parameters" ], RandomArcheSceneInstance[ partial ][ "Parameters" ],
      RandomArcheSceneInstance[ objectScene, <| objectEnd -> 5 |> ][ "Parameters" ] } ],
  { { objectPoint -> 1, objectEnd -> 5 }, objectInstance[ "Parameters" ], objectInstance[ "Parameters" ] },
  TestID -> "ArcheSceneObject-partial-bindings-continuation-and-init"
]

VerificationTest[
  With[ { scene = ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint },
      { objectPoint == ArchePoint[], ArcheDistance[ objectPoint, 1 ] > 10 } ] },
    RandomArcheSceneInstance[ scene ] ],
  {},
  TestID -> "ArcheSceneObject-impossible-assertion"
]

VerificationTest[
  { MatchQ[ ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint }, { ArcheObjectUnknownQ[ objectPoint ] } ],
      ArcheScene[ _Graph, _List, _List ] ],
    Head[ RandomArcheSceneInstance[ ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint },
      { objectPoint == objectUnknown[ 1 ] } ] ] ] },
  { True, RandomArcheSceneInstance },
  TestID -> "ArcheSceneObject-unsupported-construction-stays-unevaluated"
]

VerificationTest[
  With[ { legacy = ArcheScene[ { objectPoint }, { objectPoint == ArchePoint[ 1 ] } ] },
    { Head[ RandomArcheSceneInstance[ legacy, PathGraph[ Range[ 3 ] ] ] ],
      ArcheSceneInstance[ RandomArcheSceneInstance[ legacy, PathGraph[ Range[ 3 ] ] ], objectPoint ] } ],
  { ArcheSceneInstance, 1 },
  TestID -> "ArcheSceneObject-legacy-sampler-retains-return-type"
]

VerificationTest[
  { GraphQ[ objectInstance[ "Graphics" ] ], GraphQ[ ArcheScenePlot[ objectInstance, { objectSegment } ] ],
    ImageSize /. Options[ objectInstance[ "Graphics", ImageSize -> 321 ] ] },
  { True, True, 321 },
  TestID -> "ArcheSceneObject-graphics-and-display-selection-options"
]

VerificationTest[
  With[ { partial = RandomArcheSceneInstance[ objectScene, "Steps" -> 1 ] },
    GraphQ[ partial[ "Graphics" ] ] ],
  True,
  TestID -> "ArcheSceneObject-partial-instance-renders-bound-objects"
]

VerificationTest[
  Block[ { ArcheSubstrateHighlight },
    ArcheSubstrateHighlight[ _Graph, objects_, ___ ] := objects;
    ArcheScenePlot[ objectInstance, { objectSegment } ] ],
  { ArcheWalk[ { 1, 2, 3, 4, 5 } ] },
  TestID -> "ArcheSceneObject-graphics-draws-saved-path"
]

VerificationTest[
  With[ { scene = ArcheScene[ Graph[ { { 1, 2 }, objectVertex[ 1 ], 3 },
        { { 1, 2 } <-> objectVertex[ 1 ], objectVertex[ 1 ] <-> 3 } ],
      { objectPoint, objectEnd, objectSegment },
      { objectPoint == ArchePoint[ { 1, 2 } ], objectEnd == ArchePoint[ 3 ],
        objectSegment == ArcheSegment[ objectPoint, objectEnd ] } ] },
    { instance = RandomArcheSceneInstance[ scene ] },
    { ArcheSceneInstance[ instance, objectPoint ], GraphQ[ instance[ "Graphics" ] ] } ],
  { { 1, 2 }, True },
  TestID -> "ArcheSceneObject-structured-vertex-labels"
]

VerificationTest[
  Block[ { RandomArcheSceneInstance },
    RandomArcheSceneInstance[ ___ ] := Throw[ "resampled" ];
    Catch[ { GraphQ[ objectInstance[ "Graphics" ] ],
      MatchQ[ ToBoxes[ objectInstance, StandardForm ], _InterpretationBox ],
      MatchQ[ ToBoxes[ objectInstance, TraditionalForm ], FormBox[ _InterpretationBox, TraditionalForm ] ],
      FreeQ[ ToBoxes[ objectInstance, StandardForm ], _MakeBoxes ] } ] ],
  { True, True, True, True },
  TestID -> "ArcheSceneObject-rendering-and-boxing-do-not-sample"
]

VerificationTest[
  With[ { saved = objectInstance },
    Extract[ MakeBoxes[ saved, StandardForm ], { 2 }, HoldComplete ] === HoldComplete[ saved ] ],
  True,
  TestID -> "ArcheSceneObject-boxes-preserve-exact-interpretation"
]

VerificationTest[
  SeedRandom[ 345 ];
  With[ { expected = RandomInteger[ 10^6, 6 ] },
    SeedRandom[ 345 ];
    objectInstance[ "Graphics" ];
    ToBoxes[ objectInstance, StandardForm ];
    RandomInteger[ 10^6, 6 ] === expected ],
  True,
  TestID -> "ArcheSceneObject-rendering-preserves-random-state"
]

VerificationTest[
  FreeQ[ ArcheSceneViewer[ objectInstance ], $Failed ],
  True,
  TestID -> "ArcheSceneObject-bound-viewer-constructs"
]

VerificationTest[
  With[ { paired = ArcheSubstrate[ { "SquareGridGraph", { 4, 4 } }, "Default",
        "KeepCoordinates" -> True, ImageSize -> 210 ],
      legacy = ArcheSubstrate[ "SquareGridGraph", { 4, 4 }, "Default",
        "KeepCoordinates" -> True, ImageSize -> 210 ] },
    { VertexList[ paired ] === VertexList[ legacy ], EdgeList[ paired ] === EdgeList[ legacy ],
      GraphEmbedding[ paired ] === GraphEmbedding[ legacy ], ImageSize /. Options[ paired ] } ],
  { True, True, True, 210 },
  TestID -> "ArcheSubstrate-pair-syntax-forwards-size-style-and-options"
]

VerificationTest[
  With[ { graph = ArcheSubstrate[ "SquareGridGraph", "KeepCoordinates" -> True, ImageSize -> 211 ] },
    { GraphQ[ graph ], VertexCount[ graph ] === VertexCount[ ArcheSubstrate[ { "SquareGridGraph", "Medium" } ] ],
      ImageSize /. Options[ graph ] } ],
  { True, True, 211 },
  TestID -> "ArcheSubstrate-default-size-with-options"
]

VerificationTest[
  ArcheSubstrateCode[ { "SquareGridGraph", { 4, 4 } }, "KeepCoordinates" -> True ] ===
    ArcheSubstrateCode[ "SquareGridGraph", { 4, 4 }, "KeepCoordinates" -> True ],
  True,
  TestID -> "ArcheSubstrateCode-pair-syntax"
]

VerificationTest[
  With[ { scene = ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint }, { objectPoint == ArchePoint[ 1 ] } ] },
    { RandomArcheSceneInstance[ scene, <| objectPoint -> 3 |> ],
      RandomArcheSceneInstance[ scene, <| objectPoint -> 99 |> ],
      RandomArcheSceneInstance[ scene, <| objectPoint -> 1 |>, "NextVertexFunction" -> ({} &) ][ "Parameters" ] } ],
  { {}, {}, { objectPoint -> 1 } },
  TestID -> "ArcheSceneObject-prebound-point-must-satisfy-construction"
]

VerificationTest[
  With[ { scene = ArcheScene[ { objectPoint, objectEnd },
      { { objectPoint, objectEnd } == ArcheSegment[ { 1, 2 }, { 3, 4 } ] } ] },
    RandomArcheSceneInstance[ scene, CompleteGraph[ 4 ], All, <| objectPoint -> 1, objectEnd -> 2 |> ] ],
  {},
  TestID -> "ArcheSceneObject-fully-fixed-tuple-must-belong-to-family"
]

VerificationTest[
  With[ { scene = ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint, objectEnd },
      { objectPoint == ArchePoint[ 1 ] } ] },
    { RandomArcheSceneInstance[ scene ], RandomArcheSceneInstance[ scene, "Steps" -> 99 ],
      RandomArcheSceneInstance[ scene, <| objectEnd -> 2 |> ][ "Parameters" ] } ],
  { {}, {}, { objectPoint -> 1, objectEnd -> 2 } },
  TestID -> "ArcheSceneObject-full-search-requires-external-parameters"
]

VerificationTest[
  With[ { scene = ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint, objectEnd, objectSegment },
      { objectPoint == ArchePoint[ 1 ], ArcheSceneStep[ { objectEnd == ArchePoint[ 3 ] }, "end" ],
        objectSegment == ArcheSegment[ objectPoint, objectEnd ] } ] },
    { scene[ "Labels" ], RandomArcheSceneInstance[ scene, "Steps" -> 1 ][ "Parameters" ],
      RandomArcheSceneInstance[ scene ][ "Parameters" ] } ],
  { { None, "end", None }, { objectPoint -> 1 },
    { objectPoint -> 1, objectEnd -> 3, objectSegment -> { 1, 2, 3 } } },
  TestID -> "ArcheSceneObject-mixed-constructions-follow-written-steps"
]

VerificationTest[
  { MatchQ[ ArcheScene[ { objectPoint }, { objectPoint == ArchePoint[ 1 ], objectPoint == ArchePoint[ 2 ] } ],
      ArcheScene[ _List, _List ] ],
    MatchQ[ ArcheScene[ { objectPoint, objectEnd },
      { ArcheSceneStep[ { { objectPoint, objectEnd } == ArcheSegment[ 1, 2 ] } ], objectEnd == ArchePoint[ 3 ] } ],
      ArcheScene[ _List, _List ] ] },
  { True, True },
  TestID -> "ArcheSceneObject-duplicate-and-overlapping-targets-remain-unevaluated"
]

EndTestSection[]
