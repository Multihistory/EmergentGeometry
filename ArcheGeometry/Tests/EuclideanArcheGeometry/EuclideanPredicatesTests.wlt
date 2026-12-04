BeginTestSection["EuclideanPredicates"]

geodesicGraph = ArcheGeometry`PackageScope`geodesicGraph;
archeSpread   = ArcheGeometry`PackageScope`archeSpread;
SeparatesQ    = ArcheGeometry`PackageScope`SeparatesQ;

(* ===== ArcheWalkQ ===== *)

VerificationTest[
  ArcheWalkQ[PathGraph[Range[5]], {1, 2, 3, 4, 5}],
  True,
  TestID -> "ArcheWalkQ-simple-path"
]

VerificationTest[
  ArcheWalkQ[PathGraph[Range[5]], {1, 3}],
  False,
  TestID -> "ArcheWalkQ-non-edge"
]

(* revisits are allowed -- ArcheWalkQ is adjacency-only, no DuplicateFreeQ clause *)
VerificationTest[
  ArcheWalkQ[CycleGraph[5], {1, 2, 3, 4, 5, 1}],
  True,
  TestID -> "ArcheWalkQ-vertex-repeat-allowed"
]

VerificationTest[
  ArcheWalkQ[GridGraph[{3, 3}], {1, 2, 5, 4}],
  True,
  TestID -> "ArcheWalkQ-non-geodesic-simple"
]

VerificationTest[
  ArcheSegmentQ[GridGraph[{3, 3}], {1, 2, 5, 4}],
  False,
  TestID -> "ArcheWalkQ-non-geodesic-ArcheSegmentQ-false"
]

VerificationTest[
  ArcheWalkQ[PathGraph[Range[5]], {3}],
  False,
  TestID -> "ArcheWalkQ-single-vertex"
]

(* ===== ArcheSegmentQ ===== *)

VerificationTest[
  ArcheSegmentQ[PathGraph[Range[5]], {1, 2, 3}],
  True,
  TestID -> "ArcheSegmentQ-valid-geodesic"
]

VerificationTest[
  ArcheSegmentQ[PathGraph[Range[5]], {1, 3, 5}],
  False,
  TestID -> "ArcheSegmentQ-non-adjacent-vertices"
]

VerificationTest[
  ArcheSegmentQ[GridGraph[{3, 3}], {1, 4, 7}],
  True,
  TestID -> "ArcheSegmentQ-GridGraph-geodesic"
]

VerificationTest[
  ArcheSegmentQ[GridGraph[{3, 3}], {1, 4, 5, 2, 3}],
  False,
  TestID -> "ArcheSegmentQ-not-shortest-path"
]

VerificationTest[
  ArcheSegmentQ[PathGraph[Range[5]], {3}],
  False,
  TestID -> "ArcheSegmentQ-single-vertex"
]

(* ===== ArcheInfiniteLineQ ===== *)

VerificationTest[
  ArcheInfiniteLineQ[PathGraph[Range[5]], {1, 2, 3, 4, 5}],
  True,
  TestID -> "ArcheInfiniteLineQ-maximal-geodesic"
]

VerificationTest[
  ArcheInfiniteLineQ[PathGraph[Range[5]], {2, 3, 4}],
  False,
  TestID -> "ArcheInfiniteLineQ-extendable-segment"
]

(* ===== ArcheShellQ ===== *)

VerificationTest[
  With[{g = PetersenGraph[]},
    ArcheShellQ[g, {2, 5, 10, 9, 8, 7}]
  ],
  True,
  TestID -> "ArcheShellQ-valid-shell"
]

VerificationTest[
  With[{g = PathGraph[Range[5]]},
    ArcheShellQ[g, {1, 4}]
  ],
  False,
  TestID -> "ArcheShellQ-non-symmetric-pair-not-shell"
]

(* ===== FindArcheShellCenter (per-radius estimates, two methods) ===== *)

(* even chord d(1,7)=6: one estimate, exact midpoint 4 at radius 3 *)
VerificationTest[
  FindArcheShellCenter[PathGraph[Range[7]], {1, 7}],
  {{<| 4 -> 1 |>, 3}},
  TestID -> "FindArcheShellCenter-path-even-exact-midpoint"
]

