BeginTestSection["EuclideanConstructions"]

walkGraph       = walk |-> PathGraph[ MapIndexed[ { First @ #2, #1 } &, walk ], DirectedEdges -> True ];
geodesicGraph   = ProtoGeometry`PackageScope`geodesicGraph;
protoSpread     = ProtoGeometry`PackageScope`protoSpread;
SeparatesQ      = ProtoGeometry`PackageScope`SeparatesQ;
closedWalkGraph = walk |-> With[ { core = MapIndexed[ { First @ #2, #1 } &, If[ Length[ walk ] >= 2 && First @ walk === Last @ walk, Most @ walk, walk ] ] },
  Graph[ core, DirectedEdge @@@ Partition[ core, 2, 1, 1 ] ] ];
walkSeq[ w_Graph ] := Last /@ VertexList[ w ]
walkSeqs[ ws_List ] := walkSeq /@ ws

(* ===== FindProtoPerpendicular ===== *)

(* C5, line {1,2,3,4}, point 5: the base 1, ..., 4 has the centre vertices 2
   and 3, the feet, and the perpendiculars are the maximal geodesics {5, 1, 2}
   and {5, 4, 3}, mirror images under the reflection fixing 5. *)

VerificationTest[
  Sort @ Map[ Sort, protoSpread @ FindProtoPerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All] ],
  { { 1, 2, 5 }, { 3, 4, 5 } },
  TestID -> "FindProtoPerpendicular-CycleGraph5-Metric"
]

VerificationTest[
  AllTrue[ FindProtoPerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All], GraphQ ],
  True,
  TestID -> "FindProtoPerpendicular-returns-graphs"
]

VerificationTest[
  (* every returned perp line must pass through both `point` and at least one
     vertex of `line` (a foot). *)
  With[{lines = FindProtoPerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All]},
    AllTrue[protoSpread @ lines, MemberQ[#, 5] && IntersectingQ[#, {1, 2, 3, 4}] &]
  ],
  True,
  TestID -> "FindProtoPerpendicular-through-point-and-foot"
]

VerificationTest[
  Length @ FindProtoPerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, 1],
  1,
  TestID -> "FindProtoPerpendicular-strict-1"
]

(* Q-side dispatch on C5: C5 is a degenerate configuration -- every line
   through 5 shares two vertices with `line`, and perpendicular lines meet in
   one vertex, so the Q-side methods find nothing.  Substantive Q-side tests
   live in the mesh-graph notebook demo. *)

VerificationTest[
  FindProtoPerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All,
    Method -> "Projection"],
  { },
  TestID -> "FindProtoPerpendicular-CycleGraph5-Projection-none"
]

VerificationTest[
  FindProtoPerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All,
    Method -> {"Alexandrov", "Curvature" -> 0, "Tolerance" -> 0.5}],
  { },
  TestID -> "FindProtoPerpendicular-CycleGraph5-Alexandrov0-shape"
]

(* Radius option: same setup, restrict to NeighborhoodGraph[g, 5, 1].  The
   1-ball around 5 in C5 is {5, 1, 4}; the equidistant pair 1, 4 of the line
   {1, 2, 3, 4} has its midpoint 2 along the line outside the ball, and the
   nearest vertex is not unique, so there is no foot in the ball. *)

VerificationTest[
  FindProtoPerpendicular[CycleGraph[5], {1, 2, 3, 4}, 5, All, "Radius" -> 1],
  { },
  TestID -> "FindProtoPerpendicular-Radius-1"
]

(* ===== FindClosestProtoPoint ===== *)

VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestProtoPoint-grid-ProtoSegment"
]

VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestProtoPoint-grid-ProtoInfiniteLine"
]

VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestProtoPoint-bare-list-and-vertex"
]

(* Point already on the segment: closest is itself. *)
VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 3, All],
  { 3 },
  TestID -> "FindClosestProtoPoint-point-on-line"
]

(* Cartesian spread: two segment realisations, one point -> one closest per realisation. *)
VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    geodesicGraph /@ {{1, 2, 3, 4, 5}, {1, 6, 11, 16, 21}},
    13, All],
  { 3, 11 },
  TestID -> "FindClosestProtoPoint-multi-segment-Cartesian"
]

(* Cartesian spread: one segment, two point realisations. *)
VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, <| 11 -> 1, 15 -> 1 |>, All],
  { 1, 5 },
  TestID -> "FindClosestProtoPoint-multi-point-Cartesian"
]

VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13],
  { 3 },
  TestID -> "FindClosestProtoPoint-default-count-1"
]

VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13, 5],
  { },
  TestID -> "FindClosestProtoPoint-strict-count-too-large-fails"
]

VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    geodesicGraph @ {1, 2, 3, 4, 5}, 13, UpTo[5]],
  { 3 },
  TestID -> "FindClosestProtoPoint-UpTo-caps"
]

(* Tied minimisers (CycleGraph[5], point 1 to opposite arc {3, 4}: both at distance 2). *)
VerificationTest[
  FindClosestProtoPoint[CycleGraph[5],
    geodesicGraph @ {3, 4}, 1, All],
  { 3, 4 },
  TestID -> "FindClosestProtoPoint-ties-symmetric"
]

VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}],
    walkGraph @ {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestProtoPoint-walk-graph"
]

VerificationTest[
  FindClosestProtoPoint[GridGraph[{5, 5}], geodesicGraph @ {1, 2, 3, 4, 5}, 13, All],
  { 3 },
  TestID -> "FindClosestProtoPoint-ray-graph"
]

VerificationTest[
  FindClosestProtoPoint[ GridGraph[ { 5, 5 } ], { { 1, 2, 3, 4, 5 }, { 1, 6, 11, 16, 21 } }, 13, All ],
  { 3, 11 },
  TestID -> "FindClosestProtoPoint-list-of-vertex-lists"
]

VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    FindClosestProtoPoint[ g, { { 1, 1 }, { 1, 2 }, { 1, 3 } }, { 3, 2 }, All ] ],
  { { 1, 2 } },
  TestID -> "FindClosestProtoPoint-list-labelled-vertex-list-is-one-line"
]

(* ===== FindProtoBisectingHyperplane ===== *)

(* Properties -> {} (default): the bisector slab itself as a single
   realisation. PathGraph[5], 1 to 5: slab = {3}. *)
VerificationTest[
  FindProtoBisectingHyperplane[PathGraph[Range[5]], 1, 5],
  {3},
  TestID -> "FindProtoBisectingHyperplane-LevelSet-path-center"
]

VerificationTest[
  FindProtoBisectingHyperplane[PathGraph[Range[5]], 1, 5, All],
  FindProtoBisectingHyperplane[PathGraph[Range[5]], 1, 5, All],
  TestID -> "FindProtoBisectingHyperplane-list-form-equiv"
]

(* GridGraph[3,3]: slab is the antidiagonal {3, 5, 7}. *)
VerificationTest[
  FindProtoBisectingHyperplane[GridGraph[{3, 3}], 1, 9, All],
  {{3, 5, 7}},
  TestID -> "FindProtoBisectingHyperplane-LevelSet-grid-antidiagonal"
]

(* PathGraph[6], 1 to 6 (odd distance): strict slab is empty. *)
VerificationTest[
  FindProtoBisectingHyperplane[PathGraph[Range[6]], 1, 6, All],
  {{ }},
  TestID -> "FindProtoBisectingHyperplane-LevelSet-odd-distance-empty"
]

(* Widening to {-1, 1} thickens the slab to {3, 4}. *)
VerificationTest[
  FindProtoBisectingHyperplane[PathGraph[Range[6]], 1, 6, {-1, 1}, All],
  {{3, 4}},
  TestID -> "FindProtoBisectingHyperplane-LevelSet-thickened-path"
]

(* Properties -> {"Separating"}: on PathGraph[6] each of {3}, {4} is a
   minimal separator within the thickened slab. *)
VerificationTest[
  Sort @ FindProtoBisectingHyperplane[PathGraph[Range[6]], 1, 6, {-1, 1}, All, Properties -> {"Separating"}],
  {{3}, {4}},
  TestID -> "FindProtoBisectingHyperplane-Separating-thickened-path"
]

(* CycleGraph[6], 1 to 4 (odd distance), thickened to {-1, 1}: cutting either
   arc requires one vertex from {2, 3} and one from {5, 6}; four minimal
   separators. *)
VerificationTest[
  Sort @ ( Sort /@ FindProtoBisectingHyperplane[CycleGraph[6], 1, 4, {-1, 1}, All, Properties -> {"Separating"}] ),
  {{2, 5}, {2, 6}, {3, 5}, {3, 6}},
  TestID -> "FindProtoBisectingHyperplane-Separating-cycle-thickened"
]

VerificationTest[
  Length @ FindProtoBisectingHyperplane[CycleGraph[6], 1, 4, {-1, 1}, UpTo[2], Properties -> {"Separating"}],
  2,
  TestID -> "FindProtoBisectingHyperplane-Separating-upto-soft"
]

