BeginTestSection["ArcheSegment"]

(* ===== the head is inert ===== *)

VerificationTest[
  {ArcheSegment[1, 9], ArcheSegment[1, 9, 3]},
  {ArcheSegment[1, 9], ArcheSegment[1, 9, 3]},
  TestID -> "ArcheSegment-head-is-inert"
]

(* ===== the graph is the interval DAG and its chains are the geodesics ===== *)

(* I(p, q) = { v : d(p, v) + d(v, q) == d(p, q) }, arrows by rising d(p, .) *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]}, {dag = ArcheMeasurement[g, ArcheSegment[2, 15], "Graph"]},
    {Sort[VertexList[dag]] === Sort[Select[VertexList[g],
       GraphDistance[g, 2, #] + GraphDistance[g, #, 15] == GraphDistance[g, 2, 15] &]],
     AllTrue[EdgeList[dag], GraphDistance[g, 2, Last[#]] == GraphDistance[g, 2, First[#]] + 1 &],
     AcyclicGraphQ[dag]}],
  {True, True, True},
  TestID -> "ArcheSegment-graph-is-the-interval-DAG"
]

(* a DAG with a unique source and a unique sink *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]}, {dag = ArcheMeasurement[g, ArcheSegment[2, 15], "Graph"]},
    {Pick[VertexList[dag], VertexInDegree[dag], 0], Pick[VertexList[dag], VertexOutDegree[dag], 0]}],
  {{2}, {15}},
  TestID -> "ArcheSegment-graph-has-one-source-and-one-sink"
]

(* the members are exactly the geodesics, on graphs with very different interval shapes *)
VerificationTest[
  AllTrue[
    {{GridGraph[{4, 4}], 1, 16}, {CycleGraph[6], 1, 4}, {HypercubeGraph[4], 1, 16},
     {PetersenGraph[], 1, 3}, {PathGraph[Range[7]], 2, 6}},
    Apply[{g, p, q} |->
      Sort[RandomArcheSegment[ g, ArcheSegment[p, q], All ]] === Sort[FindPath[g, p, q, {GraphDistance[g, p, q]}, All]]]],
  True,
  TestID -> "ArcheSegment-members-are-the-geodesics"
]

(* a segment draw is random by default and reproducible after resetting the random state *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    With[{draws = BlockRandom[Table[RandomArcheSegment[g, 1, 9, RandomSeeding -> None ], {10}], RandomSeeding -> 1]},
      {draws === BlockRandom[Table[RandomArcheSegment[g, 1, 9, RandomSeeding -> None ], {10}], RandomSeeding -> 1],
       Length[DeleteDuplicates[draws]] > 1, ArcheSegmentQ[g, First[draws]]}]],
  {True, True, True},
  TestID -> "RandomArcheSegment-default-draw-is-random-and-seeded"
]

(* every vertex and every arrow of the DAG lies on a member *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]}, {obj = ArcheSegment[1, 16]},
    {Min[ArcheMeasurement[g, obj, "VertexDensity"]] > 0, Min[ArcheMeasurement[g, obj, "EdgeDensity"]] > 0}],
  {True, True},
  TestID -> "ArcheSegment-every-vertex-and-arrow-lies-on-a-member"
]

(* the family size is the occupation of the endpoints: the 3x3 grid centre lies on 4 of the 6 geodesics,
   a path has one geodesic and antipodal points of the hexagon two *)
VerificationTest[
  {With[{d = ArcheMeasurement[GridGraph[{3, 3}], ArcheSegment[1, 9], "VertexDensity"]}, {Max[d], d[5]}],
   Max @ ArcheMeasurement[PathGraph[Range[5]], ArcheSegment[1, 5], "VertexDensity"],
   Max @ ArcheMeasurement[CycleGraph[6], ArcheSegment[1, 4], "VertexDensity"]},
  {{6, 4}, 1, 2},
  TestID -> "ArcheSegment-vertex-density-counts"
]

