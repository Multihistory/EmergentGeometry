BeginTestSection["ProtoHalfLine"]

(* ===== the head is inert ===== *)

VerificationTest[
  {ProtoHalfLine[1, 2], ProtoHalfLine[5, 5]},
  {ProtoHalfLine[1, 2], ProtoHalfLine[5, 5]},
  TestID -> "ProtoHalfLine-head-is-inert"
]

(* ===== the graph is the ray DAG ===== *)

(* R(p, q) = I(p, q) union F(p, q), F(p, q) = { v : d(p, v) == d(p, q) + d(q, v) } *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]}, {dag = ProtoMeasurement[g, ProtoHalfLine[6, 7], "Graph"]},
    {k = GraphDistance[g, 6, 7]},
    {Sort[VertexList[dag]] === Sort[Select[VertexList[g],
       GraphDistance[g, 6, #] + GraphDistance[g, #, 7] == k ||
       GraphDistance[g, 6, #] == k + GraphDistance[g, 7, #] &]],
     AllTrue[EdgeList[dag], GraphDistance[g, 6, Last[#]] == GraphDistance[g, 6, First[#]] + 1 &],
     Pick[VertexList[dag], VertexInDegree[dag], 0]}],
  {True, True, {6}},
  TestID -> "ProtoHalfLine-graph-is-the-ray-DAG-from-the-origin"
]

(* the part of the ray DAG within d(p, q) of p is the interval DAG *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {k = GraphDistance[g, 6, 7]},
    Sort[EdgeList[Subgraph[ProtoMeasurement[g, ProtoHalfLine[6, 7], "Graph"],
        Select[VertexList[g], GraphDistance[g, 6, #] <= k &]]]] ===
      Sort[EdgeList[ProtoMeasurement[g, ProtoSegment[6, 7], "Graph"]]]],
  True,
  TestID -> "ProtoHalfLine-graph-restricted-to-the-interval"
]

(* ===== the members are the inextensible geodesics through q ===== *)

(* against a brute-force enumeration of every geodesic out of p that reaches q and stops *)
VerificationTest[
  AllTrue[
    {{GridGraph[{3, 3}], 1, 2}, {GridGraph[{4, 4}], 1, 6}, {PetersenGraph[], 1, 2},
     {HypercubeGraph[3], 1, 2}, {CycleGraph[7], 1, 2}},
    Apply[{g, p, q} |->
      Sort[RandomProtoHalfLine[ g, ProtoHalfLine[p, q], All ]] === Sort[Catenate[Table[
        Select[FindPath[g, p, e, {GraphDistance[g, p, e]}, All],
          path |-> MemberQ[path, q] && NoneTrue[AdjacencyList[g, e],
            GraphDistance[g, p, #] == GraphDistance[g, p, e] + 1 &]],
        {e, DeleteCases[VertexList[g], p]}]]]]],
  True,
  TestID -> "ProtoHalfLine-members-equal-the-brute-force-class"
]

(* every member is a ray *)
VerificationTest[
  AllTrue[
    {PathGraph[Range[7]], CycleGraph[7], GridGraph[{3, 3}], GridGraph[{4, 4}],
     PetersenGraph[], HypercubeGraph[3]},
    g |-> AllTrue[Join[List @@@ EdgeList[g], Reverse /@ List @@@ EdgeList[g]],
      pair |-> AllTrue[Replace[ ProtoHalfLine @@ pair, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], ProtoHalfLineQ[g, #] &]]],
  True,
  TestID -> "ProtoHalfLine-members-satisfy-ProtoHalfLineQ-on-the-spread-table"
]

VerificationTest[
  {RandomProtoHalfLine[ PathGraph[Range[7]], ProtoHalfLine[4, 7], All ],
   Sort[RandomProtoHalfLine[ CycleGraph[6], ProtoHalfLine[1, 4], All ]]},
  {{{4, 5, 6, 7}}, {{1, 2, 3, 4}, {1, 6, 5, 4}}},
  TestID -> "ProtoHalfLine-small-fixtures"
]

(* the cardinality is read off the DAG, without enumeration *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    AllTrue[{{1, 2}, {13, 14}, {13, 8}, {7, 12}},
      pair |-> ProtoMeasurement[g, ProtoHalfLine @@ pair, "Cardinality"] ===
        Length[Replace[ ProtoHalfLine @@ pair, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]]]],
  True,
  TestID -> "ProtoHalfLine-Cardinality-agrees-with-enumeration"
]

(* ===== RandomProtoHalfLine: the independent search ===== *)

VerificationTest[
  AllTrue[
    {{GridGraph[{4, 4}], 6, 7}, {CycleGraph[6], 1, 4}, {PetersenGraph[], 1, 2}, {HypercubeGraph[3], 1, 2}},
    Apply[{g, p, q} |-> Sort[RandomProtoHalfLine[g, p, q, All]] === Sort[RandomProtoHalfLine[ g, ProtoHalfLine[p, q], All ]]]],
  True,
  TestID -> "RandomProtoHalfLine-agrees-with-the-graph"
]

VerificationTest[
  With[{g = CycleGraph[6]},
    {ProtoHalfLineQ[g, RandomProtoHalfLine[g, 1, 4]], Length[RandomProtoHalfLine[g, 1, 4, UpTo[9]]], RandomProtoHalfLine[g, 1, 4, 5]}],
  {True, 2, { }},
  TestID -> "RandomProtoHalfLine-count-contract"
]

(* ===== the pencil ===== *)

(* the pencil at O is the ray from O through O itself: every maximal geodesic out of O *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {pencil = RandomProtoHalfLine[g, 5, 5, All]},
    {ProtoMeasurement[g, ProtoHalfLine[5, 5], "Cardinality"], Length[pencil],
     AllTrue[pencil, First[#] === 5 && ProtoHalfLineQ[g, #] &],
     Sort[pencil] === Sort[Catenate[RandomProtoHalfLine[g, 5, #, All] & /@ AdjacencyList[g, 5]]]}],
  {8, 8, True, True},
  TestID -> "ProtoHalfLine-pencil-is-every-ray-from-the-origin"
]

VerificationTest[
  {Sort[RandomProtoHalfLine[PathGraph[Range[7]], 4, 4, All]],
   ProtoMeasurement[#1, ProtoHalfLine[#2, #2], "Cardinality"] & @@@
     {{PathGraph[Range[7]], 4}, {CycleGraph[6], 1}, {CycleGraph[7], 1}, {HypercubeGraph[3], 1}}},
  {{{4, 3, 2, 1}, {4, 5, 6, 7}}, {2, 2, 2, 6}},
  TestID -> "ProtoHalfLine-pencil-cardinality-small-fixtures"
]

VerificationTest[
  Length[RandomProtoHalfLine[HypercubeGraph[3], 1, 1, All]] === ProtoMeasurement[HypercubeGraph[3], ProtoHalfLine[1, 1], "Cardinality"],
  True,
  TestID -> "ProtoHalfLine-pencil-cardinality-agrees-with-enumeration-hypercube"
]

VerificationTest[
  With[{g = TorusGraph[{4, 5}]}, {rays = RandomProtoHalfLine[g, 1, 2, All]},
    {Sort[rays] === Sort[RandomProtoHalfLine[ g, ProtoHalfLine[1, 2], All ]], Length[rays],
     AllTrue[rays, ProtoHalfLineQ[g, #] &]}],
  {True, 6, True},
  TestID -> "RandomProtoHalfLine-agrees-with-the-graph-TorusGraph"
]

(* Identity preserves the first member in the old enumeration order. *)
VerificationTest[
  With[{g = CycleGraph[6], rays = RandomProtoHalfLine[CycleGraph[6], 1, 4, All]},
    RandomProtoHalfLine[g, 1, 4, "NextVertexFunction" -> Identity] === First[rays]],
  True,
  TestID -> "RandomProtoHalfLine-Identity-preserves-first-member"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    BlockRandom[RandomProtoHalfLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17] ===
      BlockRandom[RandomProtoHalfLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17] &&
    ProtoHalfLineQ[g, BlockRandom[RandomProtoHalfLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17]]],
  True,
  TestID -> "RandomProtoHalfLine-default-is-seeded-and-valid"
]

VerificationTest[
  Length @ DeleteDuplicates @ Table[
    BlockRandom[RandomProtoHalfLine[GridGraph[{4, 4}], 6, 7, RandomSeeding -> None ], RandomSeeding -> s],
    {s, 1, 8}] > 1,
  True,
  TestID -> "RandomProtoHalfLine-default-varies-across-seeds"
]

EndTestSection[]
