BeginTestSection["ArcheQuadric"]

(* PathGraph 1-2-3-4-5; foci {1, 3}: d(1,v)+d(3,v) = {2, 2, 2, 4, 6} *)

(* ===== Scalar c: the solid { v : sum d <= c } ===== *)

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheQuadric[ { 1, 3 }, # ], "VertexDensity" ] & /@ { 2, 3, 4, 6 },
  { { 1, 2, 3 }, { 1, 2, 3 }, { 1, 2, 3, 4 }, { 1, 2, 3, 4, 5 } },
  TestID -> "InfraQuadric-PathGraph-ellipse-solids"
]

(* ===== Band c = {lo, hi}; {c, c} is the elliptic shell ===== *)

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheQuadric[ { 1, 3 }, # ], "VertexDensity" ] & /@ { { 4, 6 }, { 2, 2 }, { 4, 4 }, { 6, 6 } },
  { { 4, 5 }, { 1, 2, 3 }, { 4 }, { 5 } },
  TestID -> "InfraQuadric-PathGraph-bands-and-elliptic-shells"
]

(* on the path the band {d(p, q), d(p, q)} is the interval I(p, q) *)
VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 9 ] ], ArcheQuadric[ { 3, 7 }, { 4, 4 } ], "VertexDensity" ],
  Range[ 3, 7 ],
  TestID -> "InfraQuadric-PathGraph-interval-band"
]

(* GridGraph[{4,4}], foci 2 and 15: the sum is 4 on the 2-column inner strip *)
VerificationTest[
  Keys @ ArcheMeasurement[ GridGraph[ { 4, 4 } ], ArcheQuadric[ { 2, 15 }, { 4, 4 } ], "VertexDensity" ],
  { 2, 3, 6, 7, 10, 11, 14, 15 },
  TestID -> "InfraQuadric-Grid4x4-elliptic-shell-inner-strip"
]

(* GridGraph[{4,4}], foci at opposite corners: the sum is 6 everywhere *)
VerificationTest[
  Length @ ArcheMeasurement[ GridGraph[ { 4, 4 } ], ArcheQuadric[ { 1, 16 }, 6 ], "VertexDensity" ],
  16,
  TestID -> "InfraQuadric-Grid4x4-corner-corner-solid"
]

(* ===== Weights ===== *)

VerificationTest[
  ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheQuadric[ { 1, 3 }, 2, { 1, 1 } ], "VertexDensity" ] ===
    ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheQuadric[ { 1, 3 }, 2 ], "VertexDensity" ],
  True,
  TestID -> "InfraQuadric-explicit-unit-weights"
]

(* d(1,v) - d(5,v) on PathGraph 1..5 = { -4, -2, 0, 2, 4 } *)
VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheQuadric[ { 1, 5 }, #, { 1, -1 } ], "VertexDensity" ] & /@ { 0, { -1, 1 }, { -2, 2 } },
  { { 1, 2, 3 }, { 3 }, { 2, 3, 4 } },
  TestID -> "InfraQuadric-PathGraph-signed-sum"
]

(* the 7 x 7 grid, foci (2, 4) and (6, 4): d(p, v) - d(q, v) = |x - 2| - |x - 6|, so the band {2, 2} is the hyperbola branch x = 5, a column,
   and the solid <= 2 the half-plane x <= 5 *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { Keys @ ArcheMeasurement[ g, ArcheQuadric[ { 11, 39 }, { 2, 2 }, { 1, -1 } ], "VertexDensity" ],
      Length @ ArcheMeasurement[ g, ArcheQuadric[ { 11, 39 }, 2, { 1, -1 } ], "VertexDensity" ] } ],
  { Range[ 29, 35 ], 35 },
  TestID -> "InfraQuadric-Grid7x7-hyperbola-branch"
]

(* a weight list of the wrong length is a non-match *)
VerificationTest[
  MatchQ[ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheQuadric[ { 1, 3 }, 2, { 1 } ], "VertexDensity" ], _ArcheMeasurement ],
  True,
  TestID -> "InfraQuadric-wrong-weight-length-unevaluated"
]

