BeginTestSection["ArcheConvexHull"]

(* ArcheConvexHull[S, k] is the k-th round of the interval closure: round 0 is S, round i + 1 adds MetricInterval[g, u, v] for every
   pair u, v of round i; ArcheConvexHull[S] is the fixed point, the geodesic convex hull *)

VerificationTest[
  With[ { g = PetersenGraph[ ], s = { 1, 2, 8 } },
    Table[
      Keys @ ArcheMeasurement[ g, ArcheConvexHull[ s, k ], "VertexDensity" ] ===
        Sort @ Nest[ t |-> Union[ t, Catenate[ MetricInterval[ g, ##1 ] & @@@ Subsets[ t, { 2 } ] ] ], s, k ],
      { k, 0, 4 } ] ],
  { True, True, True, True, True },
  TestID -> "ArcheConvexHull-rounds-equal-iterated-intervals"
]

VerificationTest[
  Length @ ArcheMeasurement[ PetersenGraph[ ], ArcheConvexHull[ { 1, 2, 8 }, # ], "VertexDensity" ] & /@ { 0, 1, 2, 3, 4, Infinity },
  { 3, 6, 9, 10, 10, 10 },
  TestID -> "ArcheConvexHull-Petersen-three-strict-rounds"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ] },
    ArcheMeasurement[ g, ArcheConvexHull[ { 1, 22 } ], "VertexDensity" ] ===
      ArcheMeasurement[ g, ArcheConvexHull[ { 1, 22 }, Infinity ], "VertexDensity" ] ],
  True,
  TestID -> "ArcheConvexHull-omitted-round-is-infinity"
]

(* geometry: on a rhombic patch of the triangular lattice the first round of the corners of the equilateral triangle of side 3
   is its three sides, the second the solid triangle, which is the hull *)

VerificationTest[
  With[ { g = Graph[ Flatten[ Table[ Select[ { { i, j } <-> { i + 1, j }, { i, j } <-> { i, j + 1 }, { i + 1, j } <-> { i, j + 1 } },
      AllTrue[ Flatten[ List @@ # ], # <= 4 & ] & ], { i, 0, 4 }, { j, 0, 4 } ], 2 ] ], s = { { 0, 0 }, { 0, 3 }, { 3, 0 } } },
    { Keys @ ArcheMeasurement[ g, ArcheConvexHull[ s, 0 ], "VertexDensity" ] === Sort @ s,
      Keys @ ArcheMeasurement[ g, ArcheConvexHull[ s, 1 ], "VertexDensity" ] ===
        Sort @ Select[ VertexList @ g, Total[ # ] == 3 || Min[ # ] == 0 && Total[ # ] <= 3 & ],
      Keys @ ArcheMeasurement[ g, ArcheConvexHull[ s, 2 ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Total[ # ] <= 3 & ],
      Keys @ ArcheMeasurement[ g, ArcheConvexHull[ s ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Total[ # ] <= 3 & ] } ],
  { True, True, True, True },
  TestID -> "ArcheConvexHull-triangular-lattice-sides-then-triangle"
]

(* the hulls of the former FindSegmentHull fixtures *)

VerificationTest[
  Keys @ ArcheMeasurement[ #1, ArcheConvexHull[ #2 ], "VertexDensity" ] & @@@ {
    { PathGraph @ Range[ 5 ], { 1, 5 } },
    { PathGraph @ Range[ 5 ], { 2, 4 } },
    { PathGraph @ Range[ 5 ], { 3 } },
    { PathGraph @ Range[ 5 ], { } },
    { CycleGraph[ 4 ], { 1, 3 } },
    { GridGraph[ { 3, 3 } ], { 1, 9 } },
    { GridGraph[ { 3, 3 } ], { 1, 3 } },
    { CompleteGraph[ 5 ], { 1, 2 } } },
  { { 1, 2, 3, 4, 5 }, { 2, 3, 4 }, { 3 }, { }, { 1, 2, 3, 4 }, Range[ 9 ], { 1, 2, 3 }, { 1, 2 } },
  TestID -> "ArcheConvexHull-fixtures"
]

(* a set is geodesically convex iff it is its own hull: a path interval, a whole cycle, a grid row and any set of a complete graph
   are; two path endpoints, two antipodes of C4 and an arc of C6 with two geodesics between its ends are not *)

VerificationTest[
  ( Keys @ ArcheMeasurement[ #1, ArcheConvexHull[ #2 ], "VertexDensity" ] === #2 ) & @@@ {
    { PathGraph @ Range[ 5 ], { 2, 3, 4 } },
    { CycleGraph[ 4 ], { 1, 2, 3, 4 } },
    { GridGraph[ { 3, 3 } ], { 1, 2, 3 } },
    { CompleteGraph[ 5 ], { 1, 3, 5 } },
    { PathGraph @ Range[ 5 ], { 1, 5 } },
    { CycleGraph[ 4 ], { 1, 3 } },
    { CycleGraph[ 6 ], { 1, 2, 3, 4 } } },
  { True, True, True, True, False, False, False },
  TestID -> "ArcheConvexHull-convex-iff-own-hull"
]

VerificationTest[
  With[ { g = Graph[ { 1, 2, 3, 4 }, { 1 <-> 2, 3 <-> 4 } ] },
    Keys @ ArcheMeasurement[ g, ArcheConvexHull[ # ], "VertexDensity" ] & /@ { { 1, 3 }, { 1, 2, 3 } } ],
  { { 1, 3 }, { 1, 2, 3 } },
  TestID -> "ArcheConvexHull-no-interval-across-components"
]

(* S is read as ArcheTube reads its core *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ] },
    { SameQ[
        ArcheMeasurement[ g, ArcheConvexHull[ { 1, 23 } ], "VertexDensity" ],
        ArcheMeasurement[ g, ArcheConvexHull[ <| 1 -> 1, 23 -> 3 |> ], "VertexDensity" ],
        ArcheMeasurement[ g, ArcheConvexHull[ Subgraph[ g, { 1, 23 } ] ], "VertexDensity" ],
        ArcheMeasurement[ g, ArcheConvexHull[ ArcheSegment[ 1, 23 ] ], "VertexDensity" ] ],
      Keys @ ArcheMeasurement[ g, ArcheConvexHull[ 7 ], "VertexDensity" ] } ],
  { True, { 7 } },
  TestID -> "ArcheConvexHull-seed-forms"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], hull = ArcheConvexHull[ { 2, 9, 17 }, 1 ] },
    { support = Keys @ ArcheMeasurement[ g, hull, "VertexDensity" ] },
    { ArcheMeasurement[ g, hull, "Cardinality" ],
      ArcheMeasurement[ g, hull, "Faithful" ],
      Replace[ hull, { token_ArchePoint :> RandomArchePoint[ g, token ], token_ArcheSegment :> RandomArcheSegment[ g, token ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token ], token_ArcheCircle :> RandomArcheCircle[ g, token ], token_ArcheArc :> RandomArcheArc[ g, token ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token ], token_ArchePlane :> RandomArchePlane[ g, token ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token ], token_ArcheEllipse :> RandomArcheEllipse[ g, token ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ] === support,
      Sort @ Keys @ ArcheMeasurement[ g, hull, "EdgeDensity" ] === Sort @ EdgeList @ Subgraph[ g, support ],
      ArcheMeasurement[ g, hull, "CountingMeasure" ] === Length @ support,
      Keys @ ArcheMeasurement[ g, hull, All ],
      GraphQ @ ArcheSubstrateHighlight[ g, { hull, { 2, 9, 17 } } ] } ],
  { 1, True, True, True, True,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" }, True },
  TestID -> "ArcheConvexHull-readings"
]

EndTestSection[]
