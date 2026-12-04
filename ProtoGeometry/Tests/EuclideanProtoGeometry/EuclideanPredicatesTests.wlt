BeginTestSection["EuclideanPredicates"]

geodesicGraph = ProtoGeometry`PackageScope`geodesicGraph;
protoSpread   = ProtoGeometry`PackageScope`protoSpread;
SeparatesQ    = ProtoGeometry`PackageScope`SeparatesQ;

(* ===== ProtoWalkQ ===== *)

VerificationTest[
  ProtoWalkQ[PathGraph[Range[5]], {1, 2, 3, 4, 5}],
  True,
  TestID -> "ProtoWalkQ-simple-path"
]

VerificationTest[
  ProtoWalkQ[PathGraph[Range[5]], {1, 3}],
  False,
  TestID -> "ProtoWalkQ-non-edge"
]

(* revisits are allowed -- ProtoWalkQ is adjacency-only, no DuplicateFreeQ clause *)
VerificationTest[
  ProtoWalkQ[CycleGraph[5], {1, 2, 3, 4, 5, 1}],
  True,
  TestID -> "ProtoWalkQ-vertex-repeat-allowed"
]

VerificationTest[
  ProtoWalkQ[GridGraph[{3, 3}], {1, 2, 5, 4}],
  True,
  TestID -> "ProtoWalkQ-non-geodesic-simple"
]

VerificationTest[
  ProtoSegmentQ[GridGraph[{3, 3}], {1, 2, 5, 4}],
  False,
  TestID -> "ProtoWalkQ-non-geodesic-ProtoSegmentQ-false"
]

VerificationTest[
  ProtoWalkQ[PathGraph[Range[5]], {3}],
  False,
  TestID -> "ProtoWalkQ-single-vertex"
]

(* ===== ProtoSegmentQ ===== *)

VerificationTest[
  ProtoSegmentQ[PathGraph[Range[5]], {1, 2, 3}],
  True,
  TestID -> "ProtoSegmentQ-valid-geodesic"
]

VerificationTest[
  ProtoSegmentQ[PathGraph[Range[5]], {1, 3, 5}],
  False,
  TestID -> "ProtoSegmentQ-non-adjacent-vertices"
]

VerificationTest[
  ProtoSegmentQ[GridGraph[{3, 3}], {1, 4, 7}],
  True,
  TestID -> "ProtoSegmentQ-GridGraph-geodesic"
]

VerificationTest[
  ProtoSegmentQ[GridGraph[{3, 3}], {1, 4, 5, 2, 3}],
  False,
  TestID -> "ProtoSegmentQ-not-shortest-path"
]

VerificationTest[
  ProtoSegmentQ[PathGraph[Range[5]], {3}],
  False,
  TestID -> "ProtoSegmentQ-single-vertex"
]

(* ===== ProtoInfiniteLineQ ===== *)

VerificationTest[
  ProtoInfiniteLineQ[PathGraph[Range[5]], {1, 2, 3, 4, 5}],
  True,
  TestID -> "ProtoInfiniteLineQ-maximal-geodesic"
]

VerificationTest[
  ProtoInfiniteLineQ[PathGraph[Range[5]], {2, 3, 4}],
  False,
  TestID -> "ProtoInfiniteLineQ-extendable-segment"
]

(* ===== ProtoShellQ ===== *)

VerificationTest[
  With[{g = PetersenGraph[]},
    ProtoShellQ[g, {2, 5, 10, 9, 8, 7}]
  ],
  True,
  TestID -> "ProtoShellQ-valid-shell"
]

VerificationTest[
  With[{g = PathGraph[Range[5]]},
    ProtoShellQ[g, {1, 4}]
  ],
  False,
  TestID -> "ProtoShellQ-non-symmetric-pair-not-shell"
]

(* ===== FindProtoShellCenter (per-radius estimates, two methods) ===== *)

(* even chord d(1,7)=6: one estimate, exact midpoint 4 at radius 3 *)
VerificationTest[
  FindProtoShellCenter[PathGraph[Range[7]], {1, 7}],
  {{<| 4 -> 1 |>, 3}},
  TestID -> "FindProtoShellCenter-path-even-exact-midpoint"
]

