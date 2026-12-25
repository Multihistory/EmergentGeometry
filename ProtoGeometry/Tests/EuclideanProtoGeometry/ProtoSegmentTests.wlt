BeginTestSection["ProtoSegment"]

(* ===== the head is inert ===== *)

VerificationTest[
  {ProtoSegment[1, 9], ProtoSegment[1, 9, 3]},
  {ProtoSegment[1, 9], ProtoSegment[1, 9, 3]},
  TestID -> "ProtoSegment-head-is-inert"
]

(* ===== the graph is the interval DAG and its chains are the geodesics ===== *)

(* I(p, q) = { v : d(p, v) + d(v, q) == d(p, q) }, arrows by rising d(p, .) *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]}, {dag = ProtoMeasurement[g, ProtoSegment[2, 15], "Graph"]},
    {Sort[VertexList[dag]] === Sort[Select[VertexList[g],
       GraphDistance[g, 2, #] + GraphDistance[g, #, 15] == GraphDistance[g, 2, 15] &]],
     AllTrue[EdgeList[dag], GraphDistance[g, 2, Last[#]] == GraphDistance[g, 2, First[#]] + 1 &],
     AcyclicGraphQ[dag]}],
  {True, True, True},
  TestID -> "ProtoSegment-graph-is-the-interval-DAG"
]

(* a DAG with a unique source and a unique sink *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]}, {dag = ProtoMeasurement[g, ProtoSegment[2, 15], "Graph"]},
    {Pick[VertexList[dag], VertexInDegree[dag], 0], Pick[VertexList[dag], VertexOutDegree[dag], 0]}],
  {{2}, {15}},
  TestID -> "ProtoSegment-graph-has-one-source-and-one-sink"
]

(* the members are exactly the geodesics, on graphs with very different interval shapes *)
VerificationTest[
  AllTrue[
    {{GridGraph[{4, 4}], 1, 16}, {CycleGraph[6], 1, 4}, {HypercubeGraph[4], 1, 16},
     {PetersenGraph[], 1, 3}, {PathGraph[Range[7]], 2, 6}},
    Apply[{g, p, q} |->
      Sort[RandomProtoSegment[ g, ProtoSegment[p, q], All ]] === Sort[FindPath[g, p, q, {GraphDistance[g, p, q]}, All]]]],
  True,
  TestID -> "ProtoSegment-members-are-the-geodesics"
]

(* a segment draw is random by default and reproducible after resetting the random state *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    With[{draws = BlockRandom[Table[RandomProtoSegment[g, 1, 9, RandomSeeding -> None ], {10}], RandomSeeding -> 1]},
      {draws === BlockRandom[Table[RandomProtoSegment[g, 1, 9, RandomSeeding -> None ], {10}], RandomSeeding -> 1],
       Length[DeleteDuplicates[draws]] > 1, ProtoSegmentQ[g, First[draws]]}]],
  {True, True, True},
  TestID -> "RandomProtoSegment-default-draw-is-random-and-seeded"
]

(* every vertex and every arrow of the DAG lies on a member *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]}, {obj = ProtoSegment[1, 16]},
    {Min[ProtoMeasurement[g, obj, "VertexDensity"]] > 0, Min[ProtoMeasurement[g, obj, "EdgeDensity"]] > 0}],
  {True, True},
  TestID -> "ProtoSegment-every-vertex-and-arrow-lies-on-a-member"
]

(* the family size is the occupation of the endpoints: the 3x3 grid centre lies on 4 of the 6 geodesics,
   a path has one geodesic and antipodal points of the hexagon two *)
VerificationTest[
  {With[{d = ProtoMeasurement[GridGraph[{3, 3}], ProtoSegment[1, 9], "VertexDensity"]}, {Max[d], d[5]}],
   Max @ ProtoMeasurement[PathGraph[Range[5]], ProtoSegment[1, 5], "VertexDensity"],
   Max @ ProtoMeasurement[CycleGraph[6], ProtoSegment[1, 4], "VertexDensity"]},
  {{6, 4}, 1, 2},
  TestID -> "ProtoSegment-vertex-density-counts"
]

