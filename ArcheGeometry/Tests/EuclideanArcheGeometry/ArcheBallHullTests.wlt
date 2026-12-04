BeginTestSection["ArcheBallHull"]

(* ArcheBallHull[S, r] is the intersection of the closed balls of radius at most r containing S, the whole graph when no such ball exists;
   ArcheBallHull[S, {r}] takes the balls of radius exactly r, ArcheBallHull[S, {r, s}] those between r and s, and ArcheBallHull[S] every radius,
   the Mazur hull.  The brute-force intersections below enumerate the balls B_rho(c) themselves *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], s = { 1, 6, 22 } },
    Keys @ ArcheMeasurement[ g, ArcheBallHull[ s ], "VertexDensity" ] ===
      Sort @ Fold[ Intersection, VertexList @ g,
        Table[ With[ { r = Max[ GraphDistance[ g, c, # ] & /@ s ] },
            Select[ VertexList @ g, GraphDistance[ g, c, # ] <= r & ] ], { c, VertexList @ g } ] ] ],
  True,
  TestID -> "ArcheBallHull-equals-intersection-of-enclosing-balls"
]

VerificationTest[
  With[ { g = PetersenGraph[ ], s = { 1, 7 } },
    Table[
      Keys @ ArcheMeasurement[ g, ArcheBallHull[ s, r ], "VertexDensity" ] ===
        Sort @ Fold[ Intersection, VertexList @ g,
          Select[
            Catenate @ Table[ Select[ VertexList @ g, GraphDistance[ g, c, # ] <= rho & ], { c, VertexList @ g }, { rho, 0, r } ],
            SubsetQ[ #, s ] & ] ],
      { r, 0, 3 } ] ],
  { True, True, True, True },
  TestID -> "ArcheBallHull-radius-equals-intersection-of-small-balls"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ] },
    ArcheMeasurement[ g, ArcheBallHull[ { 1, 6, 22 } ], "VertexDensity" ] ===
      ArcheMeasurement[ g, ArcheBallHull[ { 1, 6, 22 }, Infinity ], "VertexDensity" ] ],
  True,
  TestID -> "ArcheBallHull-omitted-radius-is-infinity"
]

(* the radius grammar of ArcheBall: r the balls of radius at most r, {r} exactly r, {r, s} between r and s *)

VerificationTest[
  With[ { g = PetersenGraph[ ], s = { 1, 7 } },
    { hull = band |-> Sort @ Fold[ Intersection, VertexList @ g,
        Select[
          Catenate @ Table[ Select[ VertexList @ g, GraphDistance[ g, c, # ] <= rho & ], { c, VertexList @ g }, { rho, First @ band, Last @ band } ],
          SubsetQ[ #, s ] & ] ] },
    { Table[ Keys @ ArcheMeasurement[ g, ArcheBallHull[ s, { r } ], "VertexDensity" ] === hull @ { r, r }, { r, 0, 3 } ],
      Table[ Keys @ ArcheMeasurement[ g, ArcheBallHull[ s, { r, t } ], "VertexDensity" ] === hull @ { r, t }, { r, 0, 3 }, { t, r, 3 } ] } ],
  { { True, True, True, True }, { { True, True, True, True }, { True, True, True }, { True, True }, { True } } },
  TestID -> "ArcheBallHull-exact-and-band-equal-intersection-of-balls"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], s = { 1, 6, 22 } },
    And @@ Table[
      SameQ[ ArcheMeasurement[ g, ArcheBallHull[ s, r ], "VertexDensity" ], ArcheMeasurement[ g, ArcheBallHull[ s, { 0, r } ], "VertexDensity" ] ] &&
        SameQ[ ArcheMeasurement[ g, ArcheBallHull[ s, { r } ], "VertexDensity" ],
          ArcheMeasurement[ g, ArcheBallHull[ s, { r, r } ], "VertexDensity" ] ],
      { r, 0, 9 } ] ],
  True,
  TestID -> "ArcheBallHull-radius-forms-are-bands"
]

(* where the readings differ: on the 7x7 grid the two points 2 and 6 of the bottom row at distance 4 have the half-diamond, the ball of radius 2
   about their midpoint, as their hull at every radius bound from 2 on; the balls of radius exactly r give it up to r = 5, then grow, and at the
   diameter 12 every ball is the whole grid.  On the cycle C8 every ball of radius 4 is the whole cycle, while B_0, or the three balls B_1 about
   the point and its neighbours, cut the hull of a point to it *)

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { halfDiamond = Keys @ ArcheMeasurement[ g, ArcheBall[ 4, 2 ], "VertexDensity" ] },
    { Keys @ ArcheMeasurement[ g, ArcheBallHull[ { 2, 6 }, 5 ], "VertexDensity" ] === halfDiamond,
      Keys @ ArcheMeasurement[ g, ArcheBallHull[ { 2, 6 }, { 5 } ], "VertexDensity" ] === halfDiamond,
      Length @ ArcheMeasurement[ g, ArcheBallHull[ { 2, 6 }, # ], "VertexDensity" ] & /@ Range[ 0, 12 ],
      Length @ ArcheMeasurement[ g, ArcheBallHull[ { 2, 6 }, { # } ], "VertexDensity" ] & /@ Range[ 0, 12 ] } ],
  { True, True, { 49, 49, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9 }, { 49, 49, 9, 9, 9, 9, 14, 21, 28, 35, 41, 45, 49 } },
  TestID -> "ArcheBallHull-square-grid-exact-radius-grows"
]

VerificationTest[
  With[ { g = CycleGraph[ 8 ] },
    Keys @ ArcheMeasurement[ g, ArcheBallHull[ { 1 }, # ], "VertexDensity" ] & /@ { 4, { 4 }, { 0, 4 }, { 1, 4 }, { 4, 6 } } ],
  { { 1 }, Range[ 8 ], { 1 }, { 1 }, Range[ 8 ] },
  TestID -> "ArcheBallHull-cycle-exact-radius-is-everything"
]

(* a ball of radius past the diameter of its component is the component, not the graph *)

VerificationTest[
  Keys @ ArcheMeasurement[ Graph[ { 1 <-> 2, 2 <-> 3, 4 <-> 5 } ], ArcheBallHull[ { 1 }, # ], "VertexDensity" ] & /@ { { 1 }, { 5 }, { 2, 9 } },
  { { 1, 2 }, { 1, 2, 3 }, { 1, 2, 3 } },
  TestID -> "ArcheBallHull-exact-radius-stays-in-the-component"
]

(* a closure: the hull contains S and is its own hull; a set is ball-convex iff it is its own hull *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], s = { 1, 6, 22 } },
    { h = Keys @ ArcheMeasurement[ g, ArcheBallHull[ s ], "VertexDensity" ] },
    { SubsetQ[ h, s ], Keys @ ArcheMeasurement[ g, ArcheBallHull[ h ], "VertexDensity" ] === h } ],
  { True, True },
  TestID -> "ArcheBallHull-extensive-idempotent"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { ball = Keys @ ArcheMeasurement[ g, ArcheBall[ 13, 2 ], "VertexDensity" ] },
    { Keys @ ArcheMeasurement[ g, ArcheBallHull[ { 13 } ], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheBallHull[ ball ], "VertexDensity" ] === ball } ],
  { { 13 }, True },
  TestID -> "ArcheBallHull-point-and-ball-are-their-own-hull"
]

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph @ Range[ 5 ], ArcheBallHull[ { 1, 5 } ], "VertexDensity" ],
  { 1, 2, 3, 4, 5 },
  TestID -> "ArcheBallHull-path-endpoints-fill"
]

(* the radius filtration: fewer balls at a smaller radius, so the hull shrinks as r grows; below the least radius of a ball
   containing S there is no ball, and the hull is the whole graph *)

VerificationTest[
  With[ { g = PathGraph @ Range[ 10 ] },
    Keys @ ArcheMeasurement[ g, ArcheBallHull[ { 3, 7 }, # ], "VertexDensity" ] & /@ { 0, 1, 2, 5, Infinity } ],
  { Range[ 10 ], Range[ 10 ], Range[ 3, 7 ], Range[ 3, 7 ], Range[ 3, 7 ] },
  TestID -> "ArcheBallHull-path-radius-below-half-distance-is-everything"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], s = { 1, 6, 22 } },
    { hulls = Keys @ ArcheMeasurement[ g, ArcheBallHull[ s, # ], "VertexDensity" ] & /@ Range[ 0, 10 ] },
    And @@ ( SubsetQ @@@ Partition[ hulls, 2, 1 ] ) && Last @ hulls === Keys @ ArcheMeasurement[ g, ArcheBallHull[ s ], "VertexDensity" ] ],
  True,
  TestID -> "ArcheBallHull-decreasing-in-the-radius"
]

(* geometry: on the square grid the ball hull of two points of a row at distance 4 is the diamond, the ball of radius 2 at
   their midpoint; on a rhombic patch of the triangular lattice the corners of the equilateral triangle of side 3 at its
   corner give the whole patch at radius 1, the solid triangle with one more row beyond its inner side at radius 2, and the
   solid triangle from radius 3 on *)

VerificationTest[
  With[ { g = Graph[ Flatten[ Table[ Select[ { { i, j } <-> { i + 1, j }, { i, j } <-> { i, j + 1 } },
      AllTrue[ Flatten[ List @@ # ], # <= 6 & ] & ], { i, 0, 6 }, { j, 0, 6 } ], 2 ] ] },
    { Keys @ ArcheMeasurement[ g, ArcheBallHull[ { { 3, 1 }, { 3, 5 } } ], "VertexDensity" ] ===
        Keys @ ArcheMeasurement[ g, ArcheBall[ { 3, 3 }, 2 ], "VertexDensity" ],
      Length @ ArcheMeasurement[ g, ArcheBallHull[ { { 3, 1 }, { 3, 5 } }, 1 ], "VertexDensity" ] } ],
  { True, 49 },
  TestID -> "ArcheBallHull-square-grid-diamond"
]

VerificationTest[
  With[ { g = Graph[ Flatten[ Table[ Select[ { { i, j } <-> { i + 1, j }, { i, j } <-> { i, j + 1 }, { i + 1, j } <-> { i, j + 1 } },
      AllTrue[ Flatten[ List @@ # ], # <= 4 & ] & ], { i, 0, 4 }, { j, 0, 4 } ], 2 ] ], s = { { 0, 0 }, { 0, 3 }, { 3, 0 } } },
    { Keys @ ArcheMeasurement[ g, ArcheBallHull[ s, 1 ], "VertexDensity" ] === Sort @ VertexList @ g,
      Keys @ ArcheMeasurement[ g, ArcheBallHull[ s, 2 ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Max[ # ] <= 3 && Total[ # ] <= 4 & ],
      Keys @ ArcheMeasurement[ g, ArcheBallHull[ s, 3 ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Total[ # ] <= 3 & ],
      Keys @ ArcheMeasurement[ g, ArcheBallHull[ s ], "VertexDensity" ] === Sort @ Select[ VertexList @ g, Total[ # ] <= 3 & ] } ],
  { True, True, True, True },
  TestID -> "ArcheBallHull-triangular-lattice-radius-filtration"
]

(* S is read as ArcheTube reads its core: a vertex, a vertex list, a density, a subgraph, or a Euclidean head through its support *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ] },
    { SameQ[
        ArcheMeasurement[ g, ArcheBallHull[ { 1, 6, 22 } ], "VertexDensity" ],
        ArcheMeasurement[ g, ArcheBallHull[ <| 1 -> 2, 6 -> 1, 22 -> 1 |> ], "VertexDensity" ],
        ArcheMeasurement[ g, ArcheBallHull[ Subgraph[ g, { 1, 6, 22 } ] ], "VertexDensity" ] ],
      ArcheMeasurement[ g, ArcheBallHull[ ArcheSegment[ 1, 22 ] ], "VertexDensity" ] ===
        ArcheMeasurement[ g, ArcheBallHull[ Keys @ ArcheMeasurement[ g, ArcheSegment[ 1, 22 ], "VertexDensity" ] ], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheBallHull[ 7 ], "VertexDensity" ],
      ArcheMeasurement[ g, ArcheBallHull[ { } ], "VertexDensity" ] } ],
  { True, True, { 7 }, <| |> },
  TestID -> "ArcheBallHull-seed-forms"
]

(* the readings of a region head: one member, faithful, the induced edges, the two measures *)

VerificationTest[
  With[ { g = GridGraph[ { 6, 4 } ], hull = ArcheBallHull[ { 1, 6, 22 } ] },
    { support = Keys @ ArcheMeasurement[ g, hull, "VertexDensity" ] },
    { ArcheMeasurement[ g, hull, "Cardinality" ],
      ArcheMeasurement[ g, hull, "Faithful" ],
      Replace[ hull, { token_ArchePoint :> RandomArchePoint[ g, token ], token_ArcheSegment :> RandomArcheSegment[ g, token ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token ], token_ArcheCircle :> RandomArcheCircle[ g, token ], token_ArcheArc :> RandomArcheArc[ g, token ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token ], token_ArchePlane :> RandomArchePlane[ g, token ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token ], token_ArcheEllipse :> RandomArcheEllipse[ g, token ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ] === support,
      Replace[ hull, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ] === { support },
      Sort @ Keys @ ArcheMeasurement[ g, hull, "EdgeDensity" ] === Sort @ EdgeList @ Subgraph[ g, support ],
      ArcheMeasurement[ g, hull, "CountingMeasure" ] === Length @ support,
      Keys @ ArcheMeasurement[ g, hull, All ] } ],
  { 1, True, True, True, True, True,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } },
  TestID -> "ArcheBallHull-readings"
]

VerificationTest[
  GraphQ @ ArcheSubstrateHighlight[ GridGraph[ { 6, 4 } ], { ArcheBallHull[ { 1, 6, 22 }, 4 ], { 1, 6, 22 } } ],
  True,
  TestID -> "ArcheBallHull-highlight"
]

EndTestSection[]
