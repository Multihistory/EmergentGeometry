BeginTestSection["ProtoBallHull"]

(* ProtoBallHull[S, r] is the intersection of the closed balls of radius at most r containing S, the whole graph when no such ball exists;
   ProtoBallHull[S, {r}] takes the balls of radius exactly r, ProtoBallHull[S, {r, s}] those between r and s, and ProtoBallHull[S] every radius,
   the Mazur hull.  The brute-force intersections below enumerate the balls B_rho(c) themselves *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], s = { 1, 6, 22 } },
    Keys @ ProtoMeasurement[ g, ProtoBallHull[ s ], "VertexDensity" ] ===
      Sort @ Fold[ Intersection, VertexList @ g,
        Table[ With[ { r = Max[ GraphDistance[ g, c, # ] & /@ s ] },
            Select[ VertexList @ g, GraphDistance[ g, c, # ] <= r & ] ], { c, VertexList @ g } ] ] ],
  True,
  TestID -> "ProtoBallHull-equals-intersection-of-enclosing-balls"
]

VerificationTest[
  With[ { g = PetersenGraph[ ], s = { 1, 7 } },
    Table[
      Keys @ ProtoMeasurement[ g, ProtoBallHull[ s, r ], "VertexDensity" ] ===
        Sort @ Fold[ Intersection, VertexList @ g,
          Select[
            Catenate @ Table[ Select[ VertexList @ g, GraphDistance[ g, c, # ] <= rho & ], { c, VertexList @ g }, { rho, 0, r } ],
            SubsetQ[ #, s ] & ] ],
      { r, 0, 3 } ] ],
  { True, True, True, True },
  TestID -> "ProtoBallHull-radius-equals-intersection-of-small-balls"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ] },
    ProtoMeasurement[ g, ProtoBallHull[ { 1, 6, 22 } ], "VertexDensity" ] ===
      ProtoMeasurement[ g, ProtoBallHull[ { 1, 6, 22 }, Infinity ], "VertexDensity" ] ],
  True,
  TestID -> "ProtoBallHull-omitted-radius-is-infinity"
]

(* the radius grammar of ProtoBall: r the balls of radius at most r, {r} exactly r, {r, s} between r and s *)

VerificationTest[
  With[ { g = PetersenGraph[ ], s = { 1, 7 } },
    { hull = band |-> Sort @ Fold[ Intersection, VertexList @ g,
        Select[
          Catenate @ Table[ Select[ VertexList @ g, GraphDistance[ g, c, # ] <= rho & ], { c, VertexList @ g }, { rho, First @ band, Last @ band } ],
          SubsetQ[ #, s ] & ] ] },
    { Table[ Keys @ ProtoMeasurement[ g, ProtoBallHull[ s, { r } ], "VertexDensity" ] === hull @ { r, r }, { r, 0, 3 } ],
      Table[ Keys @ ProtoMeasurement[ g, ProtoBallHull[ s, { r, t } ], "VertexDensity" ] === hull @ { r, t }, { r, 0, 3 }, { t, r, 3 } ] } ],
  { { True, True, True, True }, { { True, True, True, True }, { True, True, True }, { True, True }, { True } } },
  TestID -> "ProtoBallHull-exact-and-band-equal-intersection-of-balls"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], s = { 1, 6, 22 } },
    And @@ Table[
      SameQ[ ProtoMeasurement[ g, ProtoBallHull[ s, r ], "VertexDensity" ], ProtoMeasurement[ g, ProtoBallHull[ s, { 0, r } ], "VertexDensity" ] ] &&
        SameQ[ ProtoMeasurement[ g, ProtoBallHull[ s, { r } ], "VertexDensity" ],
          ProtoMeasurement[ g, ProtoBallHull[ s, { r, r } ], "VertexDensity" ] ],
      { r, 0, 9 } ] ],
  True,
  TestID -> "ProtoBallHull-radius-forms-are-bands"
]

(* where the readings differ: on the 7x7 grid the two points 2 and 6 of the bottom row at distance 4 have the half-diamond, the ball of radius 2
   about their midpoint, as their hull at every radius bound from 2 on; the balls of radius exactly r give it up to r = 5, then grow, and at the
   diameter 12 every ball is the whole grid.  On the cycle C8 every ball of radius 4 is the whole cycle, while B_0, or the three balls B_1 about
   the point and its neighbours, cut the hull of a point to it *)

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { halfDiamond = Keys @ ProtoMeasurement[ g, ProtoBall[ 4, 2 ], "VertexDensity" ] },
    { Keys @ ProtoMeasurement[ g, ProtoBallHull[ { 2, 6 }, 5 ], "VertexDensity" ] === halfDiamond,
      Keys @ ProtoMeasurement[ g, ProtoBallHull[ { 2, 6 }, { 5 } ], "VertexDensity" ] === halfDiamond,
      Length @ ProtoMeasurement[ g, ProtoBallHull[ { 2, 6 }, # ], "VertexDensity" ] & /@ Range[ 0, 12 ],
      Length @ ProtoMeasurement[ g, ProtoBallHull[ { 2, 6 }, { # } ], "VertexDensity" ] & /@ Range[ 0, 12 ] } ],
  { True, True, { 49, 49, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9 }, { 49, 49, 9, 9, 9, 9, 14, 21, 28, 35, 41, 45, 49 } },
  TestID -> "ProtoBallHull-square-grid-exact-radius-grows"
]

VerificationTest[
  With[ { g = CycleGraph[ 8 ] },
    Keys @ ProtoMeasurement[ g, ProtoBallHull[ { 1 }, # ], "VertexDensity" ] & /@ { 4, { 4 }, { 0, 4 }, { 1, 4 }, { 4, 6 } } ],
  { { 1 }, Range[ 8 ], { 1 }, { 1 }, Range[ 8 ] },
  TestID -> "ProtoBallHull-cycle-exact-radius-is-everything"
]

(* a ball of radius past the diameter of its component is the component, not the graph *)

VerificationTest[
  Keys @ ProtoMeasurement[ Graph[ { 1 <-> 2, 2 <-> 3, 4 <-> 5 } ], ProtoBallHull[ { 1 }, # ], "VertexDensity" ] & /@ { { 1 }, { 5 }, { 2, 9 } },
  { { 1, 2 }, { 1, 2, 3 }, { 1, 2, 3 } },
  TestID -> "ProtoBallHull-exact-radius-stays-in-the-component"
]

(* a closure: the hull contains S and is its own hull; a set is ball-convex iff it is its own hull *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], s = { 1, 6, 22 } },
    { h = Keys @ ProtoMeasurement[ g, ProtoBallHull[ s ], "VertexDensity" ] },
    { SubsetQ[ h, s ], Keys @ ProtoMeasurement[ g, ProtoBallHull[ h ], "VertexDensity" ] === h } ],
  { True, True },
  TestID -> "ProtoBallHull-extensive-idempotent"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { ball = Keys @ ProtoMeasurement[ g, ProtoBall[ 13, 2 ], "VertexDensity" ] },
    { Keys @ ProtoMeasurement[ g, ProtoBallHull[ { 13 } ], "VertexDensity" ],
      Keys @ ProtoMeasurement[ g, ProtoBallHull[ ball ], "VertexDensity" ] === ball } ],
  { { 13 }, True },
  TestID -> "ProtoBallHull-point-and-ball-are-their-own-hull"
]

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph @ Range[ 5 ], ProtoBallHull[ { 1, 5 } ], "VertexDensity" ],
  { 1, 2, 3, 4, 5 },
  TestID -> "ProtoBallHull-path-endpoints-fill"
]

(* the radius filtration: fewer balls at a smaller radius, so the hull shrinks as r grows; below the least radius of a ball
   containing S there is no ball, and the hull is the whole graph *)

VerificationTest[
  With[ { g = PathGraph @ Range[ 10 ] },
    Keys @ ProtoMeasurement[ g, ProtoBallHull[ { 3, 7 }, # ], "VertexDensity" ] & /@ { 0, 1, 2, 5, Infinity } ],
  { Range[ 10 ], Range[ 10 ], Range[ 3, 7 ], Range[ 3, 7 ], Range[ 3, 7 ] },
  TestID -> "ProtoBallHull-path-radius-below-half-distance-is-everything"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], s = { 1, 6, 22 } },
    { hulls = Keys @ ProtoMeasurement[ g, ProtoBallHull[ s, # ], "VertexDensity" ] & /@ Range[ 0, 10 ] },
    And @@ ( SubsetQ @@@ Partition[ hulls, 2, 1 ] ) && Last @ hulls === Keys @ ProtoMeasurement[ g, ProtoBallHull[ s ], "VertexDensity" ] ],
  True,
  TestID -> "ProtoBallHull-decreasing-in-the-radius"
]

(* geometry: on the square grid the ball hull of two points of a row at distance 4 is the diamond, the ball of radius 2 at
   their midpoint; on a rhombic patch of the triangular lattice the corners of the equilateral triangle of side 3 at its
   corner give the whole patch at radius 1, the solid triangle with one more row beyond its inner side at radius 2, and the
   solid triangle from radius 3 on *)

VerificationTest[
  With[ { g = Graph[ Flatten[ Table[ Select[ { { i, j } <-> { i + 1, j }, { i, j } <-> { i, j + 1 } },
      AllTrue[ Flatten[ List @@ # ], # <= 6 & ] & ], { i, 0, 6 }, { j, 0, 6 } ], 2 ] ] },
    { Keys @ ProtoMeasurement[ g, ProtoBallHull[ { { 3, 1 }, { 3, 5 } } ], "VertexDensity" ] ===
        Keys @ ProtoMeasurement[ g, ProtoBall[ { 3, 3 }, 2 ], "VertexDensity" ],
      Length @ ProtoMeasurement[ g, ProtoBallHull[ { { 3, 1 }, { 3, 5 } }, 1 ], "VertexDensity" ] } ],
  { True, 49 },
  TestID -> "ProtoBallHull-square-grid-diamond"
]

VerificationTest[
  With[ { g = Graph[ Flatten[ Table[ Select[ { { i, j } <-> { i + 1, j }, { i, j } <-> { i, j + 1 }, { i + 1, j } <-> { i, j + 1 } },
      AllTrue[ Flatten[ List @@ # ], # <= 4 & ] & ], { i, 0, 4 }, { j, 0, 4 } ], 2 ] ], s = { { 0, 0 }, { 0, 3 }, { 3, 0 } } },
    { Keys @ ProtoMeasurement[ g, ProtoBallHull[ s, 1 ], "VertexDensity" ] === Sort @ VertexList @ g,
      Keys @ ProtoMeasurement[ g, ProtoBallHull[ s, 2 ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Max[ # ] <= 3 && Total[ # ] <= 4 & ],
      Keys @ ProtoMeasurement[ g, ProtoBallHull[ s, 3 ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Total[ # ] <= 3 & ],
      Keys @ ProtoMeasurement[ g, ProtoBallHull[ s ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Total[ # ] <= 3 & ] } ],
  { True, True, True, True },
  TestID -> "ProtoBallHull-triangular-lattice-radius-filtration"
]

(* S is read as ProtoTube reads its core: a vertex, a vertex list, a density, a subgraph, or a Euclidean head through its support *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ] },
    { SameQ[
        ProtoMeasurement[ g, ProtoBallHull[ { 1, 6, 22 } ], "VertexDensity" ],
        ProtoMeasurement[ g, ProtoBallHull[ <| 1 -> 2, 6 -> 1, 22 -> 1 |> ], "VertexDensity" ],
        ProtoMeasurement[ g, ProtoBallHull[ Subgraph[ g, { 1, 6, 22 } ] ], "VertexDensity" ] ],
      ProtoMeasurement[ g, ProtoBallHull[ ProtoSegment[ 1, 22 ] ], "VertexDensity" ] ===
        ProtoMeasurement[ g, ProtoBallHull[ Keys @ ProtoMeasurement[ g, ProtoSegment[ 1, 22 ], "VertexDensity" ] ], "VertexDensity" ],
      Keys @ ProtoMeasurement[ g, ProtoBallHull[ 7 ], "VertexDensity" ],
      ProtoMeasurement[ g, ProtoBallHull[ { } ], "VertexDensity" ] } ],
  { True, True, { 7 }, <| |> },
  TestID -> "ProtoBallHull-seed-forms"
]

(* the readings of a region head: one member, faithful, the induced edges, the two measures *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], hull = ProtoBallHull[ { 1, 6, 22 } ] },
    { support = Keys @ ProtoMeasurement[ g, hull, "VertexDensity" ] },
    { ProtoMeasurement[ g, hull, "Cardinality" ],
      ProtoMeasurement[ g, hull, "Faithful" ],
      Replace[ hull, { token_ProtoPoint :> RandomProtoPoint[ g, token ], token_ProtoSegment :> RandomProtoSegment[ g, token ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token ], token_ProtoCircle :> RandomProtoCircle[ g, token ], token_ProtoArc :> RandomProtoArc[ g, token ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token ], token_ProtoPlane :> RandomProtoPlane[ g, token ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token ], token_ProtoEllipse :> RandomProtoEllipse[ g, token ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ] === support,
      Replace[ hull, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ] === { support },
      Sort @ Keys @ ProtoMeasurement[ g, hull, "EdgeDensity" ] === Sort @ EdgeList @ Subgraph[ g, support ],
      ProtoMeasurement[ g, hull, "CountingMeasure" ] === Length @ support,
      Keys @ ProtoMeasurement[ g, hull, All ] } ],
  { 1, True, True, True, True, True,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } },
  TestID -> "ProtoBallHull-readings"
]

VerificationTest[
  GraphQ @ ProtoSubstrateHighlight[ GridGraph[ { 6, 4 } ], { ProtoBallHull[ { 1, 6, 22 }, 4 ], { 1, 6, 22 } } ],
  True,
  TestID -> "ProtoBallHull-highlight"
]

EndTestSection[]