(* every arrow of a unique geodesic carries 1, and the arrows out of the source carry the whole family *)
VerificationTest[
  {Values @ ProtoMeasurement[PathGraph[Range[5]], ProtoSegment[1, 5], "EdgeDensity"],
   Total @ KeySelect[ProtoMeasurement[GridGraph[{3, 3}], ProtoSegment[1, 9], "EdgeDensity"], First[#] === 1 &]},
  {{1, 1, 1, 1}, 6},
  TestID -> "ProtoSegment-edge-density-conserves-the-family"
]

(* list-valued vertex labels: the arrow occupation finds every arrow *)
VerificationTest[
  With[{g = Graph[Map[{Quotient[# - 1, 3] + 1, Mod[# - 1, 3] + 1} &, EdgeList[GridGraph[{3, 3}]], {2}]]},
    {d = ProtoMeasurement[g, ProtoSegment[{1, 1}, {3, 3}], "EdgeDensity"]},
    {FreeQ[d, _Missing], Length[d], Total @ KeySelect[d, First[#] === {1, 1} &]}],
  {True, 12, 6},
  TestID -> "ProtoSegment-edge-density-list-valued-labels"
]

(* endpoints in different components: the graph is empty *)
VerificationTest[
  VertexCount @ ProtoMeasurement[Graph[{1, 2, 3}, {1 <-> 2}], ProtoSegment[1, 3], "Graph"],
  0,
  TestID -> "ProtoSegment-disconnected-endpoints-empty-graph"
]

(* ===== the polyline ===== *)

(* the graph of a polyline is the List of its pieces' DAGs *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {gs = ProtoMeasurement[g, ProtoSegment[1, 9, 3], "Graph"]},
    {Head /@ gs, Length[gs], Sort[VertexList[Last[gs]]]}],
  {{Graph, Graph}, 2, {3, 6, 9}},
  TestID -> "ProtoSegment-polyline-graph-is-a-list-of-pieces"
]

(* a member concatenates one chain per piece, so the pieces are factors *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {obj = ProtoSegment[1, 5, 9]},
    {ProtoMeasurement[g, obj, "Cardinality"] ===
       ProtoMeasurement[g, ProtoSegment[1, 5], "Cardinality"] ProtoMeasurement[g, ProtoSegment[5, 9], "Cardinality"],
     Length[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]] === ProtoMeasurement[g, obj, "Cardinality"],
     ProtoMeasurement[g, obj, "Length"] === GraphDistance[g, 1, 5] + GraphDistance[g, 5, 9],
     AllTrue[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], Length[#] === ProtoMeasurement[g, obj, "Length"] + 1 &]}],
  {True, True, True, True},
  TestID -> "ProtoSegment-polyline-members-concatenate-the-pieces"
]

(* the union of the pieces is not faithful, which is why the graph stays a List: the polyline
   p, q, p retraces its one edge, and a union would carry both orientations of it *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {RandomProtoSegment[ g, ProtoSegment[1, 2, 1], All ], ProtoMeasurement[g, ProtoSegment[1, 2, 1], "Cardinality"]}],
  {{{1, 2, 1}}, 1},
  TestID -> "ProtoSegment-polyline-may-retrace-a-side"
]

(* membership on a polyline cuts the path at the knots *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {obj = ProtoSegment[1, 5, 9]},
    {AllTrue[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], ProtoMemberQ[g, obj, #] &],
     ProtoMemberQ[g, obj, {1, 2, 3, 6, 9}]}],
  {True, False},
  TestID -> "ProtoSegment-polyline-membership"
]

(* the density of a polyline counts its members: a vertex of one piece lies on every member of the
   others, and a knot is visited once *)
VerificationTest[
  With[{g = GridGraph[{6, 6}]}, {obj = ProtoSegment[1, 16, 36]},
    {members = Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    {ProtoMeasurement[g, obj, "VertexDensity"] === KeySort @ Counts @ Catenate @ members,
     ProtoMeasurement[g, obj, "EdgeDensity"] ===
       KeySort @ Counts @ Catenate[DirectedEdge @@@ Partition[#, 2, 1] & /@ members],
     ProtoMeasurement[g, obj, "VertexDensity"][16] === ProtoMeasurement[g, obj, "Cardinality"]}],
  {True, True, True},
  TestID -> "ProtoSegment-polyline-density-counts-members"
]

(* a retraced side is visited twice at the vertex it returns to *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, ProtoMeasurement[g, ProtoSegment[1, 2, 1], "VertexDensity"]],
  <|1 -> 2, 2 -> 1|>,
  TestID -> "ProtoSegment-polyline-density-on-a-retraced-side"
]

(* ===== the closed polyline: a polygon ===== *)

(* the first corner repeated at the end closes the polyline: the triangle 1, 3, 9 of the 3x3 grid
   is the product of its sides, two unique and the diagonal one six-fold, and every member is a
   closed walk through the corners *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ProtoSegment[1, 3, 9, 1]},
    {members = Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    {Length[ProtoMeasurement[g, obj, "Graph"]], ProtoMeasurement[g, obj, "Cardinality"], ProtoMeasurement[g, obj, "Length"],
     Length[members], AllTrue[members, First[#] === 1 && Last[#] === 1 && Length[#] === 9 &],
     AllTrue[members, SubsetQ[#, {1, 3, 9}] &], AllTrue[members, ProtoMemberQ[g, obj, #] &]}],
  {3, 6, 8, 6, True, True, True},
  TestID -> "ProtoSegment-closed-polyline-is-the-polygon"
]

(* the density of a closed polyline counts its members as for an open one, so the corner it
   returns to is visited twice by every member *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ProtoSegment[1, 3, 9, 1]},
    {members = Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    {ProtoMeasurement[g, obj, "VertexDensity"] === KeySort @ Counts @ Catenate @ members,
     ProtoMeasurement[g, obj, "EdgeDensity"] === KeySort @ Counts @ Catenate[DirectedEdge @@@ Partition[#, 2, 1] & /@ members],
     ProtoMeasurement[g, obj, "VertexDensity"][1] === 2 ProtoMeasurement[g, obj, "Cardinality"],
     ProtoMeasurement[g, obj, "CountingMeasure"]}],
  {True, True, True, 9},
  TestID -> "ProtoSegment-closed-polyline-density-counts-the-return"
]

(* a count-less closed-polyline draw is random, reproducible by seed, and remains a member *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ProtoSegment[1, 3, 9, 1]},
    With[{draws = BlockRandom[Table[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], {10}], RandomSeeding -> 1]},
      {draws === BlockRandom[Table[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], {10}], RandomSeeding -> 1],
       Length[DeleteDuplicates[draws]] > 1, AllTrue[draws, ProtoMemberQ[g, obj, #] &],
       Length[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, UpTo[1], RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]] === 1}]],
  {True, True, True, True},
  TestID -> "ProtoSegment-closed-polyline-random-draw"
]

VerificationTest[
  With[{g3 = GridGraph[{3, 3}]}, {g8 = GridGraph[{8, 8}]}, {obj8 = ProtoSegment[1, 64, 1, 2, 1]},
    {g20 = GridGraph[{20, 20}]}, {obj20 = ProtoSegment[1, 210, 400, 191, 1]},
    {w8 = BlockRandom[Replace[ obj8, { token_ProtoPoint :> RandomProtoPoint[ g8, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g8, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g8, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g8, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g8, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g8, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g8, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g8, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g8, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g8, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g8, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g8, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] } ], RandomSeeding -> 12],
     upTo = BlockRandom[Replace[ obj8, { token_ProtoPoint :> RandomProtoPoint[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g8, token, UpTo[1], RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g8, token, "VertexDensity" ] } ], RandomSeeding -> 12],
     w20 = Replace[ obj20, { token_ProtoPoint :> RandomProtoPoint[ g20, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g20, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g20, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g20, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g20, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g20, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g20, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g20, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g20, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g20, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g20, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g20, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g20, token, "VertexDensity" ] } ]},
    {RandomProtoSegment[ g3, ProtoSegment[1, 2, 1], "NextVertexFunction" -> Identity, RandomSeeding -> None ],
     w8 === First[upTo], ProtoMemberQ[g8, obj8, w8], ProtoMemberQ[g20, obj20, w20]}],
  {{1, 2, 1}, True, True, True},
  TestID -> "ProtoSegment-closed-polyline-witness-fallback-and-scale"
]

(* a bounded count reads the first members of the product of the sides: the 4x4 grid square
   1, 16, 1, 16 has 20^4 members, and fifty of them come without forming the class *)
VerificationTest[
  With[{g = GridGraph[{4, 4}], obj = ProtoSegment[1, 16, 1, 16, 1]},
    {members = Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, 50, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, 50, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, 50, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, 50, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, 50, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, 50, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, 50, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, 50, RandomSeeding -> None ], token_ProtoBall :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoShell :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoSphere :> RandomProtoSphere[ g, token, 50, RandomSeeding -> None ], token_ProtoTube :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoCylinder :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoCone :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoSolidOfRevolution :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoBallHull :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoConvexHull :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoQuadric :> If[ 50 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 50 ] ], token_ProtoWalk :> RandomProtoWalk[ g, token, 50, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, 50, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, 50, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    {ProtoMeasurement[g, obj, "Cardinality"], Length[members], DuplicateFreeQ[members],
     AllTrue[members, ProtoMemberQ[g, obj, #] &],
     AllTrue[BlockRandom[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoBall :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoShell :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoSphere :> RandomProtoSphere[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoTube :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoCylinder :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoCone :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoSolidOfRevolution :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoBallHull :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoConvexHull :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoQuadric :> If[ 5 === All, { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, Take[ { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, 5 ] ], token_ProtoWalk :> RandomProtoWalk[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, 5, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ],
       RandomSeeding -> 1], ProtoMemberQ[g, obj, #] &]}],
  {160000, 50, True, True, True},
  TestID -> "ProtoSegment-closed-polyline-bounded-count"
]

(* the segment from a point back to itself is no polygon: the one-vertex walk *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {RandomProtoSegment[ g, ProtoSegment[5, 5], All ], ProtoMeasurement[g, ProtoSegment[5, 5], "VertexDensity"]}],
  {{{5}}, <|5 -> 1|>},
  TestID -> "ProtoSegment-point-to-itself-is-not-a-polygon"
]

(* ===== RandomProtoSegment: the independent search ===== *)

(* the search and the graph agree on the whole class *)
VerificationTest[
  AllTrue[
    {{GridGraph[{4, 4}], 1, 16}, {CycleGraph[6], 1, 4}, {HypercubeGraph[4], 1, 16}, {PetersenGraph[], 1, 3}},
    Apply[{g, p, q} |->
      Sort[RandomProtoSegment[g, p, q, All]] === Sort[RandomProtoSegment[ g, ProtoSegment[p, q], All ]]]],
  True,
  TestID -> "RandomProtoSegment-agrees-with-the-graph"
]

(* the count contract: one geodesic, a List under a count, the class under All *)
VerificationTest[
  With[{g = CycleGraph[6]},
    {ProtoSegmentQ[g, RandomProtoSegment[g, 1, 4]],
     Length[RandomProtoSegment[g, 1, 4, 2]], Length[RandomProtoSegment[g, 1, 4, UpTo[9]]],
     RandomProtoSegment[g, 1, 4, 5]}],
  {True, 2, 2, { }},
  TestID -> "RandomProtoSegment-count-contract"
]

(* unreachable endpoints have no geodesic *)
VerificationTest[
  With[{g = Graph[{1, 2}, {}]}, {RandomProtoSegment[g, 1, 2], RandomProtoSegment[g, 1, 2, All]}],
  {{}, {}},
  TestID -> "RandomProtoSegment-disconnected-endpoints"
]

(* ===== the predicates ===== *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {ProtoSegmentQ[g, {1, 2, 3, 6, 9}], ProtoSegmentQ[g, {1, 2, 5, 4, 7, 8, 9}],
     ProtoWalkQ[g, {1, 2, 5, 4, 7, 8, 9}], ProtoWalkQ[g, {1, 3}],
     UniqueProtoSegmentQ[g, 1, 3], UniqueProtoSegmentQ[g, 1, 9]}],
  {True, False, True, False, True, False},
  TestID -> "ProtoSegment-predicates-on-vertex-lists"
]

(* the segment from a point to itself is the one-vertex walk *)
VerificationTest[
  RandomProtoSegment[GridGraph[{3, 3}], 5, 5, All],
  {{5}},
  TestID -> "RandomProtoSegment-same-point"
]

VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 7 ] ], ProtoSegment[ 1, 7 ], "Midpoint" ],
  <| 4 -> 1 |>,
  TestID -> "Midpoint-path"
]

VerificationTest[
  ProtoMeasurement[ GridGraph[ { 5, 5 } ], ProtoSegment[ 1, 25 ], "Midpoint" ],
  <| 5 -> 1, 9 -> 16, 13 -> 36, 17 -> 16, 21 -> 1 |>,
  TestID -> "Midpoint-grid"
]

VerificationTest[
  ProtoMeasurement[ CycleGraph[ 8 ], ProtoSegment[ 1, 5 ], "Midpoint" ],
  <| 3 -> 1, 7 -> 1 |>,
  TestID -> "Midpoint-cycle"
]

VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoSegment[ 2, 2 ], "Midpoint" ],
  <| 2 -> 1 |>,
  TestID -> "Midpoint-degenerate"
]

VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 6 ] ], ProtoSegment[ 1, 6 ], "Midpoint" ],
  <| 3 -> 1, 4 -> 1 |>,
  TestID -> "Midpoint-odd-distance-central-pair"
]

VerificationTest[
  ProtoMeasurement[ Graph[ { 1 <-> 2, 3 <-> 4 } ], ProtoSegment[ 1, 4 ], "Midpoint" ],
  <| |>,
  TestID -> "Midpoint-disconnected-anchors"
]

VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 7 ] ], ProtoSegment[ { 1, 2 }, { 6, 7 } ], "Midpoint" ],
  <| 4 -> 1 |>,
  TestID -> "Midpoint-list-anchors-set-distance"
]

VerificationTest[
  With[ { graph = GridGraph[ { 5, 5 } ] },
    { interval = Select[ VertexList @ graph,
        v |-> GraphDistance[ graph, 1, v ] + GraphDistance[ graph, v, 25 ] == GraphDistance[ graph, 1, 25 ] ] },
    Sort @ Keys @ ProtoMeasurement[ graph, ProtoSegment[ 1, 25 ], "Midpoint" ] ===
      Sort @ MinimalBy[ interval, v |-> Max[ GraphDistance[ graph, 1, v ], GraphDistance[ graph, v, 25 ] ] ] ],
  True,
  TestID -> "Midpoint-is-centre-of-interval"
]

VerificationTest[
  Table[
    With[ { graph = ProtoSubstrate[ name, "Large", "KeepCoordinates" -> True ] },
      { a = First @ GraphCenter[ graph ] },
      { b = First @ Sort @ Select[ VertexList @ graph, v |-> GraphDistance[ graph, a, v ] == 6 ] },
      { GraphDistance[ graph, a, b ], Length @ ProtoMeasurement[ graph, ProtoSegment[ a, b ], "Midpoint" ] } ],
    { name, { "SquareMeshGraph", "SquareTilingGraph", "HexagonalTilingGraph" } } ],
  { { 6, 2 }, { 6, 3 }, { 6, 2 } },
  TestID -> "Midpoint-historical-distance-six-support-counts"
]

VerificationTest[
  ProtoMeasurement[ PathGraph[ { { 1, 2 }, { 3, 4 }, { 5, 6 } } ],
    ProtoSegment[ { 1, 2 }, { 5, 6 } ], "Midpoint" ],
  <| { 3, 4 } -> 1 |>,
  TestID -> "Midpoint-list-valued-vertices-are-single-anchors"
]

VerificationTest[
  Table[
    With[ { graph = ProtoSubstrate[ name, "Large", "KeepCoordinates" -> True ] },
      { a = First @ GraphCenter[ graph ] },
      { b = First @ Sort @ Select[ VertexList @ graph, v |-> GraphDistance[ graph, a, v ] == 6 ] },
      ProtoMeasurement[ graph, ProtoSegment[ a, b ], "Midpoint" ] ],
    { name, { "SquareMeshGraph", "SquareTilingGraph", "HexagonalTilingGraph" } } ],
  { <| 23 -> 2, 199 -> 2 |>, <| 8 -> 3, 10 -> 9, 21 -> 3 |>, <| 11 -> 2, 13 -> 1 |> },
  TestID -> "Midpoint-historical-default-densities"
]

VerificationTest[
  With[{g = PathGraph[Range[5]], obj = ProtoSegment[1, {2, 4}, 5]},
    {RandomProtoSegment[g, obj, All], RandomProtoSegment[g, obj],
     Values @ ProtoMeasurement[g, obj, {"Graph", "Cardinality", "Length", "VertexDensity", "EdgeDensity"}],
     ProtoMemberQ[g, obj, {1, 2, 5}]}],
  {{}, {}, {{}, 0, {}, <||>, <||>}, False},
  TestID -> "ProtoSegment-interior-regions-have-no-independent-join"
]

VerificationTest[
  With[{g = PathGraph[Range[5]], obj = ProtoSegment[{1, 2}, 3, {4, 5}]},
    With[{members = RandomProtoSegment[g, obj, All]},
      {members, ProtoMeasurement[g, obj, "Length"], AllTrue[members, ProtoMemberQ[g, obj, #] &],
       ProtoMeasurement[g, obj, "VertexDensity"] === KeySort[Counts[Catenate[members]]]}]],
  {{{2, 3, 4}}, 2, True, True},
  TestID -> "ProtoSegment-regional-ends-share-a-concrete-interior-vertex"
]

VerificationTest[
  With[{g = PathGraph[{{1, 2}, {2, 4}, {3, 5}}], obj = ProtoSegment[{1, 2}, {2, 4}, {3, 5}]},
    RandomProtoSegment[g, obj, All]],
  {{{1, 2}, {2, 4}, {3, 5}}},
  TestID -> "ProtoSegment-list-valued-vertex-is-a-valid-interior-waypoint"
]

VerificationTest[
  With[{g = PathGraph[Range[4]], obj = ProtoSegment[{1, 4}, {2, 3}]},
    {Sort[RandomProtoSegment[g, obj, 2, "NextVertexFunction" -> RandomChoice, RandomSeeding -> 17]],
     RandomProtoSegment[g, obj, 3, "NextVertexFunction" -> RandomChoice],
     Sort[RandomProtoSegment[g, obj, UpTo[3], "NextVertexFunction" -> RandomChoice]]}],
  {{{1, 2}, {4, 3}}, {}, {{1, 2}, {4, 3}}},
  TestID -> "RandomProtoSegment-samples-all-regional-sources-without-retries"
]

VerificationTest[
  With[{g = CycleGraph[4], obj = ProtoSegment[1, 3, 1]},
    With[{expected = Sort[RandomProtoSegment[g, obj, All]]},
      {Length[expected], And @@ Table[
         Sort[RandomProtoSegment[g, obj, 4, "NextVertexFunction" -> mode, RandomSeeding -> 8]] === expected,
         {mode, {Automatic, RandomChoice}}]}]],
  {4, True},
  TestID -> "RandomProtoSegment-covers-every-pair-of-polyline-pieces-once"
]

VerificationTest[
  With[{g = CycleGraph[4], obj = ProtoSegment[1, 3, 1], opt = "NextVertexFunction" -> Identity},
    With[{w = RandomProtoSegment[g, obj, opt], ordered = RandomProtoSegment[g, obj, All, opt]},
      {w === RandomProtoSegment[g, obj, Automatic, opt], ProtoMemberQ[g, obj, w],
       DuplicateFreeQ[Sort /@ Partition[w, 2, 1]],
       RandomProtoSegment[g, obj, UpTo[2], opt] === Take[ordered, 2]}]],
  {True, True, True, True},
  TestID -> "RandomProtoSegment-closed-witness-agrees-with-explicit-Automatic"
]

EndTestSection[]
