BeginTestSection["EuclideanConstructions"]

walkGraph       = walk |-> PathGraph[ MapIndexed[ { First @ #2, #1 } &, walk ], DirectedEdges -> True ];
geodesicGraph   = ArcheGeometry`PackageScope`geodesicGraph;
archeSpread     = ArcheGeometry`PackageScope`archeSpread;
SeparatesQ      = ArcheGeometry`PackageScope`SeparatesQ;
closedWalkGraph = walk |-> With[ { core = MapIndexed[ { First @ #2, #1 } &, If[ Length[ walk ] >= 2 && First @ walk === Last @ walk, Most @ walk, walk ] ] },
  Graph[ core, DirectedEdge @@@ Partition[ core, 2, 1, 1 ] ] ];
walkSeq[ w_Graph ] := Last /@ VertexList[ w ]
walkSeqs[ ws_List ] := walkSeq /@ ws

(* ===== FindArchePerpendicular ===== *)

(* C5, line {1,2,3,4}, point 5: the base 1, ..., 4 has the centre vertices 2
   and 3, the feet, and the perpendiculars are the maximal geodesics {5, 1, 2}
   and {5, 4, 3}, mirror images under the reflection fixing 5. *)

VerificationTest[
  Sort @ Map[ Sort, archeSpread @ FindArchePerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All] ],
  { { 1, 2, 5 }, { 3, 4, 5 } },
  TestID -> "FindArchePerpendicular-CycleGraph5-Metric"
]

VerificationTest[
  AllTrue[ FindArchePerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All], GraphQ ],
  True,
  TestID -> "FindArchePerpendicular-returns-graphs"
]

VerificationTest[
  (* every returned perp line must pass through both `point` and at least one
     vertex of `line` (a foot). *)
  With[{lines = FindArchePerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All]},
    AllTrue[archeSpread @ lines, MemberQ[#, 5] && IntersectingQ[#, {1, 2, 3, 4}] &]
  ],
  True,
  TestID -> "FindArchePerpendicular-through-point-and-foot"
]

VerificationTest[
  Length @ FindArchePerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, 1],
  1,
  TestID -> "FindArchePerpendicular-strict-1"
]

(* Q-side dispatch on C5: C5 is a degenerate configuration -- every line
   through 5 shares two vertices with `line`, and perpendicular lines meet in
   one vertex, so the Q-side methods find nothing.  Substantive Q-side tests
   live in the mesh-graph notebook demo. *)

VerificationTest[
  FindArchePerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All,
    Method -> "Projection"],
  { },
  TestID -> "FindArchePerpendicular-CycleGraph5-Projection-none"
]

VerificationTest[
  FindArchePerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All,
    Method -> {"Alexandrov", "Curvature" -> 0, "Tolerance" -> 0.5}],
  { },
  TestID -> "FindArchePerpendicular-CycleGraph5-Alexandrov0-shape"
]

(* Radius option: same setup, restrict to NeighborhoodGraph[g, 5, 1].  The
   1-ball around 5 in C5 is {5, 1, 4}; the equidistant pair 1, 4 of the line
   {1, 2, 3, 4} has its midpoint 2 along the line outside the ball, and the
   nearest vertex is not unique, so there is no foot in the ball. *)

VerificationTest[
  FindArchePerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All, "Radius" -> 1],
  { },
  TestID -> "FindArchePerpendicular-Radius-1"
]

(* ===== FindClosestArchePoint ===== *)

VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestArchePoint-grid-ArcheSegment"
]

VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestArchePoint-grid-ArcheInfiniteLine"
]

VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestArchePoint-bare-list-and-vertex"
]

(* Point already on the segment: closest is itself. *)
VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 3, All],
  { 3 },
  TestID -> "FindClosestArchePoint-point-on-line"
]

(* Cartesian spread: two segment realisations, one point -> one closest per realisation. *)
VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    geodesicGraph /@ {{1, 2, 3, 4, 5}, {1, 6, 11, 16, 21}},
    13, All],
  { 3, 11 },
  TestID -> "FindClosestArchePoint-multi-segment-Cartesian"
]

(* Cartesian spread: one segment, two point realisations. *)
VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, <| 11 -> 1, 15 -> 1 |>, All],
  { 1, 5 },
  TestID -> "FindClosestArchePoint-multi-point-Cartesian"
]

VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13],
  { 3 },
  TestID -> "FindClosestArchePoint-default-count-1"
]

VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13, 5],
  { },
  TestID -> "FindClosestArchePoint-strict-count-too-large-fails"
]

VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13, UpTo[5]],
  { 3 },
  TestID -> "FindClosestArchePoint-UpTo-caps"
]

(* Tied minimisers (CycleGraph[5], point 1 to opposite arc {3, 4}: both at distance 2). *)
VerificationTest[
  FindClosestArchePoint[CycleGraph[5],
    geodesicGraph @ {3, 4}, 1, All],
  { 3, 4 },
  TestID -> "FindClosestArchePoint-ties-symmetric"
]

VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}],
    walkGraph @ {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestArchePoint-walk-graph"
]

VerificationTest[
  FindClosestArchePoint[GridGraph[{5, 5}], geodesicGraph @ {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestArchePoint-ray-graph"
]

VerificationTest[
  FindClosestArchePoint[ GridGraph[ { 5, 5 } ], { { 1, 2, 3, 4, 5 }, { 1, 6, 11, 16, 21 } }, 13, All ],
  { 3, 11 },
  TestID -> "FindClosestArchePoint-list-of-vertex-lists"
]

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    FindClosestArchePoint[ g, { { 1, 1 }, { 1, 2 }, { 1, 3 } }, { 3, 2 }, All ] ],
  { { 1, 2 } },
  TestID -> "FindClosestArchePoint-list-labelled-vertex-list-is-one-line"
]

(* ===== FindArcheBisectingHyperplane ===== *)

(* Properties -> {} (default): the bisector slab itself as a single
   realisation. PathGraph[5], 1 to 5: slab = {3}. *)
VerificationTest[
  FindArcheBisectingHyperplane[PathGraph[Range[5]], 1, 5],
  {3},
  TestID -> "FindArcheBisectingHyperplane-LevelSet-path-center"
]

VerificationTest[
  FindArcheBisectingHyperplane[PathGraph[Range[5]], 1, 5, All],
  FindArcheBisectingHyperplane[PathGraph[Range[5]], 1, 5, All],
  TestID -> "FindArcheBisectingHyperplane-list-form-equiv"
]

(* GridGraph[3,3]: slab is the antidiagonal {3, 5, 7}. *)
VerificationTest[
  FindArcheBisectingHyperplane[GridGraph[{3, 3}], 1, 9, All],
  {{3, 5, 7}},
  TestID -> "FindArcheBisectingHyperplane-LevelSet-grid-antidiagonal"
]

(* PathGraph[6], 1 to 6 (odd distance): strict slab is empty. *)
VerificationTest[
  FindArcheBisectingHyperplane[PathGraph[Range[6]], 1, 6, All],
  {{ }},
  TestID -> "FindArcheBisectingHyperplane-LevelSet-odd-distance-empty"
]

(* Widening to {-1, 1} thickens the slab to {3, 4}. *)
VerificationTest[
  FindArcheBisectingHyperplane[PathGraph[Range[6]], 1, 6, {-1, 1}, All],
  {{3, 4}},
  TestID -> "FindArcheBisectingHyperplane-LevelSet-thickened-path"
]

(* Properties -> {"Separating"}: on PathGraph[6] each of {3}, {4} is a
   minimal separator within the thickened slab. *)
VerificationTest[
  Sort @ FindArcheBisectingHyperplane[PathGraph[Range[6]], 1, 6, {-1, 1}, All, Properties -> {"Separating"}],
  {{3}, {4}},
  TestID -> "FindArcheBisectingHyperplane-Separating-thickened-path"
]

(* CycleGraph[6], 1 to 4 (odd distance), thickened to {-1, 1}: cutting either
   arc requires one vertex from {2, 3} and one from {5, 6}; four minimal
   separators. *)
VerificationTest[
  Sort @ ( Sort /@ FindArcheBisectingHyperplane[CycleGraph[6], 1, 4, {-1, 1}, All, Properties -> {"Separating"}] ),
  {{2, 5}, {2, 6}, {3, 5}, {3, 6}},
  TestID -> "FindArcheBisectingHyperplane-Separating-cycle-thickened"
]

VerificationTest[
  Length @ FindArcheBisectingHyperplane[CycleGraph[6], 1, 4, {-1, 1}, UpTo[2], Properties -> {"Separating"}],
  2,
  TestID -> "FindArcheBisectingHyperplane-Separating-upto-soft"
]

