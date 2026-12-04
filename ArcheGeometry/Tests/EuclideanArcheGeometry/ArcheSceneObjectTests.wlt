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
  TestID -> "InfraSceneObject-retains-head-substrate-hypotheses-and-steps"
]

VerificationTest[
  { objectScene[ "Parameters" ], objectInstance[ "Parameters" ] },
  { { objectPoint, objectEnd, objectSegment },
    { objectPoint -> 1, objectEnd -> 5, objectSegment -> { 1, 2, 3, 4, 5 } } },
  TestID -> "InfraSceneObject-parameters-in-declaration-order"
]

VerificationTest[
  { MemberQ[ objectScene[ "Properties" ], "Graphics" ],
    ContainsAll[ objectInstance[ "Properties" ], { "Graphics", "Parameters", "Substrate", "Hypotheses", "Properties" } ],
    Head[ objectInstance[ "unknown" ] ] },
  { False, True, objectInstance },
  TestID -> "InfraSceneObject-supported-and-unknown-properties"
]

VerificationTest[
  ArcheSceneInstance[ objectInstance, { objectPoint, objectSegment } ],
  { 1, { 1, 2, 3, 4, 5 } },
  TestID -> "InfraSceneObject-compatibility-accessor"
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
  TestID -> "InfraSceneObject-seeding-counts-shortage-and-zero"
]

VerificationTest[
  With[ { partial = RandomArcheSceneInstance[ objectScene, "Steps" -> 1 ] },
    { partial[ "Parameters" ], RandomArcheSceneInstance[ partial ][ "Parameters" ],
      RandomArcheSceneInstance[ objectScene, <| objectEnd -> 5 |> ][ "Parameters" ] } ],
  { { objectPoint -> 1, objectEnd -> 5 }, objectInstance[ "Parameters" ], objectInstance[ "Parameters" ] },
  TestID -> "InfraSceneObject-partial-bindings-continuation-and-init"
]

VerificationTest[
  With[ { scene = ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint },
      { objectPoint == ArchePoint[], ArcheDistance[ objectPoint, 1 ] > 10 } ] },
    RandomArcheSceneInstance[ scene ] ],
  {},
  TestID -> "InfraSceneObject-impossible-assertion"
]

VerificationTest[
  { MatchQ[ ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint }, { ArcheObjectUnknownQ[ objectPoint ] } ],
      ArcheScene[ _Graph, _List, _List ] ],
    Head[ RandomArcheSceneInstance[ ArcheScene[ PathGraph[ Range[ 3 ] ], { objectPoint },
      { objectPoint == objectUnknown[ 1 ] } ] ] ] },
  { True, RandomArcheSceneInstance },
  TestID -> "InfraSceneObject-unsupported-construction-stays-unevaluated"
]

VerificationTest[
  With[ { legacy = ArcheScene[ { objectPoint }, { objectPoint == ArchePoint[ 1 ] } ] },
    { Head[ RandomArcheSceneInstance[ legacy, PathGraph[ Range[ 3 ] ] ] ],
      ArcheSceneInstance[ RandomArcheSceneInstance[ legacy, PathGraph[ Range[ 3 ] ] ], objectPoint ] } ],
  { ArcheSceneInstance, 1 },
  TestID -> "InfraSceneObject-legacy-sampler-retains-return-type"
]

VerificationTest[
  { GraphQ[ objectInstance[ "Graphics" ] ], GraphQ[ ArcheScenePlot[ objectInstance, { objectSegment } ] ],
    ImageSize /. Options[ objectInstance[ "Graphics", ImageSize -> 321 ] ] },
  { True, True, 321 },
  TestID -> "InfraSceneObject-graphics-and-display-selection-options"
]

VerificationTest[
  With[ { partial = RandomArcheSceneInstance[ objectScene, "Steps" -> 1 ] },
    GraphQ[ partial[ "Graphics" ] ] ],
  True,
  TestID -> "InfraSceneObject-partial-instance-renders-bound-objects"
]

VerificationTest[
  Block[ { ArcheSubstrateHighlight },
    ArcheSubstrateHighlight[ _Graph, objects_, ___ ] := objects;
    ArcheScenePlot[ objectInstance, { objectSegment } ] ],
  { ArcheWalk[ { 1, 2, 3, 4, 5 } ] },
  TestID -> "InfraSceneObject-graphics-draws-saved-path"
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
  TestID -> "InfraSceneObject-structured-vertex-labels"
]

VerificationTest[
  Block[ { RandomArcheSceneInstance },
    RandomArcheSceneInstance[ ___ ] := Throw[ "resampled" ];
    Catch[ { GraphQ[ objectInstance[ "Graphics" ] ],
      MatchQ[ ToBoxes[ objectInstance, StandardForm ], _InterpretationBox ],
      MatchQ[ ToBoxes[ objectInstance, TraditionalForm ], FormBox[ _InterpretationBox, TraditionalForm ] ],
      FreeQ[ ToBoxes[ objectInstance, StandardForm ], _MakeBoxes ] } ] ],
  { True, True, True, True },
  TestID -> "InfraSceneObject-rendering-and-boxing-do-not-sample"
]

VerificationTest[
  With[ { saved = objectInstance },
    Extract[ MakeBoxes[ saved, StandardForm ], { 2 }, HoldComplete ] === HoldComplete[ saved ] ],
  True,
  TestID -> "InfraSceneObject-boxes-preserve-exact-interpretation"
]

VerificationTest[
  SeedRandom[ 345 ];
  With[ { expected = RandomInteger[ 10^6, 6 ] },
    SeedRandom[ 345 ];
    objectInstance[ "Graphics" ];
    ToBoxes[ objectInstance, StandardForm ];
    RandomInteger[ 10^6, 6 ] === expected ],
  True,
  TestID -> "InfraSceneObject-rendering-preserves-random-state"
]

VerificationTest[
  FreeQ[ ArcheSceneViewer[ objectInstance ], $Failed ],
  True,
  TestID -> "InfraSceneObject-bound-viewer-constructs"
]

VerificationTest[
  With[ { paired = ArcheSubstrate[ { "SquareGridGraph", { 4, 4 } }, "Default",
        "KeepCoordinates" -> True, ImageSize -> 210 ],
      legacy = ArcheSubstrate[ "SquareGridGraph", { 4, 4 }, "Default",
        "KeepCoordinates" -> True, ImageSize -> 210 ] },
    { VertexList[ paired ] === VertexList[ legacy ], EdgeList[ paired ] === EdgeList[ legacy ],
      GraphEmbedding[ paired ] === GraphEmbedding[ legacy ], ImageSize /. Options[ paired ] } ],
  { True, True, True, 210 },
  TestID -> "InfraSubstrate-pair-syntax-forwards-size-style-and-options"
]

VerificationTest[
  With[ { graph = ArcheSubstrate[ "SquareGridGraph", "KeepCoordinates" -> True, ImageSize -> 211 ] },
    { GraphQ[ graph ], VertexCount[ graph ] === VertexCount[ ArcheSubstrate[ { "SquareGridGraph", "Medium" } ] ],
      ImageSize /. Options[ graph ] } ],
  { True, True, 211 },
  TestID -> "InfraSubstrate-default-size-with-options"
]

VerificationTest[
  ArcheSubstrateCode[ { "SquareGridGraph", { 4, 4 } }, "KeepCoordinates" -> True ] ===
    ArcheSubstrateCode[ "SquareGridGraph", { 4, 4 }, "KeepCoordinates" -> True ],
  True,
  TestID -> "InfraSubstrateCode-pair-syntax"
]

EndTestSection[]
