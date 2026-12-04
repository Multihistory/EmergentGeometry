BeginTestSection["ProtoQuadric"]

(* PathGraph 1-2-3-4-5; foci {1, 3}: d(1,v)+d(3,v) = {2, 2, 2, 4, 6} *)

(* ===== Scalar c: the solid { v : sum d <= c } ===== *)

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoQuadric[ { 1, 3 }, # ], "VertexDensity" ] & /@ { 2, 3, 4, 6 },
  { { 1, 2, 3 }, { 1, 2, 3 }, { 1, 2, 3, 4 }, { 1, 2, 3, 4, 5 } },
  TestID -> "ProtoQuadric-PathGraph-ellipse-solids"
]

(* ===== Band c = {lo, hi}; {c, c} is the elliptic shell ===== *)

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoQuadric[ { 1, 3 }, # ], "VertexDensity" ] & /@ { { 4, 6 }, { 2, 2 }, { 4, 4 }, { 6, 6 } },
  { { 4, 5 }, { 1, 2, 3 }, { 4 }, { 5 } },
  TestID -> "ProtoQuadric-PathGraph-bands-and-elliptic-shells"
]

(* on the path the band {d(p, q), d(p, q)} is the interval I(p, q) *)
VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 9 ] ], ProtoQuadric[ { 3, 7 }, { 4, 4 } ], "VertexDensity" ],
  Range[ 3, 7 ],
  TestID -> "ProtoQuadric-PathGraph-interval-band"
]

(* GridGraph[{4,4}], foci 2 and 15: the sum is 4 on the 2-column inner strip *)
VerificationTest[
  Keys @ ProtoMeasurement[ GridGraph[ { 4, 4 } ], ProtoQuadric[ { 2, 15 }, { 4, 4 } ], "VertexDensity" ],
  { 2, 3, 6, 7, 10, 11, 14, 15 },
  TestID -> "ProtoQuadric-Grid4x4-elliptic-shell-inner-strip"
]

(* GridGraph[{4,4}], foci at opposite corners: the sum is 6 everywhere *)
VerificationTest[
  Length @ ProtoMeasurement[ GridGraph[ { 4, 4 } ], ProtoQuadric[ { 1, 16 }, 6 ], "VertexDensity" ],
  16,
  TestID -> "ProtoQuadric-Grid4x4-corner-corner-solid"
]

(* ===== Weights ===== *)

VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoQuadric[ { 1, 3 }, 2, { 1, 1 } ], "VertexDensity" ] ===
    ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoQuadric[ { 1, 3 }, 2 ], "VertexDensity" ],
  True,
  TestID -> "ProtoQuadric-explicit-unit-weights"
]

(* d(1,v) - d(5,v) on PathGraph 1..5 = { -4, -2, 0, 2, 4 } *)
VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoQuadric[ { 1, 5 }, #, { 1, -1 } ], "VertexDensity" ] & /@ { 0, { -1, 1 }, { -2, 2 } },
  { { 1, 2, 3 }, { 3 }, { 2, 3, 4 } },
  TestID -> "ProtoQuadric-PathGraph-signed-sum"
]

(* the 7 x 7 grid, foci (2, 4) and (6, 4): d(p, v) - d(q, v) = |x - 2| - |x - 6|, so the band {2, 2} is the hyperbola branch x = 5, a column,
   and the solid <= 2 the half-plane x <= 5 *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { Keys @ ProtoMeasurement[ g, ProtoQuadric[ { 11, 39 }, { 2, 2 }, { 1, -1 } ], "VertexDensity" ],
      Length @ ProtoMeasurement[ g, ProtoQuadric[ { 11, 39 }, 2, { 1, -1 } ], "VertexDensity" ] } ],
  { Range[ 29, 35 ], 35 },
  TestID -> "ProtoQuadric-Grid7x7-hyperbola-branch"
]

(* a weight list of the wrong length is a non-match *)
VerificationTest[
  MatchQ[ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoQuadric[ { 1, 3 }, 2, { 1 } ], "VertexDensity" ], _ProtoMeasurement ],
  True,
  TestID -> "ProtoQuadric-wrong-weight-length-unevaluated"
]

(* ===== Three foci =====
   PathGraph 1..5, foci {1, 3, 5}: the sums are { 6, 5, 4, 5, 6 } *)

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoQuadric[ { 1, 3, 5 }, # ], "VertexDensity" ] & /@ { 4, 5 },
  { { 3 }, { 2, 3, 4 } },
  TestID -> "ProtoQuadric-PathGraph-three-foci"
]

