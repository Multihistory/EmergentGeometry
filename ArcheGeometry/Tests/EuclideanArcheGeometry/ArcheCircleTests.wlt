BeginTestSection["ArcheCircle"]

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
    ArcheMeasurement[g, cir, "Graph"]], UpTo[k]]

(* the oracle: the unrolled band built with the banks read off the plane drawing, which the kernel never reads, and the chain count of each of
   its atoms of least length before projection, as {seam vertex, count} *)
drawnAtomCounts[g_Graph, c_, rs_] :=
  Module[{dist, coords, local, band, radial, seam, angle, bank, onSeam, lift, cover, atoms},
    dist = AssociationThread[VertexList@g, GraphDistance[g, c]];
    coords = AssociationThread[VertexList@g, GraphEmbedding@g];
    local = Subgraph[g, Select[VertexList@g, dist[#] <= Last@rs + 1 &]];
    band = Subgraph[local, Select[VertexList@local, First@rs <= dist[#] <= Last@rs &]];
    radial = FindShortestPath[local, c, First@SortBy[Select[VertexList@local, dist[#] > Last@rs &], dist]];
    seam = Select[radial, First@rs <= dist[#] <= Last@rs &];
    angle = {x, w} |-> ArcTan @@ (coords[w] - coords[x]);
    bank = Association@Flatten@Table[
      With[{i = First@FirstPosition[radial, x]},
        {x, w} -> If[Mod[angle[x, w] - angle[x, radial[[i + 1]]], 2 Pi] < Mod[angle[x, radial[[i - 1]]] - angle[x, radial[[i + 1]]], 2 Pi], 1, -1]],
      {x, seam}, {w, Complement[AdjacencyList[band, x], seam]}];
    onSeam = AssociationThread[seam, True];
    lift = {a, b, n} |-> Switch[{TrueQ@onSeam[a], TrueQ@onSeam[b]},
      {False, False}, {a, n} <-> {b, n},
      {True, True}, {a, n + 1/2} <-> {b, n + 1/2},
      {True, False}, {b, n + (1 + bank[{a, b}])/2} <-> {a, n + 1/2},
      {False, True}, {a, n + (1 + bank[{b, a}])/2} <-> {b, n + 1/2}];
    cover = Graph@Flatten@Table[lift[First@e, Last@e, n], {e, EdgeList@band}, {n, Range[-3, 4]}];
    atoms = Table[
      With[{cut = VertexDelete[cover, Select[VertexList@cover, MemberQ[Take[seam, i - 1], First@#] &]], s = {seam[[i]], 1/2}, t = {seam[[i]], 3/2}},
        If[VertexQ[cut, s] && VertexQ[cut, t] && GraphDistance[cut, s, t] < Infinity,
          {seam[[i]], GraphDistance[cut, s, t], Length@FindPath[cut, s, t, {GraphDistance[cut, s, t]}, All]}, Nothing]],
      {i, Length@seam}];
    {#[[1]], #[[3]]} & /@ Select[atoms, #[[2]] == Min[atoms[[All, 2]]] &]]

(* every projected atom is a DAG from its seam vertex x to the copy {x, 3/2} with as many chains as the atom of the drawn cover (measured on
   every fixture, not proved); its chains are the sweep's circles and its density the sweep's *)
unrolledReport[g_Graph, c_, rs_] :=
  With[{cir = ArcheCircle[c, rs]}, {dags = ArcheMeasurement[g, cir, "Graph"], swept = Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    {AllTrue[dags, AcyclicGraphQ] &&
       Sort[Function[dag, With[{s = First@Pick[VertexList@dag, VertexInDegree@dag, 0], t = First@Pick[VertexList@dag, VertexOutDegree@dag, 0]},
         If[t === {s, 3/2}, {s, Length@FindPath[dag, s, t, Infinity, All]}, {}]]] /@ dags] === Sort[drawnAtomCounts[g, c, rs]],
     swept =!= {} && cycleSets[circleChains[g, cir]] === cycleSets[swept],
     ArcheMeasurement[g, cir, "VertexDensity"] === KeySort@Counts@Catenate[swept]}]

(* ===== the unrolled band against the drawn cover and the sweep, one fixture each ===== *)

VerificationTest[
  unrolledReport[GridGraph[{11, 11}], 61, {2, 4}],
  {True, True, True},
  TestID -> "ArcheCircle-unrolled-grid-11"
]

VerificationTest[
  unrolledReport[GridGraph[{13, 13}], 85, {2, 5}],
  {True, True, True},
  TestID -> "ArcheCircle-unrolled-grid-13"
]

VerificationTest[
  With[{g = TessellationNeighborhoodGraph[{3, 6}, 5]}, unrolledReport[g, First @ GraphCenter[g], {2, 2}]],
  {True, True, True},
  TestID -> "ArcheCircle-unrolled-triangular"
]

(* a vertex of the hexagonal tiling has one neighbour off the seam, so each seam vertex sees one bank, and the seam as a whole both *)
VerificationTest[
  With[{g = TessellationNeighborhoodGraph[{6, 3}, 8]}, unrolledReport[g, First @ GraphCenter[g], #] & /@ {{2, 4}, {3, 5}, {4, 6}}],
  {{True, True, True}, {True, True, True}, {True, True, True}},
  TestID -> "ArcheCircle-unrolled-hexagonal"
]

VerificationTest[
  SeedRandom[3]; With[{g = IndexGraph @ MeshConnectivityGraph[DelaunayMesh[RandomReal[1, {150, 2}]], 0]},
    unrolledReport[g, First @ GraphCenter[g], {2, 3}]],
  {True, True, True},
  TestID -> "ArcheCircle-unrolled-delaunay"
]

(* off the centre of the same substrate the circles split over two atoms, 30 at the first seam vertex and 10 at the second *)
VerificationTest[
  SeedRandom[3]; With[{g = IndexGraph @ MeshConnectivityGraph[DelaunayMesh[RandomReal[1, {150, 2}]], 0]},
    {unrolledReport[g, 91, {2, 3}], Sort[Last /@ drawnAtomCounts[g, 91, {2, 3}]]}],
  {{True, True, True}, {10, 30}},
  TestID -> "ArcheCircle-unrolled-delaunay-two-atoms"
]

(* ===== the triangular patch: the hexagonal ring of radius 2 is the one circle ===== *)

VerificationTest[
  Replace[
    With[{g = TessellationNeighborhoodGraph[{3, 6}, 5]}, {c = First @ GraphCenter[g]}, {cir = ArcheCircle[c, 2]},
    {ArcheMeasurement[g, cir, "Cardinality"], ArcheMeasurement[g, cir, "Length"],
     ArcheMeasurement[g, cir, "Faithful"],
     AllTrue[Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token ], token_ArcheSegment :> RandomArcheSegment[ g, token ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token ], token_ArcheCircle :> RandomArcheCircle[ g, token ], token_ArcheArc :> RandomArcheArc[ g, token ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token ], token_ArchePlane :> RandomArchePlane[ g, token ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token ], token_ArcheEllipse :> RandomArcheEllipse[ g, token ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], GraphDistance[g, c, #] == 2 &]}],
    HoldPattern[ ArcheMeasurement[ _Graph, _, "Faithful" ] ] :> Missing[ "NotCertified" ], { 0, Infinity } ],
  {1, 12, Missing[ "NotCertified" ], True},
  TestID -> "ArcheCircle-triangular-hexagonal-ring"
]

(* the search sweeps the substrate and finds the same cycle, in its own rotation and direction *)
VerificationTest[
  With[{g = TessellationNeighborhoodGraph[{3, 6}, 5]}, {c = First @ GraphCenter[g]},
    {cir = ArcheCircle[c, 2]}, {swept = Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    cycleSets[circleChains[g, cir]] === cycleSets[swept] &&
    AllTrue[swept, ArcheMemberQ[g, cir, #] &]],
  True,
  TestID -> "ArcheCircle-search-finds-the-same-circle"
]

(* ===== the square grid: the level set is edgeless, so the circle needs a band ===== *)

VerificationTest[
  With[{g = GridGraph[{7, 7}]},
    {ArcheMeasurement[g, ArcheCircle[25, 3], "Cardinality"],
     ArcheMeasurement[g, ArcheCircle[25, {2, 3}], "Cardinality"] > 0,
     ArcheMeasurement[g, ArcheCircle[25, {2, 3}], "Length"]}],
  {0, True, 16},
  TestID -> "ArcheCircle-grid-needs-the-band"
]

(* the family is the brute-force family, on several bands *)
VerificationTest[
  With[{g = GridGraph[{7, 7}]},
    AllTrue[{{1, 2}, {2, 3}, {1, 3}, {2, 4}},
      rs |-> With[{cir = ArcheCircle[25, rs]},
        cycleSets[circleChains[g, cir]] === cycleSets[bruteCircles[g, 25, rs]] &&
        ArcheMeasurement[g, cir, "Cardinality"] == Length @ circleChains[g, cir]]]],
  True,
  TestID -> "ArcheCircle-equals-brute-force-on-the-grid"
]

(* ===== a band with sixteen circles: the counting DP against the enumeration ===== *)

VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ArcheCircle[61, {2, 4}]},
    {members = circleChains[g, cir]},
    {ArcheMeasurement[g, cir, "Cardinality"] == Length[members],
     ArcheMeasurement[g, cir, "Length"] == 16 && Union[Length /@ members] === {16},
     ArcheMeasurement[g, cir, "VertexDensity"] === KeySort @ Counts @ Catenate[members],
     Total @ ArcheMeasurement[g, cir, "EdgeDensity"] ==
       ArcheMeasurement[g, cir, "Length"] ArcheMeasurement[g, cir, "Cardinality"],
     ArcheMeasurement[g, cir, "CountingMeasure"] == Length @ Union @ Catenate[members]}],
  {True, True, True, True, True},
  TestID -> "ArcheCircle-densities-by-DP-equal-the-enumeration"
]

(* every member is a simple cycle of the band that separates the centre from beyond it *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ArcheCircle[61, {2, 4}]},
    AllTrue[circleChains[g, cir],
      cyc |-> DuplicateFreeQ[cyc] &&
        AllTrue[Partition[Append[cyc, First @ cyc], 2, 1], EdgeQ[g, UndirectedEdge @@ #] &] &&
        AllTrue[cyc, 2 <= GraphDistance[g, 61, #] <= 4 &] &&
        AllTrue[VertexComponent[VertexDelete[g, cyc], 61], GraphDistance[g, 61, #] <= 4 &] &&
        ArcheMemberQ[g, cir, cyc]]],
  True,
  TestID -> "ArcheCircle-members-are-separating-band-cycles"
]

(* the count fixes the mode, and a random draw is a member *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ArcheCircle[61, {2, 4}]},
    {members = Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, All, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, All, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, All, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, All, RandomSeeding -> None ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All, RandomSeeding -> None ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    SeedRandom[7];
    {Head @ Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, RandomSeeding -> None ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token, RandomSeeding -> None ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], Length @ Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, 3, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, 3, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, 3, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, 3, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, 3, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, 3, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, 3, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, 3, RandomSeeding -> None ], token_ArcheBall :> { }, token_ArcheShell :> { }, token_ArcheSphere :> RandomArcheSphere[ g, token, 3, RandomSeeding -> None ], token_ArcheTube :> { }, token_ArcheCylinder :> { }, token_ArcheCone :> { }, token_ArcheSolidOfRevolution :> { }, token_ArcheBallHull :> { }, token_ArcheConvexHull :> { }, token_ArcheQuadric :> { }, token_ArcheWalk :> RandomArcheWalk[ g, token, 3, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, 3, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, 3, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ],
     Length @ Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, UpTo[1000], RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ],
     AllTrue[Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, UpTo[20], RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], MemberQ[members, #] &],
     Length @ DeleteDuplicates @ Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, UpTo[20], RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, UpTo[20], RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ] > 1}],
  {List, 3, 16, True, True},
  TestID -> "ArcheCircle-count-contract-and-random-draws"
]

(* ===== the hypercube: without a winding functional the banks are one-sided ===== *)

(* Q4 with the band (1, 2) has three circles, the subdivided Hamiltonian cycles of K4, and no winding functional; the cut band is connected
   but every neighbour of the seam lies on one bank, so the cover has no atom and every necklace of the seam is a subdivided triangle,
   which does not separate: the graph is empty, "Faithful" is False, and the sweep finds all three (design Ex. q4) *)
VerificationTest[
  With[{g = HypercubeGraph[4]}, {c = First @ VertexList[g]},
    {cir = ArcheCircle[c, {1, 2}]}, {swept = Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    {ArcheMeasurement[g, cir, "Graph"], ArcheMeasurement[g, cir, "Faithful"], Length[swept], Union[Length /@ swept],
     AllTrue[swept, AllTrue[VertexComponent[VertexDelete[g, #], c], GraphDistance[g, c, #] <= 2 &] &]}],
  {{}, False, 3, {8}, True},
  TestID -> "ArcheCircle-hypercube-has-no-winding-functional"
]

(* the representative finder reads the circle by the sweep, so it finds the three circles the graph misses *)
VerificationTest[
  With[{g = HypercubeGraph[4]}, {c = First @ VertexList[g]}, {cir = ArcheCircle[c, {1, 2}]},
    {Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ] === bruteCircles[g, c, {1, 2}],
     Length @ Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], circleChains[g, cir]}],
  {True, 3, {}},
  TestID -> "NamedConstructionSampler-circle-is-the-sweep"
]

(* a band cut through on the rim of the grid is not an annulus: its banks are one-sided too, and "Faithful" is False although neither the
   graph nor the sweep has a circle *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ArcheCircle[6, {2, 4}]},
    {ArcheMeasurement[g, cir, "Graph"], ArcheMeasurement[g, cir, "Faithful"], Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]}],
  {{}, False, {}},
  TestID -> "ArcheCircle-one-sided-banks-off-an-annulus"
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

(* the band (1, 3) has two circles, both through a and e.  The automatic seam is (a, b, c), whose cut band is disconnected, u hanging at a and c;
   the graph is then the necklaces, which carry one of the circles, and what they carry separates (design Ex. octagon) *)
VerificationTest[
  Replace[
    With[{g = octagonGraph[]}, {cir = ArcheCircle["o", {1, 3}]},
    {Length @ Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ],
     ArcheMeasurement[g, cir, "Cardinality"],
     ArcheMeasurement[g, cir, "Faithful"],
     AllTrue[circleChains[g, cir],
       cyc |-> Length[cyc] == 8 && AllTrue[VertexComponent[VertexDelete[g, cyc], "o"], GraphDistance[g, "o", #] <= 3 &]]}],
    HoldPattern[ ArcheMeasurement[ _Graph, _, "Faithful" ] ] :> Missing[ "NotCertified" ], { 0, Infinity } ],
  {2, 1, Missing[ "NotCertified" ], True},
  TestID -> "ArcheCircle-octagon-disconnected-cut-band-gives-the-necklaces"
]

(* on the seam (e, j, k) the cut band is connected, and the one atom at e carries both circles, the one that meets the seam (a, b, c) twice
   included *)
VerificationTest[
  Replace[
    {unrolledReport[octagonDrawn[], "o", {1, 3}], ArcheMeasurement[octagonDrawn[], ArcheCircle["o", {1, 3}], {"Cardinality", "Length", "Faithful"}]},
    HoldPattern[ ArcheMeasurement[ _Graph, _, "Faithful" ] ] :> Missing[ "NotCertified" ], { 0, Infinity } ],
  {{True, True, True}, <|"Cardinality" -> 2, "Length" -> 8, "Faithful" -> Missing[ "NotCertified" ]|>},
  TestID -> "ArcheCircle-octagon-seam-through-e-agrees-with-the-sweep"
]

(* ===== degenerate bands and the inert head ===== *)

(* radius 0 is the centre alone, so the band is empty and there is nothing to separate *)
VerificationTest[
  Replace[
    ArcheMeasurement[GridGraph[{5, 5}], ArcheCircle[13, 0], {"Cardinality", "Faithful"}],
    HoldPattern[ ArcheMeasurement[ _Graph, _, "Faithful" ] ] :> Missing[ "NotCertified" ], { 0, Infinity } ],
  <|"Cardinality" -> 0, "Faithful" -> Missing[ "NotCertified" ]|>,
  TestID -> "ArcheCircle-radius-zero-is-empty"
]

(* a positional second argument is a radius, never a point: an integer vertex label is read as a radius,
   any other label leaves the head unmatched *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]},
    {ArcheMeasurement[g, ArcheCircle[61, 4], "Cardinality"], ArcheMeasurement[g, ArcheCircle[61, {4, 5}], "Length"],
     Head @ RandomArcheCircle[ g, ArcheCircle[61, "a"], All ],
     MatchQ[ArcheMeasurement[octagonGraph[], ArcheCircle["o", "a"], "Graph"], _ArcheMeasurement]}],
  {0, 32, RandomArcheCircle, True},
  TestID -> "ArcheCircle-second-argument-is-a-radius"
]

(* a band reaching the eccentricity has nothing beyond it, so no radial geodesic leaves it and the
   seam is empty, while separation is vacuous and the sweep still returns the shortest band cycles
   -- which is what Euclid I.1 draws on the Petersen graph *)
VerificationTest[
  Replace[
    With[{g = PetersenGraph[]},
    {circleChains[g, ArcheCircle[1, 2]],
     ArcheMeasurement[g, ArcheCircle[1, 2], "Faithful"],
     Length @ RandomArcheCircle[ g, ArcheCircle[1, 2], All ],
     Union[Length /@ RandomArcheCircle[ g, ArcheCircle[1, 2], All ]]}],
    HoldPattern[ ArcheMeasurement[ _Graph, _, "Faithful" ] ] :> Missing[ "NotCertified" ], { 0, Infinity } ],
  {{}, Missing[ "NotCertified" ], 1, {6}},
  TestID -> "ArcheCircle-a-band-with-nothing-beyond-it"
]

VerificationTest[
  {ArcheCircle[13, 2], ArcheCircle[13, {2, 3}]},
  {ArcheCircle[13, 2], ArcheCircle[13, {2, 3}]},
  TestID -> "ArcheCircle-without-a-graph-stays-inert"
]

(* an atom, and a necklace alike, is a DAG from a seam vertex x to its copy {x, 3/2}, its chains the circles as closed walks *)
VerificationTest[
  AllTrue[Catenate @ {ArcheMeasurement[GridGraph[{11, 11}], ArcheCircle[61, {2, 4}], "Graph"],
      ArcheMeasurement[octagonGraph[], ArcheCircle["o", {1, 3}], "Graph"]},
    dag |-> AcyclicGraphQ[dag] && DirectedGraphQ[dag] &&
      Count[VertexInDegree[dag], 0] == 1 && Count[VertexOutDegree[dag], 0] == 1 &&
      First @ Pick[VertexList@dag, VertexOutDegree@dag, 0] === {First @ Pick[VertexList@dag, VertexInDegree@dag, 0], 3/2}],
  True,
  TestID -> "ArcheCircle-graph-closes-on-a-copy-of-the-source"
]

(* ===== the family against the search and the brute force ===== *)

VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ArcheCircle[61, {2, 4}]},
    {brute = cycleSets[bruteCircles[g, 61, {2, 4}]]},
    {Length[brute], cycleSets[Replace[ cir, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]] === brute,
     cycleSets[circleChains[g, cir]] === brute}],
  {16, True, True},
  TestID -> "ArcheCircle-search-graph-and-brute-force-agree"
]

(* widening the band keeps the least circumference *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]},
    ArcheMeasurement[g, ArcheCircle[61, #], "Length"] & /@ {{2, 3}, {2, 4}}],
  {16, 16},
  TestID -> "ArcheCircle-Length-is-the-least-circumference"
]

(* the edge into the sink copy is read as the closing edge u -> x *)
VerificationTest[
  With[{g = GridGraph[{11, 11}]}, {cir = ArcheCircle[61, {2, 4}]},
    ArcheMeasurement[g, cir, "EdgeDensity"] ===
      KeySort @ Counts @ Catenate[Apply[DirectedEdge, Partition[#, 2, 1, 1], {1}] & /@ circleChains[g, cir]]],
  True,
  TestID -> "ArcheCircle-EdgeDensity-equals-the-enumeration"
]

(* ===== a family too large to list ===== *)

(* the circle of the band (5, 9) factors into four independent quadrant arcs of 41 choices each *)
VerificationTest[
  ArcheMeasurement[GridGraph[{25, 25}], ArcheCircle[313, {5, 9}], "Cardinality"],
  41^4,
  TestID -> "ArcheCircle-counts-an-unenumerable-family"
]

VerificationTest[
  With[{g = GridGraph[{25, 25}]}, {cycles = circleChains[g, ArcheCircle[313, {5, 9}], 5]},
    {Length[cycles], Union[Length /@ cycles],
     AllTrue[cycles, cyc |-> DuplicateFreeQ[cyc] &&
       AllTrue[Partition[Append[cyc, First @ cyc], 2, 1], EdgeQ[g, UndirectedEdge @@ #] &]]}],
  {5, {40}, True},
  TestID -> "ArcheCircle-bounded-count-is-lazy"
]

(* a cycle graph's band carries no separating cycle *)
VerificationTest[
  {bruteCircles[CycleGraph[6], 1, {1, 2}],
   RandomArcheCircle[ CycleGraph[6], ArcheCircle[1, {1, 2}], All ]},
  {{}, {}},
  TestID -> "NamedConstructionSampler-circle-empty-family-is-quiet"
]

EndTestSection[]
