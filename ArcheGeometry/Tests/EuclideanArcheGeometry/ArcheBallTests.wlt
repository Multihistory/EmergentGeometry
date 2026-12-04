BeginTestSection["ArcheBall"]

(* ===== ArcheBall: the representative of a ball is its sorted vertex list ===== *)

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[Range[5]], ArcheBall[3, 1], "VertexDensity" ],
  {2, 3, 4},
  TestID -> "ArcheBall-PathGraph-interior-r1"
]

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[Range[5]], ArcheBall[1, 2], "VertexDensity" ],
  {1, 2, 3},
  TestID -> "ArcheBall-PathGraph-endpoint-r2"
]

VerificationTest[
  Keys @ ArcheMeasurement[ CycleGraph[6], ArcheBall[1, 1], "VertexDensity" ],
  {1, 2, 6},
  TestID -> "ArcheBall-CycleGraph6-r1"
]

VerificationTest[
  Keys @ ArcheMeasurement[ CompleteGraph[4], ArcheBall[1, 1], "VertexDensity" ],
  {1, 2, 3, 4},
  TestID -> "ArcheBall-CompleteGraph4-r1"
]

VerificationTest[
  Keys @ ArcheMeasurement[ StarGraph[5], ArcheBall[1, 1], "VertexDensity" ],
  {1, 2, 3, 4, 5},
  TestID -> "ArcheBall-StarGraph5-hub"
]

VerificationTest[
  Keys @ ArcheMeasurement[ StarGraph[5], ArcheBall[2, 1], "VertexDensity" ],
  {1, 2},
  TestID -> "ArcheBall-StarGraph5-leaf"
]

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[Range[5]], ArcheBall[3, 0], "VertexDensity" ],
  {3},
  TestID -> "ArcheBall-r0-singleton"
]

(* an anchor of several vertices weights one carrier: the ball of a set is its closed r-neighbourhood, the union of the balls around its members *)
VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[Range[5]], ArcheBall[<| 1 -> 1, 5 -> 1 |>, 1], "VertexDensity" ],
  {1, 2, 4, 5},
  TestID -> "ArcheBall-multi-anchor"
]

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[Range[5]], ArcheBall[{1, 5}, 1], "VertexDensity" ],
  {1, 2, 4, 5},
  TestID -> "ArcheBall-multi-anchor-vertex-list"
]

(* the ball of a walk is the tube around it *)
VerificationTest[
  Keys @ ArcheMeasurement[ GridGraph[{3, 3}], ArcheBall[RandomArcheSegment[GridGraph[{3, 3}], 1, 3], 1], "VertexDensity" ],
  {1, 2, 3, 4, 5, 6},
  TestID -> "ArcheBall-walk-anchor-is-the-tube"
]

(* a ball is a legal HighlightGraph argument *)
VerificationTest[
  Head @ HighlightGraph[PathGraph[Range[5]], Keys @ ArcheMeasurement[ PathGraph[Range[5]], ArcheBall[3, 1], "VertexDensity" ]],
  Graph,
  TestID -> "ArcheBall-is-a-HighlightGraph-argument"
]

(* ===== ArcheBall: the measured region ===== *)

VerificationTest[
  ArcheMeasurement[GridGraph[{5, 5}], ArcheBall[13, 1], All],
  <| "Faithful" -> True, "Cardinality" -> 1, "VertexDensity" -> <| 8 -> 1, 12 -> 1, 13 -> 1, 14 -> 1, 18 -> 1 |>,
     "EdgeDensity" -> <| UndirectedEdge[8, 13] -> 1, UndirectedEdge[12, 13] -> 1, UndirectedEdge[13, 14] -> 1, UndirectedEdge[13, 18] -> 1 |>,
     "Subgraph" -> Subgraph[GridGraph[{5, 5}], {8, 12, 13, 14, 18}],
     "CountingMeasure" -> 5, "RiemannianMeasure" -> 1 |>,
  TestID -> "ArcheBall-All-seven-properties"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { ArcheMeasurement[g, ArcheBall[13, 1], "Length"], ArcheMeasurement[g, ArcheBall[13, 1], "Graph"] } ],
  { ArcheMeasurement[GridGraph[{5, 5}], ArcheBall[13, 1], "Length"], ArcheMeasurement[GridGraph[{5, 5}], ArcheBall[13, 1], "Graph"] },
  TestID -> "ArcheBall-no-Length-no-Graph-stays-unevaluated"
]



VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ArcheMeasurement[ g, ArcheBall[13, Infinity], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheBall[13, 3/2], "VertexDensity" ] } ],
  { Range[25], {8, 12, 13, 14, 18} },
  TestID -> "ArcheBall-radius-infinite-and-fractional"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    Keys @ ArcheMeasurement[ g, ArcheBall[13, {1, 2}], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheShell[13, {1, 2}], "VertexDensity" ] ],
  True,
  TestID -> "ArcheBall-band-is-the-shell"
]

