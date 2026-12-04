BeginTestSection["ProtoBall"]

(* ===== ProtoBall: the representative of a ball is its sorted vertex list ===== *)

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[Range[5]], ProtoBall[3, 1], "VertexDensity" ],
  {2, 3, 4},
  TestID -> "ProtoBall-PathGraph-interior-r1"
]

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[Range[5]], ProtoBall[1, 2], "VertexDensity" ],
  {1, 2, 3},
  TestID -> "ProtoBall-PathGraph-endpoint-r2"
]

VerificationTest[
  Keys @ ProtoMeasurement[ CycleGraph[6], ProtoBall[1, 1], "VertexDensity" ],
  {1, 2, 6},
  TestID -> "ProtoBall-CycleGraph6-r1"
]

VerificationTest[
  Keys @ ProtoMeasurement[ CompleteGraph[4], ProtoBall[1, 1], "VertexDensity" ],
  {1, 2, 3, 4},
  TestID -> "ProtoBall-CompleteGraph4-r1"
]

VerificationTest[
  Keys @ ProtoMeasurement[ StarGraph[5], ProtoBall[1, 1], "VertexDensity" ],
  {1, 2, 3, 4, 5},
  TestID -> "ProtoBall-StarGraph5-hub"
]

VerificationTest[
  Keys @ ProtoMeasurement[ StarGraph[5], ProtoBall[2, 1], "VertexDensity" ],
  {1, 2},
  TestID -> "ProtoBall-StarGraph5-leaf"
]

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[Range[5]], ProtoBall[3, 0], "VertexDensity" ],
  {3},
  TestID -> "ProtoBall-r0-singleton"
]

(* an anchor of several vertices weights one carrier: the ball of a set is its closed r-neighbourhood, the union of the balls around its members *)
VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[Range[5]], ProtoBall[<| 1 -> 1, 5 -> 1 |>, 1], "VertexDensity" ],
  {1, 2, 4, 5},
  TestID -> "ProtoBall-multi-anchor"
]

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[Range[5]], ProtoBall[{1, 5}, 1], "VertexDensity" ],
  {1, 2, 4, 5},
  TestID -> "ProtoBall-multi-anchor-vertex-list"
]

(* the ball of a walk is the tube around it *)
VerificationTest[
  Keys @ ProtoMeasurement[ GridGraph[{3, 3}], ProtoBall[RandomProtoSegment[GridGraph[{3, 3}], 1, 3], 1], "VertexDensity" ],
  {1, 2, 3, 4, 5, 6},
  TestID -> "ProtoBall-walk-anchor-is-the-tube"
]

(* a ball is a legal HighlightGraph argument *)
VerificationTest[
  Head @ HighlightGraph[PathGraph[Range[5]], Keys @ ProtoMeasurement[ PathGraph[Range[5]], ProtoBall[3, 1], "VertexDensity" ]],
  Graph,
  TestID -> "ProtoBall-is-a-HighlightGraph-argument"
]

(* ===== ProtoBall: the measured region ===== *)

VerificationTest[
  ProtoMeasurement[GridGraph[{5, 5}], ProtoBall[13, 1], All],
  <| "Faithful" -> True, "Cardinality" -> 1, "VertexDensity" -> <| 8 -> 1, 12 -> 1, 13 -> 1, 14 -> 1, 18 -> 1 |>,
     "EdgeDensity" -> <| UndirectedEdge[8, 13] -> 1, UndirectedEdge[12, 13] -> 1, UndirectedEdge[13, 14] -> 1, UndirectedEdge[13, 18] -> 1 |>,
     "Subgraph" -> Subgraph[GridGraph[{5, 5}], {8, 12, 13, 14, 18}],
     "CountingMeasure" -> 5, "RiemannianMeasure" -> 1 |>,
  TestID -> "ProtoBall-All-seven-properties"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { ProtoMeasurement[g, ProtoBall[13, 1], "Length"], ProtoMeasurement[g, ProtoBall[13, 1], "Graph"] } ],
  { ProtoMeasurement[GridGraph[{5, 5}], ProtoBall[13, 1], "Length"], ProtoMeasurement[GridGraph[{5, 5}], ProtoBall[13, 1], "Graph"] },
  TestID -> "ProtoBall-no-Length-no-Graph-stays-unevaluated"
]



VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ProtoMeasurement[ g, ProtoBall[13, Infinity], "VertexDensity" ], Keys @ ProtoMeasurement[ g, ProtoBall[13, 3/2], "VertexDensity" ] } ],
  { Range[25], {8, 12, 13, 14, 18} },
  TestID -> "ProtoBall-radius-infinite-and-fractional"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    Keys @ ProtoMeasurement[ g, ProtoBall[13, {1, 2}], "VertexDensity" ] === Keys @ ProtoMeasurement[ g, ProtoShell[13, {1, 2}], "VertexDensity" ] ],
  True,
  TestID -> "ProtoBall-band-is-the-shell"
]

