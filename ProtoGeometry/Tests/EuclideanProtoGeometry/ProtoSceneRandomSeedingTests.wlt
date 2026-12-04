BeginTestSection[ "ProtoSceneRandomSeeding" ]

VerificationTest[
  RandomSeeding /. Options[ RandomProtoSceneInstance ],
  Automatic,
  TestID -> "RandomProtoSceneInstance-standard-RandomSeeding-default"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
    AllTrue[ { 41, "scene-seed" }, seed |->
      BlockRandom[ RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> seed ], RandomSeeding -> 17 ] ===
        BlockRandom[ RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> seed ], RandomSeeding -> 29 ] ] ],
  True,
  TestID -> "RandomProtoSceneInstance-explicit-integer-string-seeds-ignore-ambient-state"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ],
      state = BlockRandom[ $RandomGeneratorState, RandomSeeding -> 41 ] },
    RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> state ] ===
      RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> state ] &&
      Head @ RandomProtoSceneInstance[ scene, graph, RandomSeeding -> state ] === ProtoSceneInstance ],
  True,
  TestID -> "RandomProtoSceneInstance-saved-RandomGeneratorState-reproducible"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ],
      state = BlockRandom[ $RandomGeneratorState, RandomSeeding -> 13 ] },
    AllTrue[ { Automatic, 41, "scene-seed", Inherited, state }, seed |->
      BlockRandom[
        RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> seed ]; $RandomGeneratorState,
        RandomSeeding -> 17 ] === BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] ] ],
  True,
  TestID -> "RandomProtoSceneInstance-all-seeding-settings-preserve-outer-state"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
    BlockRandom[
      With[ { first = RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> Inherited ] },
        first === RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> Inherited ] &&
          first === RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> $RandomGeneratorState ] ],
      RandomSeeding -> 41 ] ],
  True,
  TestID -> "RandomProtoSceneInstance-Inherited-is-a-restored-snapshot"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
    BlockRandom[
      RandomInteger[ 1000000, 7 ]; RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> Inherited ],
      RandomSeeding -> 41 ] ===
    BlockRandom[
      RandomInteger[ 1000000, 7 ];
      RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> $RandomGeneratorState ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "RandomProtoSceneInstance-Inherited-uses-current-advanced-state"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
    AllTrue[ { Automatic, 41, "scene-seed", Inherited }, seed |->
      ( ProtoSceneInstance[ #, p ] & /@ RandomProtoSceneInstance[ scene, graph, All, RandomSeeding -> seed ] ) === Range[ 5 ] &&
        ProtoSceneInstance[ RandomProtoSceneInstance[ scene, graph, "NextVertexFunction" -> Identity,
          RandomSeeding -> seed ], p ] === 1 ] ],
  True,
  TestID -> "RandomProtoSceneInstance-All-and-Identity-ignore-seeding"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q, r }, { p == ProtoPoint[], q == ProtoPoint[], r == ProtoPoint[] } ],
      graph = PathGraph[ Range[ 5 ] ] },
    With[ { observed = Reap[ RandomProtoSceneInstance[ scene, graph,
        "NextVertexFunction" -> ( #[[ Sow[ RandomSample[ Range[ Length[ # ] ] ] ] ]] & ), RandomSeeding -> 41 ] ] },
      Head[ First[ observed ] ] === ProtoSceneInstance &&
        Last[ observed ] === { BlockRandom[ Table[ RandomSample[ Range[ 5 ] ], 3 ], RandomSeeding -> 41 ] } ] ],
  True,
  TestID -> "RandomProtoSceneInstance-callbacks-share-one-stream-across-constructions"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q, r }, { p == ProtoPoint[], q == ProtoPoint[], r == ProtoPoint[] } ],
      graph = PathGraph[ Range[ 5 ] ] },
    With[ { observed = Reap[ RandomProtoSceneInstance[ scene, graph,
        "NextVertexFunction" -> ( candidates |-> ( Sow[ RandomProtoPoint[ graph, ProtoPoint[], RandomSeeding -> None ] ]; candidates ) ), RandomSeeding -> 41 ] ] },
      Head[ First[ observed ] ] === ProtoSceneInstance &&
        Last[ observed ] === { BlockRandom[ Table[ RandomProtoPoint[ graph, ProtoPoint[], RandomSeeding -> None ], 3 ], RandomSeeding -> 41 ] } ] ],
  True,
  TestID -> "RandomProtoSceneInstance-nested-named-samplers-use-scene-stream"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
    With[ { instances = RandomProtoSceneInstance[ scene, graph, All,
        "NextVertexFunction" -> ( RandomSample[ #, UpTo[ 2 ] ] & ), RandomSeeding -> 41 ] },
      Length[ instances ] === 4 && DuplicateFreeQ[ instances ] &&
        instances === RandomProtoSceneInstance[ scene, graph, All,
          "NextVertexFunction" -> ( RandomSample[ #, UpTo[ 2 ] ] & ), RandomSeeding -> 41 ] ] ],
  True,
  TestID -> "RandomProtoSceneInstance-stochastic-pruning-All-seed-reproducible"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[], p > 3 } ], graph = PathGraph[ Range[ 3 ] ] },
    With[ { observed = Reap[ RandomProtoSceneInstance[ scene, graph, <| p -> 1 |>,
        "NextVertexFunction" -> ( candidates |-> ( Sow[ "Visited" ]; candidates ) ), RandomSeeding -> 41 ] ] },
      observed === { { }, { } } ] ],
  True,
  TestID -> "RandomProtoSceneInstance-rejected-root-never-visits-stochastic-callback"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == UnknownConstruction[ p ] } ],
      graph = PathGraph[ Range[ 3 ] ] },
    { Head @ RandomProtoSceneInstance[ scene, graph, RandomSeeding -> 41 ],
      BlockRandom[ RandomProtoSceneInstance[ scene, graph, RandomSeeding -> Inherited ]; $RandomGeneratorState,
        RandomSeeding -> 17 ] === BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] } ],
  { RandomProtoSceneInstance, True },
  TestID -> "RandomProtoSceneInstance-unsupported-call-unevaluated-preserves-state"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 3 ] ] },
    With[ { observed = BlockRandom[
        Reap[ RandomProtoSceneInstance[ scene, graph, All,
          "NextVertexFunction" :> ( Sow[ RandomInteger[ 1000000 ], "OptionEvaluation" ]; Identity ),
          RandomSeeding -> 41 ], "OptionEvaluation" ], RandomSeeding -> 17 ] },
      Length[ First[ observed ] ] === 3 &&
        Last[ observed ] === { { BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ] } } ] ],
  True,
  TestID -> "RandomProtoSceneInstance-delayed-next-function-evaluated-once-in-scene-stream"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 3 ] ] },
    BlockRandom[
      RandomProtoSceneInstance[ scene, graph, All,
        "NextVertexFunction" :> ( RandomInteger[ 1000000 ]; Identity ), RandomSeeding -> 41 ]; $RandomGeneratorState,
      RandomSeeding -> 17 ] === BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] ],
  True,
  TestID -> "RandomProtoSceneInstance-delayed-next-function-preserves-outer-state"
]

EndTestSection[]