VerificationTest[
  FindProtoShellCenter[CycleGraph[8], {1, 5}],
  {{<| 3 -> 1, 7 -> 1 |>, 2}},
  TestID -> "FindProtoShellCenter-cycle-two-antipodal-midpoints"
]

VerificationTest[
  MatchQ[FindProtoShellCenter[PetersenGraph[], {2, 5, 10, 9, 8, 7}],
    {{_Association ? (AllTrue[Values @ #, IntegerQ] &), _Integer} ..}],
  True,
  TestID -> "FindProtoShellCenter-returns-estimate-list"
]

VerificationTest[
  With[{g = GridGraph[{5, 5}], shell = Select[VertexList[GridGraph[{5, 5}]], GraphDistance[GridGraph[{5, 5}], 13, #] == 2 &]},
    MemberQ[Keys @ FindProtoShellCenter[g, shell][[1, 1]], 13]
  ],
  True,
  TestID -> "FindProtoShellCenter-blob-contains-true-center"
]

(* odd chord d(1,6)=5: Even parity drops it (no estimates) ... *)
VerificationTest[
  FindProtoShellCenter[PathGraph[Range[6]], {1, 6}, Method -> {"MaximalChordsBisectors", "Parity" -> "Even"}],
  {},
  TestID -> "FindProtoShellCenter-Even-drops-odd-chords"
]

(* ... Odd parity keeps it, the effective point splits across radii 2 and 3 *)
VerificationTest[
  FindProtoShellCenter[PathGraph[Range[6]], {1, 6}, Method -> {"MaximalChordsBisectors", "Parity" -> "Odd"}],
  {{<| 3 -> 1 |>, 2}, {<| 4 -> 1 |>, 3}},
  TestID -> "FindProtoShellCenter-Odd-splits-density-by-radius"
]

(* "Diameter" keeps only the globally longest chord {1,10} (odd, splits
   into 5@4 and 6@5); "PerVertex" also keeps vertex 4's chord {4,10}
   (even, midpoint 7@3). *)
VerificationTest[
  { FindProtoShellCenter[PathGraph[Range[10]], {1, 4, 10}, Method -> {"MaximalChordsBisectors", "Maximality" -> "Diameter"}],
    FindProtoShellCenter[PathGraph[Range[10]], {1, 4, 10}, Method -> {"MaximalChordsBisectors", "Maximality" -> "PerVertex"}] },
  { {{<| 5 -> 1 |>, 4}, {<| 6 -> 1 |>, 5}},
    {{<| 7 -> 1 |>, 3}, {<| 5 -> 1 |>, 4}, {<| 6 -> 1 |>, 5}} },
  TestID -> "FindProtoShellCenter-Maximality-Diameter-vs-PerVertex"
]

(* EquidistantPoints recovers the exact center / radius the bisector
   estimator misses on a small-diameter graph: Petersen's radius-2 sphere
   {2,5,10,9,8,7} is centered exactly at vertex 1. *)
VerificationTest[
  FindProtoShellCenter[PetersenGraph[], {2, 5, 10, 9, 8, 7}, Method -> "EquidistantPoints"],
  {{<| 1 -> 1 |>, 2}},
  TestID -> "FindProtoShellCenter-EquidistantPoints-Petersen-true-center"
]

VerificationTest[
  FindProtoShellCenter[CycleGraph[8], {1, 5}, Method -> "EquidistantPoints"],
  {{<| 3 -> 1, 7 -> 1 |>, 2}},
  TestID -> "FindProtoShellCenter-EquidistantPoints-cycle-two-centers"
]

VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    FindProtoShellCenter[g, Keys @ ProtoMeasurement[ g, ProtoShell[ 13, 2 ], "VertexDensity" ]] ===
      FindProtoShellCenter[g, Select[VertexList[g], GraphDistance[g, 13, #] == 2 &]]
  ],
  True,
  TestID -> "FindProtoShellCenter-accepts-ProtoShell-wrapper"
]

(* within the radius-2 estimate, the heaviest support vertex is the true center 13 *)
VerificationTest[
  With[{g = GridGraph[{5, 5}], shell = Select[VertexList[GridGraph[{5, 5}]], GraphDistance[GridGraph[{5, 5}], 13, #] == 2 &]},
    With[{center = FindProtoShellCenter[g, shell][[1, 1]]},
      MemberQ[Pick[Keys @ center, Values @ center, Max @ center], 13]
    ]
  ],
  True,
  TestID -> "FindProtoShellCenter-heaviest-support-is-true-center"
]

(* ===== ProtoCircleQ ===== *)

VerificationTest[
  With[{g = PetersenGraph[]},
    ProtoCircleQ[g, {2, 5, 10, 9, 8, 7}]
  ],
  True,
  TestID -> "ProtoCircleQ-valid-cycle"
]

VerificationTest[
  With[{g = PetersenGraph[]},
    ProtoCircleQ[g, {2, 5, 10, 9, 8, 7, 2}]
  ],
  True,
  TestID -> "ProtoCircleQ-accepts-closed-input"
]

VerificationTest[
  With[{g = PathGraph[Range[5]]},
    ProtoCircleQ[g, {1, 2, 3}]
  ],
  False,
  TestID -> "ProtoCircleQ-no-wrap-around-edge"
]

VerificationTest[
  With[{g = CycleGraph[6]},
    ProtoCircleQ[g, {1, 2}]
  ],
  False,
  TestID -> "ProtoCircleQ-too-short"
]

(* ===== ProtoParallelQ ===== *)

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    ProtoParallelQ[g, {1, 2, 3, 4}, {13, 14, 15, 16}]
  ],
  True,
  TestID -> "ProtoParallelQ-GridGraph-parallel-rows"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    ProtoParallelQ[g, {1, 2, 3, 4}, {1, 5, 9, 13}]
  ],
  False,
  TestID -> "ProtoParallelQ-GridGraph-intersecting"
]

VerificationTest[
  With[{d = GraphDistanceMatrix[GridGraph[{4, 4}]]},
    ProtoParallelQ[d, {1, 2, 3, 4}, {13, 14, 15, 16}]
  ],
  True,
  TestID -> "ProtoParallelQ-matrix-form"
]

(* ===== ProtoPerpendicularQ ===== *)

(* Empty intersection -> False regardless of method. *)
VerificationTest[
  ProtoPerpendicularQ[PathGraph[Range[5]], {1, 2, 3}, {4, 5}],
  False,
  TestID -> "ProtoPerpendicularQ-disjoint-False"
]

(* CycleGraph[5] line {1, 2, 3, 4} meets line {5, 1, 2} in the edge {1, 2}:
   perpendicular lines meet in one vertex, so even the loosest equality fails. *)
VerificationTest[
  ProtoPerpendicularQ[CycleGraph[5], {1, 2, 3, 4}, {5, 1, 2},
                      Method -> {"Projection", "Equality" -> "Overlap"}],
  False,
  TestID -> "ProtoPerpendicularQ-Projection-Overlap-shared-edge-False"
]

(* the middle row and column of the 5 x 5 grid meet in the centre only, and
   every foot from one onto the other is the centre *)
VerificationTest[
  ProtoPerpendicularQ[GridGraph[{5, 5}], {11, 12, 13, 14, 15}, {3, 8, 13, 18, 23}],
  True,
  TestID -> "ProtoPerpendicularQ-Projection-grid-cross"
]

VerificationTest[
  ProtoPerpendicularQ[CycleGraph[5], {1, 2, 3, 4}, {5, 1, 2}],
  False,
  TestID -> "ProtoPerpendicularQ-Projection-Subset-cycle-False"
]

(* GridGraph: by 4-fold symmetry of the lattice at any interior vertex, the
   four corner-wedge angles at the centre are all equal (each ArcCos[-1] = Pi
   because graph distance between opposite-quadrant endpoints exceeds the
   Euclidean diagonal -- but all four are equal, which is what the test asks).  *)
VerificationTest[
  ProtoPerpendicularQ[GridGraph[{5, 5}], {11, 12, 13, 14, 15}, {3, 8, 13, 18, 23},
                      Method -> "Alexandrov"],
  True,
  TestID -> "ProtoPerpendicularQ-Alexandrov-symmetric-True"
]

(* Asymmetric: a "+" cross with an extra diagonal edge 1<->3 collapses the
   north-east corner angle without touching the other three, so the four
   corner angles are not equal and the test must return False. *)
VerificationTest[
  ProtoPerpendicularQ[Graph[{0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3}],
                      {1, 0, 2}, {3, 0, 4}, Method -> {"Alexandrov", "Tolerance" -> 0.5}],
  False,
  TestID -> "ProtoPerpendicularQ-Alexandrov-asymmetric-False"
]

(* When the common vertex sits at an endpoint of either line, one half is
   empty and there is no second direction representative on that side, so
   the angle test returns False. *)
VerificationTest[
  ProtoPerpendicularQ[CycleGraph[5], {1, 2, 3, 4}, {5, 1, 2}, Method -> "Alexandrov"],
  False,
  TestID -> "ProtoPerpendicularQ-Alexandrov-empty-half-False"
]

(* Coordinate method (ZeroTest -> "Mean" default): GridGraph by 4-fold
   symmetry sends every projection foot to the centre, so the mean signed
   coordinate is exactly 0 in both directions and the test passes. *)
VerificationTest[
  ProtoPerpendicularQ[GridGraph[{5, 5}], {11, 12, 13, 14, 15}, {3, 8, 13, 18, 23},
                      Method -> "Coordinate"],
  True,
  TestID -> "ProtoPerpendicularQ-Coordinate-Mean-balanced-True"
]

(* Coordinate Mean on the "+"-cross with diagonal edge 1<->3: vertex 3
   projects to {1, 0} (tie), vertex 4 projects to {0}, giving signed coords
   {-0.5, 0} with mean -0.25, so the test fails. *)
VerificationTest[
  ProtoPerpendicularQ[Graph[{0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3}],
                      {1, 0, 2}, {3, 0, 4}, Method -> "Coordinate"],
  False,
  TestID -> "ProtoPerpendicularQ-Coordinate-Mean-skewed-False"
]

(* Coordinate ZeroTest -> "Contains": the same "+"-cross has signed coords
   {-0.5, 0} in one direction (interval [-0.5, 0] contains 0 -> True) and
   {-1, 1} in the other (interval [-1, 1] contains 0 -> True), so the
   strictly weaker interval-containment test passes where Mean fails. *)
VerificationTest[
  ProtoPerpendicularQ[Graph[{0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3}],
                      {1, 0, 2}, {3, 0, 4},
                      Method -> {"Coordinate", "ZeroTest" -> "Contains"}],
  True,
  TestID -> "ProtoPerpendicularQ-Coordinate-Contains-True"
]

(* Coordinate with the nested ZeroTest spec {"Mean", "Tolerance" -> 0.3}
   relaxes the Mean test enough for the skewed "+"-cross to pass
   (|mean| = 0.25 <= 0.3). *)
VerificationTest[
  ProtoPerpendicularQ[Graph[{0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3}],
                      {1, 0, 2}, {3, 0, 4},
                      Method -> {"Coordinate", "ZeroTest" -> {"Mean", "Tolerance" -> 0.3}}],
  True,
  TestID -> "ProtoPerpendicularQ-Coordinate-Mean-nested-tolerance-True"
]

(* Radius -> k localises to the k-neighborhood of the common vertex; with
   k = 1 the line restricted to the immediate neighborhood is too short for
   the isosceles-pair algorithm to find any feet (empty projection), so the
   "Overlap" equality fails -- the test correctly tightens with smaller k. *)
VerificationTest[
  ProtoPerpendicularQ[CycleGraph[5], {1, 2, 3, 4}, {5, 1, 2},
                      Method -> {"Projection", "Equality" -> "Overlap"}, "Radius" -> 1],
  False,
  TestID -> "ProtoPerpendicularQ-Projection-radius-1-tightens"
]

VerificationTest[
  ProtoPerpendicularQ[GridGraph[{5, 5}], geodesicGraph @ {11, 12, 13, 14, 15}, geodesicGraph @ {3, 8, 13, 18, 23}],
  True,
  TestID -> "ProtoPerpendicularQ-walk-graph-input"
]

(* Empty intersection still False even with Method override. *)
VerificationTest[
  ProtoPerpendicularQ[PathGraph[Range[6]], {1, 2}, {5, 6}, Method -> "Alexandrov"],
  False,
  TestID -> "ProtoPerpendicularQ-empty-intersection-False"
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
    AllTrue[FindProtoBisectingHyperplane[g, 1, 5, All], h |-> SeparatesQ[g, h, 1, 5]]
  ],
  True,
  TestID -> "SeparatesQ-bisecting-hyperplane-path"
]

(* ===== UniqueProtoSegmentQ ===== *)

VerificationTest[
  UniqueProtoSegmentQ[PathGraph[Range[5]], 1, 5],
  True,
  TestID -> "UniqueProtoSegmentQ-PathGraph-pair-true"
]

VerificationTest[
  UniqueProtoSegmentQ[CycleGraph[4], 1, 3],
  False,
  TestID -> "UniqueProtoSegmentQ-CycleGraph4-antipodes-false"
]

VerificationTest[
  UniqueProtoSegmentQ[PathGraph[Range[5]]],
  True,
  TestID -> "UniqueProtoSegmentQ-PathGraph-whole-true"
]

VerificationTest[
  UniqueProtoSegmentQ[CycleGraph[4]],
  False,
  TestID -> "UniqueProtoSegmentQ-CycleGraph4-whole-false"
]

VerificationTest[
  UniqueProtoSegmentQ[CompleteGraph[5]],
  True,
  TestID -> "UniqueProtoSegmentQ-CompleteGraph-whole-true"
]

(* ===== ProtoPlaneQ ===== *)

(* The bisector FindProtoBisectingHyperplane returns must satisfy its own predicate. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ProtoPlaneQ[g, FindProtoBisectingHyperplane[g, 11, 15], 11, 15]],
  True,
  TestID -> "ProtoPlaneQ-roundtrip-grid-bisector"
]

(* Every vertex of a bisector is equidistant from the two foci. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    AllTrue[FindProtoBisectingHyperplane[g, 11, 15],
      GraphDistance[g, 11, #] == GraphDistance[g, 15, #] &]],
  True,
  TestID -> "ProtoPlaneQ-bisector-is-equidistant"
]

(* Dropping a vertex breaks separation, so the remainder is not a hyperplane. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ProtoPlaneQ[g, Rest @ FindProtoBisectingHyperplane[g, 11, 15], 11, 15]],
  False,
  TestID -> "ProtoPlaneQ-punctured-bisector-false"
]

(* A set containing a focus never separates it from anything. *)
VerificationTest[
  ProtoPlaneQ[GridGraph[{5, 5}], {11, 13}, 11, 15],
  False,
  TestID -> "ProtoPlaneQ-set-containing-focus-false"
]

(* On an odd path the strict bisector is empty and cannot separate. *)
VerificationTest[
  ProtoPlaneQ[PathGraph[Range[5]], {3}, 1, 5],
  True,
  TestID -> "ProtoPlaneQ-path-midvertex-separates"
]

(* On a 4-cycle the two off-diagonal vertices are equidistant from the antipodal
   pair and separate it, so they form a hyperplane already at window 0; widening
   the slab cannot break that. *)
VerificationTest[
  {ProtoPlaneQ[CycleGraph[4], {2, 4}, 1, 3],
   ProtoPlaneQ[CycleGraph[4], {2, 4}, 1, 3, 1]},
  {True, True},
  TestID -> "ProtoPlaneQ-cycle4-antipodal-band"
]

(* The window widens the slab: a vertex one step off the bisector is rejected
   at window 0 and accepted at window 1. *)
VerificationTest[
  With[{g = PathGraph[Range[5]]},
    {ProtoPlaneQ[g, {2}, 1, 5], ProtoPlaneQ[g, {2}, 1, 5, 3]}],
  {False, True},
  TestID -> "ProtoPlaneQ-window-widens-slab"
]

(* The graph-free three-argument form is the inert scene assertion: it must
   stay unevaluated so ProtoScene can hold it until bindings resolve. *)
VerificationTest[
  MatchQ[ProtoPlaneQ[{3, 8, 13}, 11, 15], _ProtoPlaneQ],
  True,
  TestID -> "ProtoPlaneQ-scene-form-stays-inert"
]

(* ===== ProtoHalfLineQ ===== *)

(* Every ray RandomProtoHalfLine produces satisfies its own predicate. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    AllTrue[RandomProtoHalfLine[g, 1, 13, All], ProtoHalfLineQ[g, #] &]],
  True,
  TestID -> "ProtoHalfLineQ-RandomProtoHalfLine-roundtrip-grid"
]

(* Truncating a ray leaves its far end extensible, so it is no longer a ray. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ProtoHalfLineQ[g, Most @ First @ RandomProtoHalfLine[g, 1, 13, All]]],
  False,
  TestID -> "ProtoHalfLineQ-truncated-far-end-false"
]

(* On a path the whole graph is a ray from either end; a proper initial segment
   is not, because it can still be prolonged. *)
VerificationTest[
  With[{g = PathGraph[Range[5]]},
    {ProtoHalfLineQ[g, {1, 2, 3, 4, 5}], ProtoHalfLineQ[g, {1, 2, 3}]}],
  {True, False},
  TestID -> "ProtoHalfLineQ-path-whole-vs-initial-segment"
]

(* Inextensibility is required only at the far end: a ray may start anywhere.
   {3, 4, 5} is a geodesic out of 3 whose far end is a leaf. *)
VerificationTest[
  ProtoHalfLineQ[PathGraph[Range[5]], {3, 4, 5}],
  True,
  TestID -> "ProtoHalfLineQ-origin-need-not-be-peripheral"
]

(* A closed walk round a cycle is not a geodesic, hence not a ray. *)
VerificationTest[
  ProtoHalfLineQ[CycleGraph[6], {1, 2, 3, 4, 5, 6}],
  False,
  TestID -> "ProtoHalfLineQ-cycle-not-geodesic-false"
]

VerificationTest[
  ProtoHalfLineQ[PathGraph[Range[5]], {1}],
  False,
  TestID -> "ProtoHalfLineQ-singleton-false"
]

(* ===== Predicates accept the shapes their constructors return ===== *)

(* The family invariant: feeding a Find* result straight back into its own *Q
   must answer, not return unevaluated. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ProtoSegmentQ[g, RandomProtoSegment[g, 1, 13, All]],
     ProtoSegmentQ[g, RandomProtoSegment[g, 1, 13, All]],
     ProtoInfiniteLineQ[g, RandomProtoInfiniteLine[g, 1, 21, All]],
     ProtoShellQ[g, Keys @ ProtoMeasurement[ g, ProtoShell[ 13, 2 ], "VertexDensity" ]],
     ProtoBallQ[g, Keys @ ProtoMeasurement[ g, ProtoBall[13, 2], "VertexDensity" ]],
     ProtoMemberQ[g, ProtoQuadric[{11, 15}, {6, 6}], First @ { Keys @ ProtoMeasurement[ g, ProtoQuadric[{11, 15}, {6, 6}], "VertexDensity" ] }],
     ProtoWalkQ[g, Select[ RandomProtoWalk[ g, 1, UpTo[ 6 ], All, Properties -> { "Simple" },
         "StoppingCondition" -> ( Last[ # ] === 13 & ) ], Last @ Last @ VertexList @ # === 13 & ]],
     ProtoPlaneQ[g, FindProtoBisectingHyperplane[g, 11, 15], 11, 15],
     ProtoHalfLineQ[g, RandomProtoHalfLine[g, 1, 13, All]],
     ProtoParallelQ[g, geodesicGraph @ {1, 2, 3, 4, 5},
       RandomProtoParallel[g, {1, 2, 3, 4, 5}, 6, All]],
     ProtoRegularPolygonQ[g, RandomProtoRegularPolygon[g, {1}, 4, 1], {1}],
     ProtoMemberQ[g, ProtoSolidOfRevolution[{1, 2, 3}, 1], First @ { Keys @ ProtoMeasurement[ g, ProtoSolidOfRevolution[{1, 2, 3}, 1], "VertexDensity" ] }]}],
  ConstantArray[True, 12],
  TestID -> "predicates-accept-their-own-constructor-output"
]

(* An empty class is the empty List, and no predicate accepts it: on the square
   grid no exact-radius metric circle or ellipse exists, so those two finders
   return { } here rather than an instance.  (A banded circle's representative does
   return a separating cycle, but its vertex set spans the band and so is not a
   metric shell -- ProtoCircleQ and the circle's representatives do not round-trip off an
   exact radius.  Pre-existing; the wrappers hid it by answering vacuously.) *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {RandomProtoCircle[ g, ProtoCircle[13, 2] ], ProtoCircleQ[g, RandomProtoCircle[ g, ProtoCircle[13, 2] ]],
     RandomProtoEllipse[g, {11, 15}, 6], ProtoEllipseQ[g, RandomProtoEllipse[g, {11, 15}, 6]]}],
  {{ }, False, { }, False},
  TestID -> "an-empty-class-is-the-empty-List"
]

(* Presentation-independence: a bundle's verdict is the conjunction over its
   realisations, so the compact carrier cannot change the answer, and a set and
   the density over it agree. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {With[{pa = RandomProtoParallel[g, {1, 2, 3, 4, 5}, 6, All]},
       ProtoParallelQ[g, geodesicGraph @ {1, 2, 3, 4, 5}, pa] ===
         AllTrue[protoSpread @ pa, ProtoParallelQ[g, {1, 2, 3, 4, 5}, #] &]],
     With[{rp = RandomProtoRegularPolygon[g, {1}, 4, 1]},
       ProtoRegularPolygonQ[g, rp, {1}] ===
         AllTrue[rp, ProtoRegularPolygonQ[g, #, {1}] &]]}],
  {True, True},
  TestID -> "bundle-verdict-is-conjunction-over-realisations"
]

(* A mixed call is legal on the two-line predicates: either side may arrive as a
   path graph or as a bare vertex list, and the verdict is the same. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}], l = {1, 2, 3, 4, 5}, m = {6, 7, 8, 9, 10}},
    {ProtoParallelQ[g, geodesicGraph @ l, m], ProtoParallelQ[g, l, geodesicGraph @ m],
     ProtoParallelQ[g, geodesicGraph @ l, geodesicGraph @ m], ProtoParallelQ[g, l, m]}],
  ConstantArray[True, 4],
  TestID -> "ProtoParallelQ-mixed-graph-and-list"
]

(* a set is a sorted List, and the density over it says the same thing, so the
   set-shaped predicates must accept both. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ProtoShellQ[g, ProtoMeasurement[g, Keys @ ProtoMeasurement[ g, ProtoShell[ 13, 2 ], "VertexDensity" ], "VertexDensity" ]],
     ProtoBallQ[g, ProtoMeasurement[g, Keys @ ProtoMeasurement[ g, ProtoBall[13, 2], "VertexDensity" ], "VertexDensity" ]]}],
  {True, True},
  TestID -> "set-predicates-accept-densities"
]

(* A shape holding something that is not of the kind asked about answers False
   rather than passing by virtue of its shape. *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ProtoShellQ[g, {1, 2, 3}], ProtoInfiniteLineQ[g, geodesicGraph @ {1, 2, 3}],
     ProtoParallelQ[g, geodesicGraph @ {1, 2, 3}, geodesicGraph @ {1, 6, 11}],
     ProtoRegularPolygonQ[g, { geodesicGraph @ {1, 2, 3} }, {1}],
     ProtoMemberQ[g, ProtoSolidOfRevolution[{1, 2, 3}, 1], {1, 2}]}],
  ConstantArray[False, 5],
  TestID -> "non-instances-are-False"
]

EndTestSection[]