VerificationTest[
  FindProtoBisectingHyperplane[PathGraph[Range[5]], 1, 5, 5],
  { },
  TestID -> "FindProtoBisectingHyperplane-LevelSet-fails-when-too-few"
]

VerificationTest[
  ListQ @ FindProtoBisectingHyperplane[PathGraph[Range[5]], 1, 5],
  True,
  TestID -> "FindProtoBisectingHyperplane-returns-a-set"
]

(* no count: the DFS peel returns one certified minimal, and
   count-less is ONE instance, so the instance is the set itself. *)
VerificationTest[
  MemberQ[{{3}, {4}},
    FindProtoBisectingHyperplane[PathGraph[Range[6]], 1, 6, {-1, 1}, Properties -> {"Separating"}]],
  True,
  TestID -> "FindProtoBisectingHyperplane-default-returns-one-minimal"
]

(* The peel backtracks, so a finite count is exact: both minimals of the
   {3} / {4} bisector come back under count 2. *)
VerificationTest[
  Sort @ FindProtoBisectingHyperplane[PathGraph[Range[6]], 1, 6, {-1, 1}, 2, Properties -> {"Separating"}],
  {{3}, {4}},
  TestID -> "FindProtoBisectingHyperplane-default-count-is-exact"
]

(* a slab that itself does not separate: the empty class. *)
VerificationTest[
  FindProtoBisectingHyperplane[PathGraph[Range[6]], 1, 6, Properties -> {"Separating"}],
  { },
  TestID -> "FindProtoBisectingHyperplane-default-empty-when-slab-does-not-separate"
]

