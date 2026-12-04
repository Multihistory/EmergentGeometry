BeginTestSection[ "SamplerRandomSeeding" ]

samplerCalls = <|
  RandomProtoWorldline -> ( RandomProtoWorldline[ Graph[ { 1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4 } ], 1, 4, ## ] & ),
  RandomProtoTimelikeGeodesic -> ( RandomProtoTimelikeGeodesic[ Graph[ { 1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4 } ], 1, 4, ## ] & ),
  RandomProtoFutureLightCone -> ( RandomProtoFutureLightCone[ Graph[ { 1 -> 2, 1 -> 3 } ], 1, ## ] & ),
  RandomProtoPastLightCone -> ( RandomProtoPastLightCone[ Graph[ { 2 -> 1, 3 -> 1 } ], 1, ## ] & ),
  RandomProtoDeformation -> ( RandomProtoDeformation[ CycleGraph[ 4 ], ProtoDeformation[ { 1, 2 }, UpTo[ 2 ] ], ## ] & ),
  RandomProtoPoint -> ( RandomProtoPoint[ GridGraph[ { 4, 4 } ], 3, ## ] & ),
  RandomProtoSegment -> ( RandomProtoSegment[ GridGraph[ { 4, 4 } ], 1, 16, ## ] & ),
  RandomProtoInfiniteLine -> ( RandomProtoInfiniteLine[ GridGraph[ { 4, 4 } ], 6, 7, ## ] & ),
  RandomProtoInfiniteLine -> ( RandomProtoInfiniteLine[ GridGraph[ { 4, 4 } ], 6, 7, ## ] & ),
  RandomProtoHalfLine -> ( RandomProtoHalfLine[ GridGraph[ { 4, 4 } ], 6, 7, ## ] & ),
  RandomProtoHalfLine -> ( RandomProtoHalfLine[ GridGraph[ { 4, 4 } ], 6, 7, ## ] & ),
  RandomProtoParallel -> ( RandomProtoParallel[
    Graph[ { "a", "b", "s", "u", "v", "p", "t" }, Join[ { UndirectedEdge[ "a", "b" ] },
      Flatten @ Table[ UndirectedEdge[ x, y ], { x, { "a", "b" } }, { y, { "s", "u", "v", "p", "t" } } ],
      { UndirectedEdge[ "s", "u" ], UndirectedEdge[ "s", "v" ], UndirectedEdge[ "u", "p" ], UndirectedEdge[ "v", "p" ], UndirectedEdge[ "p", "t" ] } ] ],
    { "a", "b" }, "p", ## ] & ),
  RandomProtoCircle -> ( RandomProtoCircle[ GridGraph[ { 7, 7 } ], ProtoCircle[ 25, { 1, 3 } ], ## ] & ),
  RandomProtoCircleThrough -> ( RandomProtoCircleThrough[ GridGraph[ { 7, 7 } ], ProtoCircleThrough[ { 11 }, ProtoCircle[ 25, { 1, 3 } ] ], ## ] & ),
  RandomProtoArc -> ( RandomProtoArc[ GridGraph[ { 7, 7 } ], ProtoArc[ 25, { 11, 39 }, "RadiusDelta" -> { 1, 1 } ], ## ] & ),
  RandomProtoEllipse -> ( RandomProtoEllipse[ GridGraph[ { 5, 5 } ], { 12, 14 }, { 4, 6 }, ## ] & ),
  RandomProtoPlane -> ( RandomProtoPlane[ GridGraph[ { 7, 7 } ], ProtoPlane[ 9, 41 ], ## ] & ),
  RandomProtoRegularPolygon -> ( RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 2 }, 4, ## ] & ),
  RandomProtoSphere -> ( RandomProtoSphere[ GridGraph[ { 4, 4 } ], 6, { 1, 2 }, 1, Properties -> { "Separating", "Connected" }, ## ] & ),
  RandomProtoMidpoint -> ( RandomProtoMidpoint[ CycleGraph[ 4 ], 1, 3, ## ] & ),
  RandomProtoRegionNearest -> ( RandomProtoRegionNearest[ CycleGraph[ 4 ], { 1, 3 }, 2, ## ] & ),
  RandomProtoWalk -> ( RandomProtoWalk[ GridGraph[ { 4, 4 } ], 1, { 6 }, Properties -> { "Simple" }, ## ] & ),
  RandomProtoGeodesic -> ( RandomProtoGeodesic[ GridGraph[ { 4, 4 } ], 1, Infinity, ## ] & ),
  RandomBallCover -> ( RandomBallCover[ PathGraph[ Range[ 4 ] ], ## ] & ),
  RandomDisplacement -> ( RandomDisplacement[ GridGraph[ { 4, 4 } ], ## ] & ),
  RandomProtoFiberedGraph -> ( RandomProtoFiberedGraph[ CycleGraph[ 4 ], "VerticalVertexCount" -> { 2, 4 }, "VerticalEdgeCount" -> 3, ## ] & ),
  RandomProtoFibration -> ( RandomProtoFibration[ Graph[ Range[ 6 ], { } ], "VerticalVertices" -> { 3, 5 }, ## ] & ),
  RandomProtoSection -> ( RandomProtoSection[ ProtoFiberedGraph[ Graph[ Range[ 8 ], { } ], i |-> Ceiling[ i / 2 ] ], ## ] & ),
  RandomProtoConnection -> ( RandomProtoConnection[ ProtoFiberedGraph[ CompleteGraph[ 4 ], <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ], ## ] & )
|>;

VerificationTest[
  Sort @ Keys @ samplerCalls === Sort @ DeleteCases[
    Select[ Names[ "ProtoGeometry`Random*" ], StringStartsQ[ #, "Random" ] & ] /. s_String :> Symbol[ s ],
    RandomProtoSceneInstance ],
  True,
  TestID -> "SamplerRandomSeeding-every-sampler-is-covered"
]

VerificationTest[
  Union[ RandomSeeding /. Options[ # ] & /@ Append[ Keys @ samplerCalls, RandomProtoSceneInstance ] ],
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
  Select[ { RandomProtoWorldline, RandomProtoTimelikeGeodesic, RandomProtoFutureLightCone, RandomProtoPastLightCone, RandomProtoPoint, RandomProtoSegment, RandomProtoInfiniteLine, RandomProtoInfiniteLine, RandomProtoArc, RandomProtoPlane,
      RandomProtoRegularPolygon, RandomProtoSphere, RandomProtoWalk, RandomProtoGeodesic, RandomDisplacement,
      RandomProtoFiberedGraph, RandomProtoFibration, RandomProtoSection },
    sampler |-> With[ { call = samplerCalls @ sampler },
      Length @ DeleteDuplicates @ Table[ BlockRandom[ SeedRandom[ 1 ]; call[ ] ], 20 ] == 1 ] ],
  { },
  TestID -> "SamplerRandomSeeding-Automatic-is-independent-of-SeedRandom"
]

VerificationTest[
  Select[ { RandomProtoWorldline, RandomProtoTimelikeGeodesic, RandomProtoFutureLightCone, RandomProtoPastLightCone, RandomProtoPoint, RandomProtoSegment, RandomProtoInfiniteLine, RandomProtoInfiniteLine, RandomProtoArc, RandomProtoPlane,
      RandomProtoRegularPolygon, RandomProtoSphere, RandomProtoWalk, RandomProtoGeodesic, RandomDisplacement,
      RandomProtoFiberedGraph, RandomProtoFibration, RandomProtoSection },
    sampler |-> With[ { call = samplerCalls @ sampler },
      BlockRandom[ call[ RandomSeeding -> None ]; $RandomGeneratorState, RandomSeeding -> 17 ] ===
        BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] ] ],
  { },
  TestID -> "SamplerRandomSeeding-None-draws-from-the-ambient-stream"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { RandomProtoPoint[ g, 3, RandomSeeding -> 2, RandomSeeding -> 9 ] === RandomProtoPoint[ g, 3, RandomSeeding -> 2 ],
      MatchQ[ RandomProtoPoint[ g, -1, RandomSeeding -> 2 ], HoldPattern[ RandomProtoPoint[ _Graph, -1, RandomSeeding -> 2 ] ] ] } ],
  { True, True },
  TestID -> "SamplerRandomSeeding-first-seed-wins-and-unknown-options"
]

EndTestSection[ ]