(* ===== Three foci =====
   PathGraph 1..5, foci {1, 3, 5}: the sums are { 6, 5, 4, 5, 6 } *)

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheQuadric[ { 1, 3, 5 }, # ], "VertexDensity" ] & /@ { 4, 5 },
  { { 3 }, { 2, 3, 4 } },
  TestID -> "InfraQuadric-PathGraph-three-foci"
]

(* ===== One focus is the ball, its band the shell ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { ArcheMeasurement[ g, ArcheQuadric[ { 25 }, 2 ], "VertexDensity" ] === ArcheMeasurement[ g, ArcheBall[ 25, 2 ], "VertexDensity" ],
      ArcheMeasurement[ g, ArcheQuadric[ { 25 }, { 2, 2 } ], "VertexDensity" ] === ArcheMeasurement[ g, ArcheShell[ 25, 2 ], "VertexDensity" ] } ],
  { True, True },
  TestID -> "InfraQuadric-one-focus-ball-and-shell"
]

(* ===== Foci read like the ball's centre ===== *)

(* a density focus is the distance to its vertices: d(v, {1, 4}) + d(v, 3) = { 2, 2, 1, 1, 3 } *)
VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheQuadric[ { <| 1 -> 1, 4 -> 1 |>, 3 }, 2 ], "VertexDensity" ],
  { 1, 2, 3, 4 },
  TestID -> "InfraQuadric-density-focus"
]

(* on a list-labelled substrate a focus is a vertex, not a set *)
VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    Keys @ ArcheMeasurement[ g, ArcheQuadric[ { { 1, 1 }, { 1, 3 } }, { 2, 2 } ], "VertexDensity" ] ],
  { { 1, 1 }, { 1, 2 }, { 1, 3 } },
  TestID -> "InfraQuadric-list-labelled-substrate"
]

(* ===== Readings ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], q = ArcheQuadric[ { 2, 15 }, { 4, 4 } ] },
    { ArcheMeasurement[ g, q, "Cardinality" ], ArcheMeasurement[ g, q, "Faithful" ], ArcheMeasurement[ g, q, "CountingMeasure" ],
      Sort @ Keys @ ArcheMeasurement[ g, q, "EdgeDensity" ] === Sort @ EdgeList @ Subgraph[ g, { 2, 3, 6, 7, 10, 11, 14, 15 } ],
      Keys @ ArcheMeasurement[ g, q, All ] } ],
  { 1, True, 8, True,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } },
  TestID -> "InfraQuadric-readings"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ], q = ArcheQuadric[ { 1, 3 }, 2 ] },
    { Replace[ q, { token_ArchePoint :> RandomArchePoint[ g, token ], token_ArcheSegment :> RandomArcheSegment[ g, token ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token ], token_ArcheCircle :> RandomArcheCircle[ g, token ], token_ArcheArc :> RandomArcheArc[ g, token ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token ], token_ArchePlane :> RandomArchePlane[ g, token ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token ], token_ArcheEllipse :> RandomArcheEllipse[ g, token ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], Replace[ q, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ],
      ArcheMemberQ[ g, q, { 3, 2, 1 } ], ArcheMemberQ[ g, q, { 1, 2 } ] } ],
  { { 1, 2, 3 }, { { 1, 2, 3 } }, True, False },
  TestID -> "InfraQuadric-representative-and-member"
]

(* a List with a quadric is read head by head *)
VerificationTest[
  Keys /@ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], { ArcheQuadric[ { 1, 3 }, 2 ], ArcheBall[ 1, 1 ] }, "VertexDensity" ],
  { { 1, 2, 3 }, { 1, 2 } },
  TestID -> "InfraQuadric-in-a-List"
]

(* ===== Scene ===== *)

VerificationTest[
  RandomArcheSceneInstance[ ArcheScene[ { e }, { e == ArcheQuadric[ { 2, 15 }, { 4, 4 } ] } ], GridGraph[ { 4, 4 } ], All ][[ 1, 1 ]],
  <| e -> { 2, 3, 6, 7, 10, 11, 14, 15 } |>,
  TestID -> "InfraQuadric-scene-constructor"
]

VerificationTest[
  Head @ ArcheSubstrateHighlight[ GridGraph[ { 4, 4 } ], { ArcheQuadric[ { 2, 15 }, { 4, 4 } ] } ],
  Graph,
  TestID -> "InfraQuadric-highlight-draws"
]

EndTestSection[]
