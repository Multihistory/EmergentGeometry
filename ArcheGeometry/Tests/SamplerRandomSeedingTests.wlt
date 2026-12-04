BeginTestSection[ "SamplerRandomSeeding" ]

samplerCalls = <|
  RandomArcheWorldline -> ( RandomArcheWorldline[ Graph[ { 1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4 } ], 1, 4, ## ] & ),
  RandomArcheTimelikeGeodesic -> ( RandomArcheTimelikeGeodesic[ Graph[ { 1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4 } ], 1, 4, ## ] & ),
  RandomArcheFutureLightCone -> ( RandomArcheFutureLightCone[ Graph[ { 1 -> 2, 1 -> 3 } ], 1, ## ] & ),
  RandomArchePastLightCone -> ( RandomArchePastLightCone[ Graph[ { 2 -> 1, 3 -> 1 } ], 1, ## ] & ),
  RandomArcheDeformation -> ( RandomArcheDeformation[ CycleGraph[ 4 ], ArcheDeformation[ { 1, 2 }, UpTo[ 2 ] ], ## ] & ),
  RandomArchePoint -> ( RandomArchePoint[ GridGraph[ { 4, 4 } ], 3, ## ] & ),
  RandomArcheSegment -> ( RandomArcheSegment[ GridGraph[ { 4, 4 } ], 1, 16, ## ] & ),
  RandomArcheInfiniteLine -> ( RandomArcheInfiniteLine[ GridGraph[ { 4, 4 } ], 6, 7, ## ] & ),
  RandomArcheInfiniteLine -> ( RandomArcheInfiniteLine[ GridGraph[ { 4, 4 } ], 6, 7, ## ] & ),
  RandomArcheHalfLine -> ( RandomArcheHalfLine[ GridGraph[ { 4, 4 } ], 6, 7, ## ] & ),
  RandomArcheHalfLine -> ( RandomArcheHalfLine[ GridGraph[ { 4, 4 } ], 6, 7, ## ] & ),
  RandomArcheParallel -> ( RandomArcheParallel[
    Graph[ { "a", "b", "s", "u", "v", "p", "t" }, Join[ { UndirectedEdge[ "a", "b" ] },
      Flatten @ Table[ UndirectedEdge[ x, y ], { x, { "a", "b" } }, { y, { "s", "u", "v", "p", "t" } } ],
      { UndirectedEdge[ "s", "u" ], UndirectedEdge[ "s", "v" ], UndirectedEdge[ "u", "p" ], UndirectedEdge[ "v", "p" ], UndirectedEdge[ "p", "t" ] } ] ],
    { "a", "b" }, "p", ## ] & ),
  RandomArcheCircle -> ( RandomArcheCircle[ GridGraph[ { 7, 7 } ], ArcheCircle[ 25, { 1, 3 } ], ## ] & ),
  RandomArcheCircleThrough -> ( RandomArcheCircleThrough[ GridGraph[ { 7, 7 } ], ArcheCircleThrough[ { 11 }, ArcheCircle[ 25, { 1, 3 } ] ], ## ] & ),
  RandomArcheArc -> ( RandomArcheArc[ GridGraph[ { 7, 7 } ], ArcheArc[ 25, { 11, 39 }, "RadiusDelta" -> { 1, 1 } ], ## ] & ),
  RandomArcheEllipse -> ( RandomArcheEllipse[ GridGraph[ { 5, 5 } ], { 12, 14 }, { 4, 6 }, ## ] & ),
  RandomArchePlane -> ( RandomArchePlane[ GridGraph[ { 7, 7 } ], ArchePlane[ 9, 41 ], ## ] & ),
  RandomArcheRegularPolygon -> ( RandomArcheRegularPolygon[ GridGraph[ { 5, 5 } ], { 2 }, 4, ## ] & ),
  RandomArcheSphere -> ( RandomArcheSphere[ GridGraph[ { 4, 4 } ], 6, { 1, 2 }, 1, Properties -> { "Separating", "Connected" }, ## ] & ),
  RandomArcheMidpoint -> ( RandomArcheMidpoint[ CycleGraph[ 4 ], 1, 3, ## ] & ),
  RandomArcheRegionNearest -> ( RandomArcheRegionNearest[ CycleGraph[ 4 ], { 1, 3 }, 2, ## ] & ),
  RandomArcheWalk -> ( RandomArcheWalk[ GridGraph[ { 4, 4 } ], 1, { 6 }, Properties -> { "Simple" }, ## ] & ),
  RandomArcheGeodesic -> ( RandomArcheGeodesic[ GridGraph[ { 4, 4 } ], 1, Infinity, ## ] & ),
  RandomBallCover -> ( RandomBallCover[ PathGraph[ Range[ 4 ] ], ## ] & ),
  RandomDisplacement -> ( RandomDisplacement[ GridGraph[ { 4, 4 } ], ## ] & ),
  RandomArcheFiberedGraph -> ( RandomArcheFiberedGraph[ CycleGraph[ 4 ], "VerticalVertexCount" -> { 2, 4 }, "VerticalEdgeCount" -> 3, ## ] & ),
  RandomArcheFibration -> ( RandomArcheFibration[ Graph[ Range[ 6 ], { } ], "VerticalVertices" -> { 3, 5 }, ## ] & ),
  RandomArcheSection -> ( RandomArcheSection[ ArcheFiberedGraph[ Graph[ Range[ 8 ], { } ], i |-> Ceiling[ i / 2 ] ], ## ] & ),
  RandomArcheConnection -> ( RandomArcheConnection[ ArcheFiberedGraph[ CompleteGraph[ 4 ], <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ], ## ] & )
|>;

VerificationTest[
  Sort @ Keys @ samplerCalls === Sort @ DeleteCases[
    Select[ Names[ "ArcheGeometry`Random*" ], StringStartsQ[ #, "Random" ] & ] /. s_String :> Symbol[ s ],
    RandomArcheSceneInstance ],
  True,
  TestID -> "SamplerRandomSeeding-every-sampler-is-covered"
]

VerificationTest[
  Union[ RandomSeeding /. Options[ # ] & /@ Append[ Keys @ samplerCalls, RandomArcheSceneInstance ] ],
  { Automatic },
  TestID -> "SamplerRandomSeeding-default-is-Automatic"
]

VerificationTest[
  Select[ Keys @ samplerCalls, sampler |-> With[ { call = samplerCalls @ sampler },
    ! AllTrue[ { 41, "seed" }, seed |->
      BlockRandom[ call[ RandomSeeding -> seed ], RandomSeeding -> 17 ] ===
        BlockRandom[ call[ RandomSeeding -> seed ], RandomSeeding -> 29 ] ] ] ],
  { },
  TestID -> "SamplerRandomSeeding-integer-and-string-seeds-ignore-ambient-state"
]

VerificationTest[
  Select[ Keys @ samplerCalls, sampler |-> With[ { call = samplerCalls @ sampler },
    call[ RandomSeeding -> 5 ] =!= BlockRandom[ call[ RandomSeeding -> None ], RandomSeeding -> 5 ] ] ],
  { },
  TestID -> "SamplerRandomSeeding-integer-seed-is-the-SeedRandom-stream"
]

VerificationTest[
  Select[ Keys @ samplerCalls, sampler |-> With[ { call = samplerCalls @ sampler,
      state = BlockRandom[ $RandomGeneratorState, RandomSeeding -> 13 ] },
    ! AllTrue[ { Automatic, 41, "seed", Inherited, state }, seed |->
      BlockRandom[ call[ RandomSeeding -> seed ]; $RandomGeneratorState, RandomSeeding -> 17 ] ===
        BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] ] ] ],
  { },
  TestID -> "SamplerRandomSeeding-every-setting-restores-the-outer-state"
]

VerificationTest[
  Select[ Keys @ samplerCalls, sampler |-> With[ { call = samplerCalls @ sampler },
    BlockRandom[ { call[ RandomSeeding -> Inherited ], call[ RandomSeeding -> Inherited ] }, RandomSeeding -> 7 ] =!=
      { #, # } & @ BlockRandom[ call[ RandomSeeding -> None ], RandomSeeding -> 7 ] ] ],
  { },
  TestID -> "SamplerRandomSeeding-Inherited-is-a-local-snapshot"
]

VerificationTest[
  Select[ { RandomArcheWorldline, RandomArcheTimelikeGeodesic, RandomArcheFutureLightCone, RandomArchePastLightCone, RandomArchePoint, RandomArcheSegment, RandomArcheInfiniteLine, RandomArcheInfiniteLine, RandomArcheArc, RandomArchePlane,
      RandomArcheRegularPolygon, RandomArcheSphere, RandomArcheWalk, RandomArcheGeodesic, RandomDisplacement,
      RandomArcheFiberedGraph, RandomArcheFibration, RandomArcheSection },
    sampler |-> With[ { call = samplerCalls @ sampler },
      Length @ DeleteDuplicates @ Table[ BlockRandom[ SeedRandom[ 1 ]; call[ ] ], 20 ] == 1 ] ],
  { },
  TestID -> "SamplerRandomSeeding-Automatic-is-independent-of-SeedRandom"
]

VerificationTest[
  Select[ { RandomArcheWorldline, RandomArcheTimelikeGeodesic, RandomArcheFutureLightCone, RandomArchePastLightCone, RandomArchePoint, RandomArcheSegment, RandomArcheInfiniteLine, RandomArcheInfiniteLine, RandomArcheArc, RandomArchePlane,
      RandomArcheRegularPolygon, RandomArcheSphere, RandomArcheWalk, RandomArcheGeodesic, RandomDisplacement,
      RandomArcheFiberedGraph, RandomArcheFibration, RandomArcheSection },
    sampler |-> With[ { call = samplerCalls @ sampler },
      BlockRandom[ call[ RandomSeeding -> None ]; $RandomGeneratorState, RandomSeeding -> 17 ] ===
        BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] ] ],
  { },
  TestID -> "SamplerRandomSeeding-None-draws-from-the-ambient-stream"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { RandomArchePoint[ g, 3, RandomSeeding -> 2, RandomSeeding -> 9 ] === RandomArchePoint[ g, 3, RandomSeeding -> 2 ],
      MatchQ[ RandomArchePoint[ g, -1, RandomSeeding -> 2 ], HoldPattern[ RandomArchePoint[ _Graph, -1, RandomSeeding -> 2 ] ] ] } ],
  { True, True },
  TestID -> "SamplerRandomSeeding-first-seed-wins-and-unknown-options"
]

EndTestSection[ ]
