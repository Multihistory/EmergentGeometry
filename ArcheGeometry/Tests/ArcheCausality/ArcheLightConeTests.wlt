BeginTestSection["ArcheLightCone"]

Needs[ "ArcheGeometry`" ]

$twoSource = Graph[ { 1 -> 3, 2 -> 4, 3 -> 4, 4 -> 5 } ];

$random12 = Graph[ Range[ 12 ], { 1 -> 2, 1 -> 6, 1 -> 9, 1 -> 10, 1 -> 12, 2 -> 3, 2 -> 6, 2 -> 10, 2 -> 11, 2 -> 12, 3 -> 6, 4 -> 6, 4 -> 7,
  4 -> 8, 5 -> 6, 6 -> 12, 7 -> 11, 8 -> 9, 9 -> 10, 10 -> 12 } ];

$diamond = Graph[ Flatten @ Table[
  Select[ { { i, j } -> { i + 1, j }, { i, j } -> { i, j + 1 } }, Max @ Last @ # <= 3 & ],
  { i, 0, 3 }, { j, 0, 3 } ] ];

$cylinder = Graph[ Flatten @ Table[
  { { k, t } -> { k, t + 1 }, { k, t } -> { Mod[ k + 1, 3 ], t + 1 } },
  { k, 0, 2 }, { t, 0, 2 } ] ];

$outgoingRaysTwoSource = <| 1 -> { 1, 3, 4, 5 }, 2 -> { 2, 4, 5 }, 3 -> { 3, 4, 5 }, 4 -> { 4, 5 }, 5 -> { 5 } |>;

$outgoingRaysRandom12 = <| 1 -> { 1, 2, 3, 6, 9, 11 }, 2 -> { 2, 3, 6, 10, 11 }, 3 -> { 3, 6, 12 }, 4 -> { 4, 6, 7, 8, 9, 10, 11 },
  5 -> { 5, 6, 12 }, 6 -> { 6, 12 }, 7 -> { 7, 11 }, 8 -> { 8, 9, 10, 12 }, 9 -> { 9, 10, 12 }, 10 -> { 10, 12 }, 11 -> { 11 }, 12 -> { 12 } |>;

$incomingRaysRandom12 = <| 1 -> { 1 }, 2 -> { 1, 2 }, 3 -> { 1, 2, 3 }, 4 -> { 4 }, 5 -> { 5 }, 6 -> { 1, 2, 3, 4, 5, 6 }, 7 -> { 4, 7 },
  8 -> { 4, 8 }, 9 -> { 1, 4, 8, 9 }, 10 -> { 2, 4, 8, 9, 10 }, 11 -> { 1, 2, 4, 7, 11 }, 12 -> { 3, 5, 6, 8, 9, 10, 12 } |>;

$longestChain = { g, v, e } |-> If[ v === e, 0, Max[ Length /@ FindPath[ g, v, e, Infinity, All ] ] - 1 ];

$cone = { g, v } |-> Keys @ ArcheMeasurement[ g, ArcheFutureLightCone[ v ], "VertexDensity" ];

$inFutureQ = g |-> AllTrue[ VertexList @ g, v |-> SubsetQ[ VertexOutComponent[ g, { v } ], $cone[ g, v ] ] ];

$nullQ = g |-> AllTrue[ VertexList @ g, v |-> AllTrue[ $cone[ g, v ],
  e |-> Length @ Intersection[ VertexOutComponent[ g, { v } ], VertexInComponent[ g, { e } ] ] == 1 + $longestChain[ g, v, e ] ] ];

$treeQ = g |-> AllTrue[ VertexList @ g, v |-> With[ { tree = ArcheMeasurement[ g, ArcheFutureLightCone[ v ], "Graph" ] },
  TreeGraphQ @ tree && Pick[ VertexList @ tree, VertexInDegree @ tree, 0 ] === { v } ] ];

$pastTreeQ = g |-> AllTrue[ VertexList @ g, v |-> With[ { tree = ArcheMeasurement[ g, ArchePastLightCone[ v ], "Graph" ] },
  TreeGraphQ @ UndirectedGraph @ tree && Pick[ VertexList @ tree, VertexOutDegree @ tree, 0 ] === { v } ] ];

$raysQ = g |-> AllTrue[ VertexList @ g, v |-> With[ { rays = RandomArcheFutureLightCone[ g, v, All ] },
  AllTrue[ rays, ray |-> First @ ray === v && ArcheChainQ[ g, ray ] ] && Union @ Catenate @ rays === $cone[ g, v ] ] ];

$pastRaysQ = g |-> AllTrue[ VertexList @ g, v |-> With[ { rays = RandomArchePastLightCone[ g, v, All ] },
  AllTrue[ rays, ray |-> Last @ ray === v && ArcheChainQ[ g, ray ] ] &&
    Sort @ rays === Sort[ Reverse /@ RandomArcheFutureLightCone[ ReverseGraph @ g, v, All ] ] ] ];

$cardinalityQ = g |-> AllTrue[ VertexList @ g, v |->
  ArcheMeasurement[ g, ArcheFutureLightCone[ v ], "Cardinality" ] == Length @ RandomArcheFutureLightCone[ g, v, All ] &&
    ArcheMeasurement[ g, ArcheFutureLightCone[ v ], "Length" ] === Replace[ Union[ Length /@ RandomArcheFutureLightCone[ g, v, All ] - 1 ], { one_ } :> one ] ];

$memberQ = g |-> AllTrue[ VertexList @ g, v |-> With[ { rays = RandomArcheFutureLightCone[ g, v, All ] },
  AllTrue[ rays, ray |-> ArcheMemberQ[ g, ArcheFutureLightCone[ v ], ray ] ] &&
    NoneTrue[ Select[ rays, Length @ # >= 2 & ], ray |-> ArcheMemberQ[ g, ArcheFutureLightCone[ v ], Most @ ray ] ] ] ];

$hierarchyQ = g |-> AllTrue[ Select[ Tuples[ VertexList @ g, 2 ], pair |-> MemberQ[ VertexOutComponent[ g, { First @ pair } ], Last @ pair ] ],
  pair |-> AllTrue[ If[ SameQ @@ pair, { { First @ pair } }, FindPath[ g, First @ pair, Last @ pair, Infinity, All ] ],
    path |-> Implies[ ArcheLightRayQ[ g, path ], ArcheTimelikeGeodesicQ[ g, path ] ] && Implies[ ArcheTimelikeGeodesicQ[ g, path ], ArcheWorldlineQ[ g, path ] ] &&
      Implies[ ArcheWorldlineQ[ g, path ], ArcheChainQ[ g, path ] ] ] ];

$sampledHierarchyQ = g |-> AllTrue[ VertexList @ g, v |->
  With[ { rays = Join[ RandomArcheFutureLightCone[ g, v, All ], RandomArchePastLightCone[ g, v, All ] ] },
    ArcheLightRayQ[ g, rays ] && ArcheTimelikeGeodesicQ[ g, rays ] && ArcheWorldlineQ[ g, rays ] && ArcheChainQ[ g, rays ] ] ];

VerificationTest[
  KeySort @ AssociationMap[ $cone[ $twoSource, # ] &, VertexList @ $twoSource ],
  $outgoingRaysTwoSource,
  TestID -> "ArcheFutureLightCone-TwoSource-support-equals-old-outgoing-rays"
]

VerificationTest[
  AssociationMap[ $cone[ $random12, # ] &, VertexList @ $random12 ],
  $outgoingRaysRandom12,
  TestID -> "ArcheFutureLightCone-Random12-support-equals-old-outgoing-rays"
]

VerificationTest[
  AssociationMap[ Keys @ ArcheMeasurement[ $random12, ArchePastLightCone[ # ], "VertexDensity" ] &, VertexList @ $random12 ],
  $incomingRaysRandom12,
  TestID -> "ArchePastLightCone-Random12-support-equals-old-incoming-rays"
]

VerificationTest[ $inFutureQ[ $twoSource ], True, TestID -> "ArcheFutureLightCone-TwoSource-in-causal-future" ]

VerificationTest[ $inFutureQ[ $random12 ], True, TestID -> "ArcheFutureLightCone-Random12-in-causal-future" ]

VerificationTest[ $nullQ[ $random12 ], True, TestID -> "ArcheFutureLightCone-Random12-diamond-is-chain" ]

VerificationTest[ $nullQ[ $cylinder ], True, TestID -> "ArcheFutureLightCone-Cylinder-diamond-is-chain" ]

VerificationTest[ $treeQ[ $random12 ], True, TestID -> "ArcheFutureLightCone-Random12-graph-is-tree-from-v" ]

VerificationTest[ $treeQ[ $diamond ], True, TestID -> "ArcheFutureLightCone-Diamond-graph-is-tree-from-v" ]

VerificationTest[ $treeQ[ $cylinder ], True, TestID -> "ArcheFutureLightCone-Cylinder-graph-is-tree-from-v" ]

VerificationTest[ $pastTreeQ[ $random12 ], True, TestID -> "ArchePastLightCone-Random12-graph-is-tree-into-v" ]

VerificationTest[ $raysQ[ $random12 ], True, TestID -> "RandomArcheFutureLightCone-Random12-rays-are-chains-from-v" ]

VerificationTest[ $raysQ[ $diamond ], True, TestID -> "RandomArcheFutureLightCone-Diamond-rays-are-chains-from-v" ]

VerificationTest[ $pastRaysQ[ $random12 ], True, TestID -> "RandomArchePastLightCone-Random12-time-reverse-of-future" ]

VerificationTest[ $pastRaysQ[ $cylinder ], True, TestID -> "RandomArchePastLightCone-Cylinder-time-reverse-of-future" ]

VerificationTest[
  Sort @ RandomArcheFutureLightCone[ $diamond, { 1, 1 }, All ],
  { { { 1, 1 }, { 1, 2 }, { 1, 3 } }, { { 1, 1 }, { 2, 1 }, { 3, 1 } } },
  TestID -> "RandomArcheFutureLightCone-Diamond-two-null-rays"
]

VerificationTest[ $cardinalityQ[ $random12 ], True, TestID -> "ArcheFutureLightCone-Random12-cardinality-and-length" ]

VerificationTest[ $cardinalityQ[ $cylinder ], True, TestID -> "ArcheFutureLightCone-Cylinder-cardinality-and-length" ]

VerificationTest[ $memberQ[ $random12 ], True, TestID -> "ArcheFutureLightCone-Random12-ArcheMemberQ-agrees-with-sampler" ]

VerificationTest[ $memberQ[ $diamond ], True, TestID -> "ArcheFutureLightCone-Diamond-ArcheMemberQ-agrees-with-sampler" ]

VerificationTest[ $sampledHierarchyQ[ $random12 ], True, TestID -> "ArcheLightRayQ-Random12-sampled-rays-pass-hierarchy" ]

VerificationTest[ $sampledHierarchyQ[ $cylinder ], True, TestID -> "ArcheLightRayQ-Cylinder-sampled-rays-pass-hierarchy" ]

VerificationTest[ $hierarchyQ[ $random12 ], True, TestID -> "ArcheLightRayQ-Random12-hierarchy-on-all-paths" ]

VerificationTest[ $hierarchyQ[ $diamond ], True, TestID -> "ArcheLightRayQ-Diamond-hierarchy-on-all-paths" ]

VerificationTest[
  { ArcheLightRayQ[ $diamond, { { 0, 0 }, { 0, 1 }, { 0, 2 } } ], ArcheLightRayQ[ $diamond, { { 0, 0 }, { 0, 1 }, { 1, 1 } } ],
    ArcheTimelikeGeodesicQ[ $diamond, { { 0, 0 }, { 0, 1 }, { 1, 1 } } ] },
  { True, False, True },
  TestID -> "ArcheLightRayQ-Diamond-timelike-worldline-is-not-a-ray"
]

EndTestSection[]
