BeginTestSection["EuclideanPostulates"]

walkGraph       = walk |-> PathGraph[ MapIndexed[ { First @ #2, #1 } &, walk ], DirectedEdges -> True ];
geodesicGraph      = ProtoGeometry`PackageScope`geodesicGraph;
geodesicCycleGraph = ProtoGeometry`PackageScope`geodesicCycleGraph;
walkSequence       = ProtoGeometry`PackageScope`walkSequence;
protoSpread        = ProtoGeometry`PackageScope`protoSpread;
closedWalkGraph = walk |-> With[ { core = MapIndexed[ { First @ #2, #1 } &, If[ Length[ walk ] >= 2 && First @ walk === Last @ walk, Most @ walk, walk ] ] },
  Graph[ core, DirectedEdge @@@ Partition[ core, 2, 1, 1 ] ] ];
walkSeq[ w_Graph ] := Last /@ VertexList[ w ]
walkSeqs[ ws_List ] := walkSeq /@ ws
stopAt[ q_ ] := "StoppingCondition" -> ( Last[ # ] === q & )
endingAt[ ws_List, q_ ] := Select[ ws, Last @ Last @ VertexList @ # === q & ]

(* ===== RandomProtoPoint ===== *)

(* RandomProtoPoint[graph, reg, n] after RandomPoint[reg, n]: the region is a vertex List, a density or an inert head,
   its pool the keys of the density; "PairwiseDistance" is a condition on the drawn tuple (point region work, T1). *)

VerificationTest[
  With[ { g = PetersenGraph[ ] },
    MemberQ[ VertexList @ g, RandomProtoPoint[ g ] ] ],
  True,
  TestID -> "RandomProtoPoint-single-vertex"
]

VerificationTest[
  With[ { g = PetersenGraph[ ] },
    With[ { pts = RandomProtoPoint[ g, 3 ] },
      Length @ pts == 3 && DuplicateFreeQ @ pts && SubsetQ[ VertexList @ g, pts ] ] ],
  True,
  TestID -> "RandomProtoPoint-multiple-vertices"
]

VerificationTest[
  Keys @ Options @ RandomProtoPoint,
  { "PairwiseDistance", "MaxCliques", "NextVertexFunction", RandomSeeding },
  TestID -> "RandomProtoPoint-options-From-and-Distance-gone"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ] },
    { RandomProtoPoint[ g, { 5 } ], Length @ RandomProtoPoint[ g, 5 ] } ],
  { 5, 5 },
  TestID -> "RandomProtoPoint-bare-integer-is-a-count"
]

(* ----- one pool test per row of the translation table ----- *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Sort @ RandomProtoPoint[ g, GraphCenter @ g, All ] === Sort @ GraphCenter @ g ],
  True,
  TestID -> "RandomProtoPoint-pool-center"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    RandomProtoPoint[ g, { First @ GraphCenter @ g } ] ],
  13,
  TestID -> "RandomProtoPoint-pool-one-vertex"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ] },
    Sort @ RandomProtoPoint[ g, GraphPeriphery @ g, All ] ],
  { 1, 5 },
  TestID -> "RandomProtoPoint-pool-periphery"
]

VerificationTest[
  Sort @ RandomProtoPoint[ PetersenGraph[ ], { 4, 2, 3, 2 }, All ],
  { 2, 3, 4 },
  TestID -> "RandomProtoPoint-pool-vertex-list-distinct"
]

VerificationTest[
  With[ { g = PetersenGraph[ ] },
    { pts = RandomProtoPoint[ g, { 2, 3, 4 }, 2 ] },
    Length @ pts == 2 && SubsetQ[ { 2, 3, 4 }, pts ] ],
  True,
  TestID -> "RandomProtoPoint-draw-from-vertex-list"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort @ RandomProtoPoint[ g, ProtoMeasurement[ g, ProtoSegment[ 1, 25 ], "Midpoint" ], All ] ===
      Select[ VertexList @ g, v |-> GraphDistance[ g, 1, v ] == 4 && GraphDistance[ g, v, 25 ] == 4 ] ],
  True,
  TestID -> "RandomProtoPoint-pool-density-support"
]

VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ RandomProtoPoint[ g, ProtoShell[ 41, 3 ], All ] === Select[ VertexList @ g, GraphDistance[ g, 41, # ] == 3 & ] ],
  True,
  TestID -> "RandomProtoPoint-pool-shell"
]

VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ RandomProtoPoint[ g, ProtoShell[ 41, { 2, 3 } ], All ] ===
      Select[ VertexList @ g, 2 <= GraphDistance[ g, 41, # ] <= 3 & ] ],
  True,
  TestID -> "RandomProtoPoint-pool-shell-band"
]

VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ RandomProtoPoint[ g, ProtoBall[ 41, 2 ], All ] === Select[ VertexList @ g, GraphDistance[ g, 41, # ] <= 2 & ] ],
  True,
  TestID -> "RandomProtoPoint-pool-ball"
]

VerificationTest[
  With[ { g = CycleGraph[ 9 ] },
    Sort @ RandomProtoPoint[ g, ProtoShell[ 1, VertexEccentricity[ g, 1 ] ], All ] ],
  { 5, 6 },
  TestID -> "RandomProtoPoint-pool-farthest"
]

VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ RandomProtoPoint[ g, ProtoIntersection[ ProtoShell[ 1, 8 ], ProtoShell[ 81, 8 ] ], All ] ===
      Select[ VertexList @ g, GraphDistance[ g, 1, # ] == 8 && GraphDistance[ g, 81, # ] == 8 & ] ],
  True,
  TestID -> "RandomProtoPoint-pool-every-anchor"
]

(* the distance to a vertex set C is d(v, C) = min over c in C of d(v, c): the shell about C is a layer of the set *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Sort @ RandomProtoPoint[ g, ProtoShell[ GraphCenter @ g, 1 ], All ] ===
      Select[ VertexList @ g, v |-> Min[ GraphDistance[ g, #, v ] & /@ GraphCenter @ g ] == 1 ] ],
  True,
  TestID -> "RandomProtoPoint-pool-shell-about-center"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    Sort @ RandomProtoPoint[ g, ProtoBall[ GraphCenter @ g, 1 ], All ] ===
      Select[ VertexList @ g, v |-> Min[ GraphDistance[ g, #, v ] & /@ GraphCenter @ g ] <= 1 ] ],
  True,
  TestID -> "RandomProtoPoint-pool-ball-about-center"
]

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ] },
    { pool = Sort @ RandomProtoPoint[ g, ProtoBall[ { 12, 89 }, 3 ], All ] },
    { Length @ pool,
      pool === Union[ Select[ VertexList @ g, GraphDistance[ g, 12, # ] <= 3 & ], Select[ VertexList @ g, GraphDistance[ g, 89, # ] <= 3 & ] ] } ],
  { 34, True },
  TestID -> "RandomProtoPoint-pool-union-of-balls"
]

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ] },
    { pool = Sort @ RandomProtoPoint[ g, ProtoShell[ { 45, 47 }, 2 ], All ] },
    { Length @ pool, IntersectingQ[ pool, { 45, 47 } ],
      pool === Select[ VertexList @ g, Min[ GraphDistance[ g, 45, # ], GraphDistance[ g, 47, # ] ] == 2 & ] } ],
  { 12, False, True },
  TestID -> "RandomProtoPoint-pool-shell-of-a-set-is-the-outer-layer"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort @ RandomProtoPoint[ g, ProtoSegment[ 1, 13 ], All ] ===
      Select[ VertexList @ g, GraphDistance[ g, 1, # ] + GraphDistance[ g, #, 13 ] == GraphDistance[ g, 1, 13 ] & ] ],
  True,
  TestID -> "RandomProtoPoint-pool-segment"
]

VerificationTest[
  Sort @ RandomProtoPoint[ PathGraph[ Range[ 6 ] ], ProtoInfiniteLine[ 2, 3 ], All ],
  Range[ 6 ],
  TestID -> "RandomProtoPoint-pool-line"
]

VerificationTest[
  Sort @ RandomProtoPoint[ GridGraph[ { 5, 5 } ], ProtoUnion[ ProtoShell[ 1, 1 ], ProtoShell[ 25, 1 ] ], All ],
  { 2, 6, 20, 24 },
  TestID -> "RandomProtoPoint-pool-union"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort @ RandomProtoPoint[ g, Complement[ VertexList @ g, RandomProtoPoint[ g, ProtoBall[ 13, 1 ], All ] ], All ] ===
      Select[ VertexList @ g, GraphDistance[ g, 13, # ] > 1 & ] ],
  True,
  TestID -> "RandomProtoPoint-pool-complement"
]

(* ----- "PairwiseDistance": a condition on the drawn tuple ----- *)

VerificationTest[
  Sort @ RandomProtoPoint[ PathGraph[ Range[ 5 ] ], 2, "PairwiseDistance" -> 4 ],
  { 1, 5 },
  TestID -> "RandomProtoPoint-pairwise-distance-exact"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    With[ { vs = RandomProtoPoint[ g, 4, "PairwiseDistance" -> "Max" ] },
      Min[ GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] & /@ Subsets[ vs, { 2 } ] ] == 5 ] ],
  True,
  TestID -> "RandomProtoPoint-Max-maximizes-minimum-gap"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    With[ { spread = RandomProtoPoint[ g, 4, "PairwiseDistance" -> "Spread" ], corners = { 1, 6, 31, 36 } },
      With[ { spreadDists = GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] & /@ Subsets[ spread, { 2 } ],
              cornerDists = GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] & /@ Subsets[ corners, { 2 } ] },
        Min @ spreadDists == 5 && Variance @ spreadDists <= Variance @ cornerDists ] ] ],
  True,
  TestID -> "RandomProtoPoint-Spread-minimizes-variance-at-optimal-gap"
]

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { shell = Select[ VertexList @ g, GraphDistance[ g, 25, # ] == 3 & ],
      gap = s |-> Min[ GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] & /@ Subsets[ s, { 2 } ] ] },
    { pts = ( SeedRandom[ 1 ]; RandomProtoPoint[ g, ProtoShell[ GraphCenter @ g, 3 ], 3, "PairwiseDistance" -> "Max", RandomSeeding -> None ] ) },
    Length @ pts == 3 && SubsetQ[ shell, pts ] && gap @ pts == Max[ gap /@ Subsets[ shell, { 3 } ] ] ],
  True,
  TestID -> "RandomProtoPoint-spread-on-the-circle-about-the-center"
]

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    AllTrue[
      Tuples[ { { ProtoBall[ 25, 3 ], ProtoShell[ 25, { 2, 3 } ], ProtoSegment[ 1, 49 ], ProtoUnion[ ProtoBall[ 1, 2 ], ProtoBall[ 49, 2 ] ] },
        Range[ 5 ] } ],
      Apply[ { reg, seed } |-> With[ { pool = Keys @ ProtoMeasurement[ g, reg, "VertexDensity" ] },
        { pts = ( SeedRandom[ seed ]; RandomProtoPoint[ g, reg, 3, "PairwiseDistance" -> { 2, 4 }, RandomSeeding -> None ] ) },
        Length @ pts == 3 && DuplicateFreeQ @ pts && SubsetQ[ pool, pts ] &&
          AllTrue[ Subsets[ pts, { 2 } ], 2 <= GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] <= 4 & ] ] ] ] ],
  True,
  TestID -> "RandomProtoPoint-draws-lie-in-the-region-and-meet-the-pairwise-distance"
]

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    AllTrue[ Range[ 5 ],
      seed |-> With[ { pts = ( SeedRandom[ seed ]; RandomProtoPoint[ g, ProtoBall[ 25, 2 ], 2, "PairwiseDistance" -> "Max", RandomSeeding -> None ] ) },
        SubsetQ[ Select[ VertexList @ g, GraphDistance[ g, 25, # ] <= 2 & ], pts ] && GraphDistance[ g, Sequence @@ pts ] == 4 ] ] ],
  True,
  TestID -> "RandomProtoPoint-Max-draws-lie-in-the-region"
]

(* ----- empty results ----- *)

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { RandomProtoPoint[ g, { } ], RandomProtoPoint[ g, { }, 2 ], RandomProtoPoint[ g, { }, UpTo[ 2 ] ], RandomProtoPoint[ g, { }, All ],
      RandomProtoPoint[ g, { }, 2, "PairwiseDistance" -> "Max" ] } ],
  { { }, { }, { }, { }, { } },
  TestID -> "RandomProtoPoint-empty-vertex-list"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { RandomProtoPoint[ g, ProtoShell[ 13, 100 ] ], RandomProtoPoint[ g, ProtoShell[ 13, 100 ], 1 ],
      RandomProtoPoint[ g, ProtoShell[ 13, 100 ], UpTo[ 3 ], "PairwiseDistance" -> { 1, 2 } ] } ],
  { { }, { }, { } },
  TestID -> "RandomProtoPoint-empty-region"
]

VerificationTest[
  RandomProtoPoint[ GridGraph[ { 5, 5 } ], ProtoBall[ 13, 1 ], 2, "PairwiseDistance" -> 4 ],
  { },
  TestID -> "RandomProtoPoint-no-tuple-meets-the-pairwise-distance"
]

VerificationTest[
  RandomProtoPoint[ PathGraph[ Range[ 3 ] ], 3, "PairwiseDistance" -> 5 ],
  { },
  TestID -> "RandomProtoPoint-exact-fails-impossible-distance"
]

VerificationTest[
  RandomProtoPoint[ PathGraph[ Range[ 3 ] ], 10 ],
  { },
  TestID -> "RandomProtoPoint-exact-fails-when-too-few"
]

VerificationTest[
  With[ { pts = RandomProtoPoint[ PathGraph[ Range[ 3 ] ], UpTo[ 10 ] ] },
    Sort @ pts ],
  { 1, 2, 3 },
  TestID -> "RandomProtoPoint-upto-returns-available"
]

(* ----- list-labelled vertices: a region is a List of vertices, and the graph settles { 2, 2 } ----- *)

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    { VertexQ[ g, RandomProtoPoint[ g ] ], VertexQ[ g, RandomProtoPoint[ g, ProtoBall[ { 1, 1 }, 1 ] ] ],
      AllTrue[ RandomProtoPoint[ g, 3 ], VertexQ[ g, # ] & ] } ],
  { True, True, True },
  TestID -> "RandomProtoPoint-list-labelled-draws-are-vertices"
]

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    { Sort @ RandomProtoPoint[ g, { { 1, 1 }, { 3, 3 } }, All ], RandomProtoPoint[ g, { { 2, 2 } } ], RandomProtoPoint[ g, { 2, 2 } ],
      RandomProtoPoint[ PathGraph[ Range[ 3 ] ], { 2, 2 }, All ] } ],
  { { { 1, 1 }, { 3, 3 } }, { 2, 2 }, { 2, 2 }, { 2 } },
  TestID -> "RandomProtoPoint-list-labelled-graph-settles-the-region"
]

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    Sort @ RandomProtoPoint[ g, ProtoBall[ { 2, 2 }, 1 ], All ] ],
  { { 1, 2 }, { 2, 1 }, { 2, 2 }, { 2, 3 }, { 3, 2 } },
  TestID -> "RandomProtoPoint-list-labelled-ball"
]

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    MemberQ[ { { { 1, 1 }, { 3, 3 } }, { { 1, 3 }, { 3, 1 } } },
      Sort @ RandomProtoPoint[ g, ProtoShell[ { 2, 2 }, 2 ], 2, "PairwiseDistance" -> 4 ] ] ],
  True,
  TestID -> "RandomProtoPoint-list-labelled-pairwise-distance"
]

(* RandomProtoSegment's members, densities and count contract are pinned against
   brute force in ProtoSegmentTests.wlt / ProtoMeasurementTests.wlt
   (EuclideanInertHeads, T2); this section tested the old Method / Properties /
   DAG-return API, since removed -- the count-less call is a vertex list, not a
   geodesic DAG, and there is no Properties or Method axis to reject any more. *)

(* The narrowed bundles now come from RandomProtoGeodesic at scale Infinity, where
   the shortest window is the segment class and a selector refines it; the endpoint is a
   stopping condition, and the walks that end there a Select. *)

VerificationTest[
  With[{g = GridGraph[{3, 3}],
        degSum = w |-> VertexDegree[GridGraph[{3, 3}], w[[-2]]] + VertexDegree[GridGraph[{3, 3}], w[[-1]]]},
    With[{paths = walkSeqs @ endingAt[RandomProtoGeodesic[g, 1, Infinity, Infinity, All, stopAt[9], "NextVertexFunction" -> MinimalBy[degSum]], 9]},
      Length[paths] >= 1 &&
        AllTrue[paths, Length[#] - 1 == GraphDistance[g, 1, 9] &]
    ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-Minimal-stays-geodesic"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}],
        degSum = w |-> VertexDegree[GridGraph[{4, 4}], w[[-2]]] + VertexDegree[GridGraph[{4, 4}], w[[-1]]]},
    BlockRandom[
      Length @ walkSeqs @ endingAt[RandomProtoGeodesic[g, 1, Infinity, Infinity, All, stopAt[16],
        "NextVertexFunction" -> MinimalBy[degSum] /* (RandomSample[#, UpTo[1]] &), RandomSeeding -> None ], 16] <= 1,
      RandomSeeding -> 42
    ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-Minimal-pruning-beam-1"
]

VerificationTest[
  With[{g = GridGraph[{3, 3}],
        degSum = w |-> VertexDegree[GridGraph[{3, 3}], w[[-2]]] + VertexDegree[GridGraph[{3, 3}], w[[-1]]]},
    Length @ walkSeqs @ endingAt[RandomProtoGeodesic[g, 1, Infinity, Infinity, UpTo[2], stopAt[9], "NextVertexFunction" -> MinimalBy[degSum]], 9]
  ],
  _Integer?(# <= 2 &),
  SameTest -> MatchQ,
  TestID -> "RandomProtoGeodesic-Minimal-UpTo-truncates"
]

(* RandomProtoSegment carries no Method any more (EuclideanInertHeads, T2). *)


(* ===== RandomProtoWalk (walk family) ===== *)

(* Properties is the class axis: "Simple" gives the simple paths. *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {w = First @ walkSeqs @ endingAt[RandomProtoWalk[g, 1, Infinity, All, stopAt[9],
       Properties -> { "Simple" }], 9]},
    ProtoWalkQ[g, w] && DuplicateFreeQ[w]],
  True,
  TestID -> "RandomProtoWalk-simple-properties-class"
]

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    AllTrue[walkSeqs @ endingAt[RandomProtoWalk[g, 1, UpTo[ 8 ], All, stopAt[9], Properties -> { "Simple" }], 9], DuplicateFreeQ]],
  True,
  TestID -> "RandomProtoWalk-Simple-paths"
]

(* "Simple" has no repeats at any length. *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    With[{walks = walkSeqs @ endingAt[RandomProtoWalk[g, 1, {4}, All, stopAt[9], Properties -> { "Simple" }], 9]},
      Length[walks] >= 1 && AllTrue[walks, DuplicateFreeQ]
    ]
  ],
  True,
  TestID -> "RandomProtoWalk-Simple-no-repeats"
]

(* The local geodesic rules live on RandomProtoGeodesic: the shortest window at scale
   Infinity is the global geodesic from the first vertex. *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    Sort @ walkSeqs @ endingAt[RandomProtoGeodesic[g, 1, Infinity, Infinity, All, stopAt[9],
        Properties -> { "Simple" }], 9] ===
      Sort @ RandomProtoSegment[g, 1, 9, All]
  ],
  True,
  TestID -> "RandomProtoGeodesic-Shortest-scale-Infinity-equals-geodesics"
]

VerificationTest[
  With[{g = CycleGraph[6]},
    Sort @ walkSeqs @ endingAt[RandomProtoGeodesic[g, 1, 2, Infinity, All, stopAt[4],
        Properties -> { "Simple" }], 4]
  ],
  Sort[{{1, 2, 3, 4}, {1, 6, 5, 4}}],
  TestID -> "RandomProtoGeodesic-Shortest-scale-2-cycle-geodesics"
]


VerificationTest[
  With[{g = CycleGraph[6]},
    Sort @ walkSeqs @ endingAt[RandomProtoGeodesic[g, 1, 2, Infinity, All, stopAt[4],
        Properties -> { "Simple", { "Geodesic", "Window" -> 2 } }], 4]
  ],
  Sort[{{1, 2, 3, 4}, {1, 6, 5, 4}}],
  TestID -> "RandomProtoGeodesic-Straightness-scale-2-cycle-symmetric"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    BlockRandom[
      Length @ walkSeqs @ endingAt[RandomProtoGeodesic[g, 1, 2, Infinity, All, stopAt[16],
        Properties -> { "Simple", { "Geodesic", "Window" -> 2 } }, "NextVertexFunction" -> (RandomSample[#, UpTo[1]] &), RandomSeeding -> None ], 16] <= 1,
      RandomSeeding -> 42
    ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-Straightness-pruning-beam-1"
]

(* A selector composed with "Simple" still gives simple walks. *)

VerificationTest[
  With[{g = GridGraph[{3, 3}],
        degSum = w |-> VertexDegree[GridGraph[{3, 3}], w[[-2]]] + VertexDegree[GridGraph[{3, 3}], w[[-1]]]},
    With[{walks = walkSeqs @ endingAt[RandomProtoGeodesic[g, 1, 1, {4}, All, stopAt[9],
            Properties -> { "Simple" }, "NextVertexFunction" -> { MinimalBy[degSum], 1 }], 9]},
      AllTrue[walks, DuplicateFreeQ]
    ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-Simple-Minimal-valid-walks"
]

(* RandomProtoInfiniteLine's atoms, members, densities and the C6 compatibility fixture are
   pinned against brute force in ProtoInfiniteLineTests.wlt (EuclideanInertHeads, T3); this
   whole section tested the old Method / Properties / DAG-pool API, since removed. *)

(* ===== ProtoShell ===== *)

(* the level surface { v : d(c, v) = r }; the separating subsets are RandomProtoSphere's, ProtoSphereTests.wlt *)

VerificationTest[
  With[{g = PathGraph[Range[5]]},
    Sort @ Keys @ ProtoMeasurement[ g, ProtoShell[ 3, 2 ], "VertexDensity" ]
  ],
  {1, 5},
  TestID -> "ProtoShell-default-equidistant"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    With[{result = Keys @ ProtoMeasurement[ g, ProtoShell[ 6, {1, 2} ], "VertexDensity" ]},
      result =!= {} &&
      AllTrue[result, v |-> 1 <= GraphDistance[g, 6, v] <= 2]
    ]
  ],
  True,
  TestID -> "ProtoShell-range-radius"
]

VerificationTest[
  With[{g = PetersenGraph[]},
    MatchQ[Keys @ ProtoMeasurement[ g, ProtoShell[ 1, 2 ], "VertexDensity" ], {__Integer}]
  ],
  True,
  TestID -> "ProtoShell-default-single-result"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    FindProtoBisectingHyperplane[ g, 1, 36, 1, Properties -> { "Separating" } ] ===
      FindProtoBisectingHyperplane[ g, 1, 36, 1, Properties -> { "Separating" } ]
  ],
  True,
  TestID -> "FindProtoBisectingHyperplane-default-deterministic"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    BlockRandom[ FindProtoBisectingHyperplane[ g, 1, 36, 1, Properties -> { "Separating" }, "NextVertexFunction" -> RandomSample ], RandomSeeding -> 4 ] ===
      BlockRandom[ FindProtoBisectingHyperplane[ g, 1, 36, 1, Properties -> { "Separating" }, "NextVertexFunction" -> RandomSample ], RandomSeeding -> 4 ]
  ],
  True,
  TestID -> "FindProtoBisectingHyperplane-RandomSample-seeded-reproducible"
]

(* RandomProtoSegment carries no Method any more (EuclideanInertHeads, T2): its "RandomChoice"
   modifier on NamedConstructionSampler is the uniform witness now, tested in ProtoMeasurementTests.wlt. *)


(* ===== FindProtoOsculatingShell ===== *)

(* On K5 with window {1, 2, 3} every other vertex is at distance 1 from
   each window-vertex, so vertices 4 and 5 are both osculating centers
   with radius 1; expect the two shells as a List of vertex lists. *)

VerificationTest[
  With[{result = FindProtoOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3, All]},
    MatchQ[result, {__List}] &&
    Length[result] === 2 &&
    Sort[Sort /@ result] === Sort[{Sort[{1, 2, 3, 5}], Sort[{1, 2, 3, 4}]}]
  ],
  True,
  TestID -> "FindProtoOsculatingShell-K5-two-osculating-centers"
]

(* Realisations are sorted by ascending radius, so the first one is the
   smallest-radius shell.  Both centers here have r = 1; tie-break by
   center index puts center 4 first. *)

VerificationTest[
  Sort @ First @ FindProtoOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3],
  Sort[{1, 2, 3, 5}],
  TestID -> "FindProtoOsculatingShell-K5-default-smallest-radius"
]

(* PathGraph: window {3, 4, 5} has no integer vertex equidistant from
   all three.  count = All -> the empty class; exact count 1 -> $Failed. *)

VerificationTest[
  FindProtoOsculatingShell[PathGraph[Range[7]], Range[7], 4, 3, All],
  { },
  TestID -> "FindProtoOsculatingShell-PathGraph-no-centers-All"
]

VerificationTest[
  FindProtoOsculatingShell[PathGraph[Range[7]], Range[7], 4, 3, 1],
  { },
  TestID -> "FindProtoOsculatingShell-PathGraph-no-centers-default-fails"
]


VerificationTest[
  FindProtoOsculatingShell[CompleteGraph[5], walkGraph @ {1, 2, 3}, 2, 3, All],
  FindProtoOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3, All],
  TestID -> "FindProtoOsculatingShell-walk-graph-equiv-bare-list"
]

(* a bundle of walk graphs: centers union across walks. *)

VerificationTest[
  Length @ FindProtoOsculatingShell[CompleteGraph[5],
    walkGraph /@ {{1, 2, 3}, {1, 4, 5}}, 2, 3, All],
  4,
  TestID -> "FindProtoOsculatingShell-multi-realisation-union"
]


VerificationTest[
  Length @ FindProtoOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3, UpTo[1]],
  1,
  TestID -> "FindProtoOsculatingShell-UpTo-caps"
]


VerificationTest[
  FindProtoOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3, 3],
  { },
  TestID -> "FindProtoOsculatingShell-count-exceeds-fails"
]

(* k = 1: trivial window {path[[i]]}; every vertex is an osculating
   center at its own distance to path[[i]], so we get one shell per
   vertex. *)

VerificationTest[
  Length @ FindProtoOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 1, All],
  VertexCount[CompleteGraph[5]],
  TestID -> "FindProtoOsculatingShell-k1-every-vertex"
]

(* Shells sorted by ascending radius: in K5 with k=1 the r=0 shell
   {path[[i]]} comes first (size 1), followed by the four r=1 shells
   (size 4 each). *)

VerificationTest[
  Length /@ FindProtoOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 1, All],
  {1, 4, 4, 4, 4},
  TestID -> "FindProtoOsculatingShell-sorted-by-radius"
]

(* The circle's seam necklaces, its radius and band forms, cyclic instances,
   and the Q_4 / octagon / Petersen fixtures are pinned against brute force in
   ProtoCircleTests.wlt (EuclideanInertHeads, T4); this section and the circle-pool
   section that followed it tested the old Method / Properties / DAG-pool API and the
   positional-tuple radius spec (a bare {rmin, rmax} third argument), both removed. *)

(* ===== RandomProtoParallel ===== *)

VerificationTest[
  protoSpread @ RandomProtoParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5, All],
  {{5, 6, 7, 8}},
  TestID -> "RandomProtoParallel-GridGraph-row-from-row"
]

VerificationTest[
  protoSpread @ RandomProtoParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 6, All],
  {{5, 6, 7, 8}},
  TestID -> "RandomProtoParallel-GridGraph-row-interior-vertex"
]

VerificationTest[
  protoSpread @ RandomProtoParallel[PathGraph[Range[5]], {1, 2, 3, 4, 5}, 3, All],
  {{1, 2, 3, 4, 5}},
  TestID -> "RandomProtoParallel-self-on-line"
]

VerificationTest[
  RandomProtoParallel[Graph[{1, 2, 3, 4}, {1 <-> 2, 3 <-> 4}], {1, 2}, 3, All],
  { },
  TestID -> "RandomProtoParallel-disconnected-empty"
]

VerificationTest[
  walkSequence /@ RandomProtoParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5, 1],
  {{5, 6, 7, 8}},
  TestID -> "RandomProtoParallel-strict-1"
]

VerificationTest[
  RandomProtoParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5, 2],
  { },
  TestID -> "RandomProtoParallel-strict-fails-when-too-few"
]

(* All under "Exhaustive" hands back the pool itself, as RandomProtoInfiniteLine does; its
   realisations are the parallels -- here the middle row of the 5 x 5 grid, one
   carrier, so the lone bundle stands alone *)
VerificationTest[
  With[{pa = RandomProtoParallel[GridGraph[{5, 5}], Range[5], 13, All]},
    {MatchQ[pa, _Graph | {__Graph}], protoSpread @ pa}],
  {True, {{11, 12, 13, 14, 15}}},
  TestID -> "RandomProtoParallel-All-returns-the-pool"
]

VerificationTest[
  RandomProtoParallel[CycleGraph[8], {1, 2, 3}, 6, All],
  { },
  TestID -> "RandomProtoParallel-CycleGraph-no-parallel"
]

VerificationTest[
  ProtoParallelQ[GridGraph[{4, 4}], {1, 2, 3, 4},
    First @ protoSpread @ RandomProtoParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5]],
  True,
  TestID -> "RandomProtoParallel-output-passes-ProtoParallelQ"
]


(* ===== RandomProtoPoint All ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    Sort @ (RandomProtoPoint[ g, All ]) === VertexList[ g ]
  ],
  True,
  TestID -> "RandomProtoPoint-All-returns-every-vertex"
]

VerificationTest[
  With[ { g = PetersenGraph[ ] },
    Length @ RandomProtoPoint[ g, All ] == VertexCount[ g ]
  ],
  True,
  TestID -> "RandomProtoPoint-All-length-equals-vertex-count"
]


(* RandomProtoInfiniteLine carries no Method axis any more (EuclideanInertHeads, T3): the count
   fixes the mode, and its class is pinned against brute force in ProtoInfiniteLineTests.wlt.
   The determinism and BothSides regression guards above stay
   meaningful only for RandomProtoParallel, which the walk-family item left untouched. *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ], line = First @ RandomProtoInfiniteLine[ GridGraph[ { 6, 6 } ], 1, 2, 1 ] },
    RandomProtoParallel[ g, line, 20, 1 ] === RandomProtoParallel[ g, line, 20, 1 ]
  ],
  True,
  TestID -> "RandomProtoParallel-default-deterministic"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ], line = First @ RandomProtoInfiniteLine[ GridGraph[ { 6, 6 } ], 1, 2, 1, RandomSeeding -> None ] },
    BlockRandom[ RandomProtoParallel[ g, line, 20, 1, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ], RandomSeeding -> 3 ] ===
      BlockRandom[ RandomProtoParallel[ g, line, 20, 1, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ], RandomSeeding -> 3 ]
  ],
  True,
  TestID -> "RandomProtoParallel-RandomSample-seeded-reproducible"
]

(* ===== RandomProtoInfiniteLine[g, segment] overload (the lines through a geodesic, ProtoInfiniteLine[seg]) ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = First @ RandomProtoSegment[ g, 1, 6, All ] },
      With[ { lines = RandomProtoInfiniteLine[ g, seg, All ] },
        ListQ[ lines ] && AllTrue[ lines,
          lst |-> Length[ lst ] >= Length[ seg ] && MemberQ[ Partition[ lst, Length @ seg, 1 ], seg ] ]
      ]
    ]
  ],
  True,
  TestID -> "RandomProtoInfiniteLine-segment-contains-segment"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = First @ RandomProtoSegment[ g, 1, 6, All ] },
      Sort @ RandomProtoInfiniteLine[ g, seg, All ] ===
        Sort @ Select[ RandomProtoInfiniteLine[ g, 1, 6, All ],
          lst |-> Length[ lst ] >= Length[ seg ] && MemberQ[ Partition[ lst, Length @ seg, 1 ], seg ] ]
    ]
  ],
  True,
  TestID -> "RandomProtoInfiniteLine-segment-matches-endpoint-filtered"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ] },
    RandomProtoInfiniteLine[ g, { 2, 3 }, 1 ] === { { 1, 2, 3, 4, 5 } }
  ],
  True,
  TestID -> "RandomProtoInfiniteLine-segment-PathGraph-recovers-full-path"
]

VerificationTest[
  RandomProtoInfiniteLine[ PathGraph[ Range[ 5 ] ], { 2, 3 }, 99 ],
  { },
  TestID -> "RandomProtoInfiniteLine-segment-strict-undersupply-Failed"
]


(* RandomProtoInfiniteLine carries no "Direction" option any more (EuclideanInertHeads, T3):
   both the point form and the RandomProtoInfiniteLine[g, seq] prolongation form always grow
   from both ends, and there is no ::baddirection message left to raise. *)


(* ===== The extensions of a geodesic: ProtoInfiniteLine[germ] and RandomProtoGeodesic at scale Infinity ===== *)

(* the line through a germ: ProtoInfiniteLine[seg] spreads to RandomProtoInfiniteLine, on a walk germ and on a geodesic-DAG germ *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = ProtoMeasurement[ g, ProtoSegment[ 1, 11 ], "Graph" ] },
      Sort @ protoSpread @ ProtoMeasurement[ g, ProtoInfiniteLine[ { 6, 7 } ], "Graph" ] ===
        Sort @ RandomProtoInfiniteLine[ g, 6, 7, All ] &&
      Sort @ protoSpread @ ProtoMeasurement[ g, ProtoInfiniteLine[ seg ], "Graph" ] ===
        Sort @ RandomProtoInfiniteLine[ g, 1, 11, All ]
    ]
  ],
  True,
  TestID -> "ProtoInfiniteLine-germ-is-RandomProtoInfiniteLine"
]

(* a bent germ keeps its own edges in the middle, so it has fewer lines than its ends; a vertex germ, also a list-labelled one, is ProtoInfiniteLine[p, p] *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ], torus = ProtoSubstrate[ "SquareTorusGraph", "Small" ] },
    { Length @ ProtoMeasurement[ g, ProtoInfiniteLine[ { 16, 23, 24 } ], "Graph" ],
      ProtoMeasurement[ g, ProtoInfiniteLine[ { 16, 23, 24 } ], "Cardinality" ] < ProtoMeasurement[ g, ProtoInfiniteLine[ 16, 24 ], "Cardinality" ],
      Sort @ protoSpread @ ProtoMeasurement[ g, ProtoInfiniteLine[ 25 ], "Graph" ] === Sort @ protoSpread @ ProtoMeasurement[ g, ProtoInfiniteLine[ 25, 25 ], "Graph" ],
      Sort @ protoSpread @ ProtoMeasurement[ torus, ProtoInfiniteLine[ { 1, 1 } ], "Graph" ] ===
        Sort @ protoSpread @ ProtoMeasurement[ torus, ProtoInfiniteLine[ { 1, 1 }, { 1, 1 } ], "Graph" ] } ],
  { 1, True, True, True },
  TestID -> "ProtoInfiniteLine-germ-bent-and-vertex"
]

(* a budget of no edge is the bundle itself: all six geodesics from 1 to 11 *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = ProtoMeasurement[ g, ProtoSegment[ 1, 11 ], "Graph" ] },
      Sort @ walkSeqs @ RandomProtoGeodesic[ g, seg, Infinity, UpTo[ 0 ], All, "Direction" -> "BothSides" ] === Sort @ protoSpread @ seg
    ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-UpTo-0-is-the-bundle"
]

(* every extension is a geodesic containing the seed, with at most k edges added on each side *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], seed = { 6, 7 }, k = 2 },
    AllTrue[ walkSeqs @ RandomProtoGeodesic[ g, seed, Infinity, UpTo[ k ], All, "Direction" -> "BothSides" ],
      w |-> ProtoSegmentQ[ g, w ] &&
        With[ { pos = SequencePosition[ w, seed ] },
          pos =!= { } && pos[[ 1, 1 ]] - 1 <= k && Length[ w ] - pos[[ 1, 2 ]] <= k ] ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-germ-extensions-are-geodesics-within-budget"
]

(* inextensible within the budget: a side still under budget has no neighbour prolonging the geodesic *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], seed = { 6, 7 }, k = 2 },
    AllTrue[ walkSeqs @ RandomProtoGeodesic[ g, seed, Infinity, UpTo[ k ], All, "Direction" -> "BothSides" ],
      w |-> With[ { pos = First @ SequencePosition[ w, seed ] },
        ( pos[[ 1 ]] - 1 == k ||
          NoneTrue[ AdjacencyList[ g, First @ w ], GraphDistance[ g, #, Last @ w ] == Length[ w ] & ] ) &&
        ( Length[ w ] - pos[[ 2 ]] == k ||
          NoneTrue[ AdjacencyList[ g, Last @ w ], GraphDistance[ g, First @ w, # ] == Length[ w ] & ] ) ] ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-germ-maximal-within-budget"
]

(* where the two ends never interact -- the interior grid edge and the path -- the extensions within a budget are the lines through the germ cut at
   the budget on each side, for a budget UpTo[k], an exact {k} and a range *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], seed = { 6, 7 } },
    { lines = RandomProtoInfiniteLine[ g, seed, All ] },
    { cut = { lo, hi } |-> Union @ Select[
        Map[ line |-> With[ { pos = First @ SequencePosition[ line, seed ] },
            Take[ line, { Max[ 1, pos[[ 1 ]] - hi ], Min[ Length @ line, pos[[ 2 ]] + hi ] } ] ], lines ],
        w |-> With[ { pos = First @ SequencePosition[ w, seed ] }, Max[ pos[[ 1 ]] - 1, Length[ w ] - pos[[ 2 ]] ] >= lo ] ] },
    AllTrue[ { { UpTo[ 1 ], { 0, 1 } }, { UpTo[ 2 ], { 0, 2 } }, { UpTo[ 3 ], { 0, 3 } }, { { 2 }, { 2, 2 } }, { { 1, 2 }, { 1, 2 } },
        { Infinity, { 0, Infinity } } },
      Apply[ { k, range } |-> Sort @ walkSeqs @ RandomProtoGeodesic[ g, seed, Infinity, k, All, "Direction" -> "BothSides" ] === cut @@ range ] ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-germ-is-the-cut-lines-GridGraph"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ], seed = { 4, 5 } },
    { lines = RandomProtoInfiniteLine[ g, seed, All ] },
    { cut = { lo, hi } |-> Union @ Select[
        Map[ line |-> With[ { pos = First @ SequencePosition[ line, seed ] },
            Take[ line, { Max[ 1, pos[[ 1 ]] - hi ], Min[ Length @ line, pos[[ 2 ]] + hi ] } ] ], lines ],
        w |-> With[ { pos = First @ SequencePosition[ w, seed ] }, Max[ pos[[ 1 ]] - 1, Length[ w ] - pos[[ 2 ]] ] >= lo ] ] },
    AllTrue[ { { UpTo[ 1 ], { 0, 1 } }, { UpTo[ 2 ], { 0, 2 } }, { UpTo[ 5 ], { 0, 5 } }, { { 2 }, { 2, 2 } }, { { 2, 5 }, { 2, 5 } },
        { Infinity, { 0, Infinity } } },
      Apply[ { k, range } |-> Sort @ walkSeqs @ RandomProtoGeodesic[ g, seed, Infinity, k, All, "Direction" -> "BothSides" ] === cut @@ range ] ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-germ-is-the-cut-lines-PathGraph-asymmetric"
]

(* a geodesic-DAG germ is its geodesics: the extensions and the line atoms spread to the union over the six geodesics from 1 to 11 *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = ProtoMeasurement[ g, ProtoSegment[ 1, 11 ], "Graph" ] },
      Sort @ walkSeqs @ RandomProtoGeodesic[ g, seg, Infinity, UpTo[ 1 ], All, "Direction" -> "BothSides" ] ===
        Sort @ Union @ Catenate[ walkSeqs @ RandomProtoGeodesic[ g, #, Infinity, UpTo[ 1 ], All,
            "Direction" -> "BothSides" ] & /@ protoSpread @ seg ] &&
      Sort @ protoSpread @ ProtoMeasurement[ g, ProtoInfiniteLine[ seg ], "Graph" ] ===
        Sort @ Union @ Catenate[ RandomProtoInfiniteLine[ g, #, All ] & /@ protoSpread @ seg ]
    ]
  ],
  True,
  TestID -> "ProtoInfiniteLine-bundle-germ-spreads-to-its-geodesics"
]

(* on C_6 through the edge 1-2 the ends interact: a budget of 2 already buys all three lines, the atoms of ProtoInfiniteLine[{1, 2}] *)
VerificationTest[
  { Sort @ protoSpread @ ProtoMeasurement[ CycleGraph[ 6 ], ProtoInfiniteLine[ { 1, 2 } ], "Graph" ],
    Sort @ walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], { 1, 2 }, Infinity, UpTo[ 2 ], All, "Direction" -> "BothSides" ] },
  { Sort @ { { 6, 1, 2, 3 }, { 1, 2, 3, 4 }, { 5, 6, 1, 2 } }, Sort @ { { 6, 1, 2, 3 }, { 1, 2, 3, 4 }, { 5, 6, 1, 2 } } },
  TestID -> "ProtoInfiniteLine-germ-C6-compatibility"
]

(* "Direction": only past the right end, only past the left end *)
VerificationTest[
  { walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 7 ] ], { 3, 4 }, Infinity, UpTo[ 2 ], All, "Direction" -> "Forward" ],
    walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 7 ] ], { 3, 4 }, Infinity, UpTo[ 2 ], All, "Direction" -> "Backward" ],
    walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 7 ] ], { 3, 4 }, Infinity, Infinity, All, "Direction" -> "Forward" ] },
  { { { 3, 4, 5, 6 } }, { { 1, 2, 3, 4 } }, { { 3, 4, 5, 6, 7 } } },
  TestID -> "RandomProtoGeodesic-germ-Direction"
]

(* one class under every next-vertex function *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    SameQ @@ ( Sort @ walkSeqs @ RandomProtoGeodesic[ g, { 6, 7 }, Infinity, UpTo[ 2 ], All, "NextVertexFunction" -> #,
        "Direction" -> "BothSides" ] & /@
      { Identity, RandomSample } )
  ],
  True,
  TestID -> "RandomProtoGeodesic-germ-class-invariant-under-NextVertexFunction"
]

(* the line atoms carry the family by DP -- one atom per admissible end pair, count, occupation, lengths and ends without enumeration *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { pool = ProtoMeasurement[ g, ProtoInfiniteLine[ { 6, 7 } ], "Graph" ] },
      MatchQ[ pool, { _Graph, __Graph } ] &&
      Total[ Max @ ProtoMeasurement[ g, #, "VertexDensity" ] & /@ pool ] === Length @ protoSpread @ pool &&
      ProtoMeasurement[ g, ProtoInfiniteLine[ { 6, 7 } ], "Cardinality" ] === Length @ protoSpread @ pool &&
      Total @ ProtoMeasurement[ g, pool, "VertexDensity" ] === Total[ Length /@ protoSpread @ pool ] &&
      Sort @ Union[ First /@ protoSpread @ pool ] === { 1, 13 } &&
      Sort @ Union[ Last /@ protoSpread @ pool ] === { 4, 16 }
    ]
  ],
  True,
  TestID -> "ProtoInfiniteLine-germ-DP-counts-match-enumeration"
]

(* the longest lines are a selection on the atoms, and keep the atom form *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { pool = ProtoMeasurement[ g, ProtoInfiniteLine[ { 6, 7 } ], "Graph" ] },
      With[ { longest = SelectProtoWalk[ g, pool, All, "From" -> "MaxLength" ] },
        MatchQ[ longest, _Graph | { __Graph } ] &&
        Sort @ protoSpread @ longest === Sort @ MaximalBy[ protoSpread @ pool, Length ]
      ]
    ]
  ],
  True,
  TestID -> "ProtoInfiniteLine-germ-longest-by-SelectProtoWalk"
]

(* the count contract: count-less is one witness of the class, UpTo is soft, a strict n fails on under-supply *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { one = RandomProtoGeodesic[ g, { 6, 7 }, Infinity, UpTo[ 2 ], "Direction" -> "BothSides" ],
            all = walkSeqs @ RandomProtoGeodesic[ g, { 6, 7 }, Infinity, UpTo[ 2 ], All, "Direction" -> "BothSides" ] },
      MatchQ[ one, _Graph ] && MemberQ[ all, walkSeq @ one ] &&
      Length @ RandomProtoGeodesic[ g, { 6, 7 }, Infinity, UpTo[ 2 ], UpTo[ 3 ], "Direction" -> "BothSides" ] == 3 &&
      RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 2, 3 }, Infinity, Infinity, 99, "Direction" -> "BothSides" ] === { }
    ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-germ-count-contract"
]

(* ProtoShell / the circle's representatives: a bounded radius makes the answer depend only on
   the ball B(p, r + 1) / B(p, r + 2) around the centre.  The "Metric" and
   "Separating" recipes are graph-intrinsic; the "Embedding" recipe still
   uses the full graph for its spectral coordinates, so the local-vs-global
   cross-check is for "Metric" / "Separating". *)

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ], p = 45 },
    Keys @ ProtoMeasurement[ g, ProtoShell[ p, 2 ], "VertexDensity" ] === Keys @ ProtoMeasurement[ NeighborhoodGraph[ g, p, 3 ], ProtoShell[ p, 2 ], "VertexDensity" ]
  ],
  True,
  TestID -> "ProtoShell-locality-Metric"
]

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ], p = 45 },
    Sort[ Sort /@ RandomProtoCircle[ g, ProtoCircle[ p, { 1, 2 } ], All ] ] ===
      Sort[ Sort /@ RandomProtoCircle[ NeighborhoodGraph[ g, p, 4 ], ProtoCircle[ p, { 1, 2 } ], All ] ]
  ],
  True,
  TestID -> "NamedConstructionSampler-circle-locality-Metric"
]


(* a capped line query returns members of the full family (the cap prunes the
   enumeration, never invents realisations) *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { family = RandomProtoInfiniteLine[ g, 1, 9, All ] },
      MemberQ[ family, First @ RandomProtoInfiniteLine[ g, 1, 9, 1 ] ] &&
        SubsetQ[ family, RandomProtoInfiniteLine[ g, 1, 9, UpTo[ 3 ] ] ] ]
  ],
  True,
  TestID -> "RandomProtoInfiniteLine-cap-subset-of-family"
]

VerificationTest[
  Length @ RandomProtoInfiniteLine[ GridGraph[ { 3, 3 } ], 1, 9, 3 ],
  3,
  TestID -> "RandomProtoInfiniteLine-strict-count-exact"
]

(* the diameter lines through opposite corners are the longest ones, a selection on the pool *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { longest = SelectProtoWalk[ g, RandomProtoInfiniteLine[ g, 1, 9, All ], All, "From" -> "MaxLength" ] },
      AllTrue[ longest, Length[ # ] - 1 == GraphDiameter[ g ] & ] ]
  ],
  True,
  TestID -> "RandomProtoInfiniteLine-diameter-lines-by-MaxLength"
]

EndTestSection[]