(* |B_r| = 2r^2 + 2r + 1 on the square grid away from the rim *)
VerificationTest[
  With[ { g = GridGraph[{11, 11}] },
    ArcheMeasurement[g, ArcheBall[61, #], "CountingMeasure"] & /@ Range[0, 5] ],
  2 Range[0, 5]^2 + 2 Range[0, 5] + 1,
  TestID -> "ArcheBall-square-grid-counting-measure-2r2+2r+1"
]

(* the Riemannian measure drops the boundary shell, so on the square grid it is the counting measure one radius
   earlier, 2 (r - 1)^2 + 2 (r - 1) + 1, and 0 at the centre *)
VerificationTest[
  With[ { g = GridGraph[{11, 11}] },
    ArcheMeasurement[g, ArcheBall[61, #], "RiemannianMeasure"] & /@ Range[0, 5] ],
  { 0, 1, 5, 13, 25, 41 },
  TestID -> "ArcheBall-square-grid-Riemannian-measure-one-radius-earlier"
]

VerificationTest[
  Table[
    With[ { g = ArcheSubstrate[name, "Small"] },
      { c = First @ GraphCenter[g] },
      { profile = Accumulate @ Values @ KeySort @ Counts @ GraphDistance[g, c] },
      ArcheMeasurement[g, ArcheBall[c, #], "CountingMeasure"] & /@ Range[0, Length[profile] - 1] === profile ],
    { name, { "SquareTilingGraph", "TriangularTilingGraph" } } ],
  { True, True },
  TestID -> "ArcheBall-counting-measure-is-the-cumulative-distance-histogram"
]

VerificationTest[
  Head @ ArcheSubstrateHighlight[GridGraph[{5, 5}], { ArcheBall[13, 1] }],
  Graph,
  TestID -> "ArcheBall-draws"
]

(* ===== ArcheBallQ ===== *)

VerificationTest[
  ArcheBallQ[PathGraph[Range[5]], {2, 3, 4}],
  True,
  TestID -> "ArcheBallQ-PathGraph-r1-ball-true"
]

VerificationTest[
  ArcheBallQ[PathGraph[Range[5]], {1, 2}],
  True,
  TestID -> "ArcheBallQ-PathGraph-endpoint-r1-true"
]

VerificationTest[
  ArcheBallQ[PathGraph[Range[5]], {1, 5}],
  False,
  TestID -> "ArcheBallQ-PathGraph-endpoints-only-false"
]

VerificationTest[
  ArcheBallQ[CompleteGraph[4], {1, 2, 3, 4}],
  True,
  TestID -> "ArcheBallQ-CompleteGraph4-full-true"
]

VerificationTest[
  ArcheBallQ[CompleteGraph[4], {1, 2}],
  False,
  TestID -> "ArcheBallQ-CompleteGraph4-half-false"
]

VerificationTest[
  ArcheBallQ[StarGraph[5], {1, 2, 3, 4, 5}],
  True,
  TestID -> "ArcheBallQ-StarGraph5-full-true"
]

VerificationTest[
  ArcheBallQ[StarGraph[5], {1, 2}],
  True,
  TestID -> "ArcheBallQ-StarGraph5-leaf-with-hub-true"
]

VerificationTest[
  ArcheBallQ[PathGraph[Range[5]], {}],
  False,
  TestID -> "ArcheBallQ-empty-false"
]

(* a family of sets passes iff every member does *)
VerificationTest[
  { ArcheBallQ[PathGraph[Range[5]], {{2, 3, 4}, {1, 2}}], ArcheBallQ[PathGraph[Range[5]], {{2, 3, 4}, {1, 5}}] },
  { True, False },
  TestID -> "ArcheBallQ-family-is-the-conjunction"
]

(* ===== ArcheDistance between balls ===== *)

VerificationTest[
  ArcheDistance[PathGraph[Range[7]], Keys @ ArcheMeasurement[ PathGraph[Range[7]], ArcheBall[2, 1], "VertexDensity" ], Keys @ ArcheMeasurement[ PathGraph[Range[7]], ArcheBall[7, 1], "VertexDensity" ]],
  3,
  TestID -> "ArcheDistance-ball-ball"
]

(* the one member of a ball is its vertex set, in any order *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] }, { ArcheMemberQ[ g, ArcheBall[ 1, 1 ], { 4, 1, 2 } ], ArcheMemberQ[ g, ArcheBall[ 1, 1 ], { 1, 2 } ] } ],
  { True, False },
  TestID -> "ArcheMemberQ-ball-member-is-its-vertex-set"
]

EndTestSection[]
