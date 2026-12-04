BeginTestSection["ProtoCircle"]

(* the shortest cycles of the band r <= d(c, v) <= s that separate c from beyond it, by brute force *)
bruteCircles[g_Graph, c_, rs_] :=
  Module[{dist, band, local, bandGraph, sepQ, found = {}},
    dist = AssociationThread[VertexList@g, GraphDistance[g, c]];
    band = Replace[rs, k : Except[_List] :> {k, k}];
    local = Subgraph[g, Select[VertexList@g, dist[#] <= Last@band + 1 &]];
    bandGraph = Subgraph[local, Select[VertexList@local, Max[1, First@band] <= dist[#] <= Last@band &]];
    sepQ = Function[cyc, AllTrue[VertexComponent[VertexDelete[local, cyc], c], dist[#] <= Last@band &]];
    Do[With[{cycles = Select[First /@ # & /@ FindCycle[bandGraph, {k}, All], sepQ]},
      If[cycles =!= {}, found = cycles; Break[]]], {k, 3, VertexCount@bandGraph}];
    found]

cycleSets[cycles_] := Sort[Sort /@ cycles]

(* the chains of the circle's graph, from the source x to its sink copy {x, 3/2}, read as cycles with the copy dropped, and without the
   representative finder (whose circle clause is the sweep) *)
circleChains[g_Graph, cir_, k_ : Infinity] :=
  Take[Catenate[Function[dag,
      Most /@ Catenate[FindPath[dag, #1, #2, Infinity, Replace[k, Infinity -> All]] & @@@
        Tuples[{Pick[VertexList@dag, VertexInDegree@dag, 0], Pick[VertexList@dag, VertexOutDegree@dag, 0]}]]] /@
    ProtoMeasurement[g, cir, "Graph"]], UpTo[k]]

(* Compare the complete carrier family to the independent length sweep. Cycles are
   unoriented; distinct Hamiltonian cycles can have the same vertex support. *)
canonicalCircle[ cycle_List ] :=
  First @ Sort @ Join[ NestList[ RotateLeft, cycle, Length[ cycle ] - 1 ],
    NestList[ RotateLeft, Reverse[ cycle ], Length[ cycle ] - 1 ] ]

circleReport[ graph_, center_, band_ ] :=
  With[ { object = ProtoCircle[ center, band ], swept = bruteCircles[ graph, center, band ] },
    { AllTrue[ ProtoMeasurement[ graph, object, "Graph" ], AcyclicGraphQ ],
      Sort[ canonicalCircle /@ circleChains[ graph, object ] ] === Sort[ canonicalCircle /@ swept ],
      ProtoMeasurement[ graph, object, "VertexDensity" ] === KeySort[ Counts[ Catenate[ swept ] ] ] } ]

VerificationTest[
  circleReport[GridGraph[{11, 11}], 61, {2, 4}],
  {True, True, True},
  TestID -> "ProtoCircle-grid-11-carrier-agrees-with-sweep"
]

VerificationTest[
  circleReport[GridGraph[{13, 13}], 85, {2, 5}],
  {True, True, True},
  TestID -> "ProtoCircle-grid-13-carrier-agrees-with-sweep"
]

VerificationTest[
  With[{g = TessellationNeighborhoodGraph[{3, 6}, 5]}, circleReport[g, First @ GraphCenter[g], {2, 2}]],
  {True, True, True},
  TestID -> "ProtoCircle-triangular-carrier-agrees-with-sweep"
]

VerificationTest[
  With[{g = TessellationNeighborhoodGraph[{6, 3}, 8]}, circleReport[g, First @ GraphCenter[g], #] & /@ {{2, 4}, {3, 5}, {4, 6}}],
  {{True, True, True}, {True, True, True}, {True, True, True}},
  TestID -> "ProtoCircle-hexagonal-carrier-agrees-with-sweep"
]

VerificationTest[
  SeedRandom[3]; With[{g = IndexGraph @ MeshConnectivityGraph[DelaunayMesh[RandomReal[1, {150, 2}]], 0]},
    circleReport[g, First @ GraphCenter[g], {2, 3}]],
  {True, True, True},
  TestID -> "ProtoCircle-delaunay-carrier-agrees-with-sweep"
]

VerificationTest[
  SeedRandom[3]; With[{g = IndexGraph @ MeshConnectivityGraph[DelaunayMesh[RandomReal[1, {150, 2}]], 0]},
    {circleReport[g, 91, {2, 3}], ProtoMeasurement[g, ProtoCircle[91, {2, 3}], "Cardinality"]}],
  {{True, True, True}, 40},
  TestID -> "ProtoCircle-off-center-delaunay-count"
]

(* ===== the triangular patch: the hexagonal ring of radius 2 is the one circle ===== *)

VerificationTest[
  With[{g = TessellationNeighborhoodGraph[{3, 6}, 5]}, {c = First @ GraphCenter[g]}, {cir = ProtoCircle[c, 2]},
    {ProtoMeasurement[g, cir, "Cardinality"], ProtoMeasurement[g, cir, "Length"],
     ProtoMeasurement[g, cir, "Faithful"],
     AllTrue[Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token ], token_ProtoSegment :> RandomProtoSegment[ g, token ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token ], token_ProtoCircle :> RandomProtoCircle[ g, token ], token_ProtoArc :> RandomProtoArc[ g, token ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token ], token_ProtoPlane :> RandomProtoPlane[ g, token ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token ], token_ProtoEllipse :> RandomProtoEllipse[ g, token ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], GraphDistance[g, c, #] == 2 &]}],
  {1, 12, True, True},
  TestID -> "ProtoCircle-triangular-hexagonal-ring"
]

(* the search sweeps the substrate and finds the same cycle, in its own rotation and direction *)
VerificationTest[
  With[{g = TessellationNeighborhoodGraph[{3, 6}, 5]}, {c = First @ GraphCenter[g]},
    {cir = ProtoCircle[c, 2]}, {swept = Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    cycleSets[circleChains[g, cir]] === cycleSets[swept] &&
    AllTrue[swept, ProtoMemberQ[g, cir, #] &]],
  True,
  TestID -> "ProtoCircle-search-finds-the-same-circle"
]

(* ===== the square grid: the level set is edgeless, so the circle needs a band ===== *)

VerificationTest[
  With[{g = GridGraph[{7, 7}]},
    {ProtoMeasurement[g, ProtoCircle[25, 3], "Cardinality"],
     ProtoMeasurement[g, ProtoCircle[25, {2, 3}], "Cardinality"] > 0,
     ProtoMeasurement[g, ProtoCircle[25, {2, 3}], "Length"]}],
  {0, True, 16},
  TestID -> "ProtoCircle-grid-needs-the-band"
]

(* the family is the brute-force family, on several bands *)
VerificationTest[
  With[{g = GridGraph[{7, 7}]},
    AllTrue[{{1, 2}, {2, 3}, {1, 3}, {2, 4}},
      rs |-> With[{cir = ProtoCircle[25, rs]},
        cycleSets[circleChains[g, cir]] === cycleSets[bruteCircles[g, 25, rs]] &&
        ProtoMeasurement[g, cir, "Cardinality"] == Length @ circleChains[g, cir]]]],
  True,
  TestID -> "ProtoCircle-equals-brute-force-on-the-grid"
]

(* ===== a band with sixteen circles: the counting DP against the enumeration ===== *)

VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ProtoCircle[61, {2, 4}]},
    {members = circleChains[g, cir]},
    {ProtoMeasurement[g, cir, "Cardinality"] == Length[members],
     ProtoMeasurement[g, cir, "Length"] == 16 && Union[Length /@ members] === {16},
     ProtoMeasurement[g, cir, "VertexDensity"] === KeySort @ Counts @ Catenate[members],
     Total @ ProtoMeasurement[g, cir, "EdgeDensity"] ==
       ProtoMeasurement[g, cir, "Length"] ProtoMeasurement[g, cir, "Cardinality"],
     ProtoMeasurement[g, cir, "CountingMeasure"] == Length @ Union @ Catenate[members]}],
  {True, True, True, True, True},
  TestID -> "ProtoCircle-densities-by-DP-equal-the-enumeration"
]

(* every member is a simple cycle of the band that separates the centre from beyond it *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ProtoCircle[61, {2, 4}]},
    AllTrue[circleChains[g, cir],
      cyc |-> DuplicateFreeQ[cyc] &&
        AllTrue[Partition[Append[cyc, First @ cyc], 2, 1], EdgeQ[g, UndirectedEdge @@ #] &] &&
        AllTrue[cyc, 2 <= GraphDistance[g, 61, #] <= 4 &] &&
        AllTrue[VertexComponent[VertexDelete[g, cyc], 61], GraphDistance[g, 61, #] <= 4 &] &&
        ProtoMemberQ[g, cir, cyc]]],
  True,
  TestID -> "ProtoCircle-members-are-separating-band-cycles"
]

(* the count fixes the mode, and a random draw is a member *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ProtoCircle[61, {2, 4}]},
    {members = Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, All, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, All, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, All, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, All, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, All, RandomSeeding -> None ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All, RandomSeeding -> None ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    SeedRandom[7];
    {Head @ Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], Length @ Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, 3, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, 3, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, 3, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, 3, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, 3, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, 3, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, 3, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, 3, RandomSeeding -> None ], token_ProtoBall :> { }, token_ProtoShell :> { }, token_ProtoSphere :> RandomProtoSphere[ g, token, 3, RandomSeeding -> None ], token_ProtoTube :> { }, token_ProtoCylinder :> { }, token_ProtoCone :> { }, token_ProtoSolidOfRevolution :> { }, token_ProtoBallHull :> { }, token_ProtoConvexHull :> { }, token_ProtoQuadric :> { }, token_ProtoWalk :> RandomProtoWalk[ g, token, 3, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, 3, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, 3, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ],
     Length @ Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, UpTo[1000], RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ],
     AllTrue[Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], MemberQ[members, #] &],
     Length @ DeleteDuplicates @ Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, UpTo[20], RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ] > 1}],
  {List, 3, 16, True, True},
  TestID -> "ProtoCircle-count-contract-and-random-draws"
]

(* ===== the hypercube: without a winding functional the banks are one-sided ===== *)

(* On Q4 the shortest separating cycles are the three subdivided Hamiltonian cycles of K4. *)
VerificationTest[
  With[{g = HypercubeGraph[4]}, {c = First @ VertexList[g]},
    {cir = ProtoCircle[c, {1, 2}]}, {swept = Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    {Length[circleChains[g, cir]], ProtoMeasurement[g, cir, "Faithful"], Length[swept], Union[Length /@ swept],
     AllTrue[swept, AllTrue[VertexComponent[VertexDelete[g, #], c], GraphDistance[g, c, #] <= 2 &] &]}],
  {3, True, 3, {8}, True},
  TestID -> "ProtoCircle-hypercube-has-no-winding-functional"
]

(* The sampler and the source-to-sink paths give the same three unoriented cycles. *)
VerificationTest[
  With[{g = HypercubeGraph[4]}, {c = First @ VertexList[g]}, {cir = ProtoCircle[c, {1, 2}]},
    {sweep = Sort[canonicalCircle /@ bruteCircles[g, c, {1, 2}]]},
    {Length[sweep], Sort[canonicalCircle /@ RandomProtoCircle[g, cir, All]] === sweep,
     Sort[canonicalCircle /@ circleChains[g, cir]] === sweep}],
  {3, True, True},
  TestID -> "NamedConstructionSampler-circle-is-the-sweep"
]

(* The truncated band at the rim carries no separating circle. *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ProtoCircle[6, {2, 4}]},
    {ProtoMeasurement[g, cir, "Graph"], ProtoMeasurement[g, cir, "Faithful"], Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]}],
  {{}, True, {}},
  TestID -> "ProtoCircle-one-sided-banks-off-an-annulus"
]

(* ===== the octagon: (W) holds and (T) fails ===== *)

octagonGraph[] := Graph[{
  "a" <-> "b", "b" <-> "c", "c" <-> "d", "d" <-> "e", "e" <-> "f", "f" <-> "g", "g" <-> "h", "h" <-> "a",
  "a" <-> "u", "u" <-> "c", "o" <-> "a", "o" <-> "e", "c" <-> "y",
  "e" <-> "j", "j" <-> "k", "k" <-> "z"}]

(* the same octagon drawn in the plane, its two outer vertices swapped, so that the automatic seam ends at the one beyond k and is (e, j, k) *)
octagonDrawn[] := Graph[{
  "a" <-> "b", "b" <-> "c", "c" <-> "d", "d" <-> "e", "e" <-> "f", "f" <-> "g", "g" <-> "h", "h" <-> "a",
  "a" <-> "u", "u" <-> "c", "o" <-> "a", "o" <-> "e", "c" <-> "z",
  "e" <-> "j", "j" <-> "k", "k" <-> "y"},
  VertexCoordinates -> {"a" -> {1, 0}, "b" -> {0.71, 0.71}, "c" -> {0, 1}, "d" -> {-0.71, 0.71}, "e" -> {-1, 0}, "f" -> {-0.71, -0.71},
    "g" -> {0, -1}, "h" -> {0.71, -0.71}, "u" -> {1.4, 1.4}, "o" -> {0, 0}, "z" -> {0, 1.8}, "j" -> {-1.6, 0}, "k" -> {-2.2, 0}, "y" -> {-2.8, 0}}]

(* Both octagon circles must survive a disconnected cut band and relabeling of the exterior. *)
VerificationTest[
  With[{g = octagonGraph[]}, {cir = ProtoCircle["o", {1, 3}]},
    {Length @ Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ],
     ProtoMeasurement[g, cir, "Cardinality"],
     ProtoMeasurement[g, cir, "Faithful"],
     AllTrue[circleChains[g, cir],
       cyc |-> Length[cyc] == 8 && AllTrue[VertexComponent[VertexDelete[g, cyc], "o"], GraphDistance[g, "o", #] <= 3 &]]}],
  {2, 2, True, True},
  TestID -> "ProtoCircle-octagon-disconnected-cut-band-keeps-both-circles"
]

(* The drawn octagon with the exterior labels swapped has exactly the same two circles. *)
VerificationTest[
  {circleReport[octagonDrawn[], "o", {1, 3}], ProtoMeasurement[octagonDrawn[], ProtoCircle["o", {1, 3}], {"Cardinality", "Length", "Faithful"}]},
  {{True, True, True}, <|"Cardinality" -> 2, "Length" -> 8, "Faithful" -> True|>},
  TestID -> "ProtoCircle-relabeled-octagon-agrees-with-the-sweep"
]

(* ===== degenerate bands and the inert head ===== *)

(* radius 0 is the centre alone, so the band is empty and there is nothing to separate *)
VerificationTest[
  ProtoMeasurement[GridGraph[{5, 5}], ProtoCircle[13, 0], {"Cardinality", "Faithful"}],
  <|"Cardinality" -> 0, "Faithful" -> True|>,
  TestID -> "ProtoCircle-radius-zero-is-empty"
]

(* a positional second argument is a radius, never a point: an integer vertex label is read as a radius,
   any other label leaves the head unmatched *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]},
    {ProtoMeasurement[g, ProtoCircle[61, 4], "Cardinality"], ProtoMeasurement[g, ProtoCircle[61, {4, 5}], "Length"],
     Head @ RandomProtoCircle[ g, ProtoCircle[61, "a"], All ],
     MatchQ[ProtoMeasurement[octagonGraph[], ProtoCircle["o", "a"], "Graph"], _ProtoMeasurement]}],
  {0, 32, RandomProtoCircle, True},
  TestID -> "ProtoCircle-second-argument-is-a-radius"
]

(* a band reaching the eccentricity has nothing beyond it, so no radial geodesic leaves it and the
   seam is empty, while separation is vacuous and the sweep still returns the shortest band cycles
   -- which is what Euclid I.1 draws on the Petersen graph *)
VerificationTest[
  With[{g = PetersenGraph[]},
    {Length[circleChains[g, ProtoCircle[1, 2]]],
     ProtoMeasurement[g, ProtoCircle[1, 2], "Faithful"],
     Length @ RandomProtoCircle[ g, ProtoCircle[1, 2], All ],
     Union[Length /@ RandomProtoCircle[ g, ProtoCircle[1, 2], All ]]}],
  {1, True, 1, {6}},
  TestID -> "ProtoCircle-a-band-with-nothing-beyond-it"
]

VerificationTest[
  {ProtoCircle[13, 2], ProtoCircle[13, {2, 3}]},
  {ProtoCircle[13, 2], ProtoCircle[13, {2, 3}]},
  TestID -> "ProtoCircle-without-a-graph-stays-inert"
]

(* Each carrier opens its cycles at a substrate vertex and closes them on a distinct copy. *)
VerificationTest[
  AllTrue[Catenate @ {ProtoMeasurement[GridGraph[{11, 11}], ProtoCircle[61, {2, 4}], "Graph"],
      ProtoMeasurement[octagonGraph[], ProtoCircle["o", {1, 3}], "Graph"]},
    dag |-> AcyclicGraphQ[dag] && DirectedGraphQ[dag] &&
      Count[VertexInDegree[dag], 0] == 1 && Count[VertexOutDegree[dag], 0] == 1 &&
      First @ Pick[VertexList@dag, VertexOutDegree@dag, 0] === {First @ Pick[VertexList@dag, VertexInDegree@dag, 0], 3/2}],
  True,
  TestID -> "ProtoCircle-graph-closes-on-a-copy-of-the-source"
]

(* ===== the family against the search and the brute force ===== *)

VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ProtoCircle[61, {2, 4}]},
    {brute = cycleSets[bruteCircles[g, 61, {2, 4}]]},
    {Length[brute], cycleSets[Replace[ cir, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]] === brute,
     cycleSets[circleChains[g, cir]] === brute}],
  {16, True, True},
  TestID -> "ProtoCircle-search-graph-and-brute-force-agree"
]

(* widening the band keeps the least circumference *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]},
    ProtoMeasurement[g, ProtoCircle[61, #], "Length"] & /@ {{2, 3}, {2, 4}}],
  {16, 16},
  TestID -> "ProtoCircle-Length-is-the-least-circumference"
]

(* the edge into the sink copy is read as the closing edge u -> x *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ProtoCircle[61, {2, 4}]},
    ProtoMeasurement[g, cir, "EdgeDensity"] ===
      KeySort @ Counts @ Catenate[Apply[DirectedEdge, Partition[#, 2, 1, 1], {1}] & /@ circleChains[g, cir]]],
  True,
  TestID -> "ProtoCircle-EdgeDensity-equals-the-enumeration"
]

(* ===== the same family on a larger substrate ===== *)

VerificationTest[
  ProtoMeasurement[GridGraph[{25, 25}], ProtoCircle[313, {2, 4}], "Cardinality"],
  16,
  TestID -> "ProtoCircle-counts-the-same-band-on-a-larger-substrate"
]

VerificationTest[
  With[{g = GridGraph[{25, 25}]}, {cycles = circleChains[g, ProtoCircle[313, {2, 4}], 5]},
    {Length[cycles], Union[Length /@ cycles],
     AllTrue[cycles, cyc |-> DuplicateFreeQ[cyc] &&
       AllTrue[Partition[Append[cyc, First @ cyc], 2, 1], EdgeQ[g, UndirectedEdge @@ #] &]]}],
  {5, {16}, True},
  TestID -> "ProtoCircle-carriers-open-valid-cycles"
]

(* a cycle graph's band carries no separating cycle *)
VerificationTest[
  {bruteCircles[CycleGraph[6], 1, {1, 2}],
   RandomProtoCircle[ CycleGraph[6], ProtoCircle[1, {1, 2}], All ]},
  {{}, {}},
  TestID -> "NamedConstructionSampler-circle-empty-family-is-quiet"
]

VerificationTest[
  With[{band = Range[2,5]}, {g = Graph[Range[6], Join[UndirectedEdge @@@ Subsets[band, {2}],
      UndirectedEdge[1,#]& /@ band, UndirectedEdge[6,#]& /@ band]], object = ProtoCircle[1,1]},
    {circleReport[g,1,1], ProtoMeasurement[g,object,"Cardinality"],
     ProtoMeasurement[g,object,"VertexDensity"], Total[ProtoMeasurement[g,object,"EdgeDensity"]],
     ProtoMemberQ[g,object,{2,3,4,5}], ProtoMemberQ[g,object,{2,3,4}]}],
  {{True,True,True},3,<|2->3,3->3,4->3,5->3|>,12,True,False},
  TestID -> "ProtoCircle-K4-band-with-exterior-retains-all-three-Hamiltonian-cycles"
]

VerificationTest[
  With[{g = CompleteGraph[4], object = ProtoCircle[1,1]},
    {circleReport[g,1,1], ProtoMeasurement[g,object,"Cardinality"], ProtoMemberQ[g,object,{2,3,4}]}],
  {{True,True,True},1,True},
  TestID -> "ProtoCircle-vacuous-separation-retains-shortest-band-cycle"
]

VerificationTest[
  With[ { band = Range[ 2, 5 ] },
    { edges = Join[ UndirectedEdge @@@ Subsets[ band, { 2 } ],
        UndirectedEdge[ 1, # ] & /@ band, UndirectedEdge[ 6, # ] & /@ band ] },
    { graph = Graph[ Range[ 6 ], edges, EdgeWeight -> Join[ ConstantArray[ 1, 10 ], ConstantArray[ 3, 4 ] ] ] },
    ProtoMeasurement[ graph, ProtoCircle[ 1, 1 ], { "Cardinality", "Length" } ] ],
  <| "Cardinality" -> 3, "Length" -> 4 |>,
  TestID -> "ProtoCircle-checks-first-exterior-neighbours-at-any-weighted-distance"
]

EndTestSection[]