VerificationTest[
  FindArcheShellCenter[CycleGraph[8], {1, 5}],
  {{<| 3 -> 1, 7 -> 1 |>, 2}},
  TestID -> "FindArcheShellCenter-cycle-two-antipodal-midpoints"
]

VerificationTest[
  MatchQ[FindArcheShellCenter[PetersenGraph[], {2, 5, 10, 9, 8, 7}],
    {{_Association ? (AllTrue[Values @ #, IntegerQ] &), _Integer} ..}],
  True,
  TestID -> "FindArcheShellCenter-returns-estimate-list"
]

VerificationTest[
  With[{g = GridGraph[{5, 5}], shell = Select[VertexList[GridGraph[{5, 5}]], GraphDistance[GridGraph[{5, 5}], 13, #] == 2 &]},
    MemberQ[Keys @ FindArcheShellCenter[g, shell][[1, 1]], 13]
  ],
  True,
  TestID -> "FindArcheShellCenter-blob-contains-true-center"
]

(* odd chord d(1,6)=5: Even parity drops it (no estimates) ... *)
VerificationTest[
  FindArcheShellCenter[PathGraph[Range[6]], {1, 6}, Method -> {"MaximalChordsBisectors", "Parity" -> "Even"}],
  {},
  TestID -> "FindArcheShellCenter-Even-drops-odd-chords"
]

(* ... Odd parity keeps it, the effective point splits across radii 2 and 3 *)
VerificationTest[
  FindArcheShellCenter[PathGraph[Range[6]], {1, 6}, Method -> {"MaximalChordsBisectors", "Parity" -> "Odd"}],
  {{<| 3 -> 1 |>, 2}, {<| 4 -> 1 |>, 3}},
  TestID -> "FindArcheShellCenter-Odd-splits-density-by-radius"
]

(* "Diameter" keeps only the globally longest chord {1,10} (odd, splits
   into 5@4 and 6@5); "PerVertex" also keeps vertex 4's chord {4,10}
   (even, midpoint 7@3). *)
VerificationTest[
  { FindArcheShellCenter[PathGraph[Range[10]], {1, 4, 10}, Method -> {"MaximalChordsBisectors", "Maximality" -> "Diameter"}],
    FindArcheShellCenter[PathGraph[Range[10]], {1, 4, 10}, Method -> {"MaximalChordsBisectors", "Maximality" -> "PerVertex"}] },
  { {{<| 5 -> 1 |>, 4}, {<| 6 -> 1 |>, 5}},
    {{<| 7 -> 1 |>, 3}, {<| 5 -> 1 |>, 4}, {<| 6 -> 1 |>, 5}} },
  TestID -> "FindArcheShellCenter-Maximality-Diameter-vs-PerVertex"
]

(* EquidistantPoints recovers the exact center / radius the bisector
   estimator misses on a small-diameter graph: Petersen's radius-2 sphere
   {2,5,10,9,8,7} is centered exactly at vertex 1. *)
VerificationTest[
  FindArcheShellCenter[PetersenGraph[], {2, 5, 10, 9, 8, 7}, Method -> "EquidistantPoints"],
  {{<| 1 -> 1 |>, 2}},
  TestID -> "FindArcheShellCenter-EquidistantPoints-Petersen-true-center"
]

VerificationTest[
  FindArcheShellCenter[CycleGraph[8], {1, 5}, Method -> "EquidistantPoints"],
  {{<| 3 -> 1, 7 -> 1 |>, 2}},
  TestID -> "FindArcheShellCenter-EquidistantPoints-cycle-two-centers"
]

VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    FindArcheShellCenter[g, Keys @ ArcheMeasurement[ g, ArcheShell[ 13, 2 ], "VertexDensity" ]] ===
      FindArcheShellCenter[g, Select[VertexList[g], GraphDistance[g, 13, #] == 2 &]]
  ],
  True,
  TestID -> "FindArcheShellCenter-accepts-ArcheShell-wrapper"
]

(* within the radius-2 estimate, the heaviest support vertex is the true center 13 *)
VerificationTest[
  With[{g = GridGraph[{5, 5}], shell = Select[VertexList[GridGraph[{5, 5}]], GraphDistance[GridGraph[{5, 5}], 13, #] == 2 &]},
    With[{center = FindArcheShellCenter[g, shell][[1, 1]]},
      MemberQ[Pick[Keys @ center, Values @ center, Max @ center], 13]
    ]
  ],
  True,
  TestID -> "FindArcheShellCenter-heaviest-support-is-true-center"
]

(* ===== ArcheCircleQ ===== *)

VerificationTest[
  With[{g = PetersenGraph[]},
    ArcheCircleQ[g, {2, 5, 10, 9, 8, 7}]
  ],
  True,
  TestID -> "ArcheCircleQ-valid-cycle"
]

VerificationTest[
  With[{g = PetersenGraph[]},
    ArcheCircleQ[g, {2, 5, 10, 9, 8, 7, 2}]
  ],
  True,
  TestID -> "ArcheCircleQ-accepts-closed-input"
]

VerificationTest[
  With[{g = PathGraph[Range[5]]},
    ArcheCircleQ[g, {1, 2, 3}]
  ],
  False,
  TestID -> "ArcheCircleQ-no-wrap-around-edge"
]

VerificationTest[
  With[{g = CycleGraph[6]},
    ArcheCircleQ[g, {1, 2}]
  ],
  False,
  TestID -> "ArcheCircleQ-too-short"
]

(* ===== ArcheParallelQ ===== *)

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    ArcheParallelQ[g, {1, 2, 3, 4}, {13, 14, 15, 16}]
  ],
  True,
  TestID -> "ArcheParallelQ-GridGraph-parallel-rows"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    ArcheParallelQ[g, {1, 2, 3, 4}, {1, 5, 9, 13}]
  ],
  False,
  TestID -> "ArcheParallelQ-GridGraph-intersecting"
]

VerificationTest[
  With[{d = GraphDistanceMatrix[GridGraph[{4, 4}]]},
    ArcheParallelQ[d, {1, 2, 3, 4}, {13, 14, 15, 16}]
  ],
  True,
  TestID -> "ArcheParallelQ-matrix-form"
]

(* ===== ArchePerpendicularQ ===== *)

(* Empty intersection -> False regardless of method. *)
VerificationTest[
  ArchePerpendicularQ[PathGraph[Range[5]], {1, 2, 3}, {4, 5}],
  False,
  TestID -> "ArchePerpendicularQ-disjoint-False"
]

(* CycleGraph[5] line {1, 2, 3, 4} meets line {5, 1, 2} in the edge {1, 2}:
   perpendicular lines meet in one vertex, so even the loosest equality fails. *)
VerificationTest[
  ArchePerpendicularQ[CycleGraph[5], {1, 2, 3, 4}, {5, 1, 2},
                      Method -> {"Projection", "Equality" -> "Overlap"}],
  False,
  TestID -> "ArchePerpendicularQ-Projection-Overlap-shared-edge-False"
]

(* the middle row and column of the 5 x 5 grid meet in the centre only, and
   every foot from one onto the other is the centre *)
VerificationTest[
  ArchePerpendicularQ[GridGraph[{5, 5}], {11, 12, 13, 14, 15}, {3, 8, 13, 18, 23}],
  True,
  TestID -> "ArchePerpendicularQ-Projection-grid-cross"
]

VerificationTest[
  ArchePerpendicularQ[CycleGraph[5], {1, 2, 3, 4}, {5, 1, 2}],
  False,
  TestID -> "ArchePerpendicularQ-Projection-Subset-cycle-False"
]

(* GridGraph: by 4-fold symmetry of the lattice at any interior vertex, the
   four corner-wedge angles at the centre are all equal (each ArcCos[-1] = Pi
   because graph distance between opposite-quadrant endpoints exceeds the
   Euclidean diagonal -- but all four are equal, which is what the test asks).  *)
VerificationTest[
  ArchePerpendicularQ[GridGraph[{5, 5}], {11, 12, 13, 14, 15}, {3, 8, 13, 18, 23},
                      Method -> "Alexandrov"],
  True,
  TestID -> "ArchePerpendicularQ-Alexandrov-symmetric-True"
]

(* Asymmetric: a "+" cross with an extra diagonal edge 1<->3 collapses the
   north-east corner angle without touching the other three, so the four
   corner angles are not equal and the test must return False. *)
VerificationTest[
  ArchePerpendicularQ[Graph[{0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3}],
                      {1, 0, 2}, {3, 0, 4}, Method -> {"Alexandrov", "Tolerance" -> 0.5}],
  False,
  TestID -> "ArchePerpendicularQ-Alexandrov-asymmetric-False"
]

(* When the common vertex sits at an endpoint of either line, one half is
   empty and there is no second direction representative on that side, so
   the angle test returns False. *)
VerificationTest[
  ArchePerpendicularQ[CycleGraph[5], {1, 2, 3, 4}, {5, 1, 2}, Method -> "Alexandrov"],
  False,
  TestID -> "ArchePerpendicularQ-Alexandrov-empty-half-False"
]

(* Coordinate method (ZeroTest -> "Mean" default): GridGraph by 4-fold
   symmetry sends every projection foot to the centre, so the mean signed
   coordinate is exactly 0 in both directions and the test passes. *)
VerificationTest[
  ArchePerpendicularQ[GridGraph[{5, 5}], {11, 12, 13, 14, 15}, {3, 8, 13, 18, 23},
                      Method -> "Coordinate"],
  True,
  TestID -> "ArchePerpendicularQ-Coordinate-Mean-balanced-True"
]

(* Coordinate Mean on the "+"-cross with diagonal edge 1<->3: vertex 3
   projects to {1, 0} (tie), vertex 4 projects to {0}, giving signed coords
   {-0.5, 0} with mean -0.25, so the test fails. *)
VerificationTest[
  ArchePerpendicularQ[Graph[{0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3}],
                      {1, 0, 2}, {3, 0, 4}, Method -> "Coordinate"],
  False,
  TestID -> "ArchePerpendicularQ-Coordinate-Mean-skewed-False"
]

(* Coordinate ZeroTest -> "Contains": the same "+"-cross has signed coords
   {-0.5, 0} in one direction (interval [-0.5, 0] contains 0 -> True) and
   {-1, 1} in the other (interval [-1, 1] contains 0 -> True), so the
   strictly weaker interval-containment test passes where Mean fails. *)
VerificationTest[
  ArchePerpendicularQ[Graph[{0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3}],
                      {1, 0, 2}, {3, 0, 4},
                      Method -> {"Coordinate", "ZeroTest" -> "Contains"}],
  True,
  TestID -> "ArchePerpendicularQ-Coordinate-Contains-True"
]

(* Coordinate with the nested ZeroTest spec {"Mean", "Tolerance" -> 0.3}
   relaxes the Mean test enough for the skewed "+"-cross to pass
   (|mean| = 0.25 <= 0.3). *)
VerificationTest[
  ArchePerpendicularQ[Graph[{0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3}],
                      {1, 0, 2}, {3, 0, 4},
                      Method -> {"Coordinate", "ZeroTest" -> {"Mean", "Tolerance" -> 0.3}}],
  True,
  TestID -> "ArchePerpendicularQ-Coordinate-Mean-nested-tolerance-True"
]

(* Radius -> k localises to the k-neighborhood of the common vertex; with
   k = 1 the line restricted to the immediate neighborhood is too short for
   the isosceles-pair algorithm to find any feet (empty projection), so the
   "Overlap" equality fails -- the test correctly tightens with smaller k. *)
VerificationTest[
  ArchePerpendicularQ[CycleGraph[5], {1, 2, 3, 4}, {5, 1, 2},
                      Method -> {"Projection", "Equality" -> "Overlap"}, "Radius" -> 1],
  False,
  TestID -> "ArchePerpendicularQ-Projection-radius-1-tightens"
]

VerificationTest[
  ArchePerpendicularQ[GridGraph[{5, 5}], geodesicGraph @ {11, 12, 13, 14, 15}, geodesicGraph @ {3, 8, 13, 18, 23}],
  True,
  TestID -> "ArchePerpendicularQ-walk-graph-input"
]

(* Empty intersection still False even with Method override. *)
VerificationTest[
  ArchePerpendicularQ[PathGraph[Range[6]], {1, 2}, {5, 6}, Method -> "Alexandrov"],
  False,
  TestID -> "ArchePerpendicularQ-empty-intersection-False"
]

(* ===== SeparatesQ, the internal test behind the "Separating" property ===== *)

VerificationTest[
  SeparatesQ[PathGraph[Range[5]], {3}, 1, 5],
  True,
  TestID -> "SeparatesQ-path-center"
]

VerificationTest[
  SeparatesQ[PathGraph[Range[5]], {2}, 4, 5],
  False,
  TestID -> "SeparatesQ-path-non-separating"
]

VerificationTest[
  SeparatesQ[PathGraph[Range[5]], {1}, 1, 5],
  False,
  TestID -> "SeparatesQ-endpoint-deletion-false"
]

VerificationTest[
  With[{g = PathGraph[Range[5]]},
    AllTrue[FindArcheBisectingHyperplane[g, 1, 5, All], h |-> SeparatesQ[g, h, 1, 5]]
  ],
  True,
  TestID -> "SeparatesQ-bisecting-hyperplane-path"
]

(* ===== UniqueArcheSegmentQ ===== *)

VerificationTest[
  UniqueArcheSegmentQ[PathGraph[Range[5]], 1, 5],
  True,
  TestID -> "UniqueArcheSegmentQ-PathGraph-pair-true"
]

VerificationTest[
  UniqueArcheSegmentQ[CycleGraph[4], 1, 3],
  False,
  TestID -> "UniqueArcheSegmentQ-CycleGraph4-antipodes-false"
]

VerificationTest[
  UniqueArcheSegmentQ[PathGraph[Range[5]]],
  True,
  TestID -> "UniqueArcheSegmentQ-PathGraph-whole-true"
]

VerificationTest[
  UniqueArcheSegmentQ[CycleGraph[4]],
  False,
  TestID -> "UniqueArcheSegmentQ-CycleGraph4-whole-false"
]

VerificationTest[
  UniqueArcheSegmentQ[CompleteGraph[5]],
  True,
  TestID -> "UniqueArcheSegmentQ-CompleteGraph-whole-true"
]

(* ===== ArchePlaneQ ===== *)

(* The bisector FindArcheBisectingHyperplane returns must satisfy its own predicate. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ArchePlaneQ[g, FindArcheBisectingHyperplane[g, 11, 15], 11, 15]],
  True,
  TestID -> "ArchePlaneQ-roundtrip-grid-bisector"
]

(* Every vertex of a bisector is equidistant from the two foci. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    AllTrue[FindArcheBisectingHyperplane[g, 11, 15],
      GraphDistance[g, 11, #] == GraphDistance[g, 15, #] &]],
  True,
  TestID -> "ArchePlaneQ-bisector-is-equidistant"
]

(* Dropping a vertex breaks separation, so the remainder is not a hyperplane. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ArchePlaneQ[g, Rest @ FindArcheBisectingHyperplane[g, 11, 15], 11, 15]],
  False,
  TestID -> "ArchePlaneQ-punctured-bisector-false"
]

(* A set containing a focus never separates it from anything. *)
VerificationTest[
  ArchePlaneQ[GridGraph[{5, 5}], {11, 13}, 11, 15],
  False,
  TestID -> "ArchePlaneQ-set-containing-focus-false"
]

(* On an odd path the strict bisector is empty and cannot separate. *)
VerificationTest[
  ArchePlaneQ[PathGraph[Range[5]], {3}, 1, 5],
  True,
  TestID -> "ArchePlaneQ-path-midvertex-separates"
]

(* On a 4-cycle the two off-diagonal vertices are equidistant from the antipodal
   pair and separate it, so they form a hyperplane already at window 0; widening
   the slab cannot break that. *)
VerificationTest[
  {ArchePlaneQ[CycleGraph[4], {2, 4}, 1, 3],
   ArchePlaneQ[CycleGraph[4], {2, 4}, 1, 3, 1]},
  {True, True},
  TestID -> "ArchePlaneQ-cycle4-antipodal-band"
]

(* The window widens the slab: a vertex one step off the bisector is rejected
   at window 0 and accepted at window 1. *)
VerificationTest[
  With[{g = PathGraph[Range[5]]},
    {ArchePlaneQ[g, {2}, 1, 5], ArchePlaneQ[g, {2}, 1, 5, 3]}],
  {False, True},
  TestID -> "ArchePlaneQ-window-widens-slab"
]

(* The graph-free three-argument form is the inert scene assertion: it must
   stay unevaluated so ArcheScene can hold it until bindings resolve. *)
VerificationTest[
  MatchQ[ArchePlaneQ[{3, 8, 13}, 11, 15], _ArchePlaneQ],
  True,
  TestID -> "ArchePlaneQ-scene-form-stays-inert"
]

(* ===== ArcheHalfLineQ ===== *)

(* Every ray RandomArcheHalfLine produces satisfies its own predicate. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    AllTrue[RandomArcheHalfLine[g, 1, 13, All], ArcheHalfLineQ[g, #] &]],
  True,
  TestID -> "ArcheHalfLineQ-RandomArcheHalfLine-roundtrip-grid"
]

(* Truncating a ray leaves its far end extensible, so it is no longer a ray. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ArcheHalfLineQ[g, Most @ First @ RandomArcheHalfLine[g, 1, 13, All]]],
  False,
  TestID -> "ArcheHalfLineQ-truncated-far-end-false"
]

(* On a path the whole graph is a ray from either end; a proper initial segment
   is not, because it can still be prolonged. *)
VerificationTest[
  With[{g = PathGraph[Range[5]]},
    {ArcheHalfLineQ[g, {1, 2, 3, 4, 5}], ArcheHalfLineQ[g, {1, 2, 3}]}],
  {True, False},
  TestID -> "ArcheHalfLineQ-path-whole-vs-initial-segment"
]

(* Inextensibility is required only at the far end: a ray may start anywhere.
   {3, 4, 5} is a geodesic out of 3 whose far end is a leaf. *)
VerificationTest[
  ArcheHalfLineQ[PathGraph[Range[5]], {3, 4, 5}],
  True,
  TestID -> "ArcheHalfLineQ-origin-need-not-be-peripheral"
]

(* A closed walk round a cycle is not a geodesic, hence not a ray. *)
VerificationTest[
  ArcheHalfLineQ[CycleGraph[6], {1, 2, 3, 4, 5, 6}],
  False,
  TestID -> "ArcheHalfLineQ-cycle-not-geodesic-false"
]

VerificationTest[
  ArcheHalfLineQ[PathGraph[Range[5]], {1}],
  False,
  TestID -> "ArcheHalfLineQ-singleton-false"
]

(* ===== Predicates accept the shapes their constructors return ===== *)

(* The family invariant: feeding a Find* result straight back into its own *Q
   must answer, not return unevaluated. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ArcheSegmentQ[g, RandomArcheSegment[g, 1, 13, All]],
     ArcheSegmentQ[g, RandomArcheSegment[g, 1, 13, All]],
     ArcheInfiniteLineQ[g, RandomArcheInfiniteLine[g, 1, 21, All]],
     ArcheShellQ[g, Keys @ ArcheMeasurement[ g, ArcheShell[ 13, 2 ], "VertexDensity" ]],
     ArcheBallQ[g, Keys @ ArcheMeasurement[ g, ArcheBall[13, 2], "VertexDensity" ]],
     ArcheMemberQ[g, ArcheQuadric[{11, 15}, {6, 6}], First @ { Keys @ ArcheMeasurement[ g, ArcheQuadric[{11, 15}, {6, 6}], "VertexDensity" ] }],
     ArcheWalkQ[g, Select[ RandomArcheWalk[ g, 1, UpTo[ 6 ], All, Properties -> { "Simple" },
         "StoppingCondition" -> ( Last[ # ] === 13 & ) ], Last @ Last @ VertexList @ # === 13 & ]],
     ArchePlaneQ[g, FindArcheBisectingHyperplane[g, 11, 15], 11, 15],
     ArcheHalfLineQ[g, RandomArcheHalfLine[g, 1, 13, All]],
     ArcheParallelQ[g, geodesicGraph @ {1, 2, 3, 4, 5},
       RandomArcheParallel[g, {1, 2, 3, 4, 5}, 6, All]],
     ArcheRegularPolygonQ[g, RandomArcheRegularPolygon[g, {1}, 4, 1], {1}],
     ArcheMemberQ[g, ArcheSolidOfRevolution[{1, 2, 3}, 1], First @ { Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[{1, 2, 3}, 1], "VertexDensity" ] }]}],
  ConstantArray[True, 12],
  TestID -> "predicates-accept-their-own-constructor-output"
]

(* An empty class is the empty List, and no predicate accepts it: on the square
   grid no exact-radius metric circle or ellipse exists, so those two finders
   return { } here rather than an instance.  (A banded circle's representative does
   return a separating cycle, but its vertex set spans the band and so is not a
   metric shell -- ArcheCircleQ and the circle's representatives do not round-trip off an
   exact radius.  Pre-existing; the wrappers hid it by answering vacuously.) *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {RandomArcheCircle[ g, ArcheCircle[13, 2] ], ArcheCircleQ[g, RandomArcheCircle[ g, ArcheCircle[13, 2] ]],
     RandomArcheEllipse[g, {11, 15}, 6], ArcheEllipseQ[g, RandomArcheEllipse[g, {11, 15}, 6]]}],
  {{ }, False, { }, False},
  TestID -> "an-empty-class-is-the-empty-List"
]

(* Presentation-independence: a bundle's verdict is the conjunction over its
   realisations, so the compact carrier cannot change the answer, and a set and
   the density over it agree. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {With[{pa = RandomArcheParallel[g, {1, 2, 3, 4, 5}, 6, All]},
       ArcheParallelQ[g, geodesicGraph @ {1, 2, 3, 4, 5}, pa] ===
         AllTrue[archeSpread @ pa, ArcheParallelQ[g, {1, 2, 3, 4, 5}, #] &]],
     With[{rp = RandomArcheRegularPolygon[g, {1}, 4, 1]},
       ArcheRegularPolygonQ[g, rp, {1}] ===
         AllTrue[rp, ArcheRegularPolygonQ[g, #, {1}] &]]}],
  {True, True},
  TestID -> "bundle-verdict-is-conjunction-over-realisations"
]

(* A mixed call is legal on the two-line predicates: either side may arrive as a
   path graph or as a bare vertex list, and the verdict is the same. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}], l = {1, 2, 3, 4, 5}, m = {6, 7, 8, 9, 10}},
    {ArcheParallelQ[g, geodesicGraph @ l, m], ArcheParallelQ[g, l, geodesicGraph @ m],
     ArcheParallelQ[g, geodesicGraph @ l, geodesicGraph @ m], ArcheParallelQ[g, l, m]}],
  ConstantArray[True, 4],
  TestID -> "ArcheParallelQ-mixed-graph-and-list"
]

(* a set is a sorted List, and the density over it says the same thing, so the
   set-shaped predicates must accept both. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ArcheShellQ[g, ArcheMeasurement[g, Keys @ ArcheMeasurement[ g, ArcheShell[ 13, 2 ], "VertexDensity" ], "VertexDensity" ]],
     ArcheBallQ[g, ArcheMeasurement[g, Keys @ ArcheMeasurement[ g, ArcheBall[13, 2], "VertexDensity" ], "VertexDensity" ]]}],
  {True, True},
  TestID -> "set-predicates-accept-densities"
]

(* A shape holding something that is not of the kind asked about answers False
   rather than passing by virtue of its shape. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ArcheShellQ[g, {1, 2, 3}], ArcheInfiniteLineQ[g, geodesicGraph @ {1, 2, 3}],
     ArcheParallelQ[g, geodesicGraph @ {1, 2, 3}, geodesicGraph @ {1, 6, 11}],
     ArcheRegularPolygonQ[g, { geodesicGraph @ {1, 2, 3} }, {1}],
     ArcheMemberQ[g, ArcheSolidOfRevolution[{1, 2, 3}, 1], {1, 2}]}],
  ConstantArray[False, 5],
  TestID -> "non-instances-are-False"
]

EndTestSection[]