(* ===== One focus is the ball, its band the shell ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { ProtoMeasurement[ g, ProtoQuadric[ { 25 }, 2 ], "VertexDensity" ] === ProtoMeasurement[ g, ProtoBall[ 25, 2 ], "VertexDensity" ],
      ProtoMeasurement[ g, ProtoQuadric[ { 25 }, { 2, 2 } ], "VertexDensity" ] === ProtoMeasurement[ g, ProtoShell[ 25, 2 ], "VertexDensity" ] } ],
  { True, True },
  TestID -> "ProtoQuadric-one-focus-ball-and-shell"
]

(* ===== Foci read like the ball's centre ===== *)

(* a density focus is the distance to its vertices: d(v, {1, 4}) + d(v, 3) = { 2, 2, 1, 1, 3 } *)
VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoQuadric[ { <| 1 -> 1, 4 -> 1 |>, 3 }, 2 ], "VertexDensity" ],
  { 1, 2, 3, 4 },
  TestID -> "ProtoQuadric-density-focus"
]

(* on a list-labelled substrate a focus is a vertex, not a set *)
VerificationTest[
  With[ { g = VertexReplace[ GridGraph[ { 3, 3 } ], Thread[ Range[ 9 ] -> Tuples[ Range[ 3 ], 2 ] ] ] },
    Keys @ ProtoMeasurement[ g, ProtoQuadric[ { { 1, 1 }, { 1, 3 } }, { 2, 2 } ], "VertexDensity" ] ],
  { { 1, 1 }, { 1, 2 }, { 1, 3 } },
  TestID -> "ProtoQuadric-list-labelled-substrate"
]

(* ===== Readings ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], q = ProtoQuadric[ { 2, 15 }, { 4, 4 } ] },
    { ProtoMeasurement[ g, q, "Cardinality" ], ProtoMeasurement[ g, q, "Faithful" ], ProtoMeasurement[ g, q, "CountingMeasure" ],
      Sort @ Keys @ ProtoMeasurement[ g, q, "EdgeDensity" ] === Sort @ EdgeList @ Subgraph[ g, { 2, 3, 6, 7, 10, 11, 14, 15 } ],
      Keys @ ProtoMeasurement[ g, q, All ] } ],
  { 1, True, 8, True,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } },
  TestID -> "ProtoQuadric-readings"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ], q = ProtoQuadric[ { 1, 3 }, 2 ] },
    { Replace[ q, { token_ProtoPoint :> RandomProtoPoint[ g, token ], token_ProtoSegment :> RandomProtoSegment[ g, token ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token ], token_ProtoCircle :> RandomProtoCircle[ g, token ], token_ProtoArc :> RandomProtoArc[ g, token ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token ], token_ProtoPlane :> RandomProtoPlane[ g, token ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token ], token_ProtoEllipse :> RandomProtoEllipse[ g, token ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], Replace[ q, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ],
      ProtoMemberQ[ g, q, { 3, 2, 1 } ], ProtoMemberQ[ g, q, { 1, 2 } ] } ],
  { { 1, 2, 3 }, { { 1, 2, 3 } }, True, False },
  TestID -> "ProtoQuadric-representative-and-member"
]

(* a List with a quadric is read head by head *)
VerificationTest[
  Keys /@ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], { ProtoQuadric[ { 1, 3 }, 2 ], ProtoBall[ 1, 1 ] }, "VertexDensity" ],
  { { 1, 2, 3 }, { 1, 2 } },
  TestID -> "ProtoQuadric-in-a-List"
]

(* ===== Scene ===== *)

VerificationTest[
  RandomProtoSceneInstance[ ProtoScene[ { e }, { e == ProtoQuadric[ { 2, 15 }, { 4, 4 } ] } ], GridGraph[ { 4, 4 } ], All ][[ 1, 1 ]],
  <| e -> { 2, 3, 6, 7, 10, 11, 14, 15 } |>,
  TestID -> "ProtoQuadric-scene-constructor"
]

VerificationTest[
  Head @ ProtoSubstrateHighlight[ GridGraph[ { 4, 4 } ], { ProtoQuadric[ { 2, 15 }, { 4, 4 } ] } ],
  Graph,
  TestID -> "ProtoQuadric-highlight-draws"
]

EndTestSection[]
