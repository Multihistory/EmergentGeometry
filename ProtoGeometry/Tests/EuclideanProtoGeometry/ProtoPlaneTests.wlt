VerificationTest[
  With[{g = PathGraph[Range[6]], plane = ProtoPlane[1, 6, {-1, 1}]},
    {all = Replace[ plane, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    {Sort[all] === {{3}, {4}},
     Replace[ plane, { token_ProtoPoint :> RandomProtoPoint[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoSegment :> RandomProtoSegment[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoCircle :> RandomProtoCircle[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoArc :> RandomProtoArc[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoPlane :> RandomProtoPlane[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ] === all}],
  {True, True},
  TestID -> "NamedConstructionSampler-ProtoPlane-All-is-deterministic"
]

VerificationTest[
  With[{g = PathGraph[Range[6]], plane = ProtoPlane[1, 6, {-1, 1}]},
    {draw = BlockRandom[Replace[ plane, { token_ProtoPoint :> RandomProtoPoint[ g, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], RandomSeeding -> 17]},
    {draw === BlockRandom[Replace[ plane, { token_ProtoPoint :> RandomProtoPoint[ g, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], RandomSeeding -> 17],
     ProtoPlaneQ[g, draw, 1, 6, {-1, 1}],
     Length @ DeleteDuplicates @ Table[
       BlockRandom[Replace[ plane, { token_ProtoPoint :> RandomProtoPoint[ g, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], RandomSeeding -> s], {s, 1, 32}] > 1}],
  {True, True, True},
  TestID -> "NamedConstructionSampler-ProtoPlane-random-and-seeded"
]

planeOracle[ g_Graph, p_, q_, window_List ] :=
  With[ { slab = FindProtoBisectingHyperplane[ g, p, q, window ],
      separatesQ = set |-> ! MemberQ[ VertexComponent[ VertexDelete[ g, set ], p ], q ] },
    Sort @ Select[ Subsets[ slab ], set |-> separatesQ[ set ] && NoneTrue[ set, v |-> separatesQ[ DeleteCases[ set, v ] ] ] ] ]

VerificationTest[
  And @@ Join[
    Flatten @ Table[ Sort @ FindProtoBisectingHyperplane[ GridGraph[ { 4, 4 } ], 1, q, w, All, Properties -> { "Separating" } ] ===
      planeOracle[ GridGraph[ { 4, 4 } ], 1, q, w ], { q, 2, 16 }, { w, { { 0, 0 }, { -1, 1 } } } ],
    Table[ Sort @ FindProtoBisectingHyperplane[ PetersenGraph[ ], 1, q, { -1, 1 }, All, Properties -> { "Separating" } ] ===
      planeOracle[ PetersenGraph[ ], 1, q, { -1, 1 } ], { q, 2, 10 } ],
    BlockRandom[ SeedRandom[ 261022 ]; Table[ With[ { g = RandomGraph[ { 8, RandomInteger[ { 8, 16 } ] } ] },
      { q = RandomInteger[ { 2, 8 } ], w = RandomChoice[ { { 0, 0 }, { -1, 1 }, { -2, 2 } } ] },
      ! ConnectedGraphQ[ g ] || Sort @ FindProtoBisectingHyperplane[ g, 1, q, w, All, Properties -> { "Separating" } ] === planeOracle[ g, 1, q, w ] ],
      { 25 } ] ] ],
  True,
  TestID -> "Separating-planes-are-all-minimal-separators-in-the-slab"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareGridGraph", "Small" ] },
    { planes = TimeConstrained[ FindProtoBisectingHyperplane[ g, 45, 56, All, Properties -> { "Separating" } ], 60 ] },
    { separatesQ = set |-> ! MemberQ[ VertexComponent[ VertexDelete[ g, set ], 45 ], 56 ] },
    { Length[ planes ], Union[ Length /@ planes ], DuplicateFreeQ[ planes ],
      AllTrue[ planes[[ ;; ;; 37 ]], set |-> separatesQ[ set ] && NoneTrue[ set, v |-> separatesQ[ DeleteCases[ set, v ] ] ] ] } ],
  { 1369, { 8, 9, 10 }, True, True },
  TestID -> "grid-diagonal-pair-has-1369-planes"
]

(* the walls of the slab: the connected separating subsets of slab - {p, q} with no proper connected separating subset, by brute force *)
wallOracle[ g_Graph, p_, q_, window_List ] :=
  With[ { slab = DeleteCases[ FindProtoBisectingHyperplane[ g, p, q, window ], p | q ],
      separatesQ = set |-> ! MemberQ[ VertexComponent[ VertexDelete[ g, set ], p ], q ] },
    { admissible = Select[ Subsets[ slab ], set |-> ConnectedGraphQ @ Subgraph[ g, set ] && separatesQ[ set ] ] },
    Sort @ Fold[ { minimal, set } |-> If[ AnyTrue[ minimal, SubsetQ[ set, # ] & ], minimal, Append[ minimal, set ] ], { }, admissible ] ]

$wallCases := Join[
  Table[ { GridGraph[ { 4, 4 } ], 1, q, { 0, 0 } }, { q, 2, 16 } ],
  Flatten[ Table[ { GridGraph[ { 5, 5 } ], 13, q, w }, { q, { 3, 7, 8, 9, 14, 15, 19 } }, { w, { { 0, 0 }, { -1, 1 } } } ], 1 ],
  Table[ { PetersenGraph[ ], 1, q, { -1, 1 } }, { q, 2, 10 } ],
  Table[ { IndexGraph @ GraphProduct[ CycleGraph[ 3 ], CycleGraph[ 3 ], "Cartesian" ], 1, q, { -1, 1 } }, { q, 2, 9 } ],
  Table[ { ProtoSubstrate[ "SquareMeshGraph", "Small" ], 5, q, { 0, 0 } }, { q, VertexList @ NeighborhoodGraph[ ProtoSubstrate[ "SquareMeshGraph", "Small" ], 5, 2 ] } ] ]

VerificationTest[
  With[ { checked = Select[ $wallCases, case |-> Length[ FindProtoBisectingHyperplane @@ case ] <= 12 ] },
    { Length @ checked, Count[ checked, case_ /; FindProtoBisectingHyperplane @@ case =!= { } ],
      Select[ checked, case |-> FindProtoBisectingHyperplane @@ Join[ case, { All, Properties -> { "Separating", "Connected" } } ] =!= wallOracle @@ case ] } ],
  { 46, 36, { } },
  TestID -> "Connected-planes-are-all-walls-in-the-slab"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { separating = FindProtoBisectingHyperplane[ g, 1, 4, { -1, 1 }, All, Properties -> { "Separating" } ],
      walls = FindProtoBisectingHyperplane[ g, 1, 4, { -1, 1 }, All, Properties -> { "Separating", "Connected" } ] },
    { SubsetQ[ walls, Select[ separating, ConnectedGraphQ @ Subgraph[ g, # ] & ] ], Length @ separating, Length @ walls } ],
  { True, 16, 6 },
  TestID -> "Connected-minimal-separators-are-walls"
]

(* on the square grid no minimal separator of a diagonal pair is connected, and neither is any wall in its bisector *)
VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareGridGraph", "Small" ] },
    { FindProtoBisectingHyperplane[ g, 45, 56, All, Properties -> { "Separating", "Connected" } ],
      FindProtoBisectingHyperplane[ g, 45, 47, All, Properties -> { "Separating", "Connected" } ],
      Length /@ FindProtoBisectingHyperplane[ g, 45, 48, { -1, 1 }, UpTo[ 2 ], Properties -> { "Separating", "Connected" } ] } ],
  { { }, { { 16, 26, 36, 46, 56, 66, 76, 86 } }, { 8, 9 } },
  TestID -> "grid-walls-of-axis-and-diagonal-pairs"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], props = Properties -> { "Separating", "Connected" } },
    { walls = Join @@ Table[ FindProtoBisectingHyperplane[ g, 13, q, { -1, 1 }, All, props ], { q, { 8, 9, 14, 15 } } ] },
    AllTrue[ Flatten[ Table[ RandomProtoPlane[ g, 13, q, { -1, 1 }, UpTo[ 3 ], props, RandomSeeding -> s ], { q, { 8, 9, 14, 15 } }, { s, 10 } ], 2 ],
      MemberQ[ walls, # ] & ] ],
  True,
  TestID -> "every-greedy-plane-draw-is-a-wall"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareMeshGraph", "Small" ], props = Properties -> { "Separating", "Connected" } }, { p = First @ GraphCenter[ g ] },
    { q = RandomProtoPoint[ g, ProtoShell[ p, 2 ], RandomSeeding -> 1 ] },
    { draws = RandomProtoPlane[ g, ProtoPlane[ p, q, { -1, 1 } ], 3, props, RandomSeeding -> 1 ] },
    { Length @ draws, DuplicateFreeQ @ draws, draws === RandomProtoPlane[ g, ProtoPlane[ p, q, { -1, 1 } ], 3, props, RandomSeeding -> 1 ],
      AllTrue[ draws, ProtoPlaneQ[ g, #, p, q, 1 ] && ConnectedGraphQ @ Subgraph[ g, # ] & ],
      FindProtoBisectingHyperplane[ g, p, q, { -1, 1 }, props ] === FindProtoBisectingHyperplane[ g, p, q, { -1, 1 }, props, "NextVertexFunction" -> Identity ],
      First @ AbsoluteTiming[ RandomProtoPlane[ g, ProtoPlane[ p, q, { -1, 1 } ], props, RandomSeeding -> 2 ] ] < 1 } ],
  { 3, True, True, True, True, True },
  TestID -> "mesh-random-walls-distinct-seeded-quick"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { RandomProtoPlane[ g, ProtoPlane[ 13, 3 ], All ] === FindProtoBisectingHyperplane[ g, 13, 3, All, Properties -> { "Separating" } ],
      RandomProtoPlane[ g, ProtoPlane[ 13, 9, { -1, 1 } ], All, Properties -> { "Separating", "Connected" } ] ===
        FindProtoBisectingHyperplane[ g, 13, 9, { -1, 1 }, All, Properties -> { "Separating", "Connected" } ] } ],
  { True, True },
  TestID -> "RandomProtoPlane-Properties-default-is-the-separators"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareMeshGraph", "Small" ] }, { p = First @ GraphCenter[ g ] },
    { q = RandomProtoPoint[ g, ProtoShell[ p, 2 ], RandomSeeding -> 1 ] },
    { planes = TimeConstrained[ RandomProtoPlane[ g, ProtoPlane[ p, q, { -1, 1 } ], 3, RandomSeeding -> 1 ], 60 ] },
    { Length[ planes ], DuplicateFreeQ[ planes ], AllTrue[ planes, ProtoPlaneQ[ g, #, p, q, 1 ] & ] } ],
  { 3, True, True },
  TestID -> "mesh-random-planes-with-a-count"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareGridGraph", "Small" ] },
    { scene = ProtoScene[ { pA, pB, h }, { pA == ProtoPoint[ 45 ], pB == ProtoPoint[ 56 ], h == ProtoPlane[ pA, pB ] } ] },
    Length @ TimeConstrained[ RandomProtoSceneInstance[ scene, g, All ], 60 ] ],
  1369,
  TestID -> "plane-in-scene"
]