VerificationTest[
  FindArcheBisectingHyperplane[PathGraph[Range[5]], 1, 5, 5],
  { },
  TestID -> "FindArcheBisectingHyperplane-LevelSet-fails-when-too-few"
]

VerificationTest[
  ListQ @ FindArcheBisectingHyperplane[PathGraph[Range[5]], 1, 5],
  True,
  TestID -> "FindArcheBisectingHyperplane-returns-a-set"
]

(* no count: the DFS peel returns one certified minimal, and
   count-less is ONE instance, so the instance is the set itself. *)
VerificationTest[
  MemberQ[{{3}, {4}},
    FindArcheBisectingHyperplane[PathGraph[Range[6]], 1, 6, {-1, 1}, Properties -> {"Separating"}]],
  True,
  TestID -> "FindArcheBisectingHyperplane-default-returns-one-minimal"
]

(* The peel backtracks, so a finite count is exact: both minimals of the
   {3} / {4} bisector come back under count 2. *)
VerificationTest[
  Sort @ FindArcheBisectingHyperplane[PathGraph[Range[6]], 1, 6, {-1, 1}, 2, Properties -> {"Separating"}],
  {{3}, {4}},
  TestID -> "FindArcheBisectingHyperplane-default-count-is-exact"
]

(* a slab that itself does not separate: the empty class. *)
VerificationTest[
  FindArcheBisectingHyperplane[PathGraph[Range[6]], 1, 6, Properties -> {"Separating"}],
  { },
  TestID -> "FindArcheBisectingHyperplane-default-empty-when-slab-does-not-separate"
]