(* |B_r| = 2r^2 + 2r + 1 on the square grid away from the rim *)
VerificationTest[
  With[ { g = GridGraph[{11, 11}] },
    ProtoMeasurement[g, ProtoBall[61, #], "CountingMeasure"] & /@ Range[0, 5] ],
  2 Range[0, 5]^2 + 2 Range[0, 5] + 1,
  TestID -> "ProtoBall-square-grid-counting-measure-2r2+2r+1"
]

(* the Riemannian measure drops the boundary shell, so on the square grid it is the counting measure one radius
   earlier, 2 (r - 1)^2 + 2 (r - 1) + 1, and 0 at the centre *)
VerificationTest[
  With[ { g = GridGraph[{11, 11}] },
    ProtoMeasurement[g, ProtoBall[61, #], "RiemannianMeasure"] & /@ Range[0, 5] ],
  { 0, 1, 5, 13, 25, 41 },
  TestID -> "ProtoBall-square-grid-Riemannian-measure-one-radius-earlier"
]

VerificationTest[
  Table[
    With[ { g = ProtoSubstrate[name, "Small"] },
      { c = First @ GraphCenter[g] },
      { profile = Accumulate @ Values @ KeySort @ Counts @ GraphDistance[g, c] },
      ProtoMeasurement[g, ProtoBall[c, #], "CountingMeasure"] & /@ Range[0, Length[profile] - 1] === profile ],
    { name, { "SquareTilingGraph", "TriangularTilingGraph" } } ],
  { True, True },
  TestID -> "ProtoBall-counting-measure-is-the-cumulative-distance-histogram"
]

VerificationTest[
  Head @ ProtoSubstrateHighlight[GridGraph[{5, 5}], { ProtoBall[13, 1] }],
  Graph,
  TestID -> "ProtoBall-draws"
]

(* ===== ProtoBallQ ===== *)

VerificationTest[
  ProtoBallQ[PathGraph[Range[5]], {2, 3, 4}],
  True,
  TestID -> "ProtoBallQ-PathGraph-r1-ball-true"
]

VerificationTest[
  ProtoBallQ[PathGraph[Range[5]], {1, 2}],
  True,
  TestID -> "ProtoBallQ-PathGraph-endpoint-r1-true"
]

VerificationTest[
  ProtoBallQ[PathGraph[Range[5]], {1, 5}],
  False,
  TestID -> "ProtoBallQ-PathGraph-endpoints-only-false"
]

VerificationTest[
  ProtoBallQ[CompleteGraph[4], {1, 2, 3, 4}],
  True,
  TestID -> "ProtoBallQ-CompleteGraph4-full-true"
]

VerificationTest[
  ProtoBallQ[CompleteGraph[4], {1, 2}],
  False,
  TestID -> "ProtoBallQ-CompleteGraph4-half-false"
]

VerificationTest[
  ProtoBallQ[StarGraph[5], {1, 2, 3, 4, 5}],
  True,
  TestID -> "ProtoBallQ-StarGraph5-full-true"
]

VerificationTest[
  ProtoBallQ[StarGraph[5], {1, 2}],
  True,
  TestID -> "ProtoBallQ-StarGraph5-leaf-with-hub-true"
]

VerificationTest[
  ProtoBallQ[PathGraph[Range[5]], {}],
  False,
  TestID -> "ProtoBallQ-empty-false"
]

(* a family of sets passes iff every member does *)
VerificationTest[
  { ProtoBallQ[PathGraph[Range[5]], {{2, 3, 4}, {1, 2}}], ProtoBallQ[PathGraph[Range[5]], {{2, 3, 4}, {1, 5}}] },
  { True, False },
  TestID -> "ProtoBallQ-family-is-the-conjunction"
]

(* ===== ProtoDistance between balls ===== *)

VerificationTest[
  ProtoDistance[PathGraph[Range[7]], Keys @ ProtoMeasurement[ PathGraph[Range[7]], ProtoBall[2, 1], "VertexDensity" ], Keys @ ProtoMeasurement[ PathGraph[Range[7]], ProtoBall[7, 1], "VertexDensity" ]],
  3,
  TestID -> "ProtoDistance-ball-ball"
]

(* the one member of a ball is its vertex set, in any order *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] }, { ProtoMemberQ[ g, ProtoBall[ 1, 1 ], { 4, 1, 2 } ], ProtoMemberQ[ g, ProtoBall[ 1, 1 ], { 1, 2 } ] } ],
  { True, False },
  TestID -> "ProtoMemberQ-ball-member-is-its-vertex-set"
]

EndTestSection[]
