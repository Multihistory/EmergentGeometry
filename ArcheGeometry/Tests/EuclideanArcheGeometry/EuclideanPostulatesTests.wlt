BeginTestSection["EuclideanPostulates"]

walkGraph       = walk |-> PathGraph[ MapIndexed[ { First @ #2, #1 } &, walk ], DirectedEdges -> True ];
geodesicGraph      = ArcheGeometry`PackageScope`geodesicGraph;
geodesicCycleGraph = ArcheGeometry`PackageScope`geodesicCycleGraph;
walkSequence       = ArcheGeometry`PackageScope`walkSequence;
archeSpread        = ArcheGeometry`PackageScope`archeSpread;
closedWalkGraph = walk |-> With[ { core = MapIndexed[ { First @ #2, #1 } &, If[ Length[ walk ] >= 2 && First @ walk === Last @ walk, Most @ walk, walk ] ] },
  Graph[ core, DirectedEdge @@@ Partition[ core, 2, 1, 1 ] ] ];
walkSeq[ w_Graph ] := Last /@ VertexList[ w ]
walkSeqs[ ws_List ] := walkSeq /@ ws
stopAt[ q_ ] := "StoppingCondition" -> ( Last[ # ] === q & )
endingAt[ ws_List, q_ ] := Select[ ws, Last @ Last @ VertexList @ # === q & ]

(* ===== RandomArchePoint ===== *)

(* RandomArchePoint[graph, reg, n] after RandomPoint[reg, n]: the region is a vertex List, a density or an inert head,
   its pool the keys of the density; "PairwiseDistance" is a condition on the drawn tuple (FindInfraPointRegion, T1). *)

VerificationTest[
  With[ { g = PetersenGraph[ ] },
    MemberQ[ VertexList @ g, RandomArchePoint[ g ] ] ],
  True,
  TestID -> "RandomInfraPoint-single-vertex"
]

VerificationTest[
  With[ { g = PetersenGraph[ ] },
    With[ { pts = RandomArchePoint[ g, 3 ] },
      Length @ pts == 3 && DuplicateFreeQ @ pts && SubsetQ[ VertexList @ g, pts ] ] ],
  True,
  TestID -> "RandomInfraPoint-multiple-vertices"
]

VerificationTest[
  Keys @ Options @ RandomArchePoint,
  { "PairwiseDistance", "MaxCliques", "NextVertexFunction", RandomSeeding },
  TestID -> "RandomInfraPoint-options-From-and-Distance-gone"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ] },
    { RandomArchePoint[ g, { 5 } ], Length @ RandomArchePoint[ g, 5 ] } ],
  { 5, 5 },
  TestID -> "RandomInfraPoint-bare-integer-is-a-count"
]

(* ----- one pool test per row of the translation table ----- *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Sort @ RandomArchePoint[ g, GraphCenter @ g, All ] === Sort @ GraphCenter @ g ],
  True,
  TestID -> "RandomInfraPoint-pool-center"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    RandomArchePoint[ g, { First @ GraphCenter @ g } ] ],
  13,
  TestID -> "RandomInfraPoint-pool-one-vertex"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ] },
    Sort @ RandomArchePoint[ g, GraphPeriphery @ g, All ] ],
  { 1, 5 },
  TestID -> "RandomInfraPoint-pool-periphery"
]

VerificationTest[
  Sort @ RandomArchePoint[ PetersenGraph[ ], { 4, 2, 3, 2 }, All ],
  { 2, 3, 4 },
  TestID -> "RandomInfraPoint-pool-vertex-list-distinct"
]

VerificationTest[
  With[ { g = PetersenGraph[ ] },
    { pts = RandomArchePoint[ g, { 2, 3, 4 }, 2 ] },
    Length @ pts == 2 && SubsetQ[ { 2, 3, 4 }, pts ] ],
  True,
  TestID -> "RandomInfraPoint-draw-from-vertex-list"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort @ RandomArchePoint[ g, ArcheMeasurement[ g, ArcheSegment[ 1, 25 ], "Midpoint" ], All ] ===
      Select[ VertexList @ g, v |-> GraphDistance[ g, 1, v ] == 4 && GraphDistance[ g, v, 25 ] == 4 ] ],
  True,
  TestID -> "RandomInfraPoint-pool-density-support"
]

VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ RandomArchePoint[ g, ArcheShell[ 41, 3 ], All ] === Select[ VertexList @ g, GraphDistance[ g, 41, # ] == 3 & ] ],
  True,
  TestID -> "RandomInfraPoint-pool-shell"
]

VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ RandomArchePoint[ g, ArcheShell[ 41, { 2, 3 } ], All ] ===
      Select[ VertexList @ g, 2 <= GraphDistance[ g, 41, # ] <= 3 & ] ],
  True,
  TestID -> "RandomInfraPoint-pool-shell-band"
]

VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ RandomArchePoint[ g, ArcheBall[ 41, 2 ], All ] === Select[ VertexList @ g, GraphDistance[ g, 41, # ] <= 2 & ] ],
  True,
  TestID -> "RandomInfraPoint-pool-ball"
]

VerificationTest[
  With[ { g = CycleGraph[ 9 ] },
    Sort @ RandomArchePoint[ g, ArcheShell[ 1, VertexEccentricity[ g, 1 ] ], All ] ],
  { 5, 6 },
  TestID -> "RandomInfraPoint-pool-farthest"
]

VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ RandomArchePoint[ g, ArcheIntersection[ ArcheShell[ 1, 8 ], ArcheShell[ 81, 8 ] ], All ] ===
      Select[ VertexList @ g, GraphDistance[ g, 1, # ] == 8 && GraphDistance[ g, 81, # ] == 8 & ] ],
  True,
  TestID -> "RandomInfraPoint-pool-every-anchor"
]

(* the distance to a vertex set C is d(v, C) = min over c in C of d(v, c): the shell about C is a layer of the set *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Sort @ RandomArchePoint[ g, ArcheShell[ GraphCenter @ g, 1 ], All ] ===
      Select[ VertexList @ g, v |-> Min[ GraphDistance[ g, #, v ] & /@ GraphCenter @ g ] == 1 ] ],
  True,
  TestID -> "RandomInfraPoint-pool-shell-about-center"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    Sort @ RandomArchePoint[ g, ArcheBall[ GraphCenter @ g, 1 ], All ] ===
      Select[ VertexList @ g, v |-> Min[ GraphDistance[ g, #, v ] & /@ GraphCenter @ g ] <= 1 ] ],
  True,
  TestID -> "RandomInfraPoint-pool-ball-about-center"
]

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ] },
    { pool = Sort @ RandomArchePoint[ g, ArcheBall[ { 12, 89 }, 3 ], All ] },
    { Length @ pool,
      pool === Union[ Select[ VertexList @ g, GraphDistance[ g, 12, # ] <= 3 & ], Select[ VertexList @ g, GraphDistance[ g, 89, # ] <= 3 & ] ] } ],
  { 34, True },
  TestID -> "RandomInfraPoint-pool-union-of-balls"
]

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ] },
    { pool = Sort @ RandomArchePoint[ g, ArcheShell[ { 45, 47 }, 2 ], All ] },
    { Length @ pool, IntersectingQ[ pool, { 45, 47 } ],
      pool === Select[ VertexList @ g, Min[ GraphDistance[ g, 45, # ], GraphDistance[ g, 47, # ] ] == 2 & ] } ],
  { 12, False, True },
  TestID -> "RandomInfraPoint-pool-shell-of-a-set-is-the-outer-layer"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort @ RandomArchePoint[ g, ArcheSegment[ 1, 13 ], All ] ===
      Select[ VertexList @ g, GraphDistance[ g, 1, # ] + GraphDistance[ g, #, 13 ] == GraphDistance[ g, 1, 13 ] & ] ],
  True,
  TestID -> "RandomInfraPoint-pool-segment"
]

VerificationTest[
  Sort @ RandomArchePoint[ PathGraph[ Range[ 6 ] ], ArcheInfiniteLine[ 2, 3 ], All ],
  Range[ 6 ],
  TestID -> "RandomInfraPoint-pool-line"
]

VerificationTest[
  Sort @ RandomArchePoint[ GridGraph[ { 5, 5 } ], ArcheUnion[ ArcheShell[ 1, 1 ], ArcheShell[ 25, 1 ] ], All ],
  { 2, 6, 20, 24 },
  TestID -> "RandomInfraPoint-pool-union"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort @ RandomArchePoint[ g, Complement[ VertexList @ g, RandomArchePoint[ g, ArcheBall[ 13, 1 ], All ] ], All ] ===
      Select[ VertexList @ g, GraphDistance[ g, 13, # ] > 1 & ] ],
  True,
  TestID -> "RandomInfraPoint-pool-complement"
]

(* ----- "PairwiseDistance": a condition on the drawn tuple ----- *)

VerificationTest[
  Sort @ RandomArchePoint[ PathGraph[ Range[ 5 ] ], 2, "PairwiseDistance" -> 4 ],
  { 1, 5 },
  TestID -> "RandomInfraPoint-pairwise-distance-exact"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    With[ { vs = RandomArchePoint[ g, 4, "PairwiseDistance" -> "Max" ] },
      Min[ GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] & /@ Subsets[ vs, { 2 } ] ] == 5 ] ],
  True,
  TestID -> "RandomInfraPoint-Max-maximizes-minimum-gap"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    With[ { spread = RandomArchePoint[ g, 4, "PairwiseDistance" -> "Spread" ], corners = { 1, 6, 31, 36 } },
      With[ { spreadDists = GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] & /@ Subsets[ spread, { 2 } ],
              cornerDists = GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] & /@ Subsets[ corners, { 2 } ] },
        Min @ spreadDists == 5 && Variance @ spreadDists <= Variance @ cornerDists ] ] ],
  True,
  TestID -> "RandomInfraPoint-Spread-minimizes-variance-at-optimal-gap"
]

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { shell = Select[ VertexList @ g, GraphDistance[ g, 25, # ] == 3 & ],
      gap = s |-> Min[ GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] & /@ Subsets[ s, { 2 } ] ] },
    { pts = ( SeedRandom[ 1 ]; RandomArchePoint[ g, ArcheShell[ GraphCenter @ g, 3 ], 3, "PairwiseDistance" -> "Max", RandomSeeding -> None ] ) },
    Length @ pts == 3 && SubsetQ[ shell, pts ] && gap @ pts == Max[ gap /@ Subsets[ shell, { 3 } ] ] ],
  True,
  TestID -> "RandomInfraPoint-spread-on-the-circle-about-the-center"
]

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    AllTrue[
      Tuples[ { { ArcheBall[ 25, 3 ], ArcheShell[ 25, { 2, 3 } ], ArcheSegment[ 1, 49 ], ArcheUnion[ ArcheBall[ 1, 2 ], ArcheBall[ 49, 2 ] ] },
        Range[ 5 ] } ],
      Apply[ { reg, seed } |-> With[ { pool = Keys @ ArcheMeasurement[ g, reg, "VertexDensity" ] },
        { pts = ( SeedRandom[ seed ]; RandomArchePoint[ g, reg, 3, "PairwiseDistance" -> { 2, 4 }, RandomSeeding -> None ] ) },
        Length @ pts == 3 && DuplicateFreeQ @ pts && SubsetQ[ pool, pts ] &&
          AllTrue[ Subsets[ pts, { 2 } ], 2 <= GraphDistance[ g, #[[ 1 ]], #[[ 2 ]] ] <= 4 & ] ] ] ] ],
  True,
  TestID -> "RandomInfraPoint-draws-lie-in-the-region-and-meet-the-pairwise-distance"
]

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    AllTrue[ Range[ 5 ],
      seed |-> With[ { pts = ( SeedRandom[ seed ]; RandomArchePoint[ g, ArcheBall[ 25, 2 ], 2, "PairwiseDistance" -> "Max", RandomSeeding -> None ] ) },
        SubsetQ[ Select[ VertexList @ g, GraphDistance[ g, 25, # ] <= 2 & ], pts ] && GraphDistance[ g, Sequence @@ pts ] == 4 ] ] ],
  True,
  TestID -> "RandomInfraPoint-Max-draws-lie-in-the-region"
]

(* ----- empty results ----- *)

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { RandomArchePoint[ g, { } ], RandomArchePoint[ g, { }, 2 ], RandomArchePoint[ g, { }, UpTo[ 2 ] ], RandomArchePoint[ g, { }, All ],
      RandomArchePoint[ g, { }, 2, "PairwiseDistance" -> "Max" ] } ],
  { { }, { }, { }, { }, { } },
  TestID -> "RandomInfraPoint-empty-vertex-list"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { RandomArchePoint[ g, ArcheShell[ 13, 100 ] ], RandomArchePoint[ g, ArcheShell[ 13, 100 ], 1 ],
      RandomArchePoint[ g, ArcheShell[ 13, 100 ], UpTo[ 3 ], "PairwiseDistance" -> { 1, 2 } ] } ],
  { { }, { }, { } },
  TestID -> "RandomInfraPoint-empty-region"
]

VerificationTest[
  RandomArchePoint[ GridGraph[ { 5, 5 } ], ArcheBall[ 13, 1 ], 2, "PairwiseDistance" -> 4 ],
  { },
  TestID -> "RandomInfraPoint-no-tuple-meets-the-pairwise-distance"
]

VerificationTest[
  RandomArchePoint[ PathGraph[ Range[ 3 ] ], 3, "PairwiseDistance" -> 5 ],
  { },
  TestID -> "RandomInfraPoint-exact-fails-impossible-distance"
]

VerificationTest[
  RandomArchePoint[ PathGraph[ Range[ 3 ] ], 10 ],
  { },
  TestID -> "RandomInfraPoint-exact-fails-when-too-few"
]

VerificationTest[
  With[ { pts = RandomArchePoint[ PathGraph[ Range[ 3 ] ], UpTo[ 10 ] ] },
    Sort @ pts ],
  { 1, 2, 3 },
  TestID -> "RandomInfraPoint-upto-returns-available"
]

(* ----- list-labelled vertices: a region is a List of vertices, and the graph settles { 2, 2 } ----- *)

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    { VertexQ[ g, RandomArchePoint[ g ] ], VertexQ[ g, RandomArchePoint[ g, ArcheBall[ { 1, 1 }, 1 ] ] ],
      AllTrue[ RandomArchePoint[ g, 3 ], VertexQ[ g, # ] & ] } ],
  { True, True, True },
  TestID -> "RandomInfraPoint-list-labelled-draws-are-vertices"
]

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    { Sort @ RandomArchePoint[ g, { { 1, 1 }, { 3, 3 } }, All ], RandomArchePoint[ g, { { 2, 2 } } ], RandomArchePoint[ g, { 2, 2 } ],
      RandomArchePoint[ PathGraph[ Range[ 3 ] ], { 2, 2 }, All ] } ],
  { { { 1, 1 }, { 3, 3 } }, { 2, 2 }, { 2, 2 }, { 2 } },
  TestID -> "RandomInfraPoint-list-labelled-graph-settles-the-region"
]

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    Sort @ RandomArchePoint[ g, ArcheBall[ { 2, 2 }, 1 ], All ] ],
  { { 1, 2 }, { 2, 1 }, { 2, 2 }, { 2, 3 }, { 3, 2 } },
  TestID -> "RandomInfraPoint-list-labelled-ball"
]

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    MemberQ[ { { { 1, 1 }, { 3, 3 } }, { { 1, 3 }, { 3, 1 } } },
      Sort @ RandomArchePoint[ g, ArcheShell[ { 2, 2 }, 2 ], 2, "PairwiseDistance" -> 4 ] ] ],
  True,
  TestID -> "RandomInfraPoint-list-labelled-pairwise-distance"
]

(* RandomArcheSegment's members, densities and count contract are pinned against
   brute force in InfraSegmentTests.wlt / InfraMeasurementTests.wlt
   (EuclideanInertHeads, T2); this section tested the old Method / Properties /
   DAG-return API, since removed -- the count-less call is a vertex list, not a
   geodesic DAG, and there is no Properties or Method axis to reject any more. *)

(* The narrowed bundles now come from RandomArcheGeodesic at scale Infinity, where
   the shortest window is the segment class and a selector refines it; the endpoint is a
   stopping condition, and the walks that end there a Select. *)

VerificationTest[
  With[{g = GridGraph[{3, 3}],
        degSum = w |-> VertexDegree[GridGraph[{3, 3}], w[[-2]]] + VertexDegree[GridGraph[{3, 3}], w[[-1]]]},
    With[{paths = walkSeqs @ endingAt[RandomArcheGeodesic[g, 1, Infinity, Infinity, All, stopAt[9], "NextVertexFunction" -> MinimalBy[degSum]], 9]},
      Length[paths] >= 1 &&
        AllTrue[paths, Length[#] - 1 == GraphDistance[g, 1, 9] &]
    ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-Minimal-stays-geodesic"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}],
        degSum = w |-> VertexDegree[GridGraph[{4, 4}], w[[-2]]] + VertexDegree[GridGraph[{4, 4}], w[[-1]]]},
    BlockRandom[
      Length @ walkSeqs @ endingAt[RandomArcheGeodesic[g, 1, Infinity, Infinity, All, stopAt[16],
        "NextVertexFunction" -> MinimalBy[degSum] /* (RandomSample[#, UpTo[1]] &), RandomSeeding -> None ], 16] <= 1,
      RandomSeeding -> 42
    ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-Minimal-pruning-beam-1"
]

VerificationTest[
  With[{g = GridGraph[{3, 3}],
        degSum = w |-> VertexDegree[GridGraph[{3, 3}], w[[-2]]] + VertexDegree[GridGraph[{3, 3}], w[[-1]]]},
    Length @ walkSeqs @ endingAt[RandomArcheGeodesic[g, 1, Infinity, Infinity, UpTo[2], stopAt[9], "NextVertexFunction" -> MinimalBy[degSum]], 9]
  ],
  _Integer?(# <= 2 &),
  SameTest -> MatchQ,
  TestID -> "RandomInfraGeodesic-Minimal-UpTo-truncates"
]

(* RandomArcheSegment carries no Method any more (EuclideanInertHeads, T2). *)


(* ===== RandomArcheWalk (walk family) ===== *)

(* Properties is the class axis: "Simple" gives the simple paths. *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {w = First @ walkSeqs @ endingAt[RandomArcheWalk[g, 1, Infinity, All, stopAt[9],
       Properties -> { "Simple" }], 9]},
    ArcheWalkQ[g, w] && DuplicateFreeQ[w]],
  True,
  TestID -> "RandomInfraWalk-simple-properties-class"
]

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    AllTrue[walkSeqs @ endingAt[RandomArcheWalk[g, 1, UpTo[ 8 ], All, stopAt[9], Properties -> { "Simple" }], 9], DuplicateFreeQ]],
  True,
  TestID -> "RandomInfraWalk-Simple-paths"
]

(* "Simple" has no repeats at any length. *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    With[{walks = walkSeqs @ endingAt[RandomArcheWalk[g, 1, {4}, All, stopAt[9], Properties -> { "Simple" }], 9]},
      Length[walks] >= 1 && AllTrue[walks, DuplicateFreeQ]
    ]
  ],
  True,
  TestID -> "RandomInfraWalk-Simple-no-repeats"
]

(* The local geodesic rules live on RandomArcheGeodesic: the shortest window at scale
   Infinity is the global geodesic from the first vertex. *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    Sort @ walkSeqs @ endingAt[RandomArcheGeodesic[g, 1, Infinity, Infinity, All, stopAt[9],
        Properties -> { "Simple" }], 9] ===
      Sort @ RandomArcheSegment[g, 1, 9, All]
  ],
  True,
  TestID -> "RandomInfraGeodesic-Shortest-scale-Infinity-equals-geodesics"
]

VerificationTest[
  With[{g = CycleGraph[6]},
    Sort @ walkSeqs @ endingAt[RandomArcheGeodesic[g, 1, 2, Infinity, All, stopAt[4],
        Properties -> { "Simple" }], 4]
  ],
  Sort[{{1, 2, 3, 4}, {1, 6, 5, 4}}],
  TestID -> "RandomInfraGeodesic-Shortest-scale-2-cycle-geodesics"
]


VerificationTest[
  With[{g = CycleGraph[6]},
    Sort @ walkSeqs @ endingAt[RandomArcheGeodesic[g, 1, 2, Infinity, All, stopAt[4],
        Properties -> { "Simple", { "Geodesic", "Window" -> 2 } }], 4]
  ],
  Sort[{{1, 2, 3, 4}, {1, 6, 5, 4}}],
  TestID -> "RandomInfraGeodesic-Straightness-scale-2-cycle-symmetric"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    BlockRandom[
      Length @ walkSeqs @ endingAt[RandomArcheGeodesic[g, 1, 2, Infinity, All, stopAt[16],
        Properties -> { "Simple", { "Geodesic", "Window" -> 2 } }, "NextVertexFunction" -> (RandomSample[#, UpTo[1]] &), RandomSeeding -> None ], 16] <= 1,
      RandomSeeding -> 42
    ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-Straightness-pruning-beam-1"
]

(* A selector composed with "Simple" still gives simple walks. *)

VerificationTest[
  With[{g = GridGraph[{3, 3}],
        degSum = w |-> VertexDegree[GridGraph[{3, 3}], w[[-2]]] + VertexDegree[GridGraph[{3, 3}], w[[-1]]]},
    With[{walks = walkSeqs @ endingAt[RandomArcheGeodesic[g, 1, 1, {4}, All, stopAt[9],
            Properties -> { "Simple" }, "NextVertexFunction" -> { MinimalBy[degSum], 1 }], 9]},
      AllTrue[walks, DuplicateFreeQ]
    ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-Simple-Minimal-valid-walks"
]

(* RandomArcheInfiniteLine's atoms, members, densities and the C6 compatibility fixture are
   pinned against brute force in InfraInfiniteLineTests.wlt (EuclideanInertHeads, T3); this
   whole section tested the old Method / Properties / DAG-pool API, since removed. *)

(* ===== ArcheShell ===== *)

(* the level surface { v : d(c, v) = r }; the separating subsets are RandomArcheSphere's, InfraSphereTests.wlt *)

VerificationTest[
  With[{g = PathGraph[Range[5]]},
    Sort @ Keys @ ArcheMeasurement[ g, ArcheShell[ 3, 2 ], "VertexDensity" ]
  ],
  {1, 5},
  TestID -> "InfraShell-default-equidistant"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    With[{result = Keys @ ArcheMeasurement[ g, ArcheShell[ 6, {1, 2} ], "VertexDensity" ]},
      result =!= {} &&
      AllTrue[result, v |-> 1 <= GraphDistance[g, 6, v] <= 2]
    ]
  ],
  True,
  TestID -> "InfraShell-range-radius"
]

VerificationTest[
  With[{g = PetersenGraph[]},
    MatchQ[Keys @ ArcheMeasurement[ g, ArcheShell[ 1, 2 ], "VertexDensity" ], {__Integer}]
  ],
  True,
  TestID -> "InfraShell-default-single-result"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    FindArcheBisectingHyperplane[ g, 1, 36, 1, Properties -> { "Separating" } ] ===
      FindArcheBisectingHyperplane[ g, 1, 36, 1, Properties -> { "Separating" } ]
  ],
  True,
  TestID -> "FindInfraBisectingHyperplane-default-deterministic"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    BlockRandom[ FindArcheBisectingHyperplane[ g, 1, 36, 1, Properties -> { "Separating" }, "NextVertexFunction" -> RandomSample ], RandomSeeding -> 4 ] ===
      BlockRandom[ FindArcheBisectingHyperplane[ g, 1, 36, 1, Properties -> { "Separating" }, "NextVertexFunction" -> RandomSample ], RandomSeeding -> 4 ]
  ],
  True,
  TestID -> "FindInfraBisectingHyperplane-RandomSample-seeded-reproducible"
]

(* RandomArcheSegment carries no Method any more (EuclideanInertHeads, T2): its "RandomChoice"
   modifier on NamedConstructionSampler is the uniform witness now, tested in InfraMeasurementTests.wlt. *)


(* ===== FindArcheOsculatingShell ===== *)

(* On K5 with window {1, 2, 3} every other vertex is at distance 1 from
   each window-vertex, so vertices 4 and 5 are both osculating centers
   with radius 1; expect the two shells as a List of vertex lists. *)

VerificationTest[
  With[{result = FindArcheOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3, All]},
    MatchQ[result, {__List}] &&
    Length[result] === 2 &&
    Sort[Sort /@ result] === Sort[{Sort[{1, 2, 3, 5}], Sort[{1, 2, 3, 4}]}]
  ],
  True,
  TestID -> "FindInfraOsculatingShell-K5-two-osculating-centers"
]

(* Realisations are sorted by ascending radius, so the first one is the
   smallest-radius shell.  Both centers here have r = 1; tie-break by
   center index puts center 4 first. *)

VerificationTest[
  Sort @ First @ FindArcheOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3],
  Sort[{1, 2, 3, 5}],
  TestID -> "FindInfraOsculatingShell-K5-default-smallest-radius"
]

(* PathGraph: window {3, 4, 5} has no integer vertex equidistant from
   all three.  count = All -> the empty class; exact count 1 -> $Failed. *)

VerificationTest[
  FindArcheOsculatingShell[PathGraph[Range[7]], Range[7], 4, 3, All],
  { },
  TestID -> "FindInfraOsculatingShell-PathGraph-no-centers-All"
]

VerificationTest[
  FindArcheOsculatingShell[PathGraph[Range[7]], Range[7], 4, 3, 1],
  { },
  TestID -> "FindInfraOsculatingShell-PathGraph-no-centers-default-fails"
]


VerificationTest[
  FindArcheOsculatingShell[CompleteGraph[5], walkGraph @ {1, 2, 3}, 2, 3, All],
  FindArcheOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3, All],
  TestID -> "FindInfraOsculatingShell-walk-graph-equiv-bare-list"
]

(* a bundle of walk graphs: centers union across walks. *)

VerificationTest[
  Length @ FindArcheOsculatingShell[CompleteGraph[5],
    walkGraph /@ {{1, 2, 3}, {1, 4, 5}}, 2, 3, All],
  4,
  TestID -> "FindInfraOsculatingShell-multi-realisation-union"
]


VerificationTest[
  Length @ FindArcheOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3, UpTo[1]],
  1,
  TestID -> "FindInfraOsculatingShell-UpTo-caps"
]


VerificationTest[
  FindArcheOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 3, 3],
  { },
  TestID -> "FindInfraOsculatingShell-count-exceeds-fails"
]

(* k = 1: trivial window {path[[i]]}; every vertex is an osculating
   center at its own distance to path[[i]], so we get one shell per
   vertex. *)

VerificationTest[
  Length @ FindArcheOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 1, All],
  VertexCount[CompleteGraph[5]],
  TestID -> "FindInfraOsculatingShell-k1-every-vertex"
]

(* Shells sorted by ascending radius: in K5 with k=1 the r=0 shell
   {path[[i]]} comes first (size 1), followed by the four r=1 shells
   (size 4 each). *)

VerificationTest[
  Length /@ FindArcheOsculatingShell[CompleteGraph[5], {1, 2, 3}, 2, 1, All],
  {1, 4, 4, 4, 4},
  TestID -> "FindInfraOsculatingShell-sorted-by-radius"
]

(* The circle's seam necklaces, its radius and band forms, cyclic instances,
   and the Q_4 / octagon / Petersen fixtures are pinned against brute force in
   InfraCircleTests.wlt (EuclideanInertHeads, T4); this section and the circle-pool
   section that followed it tested the old Method / Properties / DAG-pool API and the
   positional-tuple radius spec (a bare {rmin, rmax} third argument), both removed. *)

(* ===== RandomArcheParallel ===== *)

VerificationTest[
  archeSpread @ RandomArcheParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5, All],
  {{5, 6, 7, 8}},
  TestID -> "RandomInfraParallel-GridGraph-row-from-row"
]

VerificationTest[
  archeSpread @ RandomArcheParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 6, All],
  {{5, 6, 7, 8}},
  TestID -> "RandomInfraParallel-GridGraph-row-interior-vertex"
]

VerificationTest[
  archeSpread @ RandomArcheParallel[PathGraph[Range[5]], {1, 2, 3, 4, 5}, 3, All],
  {{1, 2, 3, 4, 5}},
  TestID -> "RandomInfraParallel-self-on-line"
]

VerificationTest[
  RandomArcheParallel[Graph[{1, 2, 3, 4}, {1 <-> 2, 3 <-> 4}], {1, 2}, 3, All],
  { },
  TestID -> "RandomInfraParallel-disconnected-empty"
]

VerificationTest[
  walkSequence /@ RandomArcheParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5, 1],
  {{5, 6, 7, 8}},
  TestID -> "RandomInfraParallel-strict-1"
]

VerificationTest[
  RandomArcheParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5, 2],
  { },
  TestID -> "RandomInfraParallel-strict-fails-when-too-few"
]

(* All under "Exhaustive" hands back the pool itself, as RandomArcheInfiniteLine does; its
   realisations are the parallels -- here the middle row of the 5 x 5 grid, one
   carrier, so the lone bundle stands alone *)
VerificationTest[
  With[{pa = RandomArcheParallel[GridGraph[{5, 5}], Range[5], 13, All]},
    {MatchQ[pa, _Graph | {__Graph}], archeSpread @ pa}],
  {True, {{11, 12, 13, 14, 15}}},
  TestID -> "RandomInfraParallel-All-returns-the-pool"
]

VerificationTest[
  RandomArcheParallel[CycleGraph[8], {1, 2, 3}, 6, All],
  { },
  TestID -> "RandomInfraParallel-CycleGraph-no-parallel"
]

VerificationTest[
  ArcheParallelQ[GridGraph[{4, 4}], {1, 2, 3, 4},
    First @ archeSpread @ RandomArcheParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5]],
  True,
  TestID -> "RandomInfraParallel-output-passes-InfraParallelQ"
]


(* ===== RandomArchePoint All ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    Sort @ (RandomArchePoint[ g, All ]) === VertexList[ g ]
  ],
  True,
  TestID -> "RandomInfraPoint-All-returns-every-vertex"
]

VerificationTest[
  With[ { g = PetersenGraph[ ] },
    Length @ RandomArchePoint[ g, All ] == VertexCount[ g ]
  ],
  True,
  TestID -> "RandomInfraPoint-All-length-equals-vertex-count"
]


(* RandomArcheInfiniteLine carries no Method axis any more (EuclideanInertHeads, T3): the count
   fixes the mode, and its class is pinned against brute force in InfraInfiniteLineTests.wlt.
   The determinism and BothSides regression guards above stay
   meaningful only for RandomArcheParallel, which the walk-family item left untouched. *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ], line = First @ RandomArcheInfiniteLine[ GridGraph[ { 6, 6 } ], 1, 2, 1 ] },
    RandomArcheParallel[ g, line, 20, 1 ] === RandomArcheParallel[ g, line, 20, 1 ]
  ],
  True,
  TestID -> "RandomInfraParallel-default-deterministic"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ], line = First @ RandomArcheInfiniteLine[ GridGraph[ { 6, 6 } ], 1, 2, 1, RandomSeeding -> None ] },
    BlockRandom[ RandomArcheParallel[ g, line, 20, 1, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ], RandomSeeding -> 3 ] ===
      BlockRandom[ RandomArcheParallel[ g, line, 20, 1, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ], RandomSeeding -> 3 ]
  ],
  True,
  TestID -> "RandomInfraParallel-RandomSample-seeded-reproducible"
]

(* ===== RandomArcheInfiniteLine[g, segment] overload (the lines through a geodesic, ArcheInfiniteLine[seg]) ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = First @ RandomArcheSegment[ g, 1, 6, All ] },
      With[ { lines = RandomArcheInfiniteLine[ g, seg, All ] },
        ListQ[ lines ] && AllTrue[ lines,
          lst |-> Length[ lst ] >= Length[ seg ] && MemberQ[ Partition[ lst, Length @ seg, 1 ], seg ] ]
      ]
    ]
  ],
  True,
  TestID -> "RandomInfraInfiniteLine-segment-contains-segment"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = First @ RandomArcheSegment[ g, 1, 6, All ] },
      Sort @ RandomArcheInfiniteLine[ g, seg, All ] ===
        Sort @ Select[ RandomArcheInfiniteLine[ g, 1, 6, All ],
          lst |-> Length[ lst ] >= Length[ seg ] && MemberQ[ Partition[ lst, Length @ seg, 1 ], seg ] ]
    ]
  ],
  True,
  TestID -> "RandomInfraInfiniteLine-segment-matches-endpoint-filtered"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ] },
    RandomArcheInfiniteLine[ g, { 2, 3 }, 1 ] === { { 1, 2, 3, 4, 5 } }
  ],
  True,
  TestID -> "RandomInfraInfiniteLine-segment-PathGraph-recovers-full-path"
]

VerificationTest[
  RandomArcheInfiniteLine[ PathGraph[ Range[ 5 ] ], { 2, 3 }, 99 ],
  { },
  TestID -> "RandomInfraInfiniteLine-segment-strict-undersupply-Failed"
]


(* RandomArcheInfiniteLine carries no "Direction" option any more (EuclideanInertHeads, T3):
   both the point form and the RandomArcheInfiniteLine[g, seq] prolongation form always grow
   from both ends, and there is no ::baddirection message left to raise. *)


(* ===== The extensions of a geodesic: ArcheInfiniteLine[germ] and RandomArcheGeodesic at scale Infinity ===== *)

(* the line through a germ: ArcheInfiniteLine[seg] spreads to RandomArcheInfiniteLine, on a walk germ and on a geodesic-DAG germ *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = ArcheMeasurement[ g, ArcheSegment[ 1, 11 ], "Graph" ] },
      Sort @ archeSpread @ ArcheMeasurement[ g, ArcheInfiniteLine[ { 6, 7 } ], "Graph" ] ===
        Sort @ RandomArcheInfiniteLine[ g, 6, 7, All ] &&
      Sort @ archeSpread @ ArcheMeasurement[ g, ArcheInfiniteLine[ seg ], "Graph" ] ===
        Sort @ RandomArcheInfiniteLine[ g, 1, 11, All ]
    ]
  ],
  True,
  TestID -> "InfraInfiniteLine-germ-is-RandomInfraInfiniteLine"
]

(* a bent germ keeps its own edges in the middle, so it has fewer lines than its ends; a vertex germ, also a list-labelled one, is ArcheInfiniteLine[p, p] *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ], torus = ArcheSubstrate[ "SquareTorusGraph", "Small" ] },
    { Length @ ArcheMeasurement[ g, ArcheInfiniteLine[ { 16, 23, 24 } ], "Graph" ],
      ArcheMeasurement[ g, ArcheInfiniteLine[ { 16, 23, 24 } ], "Cardinality" ] < ArcheMeasurement[ g, ArcheInfiniteLine[ 16, 24 ], "Cardinality" ],
      Sort @ archeSpread @ ArcheMeasurement[ g, ArcheInfiniteLine[ 25 ], "Graph" ] === Sort @ archeSpread @ ArcheMeasurement[ g, ArcheInfiniteLine[ 25, 25 ], "Graph" ],
      Sort @ archeSpread @ ArcheMeasurement[ torus, ArcheInfiniteLine[ { 1, 1 } ], "Graph" ] ===
        Sort @ archeSpread @ ArcheMeasurement[ torus, ArcheInfiniteLine[ { 1, 1 }, { 1, 1 } ], "Graph" ] } ],
  { 1, True, True, True },
  TestID -> "InfraInfiniteLine-germ-bent-and-vertex"
]

(* a budget of no edge is the bundle itself: all six geodesics from 1 to 11 *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = ArcheMeasurement[ g, ArcheSegment[ 1, 11 ], "Graph" ] },
      Sort @ walkSeqs @ RandomArcheGeodesic[ g, seg, Infinity, UpTo[ 0 ], All, "Direction" -> "BothSides" ] === Sort @ archeSpread @ seg
    ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-UpTo-0-is-the-bundle"
]

(* every extension is a geodesic containing the seed, with at most k edges added on each side *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], seed = { 6, 7 }, k = 2 },
    AllTrue[ walkSeqs @ RandomArcheGeodesic[ g, seed, Infinity, UpTo[ k ], All, "Direction" -> "BothSides" ],
      w |-> ArcheSegmentQ[ g, w ] &&
        With[ { pos = SequencePosition[ w, seed ] },
          pos =!= { } && pos[[ 1, 1 ]] - 1 <= k && Length[ w ] - pos[[ 1, 2 ]] <= k ] ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-germ-extensions-are-geodesics-within-budget"
]

(* inextensible within the budget: a side still under budget has no neighbour prolonging the geodesic *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], seed = { 6, 7 }, k = 2 },
    AllTrue[ walkSeqs @ RandomArcheGeodesic[ g, seed, Infinity, UpTo[ k ], All, "Direction" -> "BothSides" ],
      w |-> With[ { pos = First @ SequencePosition[ w, seed ] },
        ( pos[[ 1 ]] - 1 == k ||
          NoneTrue[ AdjacencyList[ g, First @ w ], GraphDistance[ g, #, Last @ w ] == Length[ w ] & ] ) &&
        ( Length[ w ] - pos[[ 2 ]] == k ||
          NoneTrue[ AdjacencyList[ g, Last @ w ], GraphDistance[ g, First @ w, # ] == Length[ w ] & ] ) ] ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-germ-maximal-within-budget"
]

(* where the two ends never interact -- the interior grid edge and the path -- the extensions within a budget are the lines through the germ cut at
   the budget on each side, for a budget UpTo[k], an exact {k} and a range *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], seed = { 6, 7 } },
    { lines = RandomArcheInfiniteLine[ g, seed, All ] },
    { cut = { lo, hi } |-> Union @ Select[
        Map[ line |-> With[ { pos = First @ SequencePosition[ line, seed ] },
            Take[ line, { Max[ 1, pos[[ 1 ]] - hi ], Min[ Length @ line, pos[[ 2 ]] + hi ] } ] ], lines ],
        w |-> With[ { pos = First @ SequencePosition[ w, seed ] }, Max[ pos[[ 1 ]] - 1, Length[ w ] - pos[[ 2 ]] ] >= lo ] ] },
    AllTrue[ { { UpTo[ 1 ], { 0, 1 } }, { UpTo[ 2 ], { 0, 2 } }, { UpTo[ 3 ], { 0, 3 } }, { { 2 }, { 2, 2 } }, { { 1, 2 }, { 1, 2 } },
        { Infinity, { 0, Infinity } } },
      Apply[ { k, range } |-> Sort @ walkSeqs @ RandomArcheGeodesic[ g, seed, Infinity, k, All, "Direction" -> "BothSides" ] === cut @@ range ] ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-germ-is-the-cut-lines-GridGraph"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ], seed = { 4, 5 } },
    { lines = RandomArcheInfiniteLine[ g, seed, All ] },
    { cut = { lo, hi } |-> Union @ Select[
        Map[ line |-> With[ { pos = First @ SequencePosition[ line, seed ] },
            Take[ line, { Max[ 1, pos[[ 1 ]] - hi ], Min[ Length @ line, pos[[ 2 ]] + hi ] } ] ], lines ],
        w |-> With[ { pos = First @ SequencePosition[ w, seed ] }, Max[ pos[[ 1 ]] - 1, Length[ w ] - pos[[ 2 ]] ] >= lo ] ] },
    AllTrue[ { { UpTo[ 1 ], { 0, 1 } }, { UpTo[ 2 ], { 0, 2 } }, { UpTo[ 5 ], { 0, 5 } }, { { 2 }, { 2, 2 } }, { { 2, 5 }, { 2, 5 } },
        { Infinity, { 0, Infinity } } },
      Apply[ { k, range } |-> Sort @ walkSeqs @ RandomArcheGeodesic[ g, seed, Infinity, k, All, "Direction" -> "BothSides" ] === cut @@ range ] ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-germ-is-the-cut-lines-PathGraph-asymmetric"
]

(* a geodesic-DAG germ is its geodesics: the extensions and the line atoms spread to the union over the six geodesics from 1 to 11 *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { seg = ArcheMeasurement[ g, ArcheSegment[ 1, 11 ], "Graph" ] },
      Sort @ walkSeqs @ RandomArcheGeodesic[ g, seg, Infinity, UpTo[ 1 ], All, "Direction" -> "BothSides" ] ===
        Sort @ Union @ Catenate[ walkSeqs @ RandomArcheGeodesic[ g, #, Infinity, UpTo[ 1 ], All,
            "Direction" -> "BothSides" ] & /@ archeSpread @ seg ] &&
      Sort @ archeSpread @ ArcheMeasurement[ g, ArcheInfiniteLine[ seg ], "Graph" ] ===
        Sort @ Union @ Catenate[ RandomArcheInfiniteLine[ g, #, All ] & /@ archeSpread @ seg ]
    ]
  ],
  True,
  TestID -> "InfraInfiniteLine-bundle-germ-spreads-to-its-geodesics"
]

(* on C_6 through the edge 1-2 the ends interact: a budget of 2 already buys all three lines, the atoms of ArcheInfiniteLine[{1, 2}] *)
VerificationTest[
  { Sort @ archeSpread @ ArcheMeasurement[ CycleGraph[ 6 ], ArcheInfiniteLine[ { 1, 2 } ], "Graph" ],
    Sort @ walkSeqs @ RandomArcheGeodesic[ CycleGraph[ 6 ], { 1, 2 }, Infinity, UpTo[ 2 ], All, "Direction" -> "BothSides" ] },
  { Sort @ { { 6, 1, 2, 3 }, { 1, 2, 3, 4 }, { 5, 6, 1, 2 } }, Sort @ { { 6, 1, 2, 3 }, { 1, 2, 3, 4 }, { 5, 6, 1, 2 } } },
  TestID -> "InfraInfiniteLine-germ-C6-compatibility"
]

(* "Direction": only past the right end, only past the left end *)
VerificationTest[
  { walkSeqs @ RandomArcheGeodesic[ PathGraph[ Range[ 7 ] ], { 3, 4 }, Infinity, UpTo[ 2 ], All, "Direction" -> "Forward" ],
    walkSeqs @ RandomArcheGeodesic[ PathGraph[ Range[ 7 ] ], { 3, 4 }, Infinity, UpTo[ 2 ], All, "Direction" -> "Backward" ],
    walkSeqs @ RandomArcheGeodesic[ PathGraph[ Range[ 7 ] ], { 3, 4 }, Infinity, Infinity, All, "Direction" -> "Forward" ] },
  { { { 3, 4, 5, 6 } }, { { 1, 2, 3, 4 } }, { { 3, 4, 5, 6, 7 } } },
  TestID -> "RandomInfraGeodesic-germ-Direction"
]

(* one class under every next-vertex function *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    SameQ @@ ( Sort @ walkSeqs @ RandomArcheGeodesic[ g, { 6, 7 }, Infinity, UpTo[ 2 ], All, "NextVertexFunction" -> #,
        "Direction" -> "BothSides" ] & /@
      { Identity, RandomSample } )
  ],
  True,
  TestID -> "RandomInfraGeodesic-germ-class-invariant-under-NextVertexFunction"
]

(* the line atoms carry the family by DP -- one atom per admissible end pair, count, occupation, lengths and ends without enumeration *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { pool = ArcheMeasurement[ g, ArcheInfiniteLine[ { 6, 7 } ], "Graph" ] },
      MatchQ[ pool, { _Graph, __Graph } ] &&
      Total[ Max @ ArcheMeasurement[ g, #, "VertexDensity" ] & /@ pool ] === Length @ archeSpread @ pool &&
      ArcheMeasurement[ g, ArcheInfiniteLine[ { 6, 7 } ], "Cardinality" ] === Length @ archeSpread @ pool &&
      Total @ ArcheMeasurement[ g, pool, "VertexDensity" ] === Total[ Length /@ archeSpread @ pool ] &&
      Sort @ Union[ First /@ archeSpread @ pool ] === { 1, 13 } &&
      Sort @ Union[ Last /@ archeSpread @ pool ] === { 4, 16 }
    ]
  ],
  True,
  TestID -> "InfraInfiniteLine-germ-DP-counts-match-enumeration"
]

(* the longest lines are a selection on the atoms, and keep the atom form *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { pool = ArcheMeasurement[ g, ArcheInfiniteLine[ { 6, 7 } ], "Graph" ] },
      With[ { longest = SelectArcheWalk[ g, pool, All, "From" -> "MaxLength" ] },
        MatchQ[ longest, _Graph | { __Graph } ] &&
        Sort @ archeSpread @ longest === Sort @ MaximalBy[ archeSpread @ pool, Length ]
      ]
    ]
  ],
  True,
  TestID -> "InfraInfiniteLine-germ-longest-by-SelectInfraWalk"
]

(* the count contract: count-less is one witness of the class, UpTo is soft, a strict n fails on under-supply *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { one = RandomArcheGeodesic[ g, { 6, 7 }, Infinity, UpTo[ 2 ], "Direction" -> "BothSides" ],
            all = walkSeqs @ RandomArcheGeodesic[ g, { 6, 7 }, Infinity, UpTo[ 2 ], All, "Direction" -> "BothSides" ] },
      MatchQ[ one, _Graph ] && MemberQ[ all, walkSeq @ one ] &&
      Length @ RandomArcheGeodesic[ g, { 6, 7 }, Infinity, UpTo[ 2 ], UpTo[ 3 ], "Direction" -> "BothSides" ] == 3 &&
      RandomArcheGeodesic[ PathGraph[ Range[ 5 ] ], { 2, 3 }, Infinity, Infinity, 99, "Direction" -> "BothSides" ] === { }
    ]
  ],
  True,
  TestID -> "RandomInfraGeodesic-germ-count-contract"
]

(* ArcheShell / the circle's representatives: a bounded radius makes the answer depend only on
   the ball B(p, r + 1) / B(p, r + 2) around the centre.  The "Metric" and
   "Separating" recipes are graph-intrinsic; the "Embedding" recipe still
   uses the full graph for its spectral coordinates, so the local-vs-global
   cross-check is for "Metric" / "Separating". *)

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ], p = 45 },
    Keys @ ArcheMeasurement[ g, ArcheShell[ p, 2 ], "VertexDensity" ] === Keys @ ArcheMeasurement[ NeighborhoodGraph[ g, p, 3 ], ArcheShell[ p, 2 ], "VertexDensity" ]
  ],
  True,
  TestID -> "InfraShell-locality-Metric"
]

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ], p = 45 },
    Sort[ Sort /@ RandomArcheCircle[ g, ArcheCircle[ p, { 1, 2 } ], All ] ] ===
      Sort[ Sort /@ RandomArcheCircle[ NeighborhoodGraph[ g, p, 4 ], ArcheCircle[ p, { 1, 2 } ], All ] ]
  ],
  True,
  TestID -> "NamedConstructionSampler-circle-locality-Metric"
]


(* a capped line query returns members of the full family (the cap prunes the
   enumeration, never invents realisations) *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { family = RandomArcheInfiniteLine[ g, 1, 9, All ] },
      MemberQ[ family, First @ RandomArcheInfiniteLine[ g, 1, 9, 1 ] ] &&
        SubsetQ[ family, RandomArcheInfiniteLine[ g, 1, 9, UpTo[ 3 ] ] ] ]
  ],
  True,
  TestID -> "RandomInfraInfiniteLine-cap-subset-of-family"
]

VerificationTest[
  Length @ RandomArcheInfiniteLine[ GridGraph[ { 3, 3 } ], 1, 9, 3 ],
  3,
  TestID -> "RandomInfraInfiniteLine-strict-count-exact"
]

(* the diameter lines through opposite corners are the longest ones, a selection on the pool *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { longest = SelectArcheWalk[ g, RandomArcheInfiniteLine[ g, 1, 9, All ], All, "From" -> "MaxLength" ] },
      AllTrue[ longest, Length[ # ] - 1 == GraphDiameter[ g ] & ] ]
  ],
  True,
  TestID -> "RandomInfraInfiniteLine-diameter-lines-by-MaxLength"
]

EndTestSection[]