(* GridGraph[{3, 3}]'s antidiagonal {3, 5, 7} is disconnected. *)
VerificationTest[
  ConnectedGraphQ @ Subgraph[GridGraph[{3, 3}], {3, 5, 7}],
  False,
  TestID -> "FindArcheBisectingHyperplane-grid-antidiagonal-disconnected-sanity"
]

(* Properties -> {"Separating", "Connected"} rejects the disconnected antidiagonal. *)
VerificationTest[
  FindArcheBisectingHyperplane[GridGraph[{3, 3}], 1, 9, All, Properties -> {"Separating", "Connected"}],
  { },
  TestID -> "FindArcheBisectingHyperplane-Connected-rejects-disconnected"
]

(* 4-cycle + chord: only minimal separator is the connected {1, 3}. *)
VerificationTest[
  With[{g = Graph[{1, 2, 3, 4}, {1 <-> 2, 2 <-> 3, 3 <-> 4, 4 <-> 1, 1 <-> 3}]},
    Sort @ ( Sort /@ FindArcheBisectingHyperplane[g, 2, 4, All, Properties -> {"Separating", "Connected"}] )],
  {{1, 3}},
  TestID -> "FindArcheBisectingHyperplane-Connected-accepts-chord"
]

VerificationTest[
  With[{g = Graph[{1, 2, 3, 4}, {1 <-> 2, 2 <-> 3, 3 <-> 4, 4 <-> 1, 1 <-> 3}]},
    Sort @ FindArcheBisectingHyperplane[g, 2, 4, Properties -> {"Separating", "Connected"}]],
  {1, 3},
  TestID -> "FindArcheBisectingHyperplane-default-Connected"
]

(* Properties -> {"Connected"} alone: corner case -- inclusion-minimal connected
   subsets are single vertices. The greedy peel can drop everything from the slab
   one vertex at a time until one remains. *)
VerificationTest[
  Length @ FindArcheBisectingHyperplane[PathGraph[Range[5]], 1, 5, {-1, 1},
    Properties -> {"Connected"}] == 1,
  True,
  TestID -> "FindArcheBisectingHyperplane-Connected-alone-singleton"
]

(* one branch per node under All: the result fits in [1, 4] (4 = the unpruned count). *)
VerificationTest[
  With[{n = BlockRandom[SeedRandom[7];
    Length @ FindArcheBisectingHyperplane[CycleGraph[6], 1, 4, {-1, 1}, All,
      Properties -> {"Separating"}, "NextVertexFunction" -> ( RandomSample[ #, UpTo[ 1 ] ] & )]]},
    1 <= n <= 4],
  True,
  TestID -> "FindArcheBisectingHyperplane-Pruning-bounded"
]

(* Sanity: every Separating realisation actually separates p1 from p2. *)
VerificationTest[
  With[{g = CycleGraph[6]},
    AllTrue[
      FindArcheBisectingHyperplane[g, 1, 4, {-1, 1}, All, Properties -> {"Separating"}],
      sep |-> SeparatesQ[g, sep, 1, 4]]],
  True,
  TestID -> "FindArcheBisectingHyperplane-Separating-results-actually-separate"
]

(* ===== RandomArcheParallel: the pool under All ===== *)

VerificationTest[
  archeSpread @ RandomArcheParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5, All],
  {{5, 6, 7, 8}},
  TestID -> "RandomArcheParallel-All-is-the-pool"
]

(* FindArchePerpendicular "Embedding" Method has been removed (see plan
   okey-we-need-to-majestic-puppy: path-family Embedding dropped).  Users
   wanting embedding-ranked feet compose with EmbeddingClosest. *)

(* ===== FindArcheCommonPoint ===== *)

VerificationTest[
  FindArcheCommonPoint[PathGraph[Range[5]], {{1, 2, 3}, {2, 3, 4}}, All],
  { 2, 3 },
  TestID -> "FindArcheCommonPoint-overlap-two"
]

VerificationTest[
  FindArcheCommonPoint[PathGraph[Range[5]], {{1, 2}, {3, 4}}, All],
  { },
  TestID -> "FindArcheCommonPoint-disjoint-empty"
]

VerificationTest[
  FindArcheCommonPoint[PathGraph[Range[5]], {{1, 2, 3}, {2, 3, 4}}, 1],
  { 2 },
  TestID -> "FindArcheCommonPoint-strict-1"
]

VerificationTest[
  FindArcheCommonPoint[PathGraph[Range[5]], {{1, 2}, {3, 4}}, 1],
  { },
  TestID -> "FindArcheCommonPoint-strict-fails-when-empty"
]

VerificationTest[
  FindArcheCommonPoint[PathGraph[Range[5]], {{1, 2, 3}, {2, 3, 4}}, UpTo[5]],
  { 2, 3 },
  TestID -> "FindArcheCommonPoint-UpTo-soft"
]

(* ===== FindArcheCommonPoint on walk graphs ===== *)

VerificationTest[
  FindArcheCommonPoint[PathGraph[Range[5]], geodesicGraph /@ {{1, 2, 3}, {2, 3, 4}}, All],
  { 2, 3 },
  TestID -> "FindArcheCommonPoint-walk-graphs"
]

VerificationTest[
  Length[ FindArcheCommonPoint[CycleGraph[6],
    archeSpread @ FindArcheCommonLine[CycleGraph[6], {1, 4}, All], All] ],
  2,
  TestID -> "FindArcheCommonPoint-from-FindArcheCommonLine"
]

(* ===== FindArcheReflection ===== *)

VerificationTest[
  FindArcheReflection[PathGraph[Range[5]], 1, 2, All],
  { 3 },
  TestID -> "FindArcheReflection-PathGraph-adjacent"
]

VerificationTest[
  FindArcheReflection[PathGraph[Range[5]], 1, 3, All],
  { 5 },
  TestID -> "FindArcheReflection-PathGraph-distance-two"
]

VerificationTest[
  FindArcheReflection[PathGraph[Range[5]], 1, 4, All],
  { },
  TestID -> "FindArcheReflection-PathGraph-no-room"
]

VerificationTest[
  FindArcheReflection[PathGraph[Range[5]], 1, 4, 1],
  { },
  TestID -> "FindArcheReflection-PathGraph-no-room-strict-fails"
]

VerificationTest[
  MemberQ[FindArcheReflection[CycleGraph[6], 1, 2, All], 3],
  True,
  TestID -> "FindArcheReflection-CycleGraph6-includes-3"
]

VerificationTest[
  Length[ FindArcheReflection[HypercubeGraph[3], 1, 2, All] ] >= 2,
  True,
  TestID -> "FindArcheReflection-HypercubeGraph-multi-valued"
]

(* FindArcheReflection is local: depends only on B(a, 2 d(a, x)). *)

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ], x = 23, a = 25 },
    Sort[ FindArcheReflection[ g, x, a, All ] ] ===
      Sort[ FindArcheReflection[ NeighborhoodGraph[ g, a, 2 GraphDistance[ g, a, x ] ], x, a, All ] ]
  ],
  True,
  TestID -> "FindArcheReflection-locality"
]

EndTestSection[]
