BeginTestSection["ArcheHalfLine"]

(* ===== the head is inert ===== *)

VerificationTest[
  {ArcheHalfLine[1, 2], ArcheHalfLine[5, 5]},
  {ArcheHalfLine[1, 2], ArcheHalfLine[5, 5]},
  TestID -> "ArcheHalfLine-head-is-inert"
]

(* ===== the graph is the ray DAG ===== *)

(* R(p, q) = I(p, q) union F(p, q), F(p, q) = { v : d(p, v) == d(p, q) + d(q, v) } *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]}, {dag = ArcheMeasurement[g, ArcheHalfLine[6, 7], "Graph"]},
    {k = GraphDistance[g, 6, 7]},
    {Sort[VertexList[dag]] === Sort[Select[VertexList[g],
       GraphDistance[g, 6, #] + GraphDistance[g, #, 7] == k ||
       GraphDistance[g, 6, #] == k + GraphDistance[g, 7, #] &]],
     AllTrue[EdgeList[dag], GraphDistance[g, 6, Last[#]] == GraphDistance[g, 6, First[#]] + 1 &],
     Pick[VertexList[dag], VertexInDegree[dag], 0]}],
  {True, True, {6}},
  TestID -> "ArcheHalfLine-graph-is-the-ray-DAG-from-the-origin"
]

(* the part of the ray DAG within d(p, q) of p is the interval DAG *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {k = GraphDistance[g, 6, 7]},
    Sort[EdgeList[Subgraph[ArcheMeasurement[g, ArcheHalfLine[6, 7], "Graph"],
        Select[VertexList[g], GraphDistance[g, 6, #] <= k &]]]] ===
      Sort[EdgeList[ArcheMeasurement[g, ArcheSegment[6, 7], "Graph"]]]],
  True,
  TestID -> "ArcheHalfLine-graph-restricted-to-the-interval"
]

(* ===== the members are the inextensible geodesics through q ===== *)

(* against a brute-force enumeration of every geodesic out of p that reaches q and stops *)
VerificationTest[
  AllTrue[
    {{GridGraph[{3, 3}], 1, 2}, {GridGraph[{4, 4}], 1, 6}, {PetersenGraph[], 1, 2},
     {HypercubeGraph[3], 1, 2}, {CycleGraph[7], 1, 2}},
    Apply[{g, p, q} |->
      Sort[RandomArcheHalfLine[ g, ArcheHalfLine[p, q], All ]] === Sort[Catenate[Table[
        Select[FindPath[g, p, e, {GraphDistance[g, p, e]}, All],
          path |-> MemberQ[path, q] && NoneTrue[AdjacencyList[g, e],
            GraphDistance[g, p, #] == GraphDistance[g, p, e] + 1 &]],
        {e, DeleteCases[VertexList[g], p]}]]]]],
  True,
  TestID -> "ArcheHalfLine-members-equal-the-brute-force-class"
]

(* every member is a ray *)
VerificationTest[
  AllTrue[
    {PathGraph[Range[7]], CycleGraph[7], GridGraph[{3, 3}], GridGraph[{4, 4}],
     PetersenGraph[], HypercubeGraph[3]},
    g |-> AllTrue[Join[List @@@ EdgeList[g], Reverse /@ List @@@ EdgeList[g]],
      pair |-> AllTrue[Replace[ ArcheHalfLine @@ pair, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], ArcheHalfLineQ[g, #] &]]],
  True,
  TestID -> "ArcheHalfLine-members-satisfy-ArcheHalfLineQ-on-the-spread-table"
]

VerificationTest[
  {RandomArcheHalfLine[ PathGraph[Range[7]], ArcheHalfLine[4, 7], All ],
   Sort[RandomArcheHalfLine[ CycleGraph[6], ArcheHalfLine[1, 4], All ]]},
  {{{4, 5, 6, 7}}, {{1, 2, 3, 4}, {1, 6, 5, 4}}},
  TestID -> "ArcheHalfLine-small-fixtures"
]

(* the cardinality is read off the DAG, without enumeration *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    AllTrue[{{1, 2}, {13, 14}, {13, 8}, {7, 12}},
      pair |-> ArcheMeasurement[g, ArcheHalfLine @@ pair, "Cardinality"] ===
        Length[Replace[ ArcheHalfLine @@ pair, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]]]],
  True,
  TestID -> "ArcheHalfLine-Cardinality-agrees-with-enumeration"
]

(* ===== RandomArcheHalfLine: the independent search ===== *)

VerificationTest[
  AllTrue[
    {{GridGraph[{4, 4}], 6, 7}, {CycleGraph[6], 1, 4}, {PetersenGraph[], 1, 2}, {HypercubeGraph[3], 1, 2}},
    Apply[{g, p, q} |-> Sort[RandomArcheHalfLine[g, p, q, All]] === Sort[RandomArcheHalfLine[ g, ArcheHalfLine[p, q], All ]]]],
  True,
  TestID -> "RandomArcheHalfLine-agrees-with-the-graph"
]

VerificationTest[
  With[{g = CycleGraph[6]},
    {ArcheHalfLineQ[g, RandomArcheHalfLine[g, 1, 4]], Length[RandomArcheHalfLine[g, 1, 4, UpTo[9]]], RandomArcheHalfLine[g, 1, 4, 5]}],
  {True, 2, { }},
  TestID -> "RandomArcheHalfLine-count-contract"
]

(* ===== the pencil ===== *)

(* the pencil at O is the ray from O through O itself: every maximal geodesic out of O *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {pencil = RandomArcheHalfLine[g, 5, 5, All]},
    {ArcheMeasurement[g, ArcheHalfLine[5, 5], "Cardinality"], Length[pencil],
     AllTrue[pencil, First[#] === 5 && ArcheHalfLineQ[g, #] &],
     Sort[pencil] === Sort[Catenate[RandomArcheHalfLine[g, 5, #, All] & /@ AdjacencyList[g, 5]]]}],
  {8, 8, True, True},
  TestID -> "ArcheHalfLine-pencil-is-every-ray-from-the-origin"
]

VerificationTest[
  {Sort[RandomArcheHalfLine[PathGraph[Range[7]], 4, 4, All]],
   ArcheMeasurement[#1, ArcheHalfLine[#2, #2], "Cardinality"] & @@@
     {{PathGraph[Range[7]], 4}, {CycleGraph[6], 1}, {CycleGraph[7], 1}, {HypercubeGraph[3], 1}}},
  {{{4, 3, 2, 1}, {4, 5, 6, 7}}, {2, 2, 2, 6}},
  TestID -> "ArcheHalfLine-pencil-cardinality-small-fixtures"
]

VerificationTest[
  Length[RandomArcheHalfLine[HypercubeGraph[3], 1, 1, All]] === ArcheMeasurement[HypercubeGraph[3], ArcheHalfLine[1, 1], "Cardinality"],
  True,
  TestID -> "ArcheHalfLine-pencil-cardinality-agrees-with-enumeration-hypercube"
]

VerificationTest[
  With[{g = TorusGraph[{4, 5}]}, {rays = RandomArcheHalfLine[g, 1, 2, All]},
    {Sort[rays] === Sort[RandomArcheHalfLine[ g, ArcheHalfLine[1, 2], All ]], Length[rays],
     AllTrue[rays, ArcheHalfLineQ[g, #] &]}],
  {True, 6, True},
  TestID -> "RandomArcheHalfLine-agrees-with-the-graph-TorusGraph"
]

(* Identity preserves the first member in the old enumeration order. *)
VerificationTest[
  With[{g = CycleGraph[6], rays = RandomArcheHalfLine[CycleGraph[6], 1, 4, All]},
    RandomArcheHalfLine[g, 1, 4, "NextVertexFunction" -> Identity] === First[rays]],
  True,
  TestID -> "RandomArcheHalfLine-Identity-preserves-first-member"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    BlockRandom[RandomArcheHalfLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17] ===
      BlockRandom[RandomArcheHalfLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17] &&
    ArcheHalfLineQ[g, BlockRandom[RandomArcheHalfLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17]]],
  True,
  TestID -> "RandomArcheHalfLine-default-is-seeded-and-valid"
]

VerificationTest[
  Length @ DeleteDuplicates @ Table[
    BlockRandom[RandomArcheHalfLine[GridGraph[{4, 4}], 6, 7, RandomSeeding -> None ], RandomSeeding -> s],
    {s, 1, 8}] > 1,
  True,
  TestID -> "RandomArcheHalfLine-default-varies-across-seeds"
]

EndTestSection[]