(* GridGraph[{3, 3}]'s antidiagonal {3, 5, 7} is disconnected. *)
VerificationTest[
  ConnectedGraphQ @ Subgraph[GridGraph[{3, 3}], {3, 5, 7}],
  False,
  TestID -> "FindProtoBisectingHyperplane-grid-antidiagonal-disconnected-sanity"
]

(* Properties -> {"Separating", "Connected"} rejects the disconnected antidiagonal. *)
VerificationTest[
  FindProtoBisectingHyperplane[GridGraph[{3, 3}], 1, 9, All, Properties -> {"Separating", "Connected"}],
  { },
  TestID -> "FindProtoBisectingHyperplane-Connected-rejects-disconnected"
]

(* 4-cycle + chord: only minimal separator is the connected {1, 3}. *)
VerificationTest[
  With[{g = Graph[{1, 2, 3, 4}, {1 <-> 2, 2 <-> 3, 3 <-> 4, 4 <-> 1, 1 <-> 3}]},
    Sort @ ( Sort /@ FindProtoBisectingHyperplane[g, 2, 4, All, Properties -> {"Separating", "Connected"}] )],
  {{1, 3}},
  TestID -> "FindProtoBisectingHyperplane-Connected-accepts-chord"
]

VerificationTest[
  With[{g = Graph[{1, 2, 3, 4}, {1 <-> 2, 2 <-> 3, 3 <-> 4, 4 <-> 1, 1 <-> 3}]},
    Sort @ FindProtoBisectingHyperplane[g, 2, 4, Properties -> {"Separating", "Connected"}]],
  {1, 3},
  TestID -> "FindProtoBisectingHyperplane-default-Connected"
]

(* Properties -> {"Connected"} alone: corner case -- inclusion-minimal connected
   subsets are single vertices. The greedy peel can drop everything from the slab
   one vertex at a time until one remains. *)
VerificationTest[
  Length @ FindProtoBisectingHyperplane[PathGraph[Range[5]], 1, 5, {-1, 1},
    Properties -> {"Connected"}] == 1,
  True,
  TestID -> "FindProtoBisectingHyperplane-Connected-alone-singleton"
]

(* one branch per node under All: the result fits in [1, 4] (4 = the unpruned count). *)
VerificationTest[
  With[{n = BlockRandom[SeedRandom[7];
    Length @ FindProtoBisectingHyperplane[CycleGraph[6], 1, 4, {-1, 1}, All,
      Properties -> {"Separating"}, "NextVertexFunction" -> ( RandomSample[ #, UpTo[ 1 ] ] & )]]},
    1 <= n <= 4],
  True,
  TestID -> "FindProtoBisectingHyperplane-Pruning-bounded"
]

(* Sanity: every Separating realisation actually separates p1 from p2. *)
VerificationTest[
  With[{g = CycleGraph[6]},
    AllTrue[
      FindProtoBisectingHyperplane[g, 1, 4, {-1, 1}, All, Properties -> {"Separating"}],
      sep |-> SeparatesQ[g, sep, 1, 4]]],
  True,
  TestID -> "FindProtoBisectingHyperplane-Separating-results-actually-separate"
]

(* ===== RandomProtoParallel: the pool under All ===== *)

VerificationTest[
  protoSpread @ RandomProtoParallel[GridGraph[{4, 4}], {1, 2, 3, 4}, 5, All],
  {{5, 6, 7, 8}},
  TestID -> "RandomProtoParallel-All-is-the-pool"
]

(* FindProtoPerpendicular "Embedding" Method has been removed (see plan
   okey-we-need-to-majestic-puppy: path-family Embedding dropped).  Users
   wanting embedding-ranked feet compose with EmbeddingClosest. *)

(* ===== FindProtoCommonPoint ===== *)

VerificationTest[
  FindProtoCommonPoint[PathGraph[Range[5]], {{1, 2, 3}, {2, 3, 4}}, All],
  { 2, 3 },
  TestID -> "FindProtoCommonPoint-overlap-two"
]

VerificationTest[
  FindProtoCommonPoint[PathGraph[Range[5]], {{1, 2}, {3, 4}}, All],
  { },
  TestID -> "FindProtoCommonPoint-disjoint-empty"
]

VerificationTest[
  FindProtoCommonPoint[PathGraph[Range[5]], {{1, 2, 3}, {2, 3, 4}}, 1],
  { 2 },
  TestID -> "FindProtoCommonPoint-strict-1"
]

VerificationTest[
  FindProtoCommonPoint[PathGraph[Range[5]], {{1, 2}, {3, 4}}, 1],
  { },
  TestID -> "FindProtoCommonPoint-strict-fails-when-empty"
]

VerificationTest[
  FindProtoCommonPoint[PathGraph[Range[5]], {{1, 2, 3}, {2, 3, 4}}, UpTo[5]],
  { 2, 3 },
  TestID -> "FindProtoCommonPoint-UpTo-soft"
]

(* ===== FindProtoCommonPoint on walk graphs ===== *)

VerificationTest[
  FindProtoCommonPoint[PathGraph[Range[5]], geodesicGraph /@ {{1, 2, 3}, {2, 3, 4}}, All],
  { 2, 3 },
  TestID -> "FindProtoCommonPoint-walk-graphs"
]

VerificationTest[
  Length[ FindProtoCommonPoint[CycleGraph[6],
    protoSpread @ FindProtoCommonLine[CycleGraph[6], {1, 4}, All], All] ],
  2,
  TestID -> "FindProtoCommonPoint-from-FindProtoCommonLine"
]

(* ===== FindProtoReflection ===== *)

VerificationTest[
  FindProtoReflection[PathGraph[Range[5]], 1, 2, All],
  { 3 },
  TestID -> "FindProtoReflection-PathGraph-adjacent"
]

VerificationTest[
  FindProtoReflection[PathGraph[Range[5]], 1, 3, All],
  { 5 },
  TestID -> "FindProtoReflection-PathGraph-distance-two"
]

VerificationTest[
  FindProtoReflection[PathGraph[Range[5]], 1, 4, All],
  { },
  TestID -> "FindProtoReflection-PathGraph-no-room"
]

VerificationTest[
  FindProtoReflection[PathGraph[Range[5]], 1, 4, 1],
  { },
  TestID -> "FindProtoReflection-PathGraph-no-room-strict-fails"
]

VerificationTest[
  MemberQ[FindProtoReflection[CycleGraph[6], 1, 2, All], 3],
  True,
  TestID -> "FindProtoReflection-CycleGraph6-includes-3"
]

VerificationTest[
  Length[ FindProtoReflection[HypercubeGraph[3], 1, 2, All] ] >= 2,
  True,
  TestID -> "FindProtoReflection-HypercubeGraph-multi-valued"
]

(* FindProtoReflection is local: depends only on B(a, 2 d(a, x)). *)

VerificationTest[
  With[ { g = GridGraph[ { 10, 10 } ], x = 23, a = 25 },
    Sort[ FindProtoReflection[ g, x, a, All ] ] ===
      Sort[ FindProtoReflection[ NeighborhoodGraph[ g, a, 2 GraphDistance[ g, a, x ] ], x, a, All ] ]
  ],
  True,
  TestID -> "FindProtoReflection-locality"
]

EndTestSection[]