(* every arrow of a unique geodesic carries 1, and the arrows out of the source carry the whole family *)
VerificationTest[
  {Values @ ArcheMeasurement[PathGraph[Range[5]], ArcheSegment[1, 5], "EdgeDensity"],
   Total @ KeySelect[ArcheMeasurement[GridGraph[{3, 3}], ArcheSegment[1, 9], "EdgeDensity"], First[#] === 1 &]},
  {{1, 1, 1, 1}, 6},
  TestID -> "ArcheSegment-edge-density-conserves-the-family"
]

(* list-valued vertex labels: the arrow occupation finds every arrow *)
VerificationTest[
  With[{g = Graph[Map[{Quotient[# - 1, 3] + 1, Mod[# - 1, 3] + 1} &, EdgeList[GridGraph[{3, 3}]], {2}]]},
    {d = ArcheMeasurement[g, ArcheSegment[{1, 1}, {3, 3}], "EdgeDensity"]},
    {FreeQ[d, _Missing], Length[d], Total @ KeySelect[d, First[#] === {1, 1} &]}],
  {True, 12, 6},
  TestID -> "ArcheSegment-edge-density-list-valued-labels"
]

(* endpoints in different components: the graph is empty *)
VerificationTest[
  VertexCount @ ArcheMeasurement[Graph[{1, 2, 3}, {1 <-> 2}], ArcheSegment[1, 3], "Graph"],
  0,
  TestID -> "ArcheSegment-disconnected-endpoints-empty-graph"
]

(* ===== the polyline ===== *)

(* the graph of a polyline is the List of its pieces' DAGs *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {gs = ArcheMeasurement[g, ArcheSegment[1, 9, 3], "Graph"]},
    {Head /@ gs, Length[gs], Sort[VertexList[Last[gs]]]}],
  {{Graph, Graph}, 2, {3, 6, 9}},
  TestID -> "ArcheSegment-polyline-graph-is-a-list-of-pieces"
]

(* a member concatenates one chain per piece, so the pieces are factors *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {obj = ArcheSegment[1, 5, 9]},
    {ArcheMeasurement[g, obj, "Cardinality"] ===
       ArcheMeasurement[g, ArcheSegment[1, 5], "Cardinality"] ArcheMeasurement[g, ArcheSegment[5, 9], "Cardinality"],
     Length[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]] === ArcheMeasurement[g, obj, "Cardinality"],
     ArcheMeasurement[g, obj, "Length"] === GraphDistance[g, 1, 5] + GraphDistance[g, 5, 9],
     AllTrue[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], Length[#] === ArcheMeasurement[g, obj, "Length"] + 1 &]}],
  {True, True, True, True},
  TestID -> "ArcheSegment-polyline-members-concatenate-the-pieces"
]

(* the union of the pieces is not faithful, which is why the graph stays a List: the polyline
   p, q, p retraces its one edge, and a union would carry both orientations of it *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {RandomArcheSegment[ g, ArcheSegment[1, 2, 1], All ], ArcheMeasurement[g, ArcheSegment[1, 2, 1], "Cardinality"]}],
  {{{1, 2, 1}}, 1},
  TestID -> "ArcheSegment-polyline-may-retrace-a-side"
]

(* membership on a polyline cuts the path at the knots *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {obj = ArcheSegment[1, 5, 9]},
    {AllTrue[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], ArcheMemberQ[g, obj, #] &],
     ArcheMemberQ[g, obj, {1, 2, 3, 6, 9}]}],
  {True, False},
  TestID -> "ArcheSegment-polyline-membership"
]

(* the density of a polyline counts its members: a vertex of one piece lies on every member of the
   others, and a knot is visited once *)
VerificationTest[
  With[{g = GridGraph[{6, 6}]}, {obj = ArcheSegment[1, 16, 36]},
    {members = Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    {ArcheMeasurement[g, obj, "VertexDensity"] === KeySort @ Counts @ Catenate @ members,
     ArcheMeasurement[g, obj, "EdgeDensity"] ===
       KeySort @ Counts @ Catenate[DirectedEdge @@@ Partition[#, 2, 1] & /@ members],
     ArcheMeasurement[g, obj, "VertexDensity"][16] === ArcheMeasurement[g, obj, "Cardinality"]}],
  {True, True, True},
  TestID -> "ArcheSegment-polyline-density-counts-members"
]

(* a retraced side is visited twice at the vertex it returns to *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, ArcheMeasurement[g, ArcheSegment[1, 2, 1], "VertexDensity"]],
  <|1 -> 2, 2 -> 1|>,
  TestID -> "ArcheSegment-polyline-density-on-a-retraced-side"
]

(* ===== the closed polyline: a polygon ===== *)

(* the first corner repeated at the end closes the polyline: the triangle 1, 3, 9 of the 3x3 grid
   is the product of its sides, two unique and the diagonal one six-fold, and every member is a
   closed walk through the corners *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ArcheSegment[1, 3, 9, 1]},
    {members = Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    {Length[ArcheMeasurement[g, obj, "Graph"]], ArcheMeasurement[g, obj, "Cardinality"], ArcheMeasurement[g, obj, "Length"],
     Length[members], AllTrue[members, First[#] === 1 && Last[#] === 1 && Length[#] === 9 &],
     AllTrue[members, SubsetQ[#, {1, 3, 9}] &], AllTrue[members, ArcheMemberQ[g, obj, #] &]}],
  {3, 6, 8, 6, True, True, True},
  TestID -> "ArcheSegment-closed-polyline-is-the-polygon"
]

(* the density of a closed polyline counts its members as for an open one, so the corner it
   returns to is visited twice by every member *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ArcheSegment[1, 3, 9, 1]},
    {members = Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    {ArcheMeasurement[g, obj, "VertexDensity"] === KeySort @ Counts @ Catenate @ members,
     ArcheMeasurement[g, obj, "EdgeDensity"] === KeySort @ Counts @ Catenate[DirectedEdge @@@ Partition[#, 2, 1] & /@ members],
     ArcheMeasurement[g, obj, "VertexDensity"][1] === 2 ArcheMeasurement[g, obj, "Cardinality"],
     ArcheMeasurement[g, obj, "CountingMeasure"]}],
  {True, True, True, 9},
  TestID -> "ArcheSegment-closed-polyline-density-counts-the-return"
]

(* a count-less closed-polyline draw is random, reproducible by seed, and remains a member *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ArcheSegment[1, 3, 9, 1]},
    With[{draws = BlockRandom[Table[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, RandomSeeding -> None ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token, RandomSeeding -> None ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], {10}], RandomSeeding -> 1]},
      {draws === BlockRandom[Table[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, RandomSeeding -> None ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token, RandomSeeding -> None ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], {10}], RandomSeeding -> 1],
       Length[DeleteDuplicates[draws]] > 1, AllTrue[draws, ArcheMemberQ[g, obj, #] &],
       Length[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, UpTo[1], RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, UpTo[1], RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]] === 1}]],
  {True, True, True, True},
  TestID -> "ArcheSegment-closed-polyline-random-draw"
]

VerificationTest[
  With[{g3 = GridGraph[{3, 3}]}, {g8 = GridGraph[{8, 8}]}, {obj8 = ArcheSegment[1, 64, 1, 2, 1]},
    {g20 = GridGraph[{20, 20}]}, {obj20 = ArcheSegment[1, 210, 400, 191, 1]},
    {w8 = BlockRandom[Replace[ obj8, { token_ArchePoint :> RandomArchePoint[ g8, token, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g8, token, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g8, token, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g8, token, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g8, token, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g8, token, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g8, token, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g8, token, RandomSeeding -> None ], token_ArcheBall :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g8, token, RandomSeeding -> None ], token_ArcheTube :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g8, token, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g8, token, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g8, token, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] } ], RandomSeeding -> 12],
     upTo = BlockRandom[Replace[ obj8, { token_ArchePoint :> RandomArchePoint[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g8, token, UpTo[1], RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g8, token, "VertexDensity" ] } ], RandomSeeding -> 12],
     w20 = Replace[ obj20, { token_ArchePoint :> RandomArchePoint[ g20, token, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g20, token, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g20, token, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g20, token, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g20, token, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g20, token, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g20, token, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g20, token, RandomSeeding -> None ], token_ArcheBall :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g20, token, RandomSeeding -> None ], token_ArcheTube :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g20, token, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g20, token, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g20, token, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g20, token, "VertexDensity" ] } ]},
    {RandomArcheSegment[ g3, ArcheSegment[1, 2, 1], "NextVertexFunction" -> Identity, RandomSeeding -> None ],
     w8 === First[upTo], ArcheMemberQ[g8, obj8, w8], ArcheMemberQ[g20, obj20, w20]}],
  {{1, 2, 1}, True, True, True},
  TestID -> "ArcheSegment-closed-polyline-witness-fallback-and-scale"
]

(* a bounded count reads the first members of the product of the sides: the 4x4 grid square
   1, 16, 1, 16 has 20^4 members, and fifty of them come without forming the class *)
VerificationTest[
  With[{g = GridGraph[{4, 4}], obj = ArcheSegment[1, 16, 1, 16, 1]},
    {members = Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, 50, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, 50, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, 50, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, 50, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, 50, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, 50, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, 50, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, 50, RandomSeeding -> None ], token_ArcheBall :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheShell :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheSphere :> RandomArcheSphere[ g, token, 50, RandomSeeding -> None ], token_ArcheTube :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheCylinder :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheCone :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheSolidOfRevolution :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheBallHull :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheConvexHull :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheQuadric :> If[ 50 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ArcheWalk :> RandomArcheWalk[ g, token, 50, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, 50, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, 50, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    {ArcheMeasurement[g, obj, "Cardinality"], Length[members], DuplicateFreeQ[members],
     AllTrue[members, ArcheMemberQ[g, obj, #] &],
     AllTrue[BlockRandom[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheBall :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheShell :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheSphere :> RandomArcheSphere[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheTube :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheCylinder :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheCone :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheSolidOfRevolution :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheBallHull :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheConvexHull :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheQuadric :> If[ 5 === All, { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ArcheWalk :> RandomArcheWalk[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ],
       RandomSeeding -> 1], ArcheMemberQ[g, obj, #] &]}],
  {160000, 50, True, True, True},
  TestID -> "ArcheSegment-closed-polyline-bounded-count"
]

(* the segment from a point back to itself is no polygon: the one-vertex walk *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {RandomArcheSegment[ g, ArcheSegment[5, 5], All ], ArcheMeasurement[g, ArcheSegment[5, 5], "VertexDensity"]}],
  {{{5}}, <|5 -> 1|>},
  TestID -> "ArcheSegment-point-to-itself-is-not-a-polygon"
]

(* ===== RandomArcheSegment: the independent search ===== *)

(* the search and the graph agree on the whole class *)
VerificationTest[
  AllTrue[
    {{GridGraph[{4, 4}], 1, 16}, {CycleGraph[6], 1, 4}, {HypercubeGraph[4], 1, 16}, {PetersenGraph[], 1, 3}},
    Apply[{g, p, q} |->
      Sort[RandomArcheSegment[g, p, q, All]] === Sort[RandomArcheSegment[ g, ArcheSegment[p, q], All ]]]],
  True,
  TestID -> "RandomArcheSegment-agrees-with-the-graph"
]

(* the count contract: one geodesic, a List under a count, the class under All *)
VerificationTest[
  With[{g = CycleGraph[6]},
    {ArcheSegmentQ[g, RandomArcheSegment[g, 1, 4]],
     Length[RandomArcheSegment[g, 1, 4, 2]], Length[RandomArcheSegment[g, 1, 4, UpTo[9]]],
     RandomArcheSegment[g, 1, 4, 5]}],
  {True, 2, 2, { }},
  TestID -> "RandomArcheSegment-count-contract"
]

(* unreachable endpoints have no geodesic *)
VerificationTest[
  With[{g = Graph[{1, 2}, {}]}, {RandomArcheSegment[g, 1, 2], RandomArcheSegment[g, 1, 2, All]}],
  {{}, {}},
  TestID -> "RandomArcheSegment-disconnected-endpoints"
]

(* ===== the predicates ===== *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {ArcheSegmentQ[g, {1, 2, 3, 6, 9}], ArcheSegmentQ[g, {1, 2, 5, 4, 7, 8, 9}],
     ArcheWalkQ[g, {1, 2, 5, 4, 7, 8, 9}], ArcheWalkQ[g, {1, 3}],
     UniqueArcheSegmentQ[g, 1, 3], UniqueArcheSegmentQ[g, 1, 9]}],
  {True, False, True, False, True, False},
  TestID -> "ArcheSegment-predicates-on-vertex-lists"
]

(* the segment from a point to itself is the one-vertex walk *)
VerificationTest[
  RandomArcheSegment[GridGraph[{3, 3}], 5, 5, All],
  {{5}},
  TestID -> "RandomArcheSegment-same-point"
]

VerificationTest[
  ArcheMeasurement[ PathGraph[ Range[ 7 ] ], ArcheSegment[ 1, 7 ], "Midpoint" ],
  <| 4 -> 1 |>,
  TestID -> "Midpoint-path"
]

VerificationTest[
  ArcheMeasurement[ GridGraph[ { 5, 5 } ], ArcheSegment[ 1, 25 ], "Midpoint" ],
  <| 5 -> 1, 9 -> 16, 13 -> 36, 17 -> 16, 21 -> 1 |>,
  TestID -> "Midpoint-grid"
]

VerificationTest[
  ArcheMeasurement[ CycleGraph[ 8 ], ArcheSegment[ 1, 5 ], "Midpoint" ],
  <| 3 -> 1, 7 -> 1 |>,
  TestID -> "Midpoint-cycle"
]

VerificationTest[
  ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheSegment[ 2, 2 ], "Midpoint" ],
  <| 2 -> 1 |>,
  TestID -> "Midpoint-degenerate"
]

VerificationTest[
  ArcheMeasurement[ PathGraph[ Range[ 6 ] ], ArcheSegment[ 1, 6 ], "Midpoint" ],
  <| 3 -> 1, 4 -> 1 |>,
  TestID -> "Midpoint-odd-distance-central-pair"
]

VerificationTest[
  ArcheMeasurement[ Graph[ { 1 <-> 2, 3 <-> 4 } ], ArcheSegment[ 1, 4 ], "Midpoint" ],
  <| |>,
  TestID -> "Midpoint-disconnected-anchors"
]

VerificationTest[
  ArcheMeasurement[ PathGraph[ Range[ 7 ] ], ArcheSegment[ { 1, 2 }, { 6, 7 } ], "Midpoint" ],
  <| 4 -> 1 |>,
  TestID -> "Midpoint-list-anchors-set-distance"
]

VerificationTest[
  With[ { graph = GridGraph[ { 5, 5 } ] },
    { interval = Select[ VertexList @ graph,
        v |-> GraphDistance[ graph, 1, v ] + GraphDistance[ graph, v, 25 ] == GraphDistance[ graph, 1, 25 ] ] },
    Sort @ Keys @ ArcheMeasurement[ graph, ArcheSegment[ 1, 25 ], "Midpoint" ] ===
      Sort @ MinimalBy[ interval, v |-> Max[ GraphDistance[ graph, 1, v ], GraphDistance[ graph, v, 25 ] ] ] ],
  True,
  TestID -> "Midpoint-is-centre-of-interval"
]

VerificationTest[
  Table[
    With[ { graph = ArcheSubstrate[ name, "Large", "KeepCoordinates" -> True ] },
      { a = First @ GraphCenter[ graph ] },
      { b = First @ Sort @ Select[ VertexList @ graph, v |-> GraphDistance[ graph, a, v ] == 6 ] },
      { GraphDistance[ graph, a, b ], Length @ ArcheMeasurement[ graph, ArcheSegment[ a, b ], "Midpoint" ] } ],
    { name, { "SquareMeshGraph", "SquareTilingGraph", "HexagonalTilingGraph" } } ],
  { { 6, 2 }, { 6, 3 }, { 6, 2 } },
  TestID -> "Midpoint-historical-distance-six-support-counts"
]

VerificationTest[
  ArcheMeasurement[ PathGraph[ { { 1, 2 }, { 3, 4 }, { 5, 6 } } ],
    ArcheSegment[ { 1, 2 }, { 5, 6 } ], "Midpoint" ],
  <| { 3, 4 } -> 1 |>,
  TestID -> "Midpoint-list-valued-vertices-are-single-anchors"
]

VerificationTest[
  Table[
    With[ { graph = ArcheSubstrate[ name, "Large", "KeepCoordinates" -> True ] },
      { a = First @ GraphCenter[ graph ] },
      { b = First @ Sort @ Select[ VertexList @ graph, v |-> GraphDistance[ graph, a, v ] == 6 ] },
      ArcheMeasurement[ graph, ArcheSegment[ a, b ], "Midpoint" ] ],
    { name, { "SquareMeshGraph", "SquareTilingGraph", "HexagonalTilingGraph" } } ],
  { <| 23 -> 2, 199 -> 2 |>, <| 8 -> 3, 10 -> 9, 21 -> 3 |>, <| 11 -> 2, 13 -> 1 |> },
  TestID -> "Midpoint-historical-default-densities"
]

EndTestSection[]

VerificationTest[
  With[{g = PathGraph[Range[5]], obj = ArcheSegment[1, {2, 4}, 5]},
    {RandomArcheSegment[g, obj, All], RandomArcheSegment[g, obj],
     Values @ ArcheMeasurement[g, obj, {"Graph", "Cardinality", "Length", "VertexDensity", "EdgeDensity"}],
     ArcheMemberQ[g, obj, {1, 2, 5}]}],
  {{}, {}, {{}, 0, {}, <||>, <||>}, False},
  TestID -> "ArcheSegment-interior-regions-have-no-independent-join"
]

VerificationTest[
  With[{g = PathGraph[Range[5]], obj = ArcheSegment[{1, 2}, 3, {4, 5}]},
    With[{members = RandomArcheSegment[g, obj, All]},
      {members, ArcheMeasurement[g, obj, "Length"], AllTrue[members, ArcheMemberQ[g, obj, #] &],
       ArcheMeasurement[g, obj, "VertexDensity"] === KeySort[Counts[Catenate[members]]]}]],
  {{{2, 3, 4}}, 2, True, True},
  TestID -> "ArcheSegment-regional-ends-share-a-concrete-interior-vertex"
]

VerificationTest[
  With[{g = PathGraph[{{1, 2}, {2, 4}, {3, 5}}], obj = ArcheSegment[{1, 2}, {2, 4}, {3, 5}]},
    RandomArcheSegment[g, obj, All]],
  {{{1, 2}, {2, 4}, {3, 5}}},
  TestID -> "ArcheSegment-list-valued-vertex-is-a-valid-interior-waypoint"
]

VerificationTest[
  With[{g = PathGraph[Range[4]], obj = ArcheSegment[{1, 4}, {2, 3}]},
    {Sort[RandomArcheSegment[g, obj, 2, "NextVertexFunction" -> RandomChoice, RandomSeeding -> 17]],
     RandomArcheSegment[g, obj, 3, "NextVertexFunction" -> RandomChoice],
     Sort[RandomArcheSegment[g, obj, UpTo[3], "NextVertexFunction" -> RandomChoice]]}],
  {{{1, 2}, {4, 3}}, {}, {{1, 2}, {4, 3}}},
  TestID -> "RandomArcheSegment-samples-all-regional-sources-without-retries"
]

VerificationTest[
  With[{g = CycleGraph[4], obj = ArcheSegment[1, 3, 1]},
    With[{expected = Sort[RandomArcheSegment[g, obj, All]]},
      {Length[expected], And @@ Table[
         Sort[RandomArcheSegment[g, obj, 4, "NextVertexFunction" -> mode, RandomSeeding -> 8]] === expected,
         {mode, {Automatic, RandomChoice}}]}]],
  {4, True},
  TestID -> "RandomArcheSegment-covers-every-pair-of-polyline-pieces-once"
]
