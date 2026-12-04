BeginTestSection["ProtoConvexHull"]

(* ProtoConvexHull[S, k] is the k-th round of the interval closure: round 0 is S, round i + 1 adds MetricInterval[g, u, v] for every
   pair u, v of round i; ProtoConvexHull[S] is the fixed point, the geodesic convex hull *)

VerificationTest[
  With[ { g = PetersenGraph[ ], s = { 1, 2, 8 } },
    Table[
      Keys @ ProtoMeasurement[ g, ProtoConvexHull[ s, k ], "VertexDensity" ] ===
        Sort @ Nest[ t |-> Union[ t, Catenate[ MetricInterval[ g, ##1 ] & @@@ Subsets[ t, { 2 } ] ] ], s, k ],
      { k, 0, 4 } ] ],
  { True, True, True, True, True },
  TestID -> "ProtoConvexHull-rounds-equal-iterated-intervals"
]

VerificationTest[
  Length @ ProtoMeasurement[ PetersenGraph[ ], ProtoConvexHull[ { 1, 2, 8 }, # ], "VertexDensity" ] & /@ { 0, 1, 2, 3, 4, Infinity },
  { 3, 6, 9, 10, 10, 10 },
  TestID -> "ProtoConvexHull-Petersen-three-strict-rounds"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ] },
    ProtoMeasurement[ g, ProtoConvexHull[ { 1, 22 } ], "VertexDensity" ] ===
      ProtoMeasurement[ g, ProtoConvexHull[ { 1, 22 }, Infinity ], "VertexDensity" ] ],
  True,
  TestID -> "ProtoConvexHull-omitted-round-is-infinity"
]

(* geometry: on a rhombic patch of the triangular lattice the first round of the corners of the equilateral triangle of side 3
   is its three sides, the second the solid triangle, which is the hull *)

VerificationTest[
  With[ { g = Graph[ Flatten[ Table[ Select[ { { i, j } <-> { i + 1, j }, { i, j } <-> { i, j + 1 }, { i + 1, j } <-> { i, j + 1 } },
      AllTrue[ Flatten[ List @@ # ], # <= 4 & ] & ], { i, 0, 4 }, { j, 0, 4 } ], 2 ] ], s = { { 0, 0 }, { 0, 3 }, { 3, 0 } } },
    { Keys @ ProtoMeasurement[ g, ProtoConvexHull[ s, 0 ], "VertexDensity" ] === Sort @ s,
      Keys @ ProtoMeasurement[ g, ProtoConvexHull[ s, 1 ], "VertexDensity" ] ===
        Sort @ Select[ VertexList @ g, Total[ # ] == 3 || Min[ # ] == 0 && Total[ # ] <= 3 & ],
      Keys @ ProtoMeasurement[ g, ProtoConvexHull[ s, 2 ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Total[ # ] <= 3 & ],
      Keys @ ProtoMeasurement[ g, ProtoConvexHull[ s ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Total[ # ] <= 3 & ] } ],
  { True, True, True, True },
  TestID -> "ProtoConvexHull-triangular-lattice-sides-then-triangle"
]

(* the hulls of the former FindSegmentHull fixtures *)

VerificationTest[
  Keys @ ProtoMeasurement[ #1, ProtoConvexHull[ #2 ], "VertexDensity" ] & @@@ {
    { PathGraph @ Range[ 5 ], { 1, 5 } },
    { PathGraph @ Range[ 5 ], { 2, 4 } },
    { PathGraph @ Range[ 5 ], { 3 } },
    { PathGraph @ Range[ 5 ], { } },
    { CycleGraph[ 4 ], { 1, 3 } },
    { GridGraph[ { 3, 3 } ], { 1, 9 } },
    { GridGraph[ { 3, 3 } ], { 1, 3 } },
    { CompleteGraph[ 5 ], { 1, 2 } } },
  { { 1, 2, 3, 4, 5 }, { 2, 3, 4 }, { 3 }, { }, { 1, 2, 3, 4 }, Range[ 9 ], { 1, 2, 3 }, { 1, 2 } },
  TestID -> "ProtoConvexHull-fixtures"
]

(* a set is geodesically convex iff it is its own hull: a path interval, a whole cycle, a grid row and any set of a complete graph
   are; two path endpoints, two antipodes of C4 and an arc of C6 with two geodesics between its ends are not *)

VerificationTest[
  ( Keys @ ProtoMeasurement[ #1, ProtoConvexHull[ #2 ], "VertexDensity" ] === #2 ) & @@@ {
    { PathGraph @ Range[ 5 ], { 2, 3, 4 } },
    { CycleGraph[ 4 ], { 1, 2, 3, 4 } },
    { GridGraph[ { 3, 3 } ], { 1, 2, 3 } },
    { CompleteGraph[ 5 ], { 1, 3, 5 } },
    { PathGraph @ Range[ 5 ], { 1, 5 } },
    { CycleGraph[ 4 ], { 1, 3 } },
    { CycleGraph[ 6 ], { 1, 2, 3, 4 } } },
  { True, True, True, True, False, False, False },
  TestID -> "ProtoConvexHull-convex-iff-own-hull"
]

VerificationTest[
  With[ { g = Graph[ { 1, 2, 3, 4 }, { 1 <-> 2, 3 <-> 4 } ] },
    Keys @ ProtoMeasurement[ g, ProtoConvexHull[ # ], "VertexDensity" ] & /@ { { 1, 3 }, { 1, 2, 3 } } ],
  { { 1, 3 }, { 1, 2, 3 } },
  TestID -> "ProtoConvexHull-no-interval-across-components"
]

(* S is read as ProtoTube reads its core *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ] },
    { SameQ[
        ProtoMeasurement[ g, ProtoConvexHull[ { 1, 23 } ], "VertexDensity" ],
        ProtoMeasurement[ g, ProtoConvexHull[ <| 1 -> 1, 23 -> 3 |> ], "VertexDensity" ],
        ProtoMeasurement[ g, ProtoConvexHull[ Subgraph[ g, { 1, 23 } ] ], "VertexDensity" ],
        ProtoMeasurement[ g, ProtoConvexHull[ ProtoSegment[ 1, 23 ] ], "VertexDensity" ] ],
      Keys @ ProtoMeasurement[ g, ProtoConvexHull[ 7 ], "VertexDensity" ] } ],
  { True, { 7 } },
  TestID -> "ProtoConvexHull-seed-forms"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], hull = ProtoConvexHull[ { 2, 9, 17 }, 1 ] },
    { support = Keys @ ProtoMeasurement[ g, hull, "VertexDensity" ] },
    { ProtoMeasurement[ g, hull, "Cardinality" ],
      ProtoMeasurement[ g, hull, "Faithful" ],
      Replace[ hull, { token_ProtoPoint :> RandomProtoPoint[ g, token ], token_ProtoSegment :> RandomProtoSegment[ g, token ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token ], token_ProtoCircle :> RandomProtoCircle[ g, token ], token_ProtoArc :> RandomProtoArc[ g, token ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token ], token_ProtoPlane :> RandomProtoPlane[ g, token ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token ], token_ProtoEllipse :> RandomProtoEllipse[ g, token ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ] === support,
      Sort @ Keys @ ProtoMeasurement[ g, hull, "EdgeDensity" ] === Sort @ EdgeList @ Subgraph[ g, support ],
      ProtoMeasurement[ g, hull, "CountingMeasure" ] === Length @ support,
      Keys @ ProtoMeasurement[ g, hull, All ],
      GraphQ @ ProtoSubstrateHighlight[ g, { hull, { 2, 9, 17 } } ] } ],
  { 1, True, True, True, True,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" }, True },
  TestID -> "ProtoConvexHull-readings"
]

EndTestSection[]
