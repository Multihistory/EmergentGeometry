BeginTestSection["ProtoInfiniteLine"]

(* ===== the head is inert ===== *)

VerificationTest[
  {ProtoInfiniteLine[1, 2], ProtoInfiniteLine[{1, 2, 3}]},
  {ProtoInfiniteLine[1, 2], ProtoInfiniteLine[{1, 2, 3}]},
  TestID -> "ProtoInfiniteLine-head-is-inert"
]

(* ===== the graph is the List of atoms ===== *)

(* one atom per compatible maximal end pair: K(a, b) = I(a, p) + I(p, q) + I(q, b), source a, sink b *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {atoms = ProtoMeasurement[g, ProtoInfiniteLine[4, 5], "Graph"]},
    {Head[atoms], Length[atoms],
     Pick[VertexList[#], VertexInDegree[#], 0] & /@ atoms,
     Pick[VertexList[#], VertexOutDegree[#], 0] & /@ atoms,
     AllTrue[atoms, dag |-> AllTrue[EdgeList[dag],
       GraphDistance[g, First[Pick[VertexList[dag], VertexInDegree[dag], 0]], Last[#]] ==
       GraphDistance[g, First[Pick[VertexList[dag], VertexInDegree[dag], 0]], First[#]] + 1 &]]}],
  {List, 2, {{1}, {7}}, {{9}, {3}}, True},
  TestID -> "ProtoInfiniteLine-graph-is-the-list-of-atoms"
]

(* the atoms are exactly the compatible maximal end pairs, against a brute-force sweep of V x V *)
VerificationTest[
  AllTrue[
    {{CycleGraph[6], 1, 2}, {GridGraph[{3, 3}], 4, 5}, {PetersenGraph[], 1, 2}, {HypercubeGraph[3], 1, 2}},
    Apply[{g, p, q} |->
      With[{d = GraphDistance[g, p, q]},
        Sort[{First[Pick[VertexList[#], VertexInDegree[#], 0]],
              First[Pick[VertexList[#], VertexOutDegree[#], 0]]} & /@
            ProtoMeasurement[g, ProtoInfiniteLine[p, q], "Graph"]] ===
        Sort[Select[Tuples[{VertexList[g], VertexList[g]}],
          Apply[{a, b} |->
            GraphDistance[g, a, b] == GraphDistance[g, a, p] + d + GraphDistance[g, q, b] &&
            NoneTrue[AdjacencyList[g, a], GraphDistance[g, #, b] > GraphDistance[g, a, b] &] &&
            NoneTrue[AdjacencyList[g, b], GraphDistance[g, a, #] > GraphDistance[g, a, b] &]]]]]]],
  True,
  TestID -> "ProtoInfiniteLine-atoms-are-the-compatible-maximal-end-pairs"
]

(* ===== the members ===== *)

(* against a brute-force enumeration of every inextensible geodesic through p and then q *)
VerificationTest[
  AllTrue[
    {{CycleGraph[6], 1, 2}, {GridGraph[{3, 3}], 4, 5}, {GridGraph[{4, 4}], 6, 7},
     {PetersenGraph[], 1, 2}, {HypercubeGraph[3], 1, 2}, {PathGraph[Range[5]], 2, 3}},
    Apply[{g, p, q} |->
      Sort[RandomProtoInfiniteLine[ g, ProtoInfiniteLine[p, q], All ]] === Sort[Select[
        Catenate[Catenate[Table[FindPath[g, a, b, {GraphDistance[g, a, b]}, All],
            {a, VertexList[g]}, {b, DeleteCases[VertexList[g], a]}]]],
        path |-> MemberQ[path, p] && MemberQ[path, q] &&
          First[FirstPosition[path, p]] < First[FirstPosition[path, q]] &&
          NoneTrue[AdjacencyList[g, First[path]], GraphDistance[g, #, Last[path]] == Length[path] &] &&
          NoneTrue[AdjacencyList[g, Last[path]], GraphDistance[g, First[path], #] == Length[path] &]]]]],
  True,
  TestID -> "ProtoInfiniteLine-members-equal-the-brute-force-class"
]

(* every member is a line *)
VerificationTest[
  AllTrue[
    {PathGraph[Range[7]], CycleGraph[7], GridGraph[{3, 3}], PetersenGraph[], HypercubeGraph[3]},
    g |-> AllTrue[Join[List @@@ EdgeList[g], Reverse /@ List @@@ EdgeList[g]],
      pair |-> AllTrue[Replace[ ProtoInfiniteLine @@ pair, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], ProtoInfiniteLineQ[g, #] &]]],
  True,
  TestID -> "ProtoInfiniteLine-members-satisfy-ProtoInfiniteLineQ-on-the-spread-table"
]

(* the C_6 through {1, 2} has three lines, not four (design Thm. line) *)
VerificationTest[
  With[{g = CycleGraph[6]}, {atoms = ProtoMeasurement[g, ProtoInfiniteLine[1, 2], "Graph"]},
    {Length[atoms], Sort[RandomProtoInfiniteLine[ g, ProtoInfiniteLine[1, 2], All ]],
     ProtoMeasurement[g, ProtoInfiniteLine[1, 2], "Cardinality"], ProtoMeasurement[g, ProtoInfiniteLine[1, 2], "Length"]}],
  {3, {{1, 2, 3, 4}, {5, 6, 1, 2}, {6, 1, 2, 3}}, 3, 3},
  TestID -> "ProtoInfiniteLine-C6-three-lines"
]

(* the union of the atoms is not faithful: it carries the chain 5,6,1,2,3,4 while d(5, 4) == 1 *)
VerificationTest[
  With[{g = CycleGraph[6]}, {atoms = ProtoMeasurement[g, ProtoInfiniteLine[1, 2], "Graph"]},
    {union = Graph[Union @@ (VertexList /@ atoms), Union @@ (EdgeList /@ atoms)]},
    {MemberQ[FindPath[union, 5, 4, Infinity, All], {5, 6, 1, 2, 3, 4}],
     GraphDistance[g, 5, 4],
     ProtoMemberQ[g, ProtoInfiniteLine[1, 2], {5, 6, 1, 2, 3, 4}]}],
  {True, 1, False},
  TestID -> "ProtoInfiniteLine-C6-the-union-of-the-atoms-is-not-faithful"
]

(* ===== the counts add across the atoms ===== *)

VerificationTest[
  AllTrue[
    {{CycleGraph[6], 1, 2}, {GridGraph[{3, 3}], 4, 5}, {GridGraph[{4, 4}], 6, 7},
     {PetersenGraph[], 1, 2}, {HypercubeGraph[3], 1, 2}},
    Apply[{g, p, q} |->
      ProtoMeasurement[g, ProtoInfiniteLine[p, q], "Cardinality"] === Length[RandomProtoInfiniteLine[ g, ProtoInfiniteLine[p, q], All ]]]],
  True,
  TestID -> "ProtoInfiniteLine-Cardinality-adds-across-the-atoms"
]

VerificationTest[
  AllTrue[
    {{GridGraph[{3, 3}], 4, 5}, {GridGraph[{4, 4}], 6, 7}, {PetersenGraph[], 1, 2}, {HypercubeGraph[3], 1, 2}},
    Apply[{g, p, q} |->
      ProtoMeasurement[g, ProtoInfiniteLine[p, q], "VertexDensity"] ===
        KeySort[Counts[Catenate[RandomProtoInfiniteLine[ g, ProtoInfiniteLine[p, q], All ]]]]]],
  True,
  TestID -> "ProtoInfiniteLine-VertexDensity-counts-the-members-through-each-vertex"
]

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {ProtoMeasurement[g, ProtoInfiniteLine[4, 5], "Length"],
     ProtoMeasurement[g, ProtoInfiniteLine[1, 5], "Length"],
     ProtoMeasurement[g, ProtoInfiniteLine[4, 5], "Faithful"],
     ProtoMeasurement[g, ProtoInfiniteLine[4, 5], "CountingMeasure"]}],
  {4, 4, True, 9},
  TestID -> "ProtoInfiniteLine-Length-Faithful-CountingMeasure"
]

(* ===== RandomProtoInfiniteLine: the independent search ===== *)

VerificationTest[
  AllTrue[
    {{CycleGraph[6], 1, 2}, {GridGraph[{3, 3}], 4, 5}, {GridGraph[{4, 4}], 6, 7},
     {PetersenGraph[], 1, 2}, {HypercubeGraph[3], 1, 2}, {PathGraph[Range[7]], 4, 5}},
    Apply[{g, p, q} |-> Sort[RandomProtoInfiniteLine[g, p, q, All]] === Sort[RandomProtoInfiniteLine[ g, ProtoInfiniteLine[p, q], All ]]]],
  True,
  TestID -> "RandomProtoInfiniteLine-agrees-with-the-graph"
]

VerificationTest[
  With[{g = CycleGraph[6]},
    {ProtoInfiniteLineQ[g, RandomProtoInfiniteLine[g, 1, 2]], Length[RandomProtoInfiniteLine[g, 1, 2, 2]],
     Length[RandomProtoInfiniteLine[g, 1, 2, UpTo[9]]], RandomProtoInfiniteLine[g, 1, 2, 5]}],
  {True, 2, 3, { }},
  TestID -> "RandomProtoInfiniteLine-count-contract"
]

(* the lines through a given geodesic *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {Sort[RandomProtoInfiniteLine[g, {6, 7}, All]] === Sort[RandomProtoInfiniteLine[g, 6, 7, All]],
     AllTrue[RandomProtoInfiniteLine[g, {2, 6, 10}, All], path |-> ProtoInfiniteLineQ[g, path] && SubsetQ[path, {2, 6, 10}]],
     Sort[RandomProtoInfiniteLine[PathGraph[Range[7]], {3, 4}, All]]}],
  {True, True, {{1, 2, 3, 4, 5, 6, 7}}},
  TestID -> "RandomProtoInfiniteLine-through-a-given-geodesic"
]

(* ===== membership ===== *)

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {AllTrue[RandomProtoInfiniteLine[g, 6, 7, All], ProtoMemberQ[g, ProtoInfiniteLine[6, 7], #] &],
     ProtoMemberQ[g, ProtoInfiniteLine[6, 7], {6, 7}],
     ProtoMemberQ[g, ProtoInfiniteLine[6, 7], Reverse[First[RandomProtoInfiniteLine[g, 6, 7, All]]]]}],
  {True, False, False},
  TestID -> "ProtoInfiniteLine-ProtoMemberQ-accepts-exactly-the-members"
]

(* ===== small fixtures ===== *)

(* a line is inextensible, not longest: {1, 2, 3} is a line although the diameter is 3 *)
VerificationTest[
  With[{g = Graph[{1 <-> 2, 2 <-> 3, 2 <-> 4, 4 <-> 5}]},
    {RandomProtoInfiniteLine[g, 1, 3, All], RandomProtoInfiniteLine[ g, ProtoInfiniteLine[1, 3], All ]}],
  {{{1, 2, 3}}, {{1, 2, 3}}},
  TestID -> "RandomProtoInfiniteLine-keeps-short-inextensible-line"
]

VerificationTest[
  With[{g = PathGraph[Range[5]]}, {RandomProtoInfiniteLine[g, 1, 5], RandomProtoInfiniteLine[ g, ProtoInfiniteLine[1, 5], All ]}],
  {Range[5], {Range[5]}},
  TestID -> "RandomProtoInfiniteLine-already-maximal"
]

VerificationTest[
  With[{g = TorusGraph[{4, 5}]}, {lines = RandomProtoInfiniteLine[g, 1, 2, All]},
    {Sort[lines] === Sort[RandomProtoInfiniteLine[ g, ProtoInfiniteLine[1, 2], All ]], Length[lines],
     AllTrue[lines, ProtoInfiniteLineQ[g, #] &]}],
  {True, 24, True},
  TestID -> "RandomProtoInfiniteLine-agrees-with-the-graph-TorusGraph"
]

(* Identity preserves the first member in the old enumeration order. *)
VerificationTest[
  With[{g = CycleGraph[6], lines = RandomProtoInfiniteLine[CycleGraph[6], 1, 2, All]},
    RandomProtoInfiniteLine[g, 1, 2, "NextVertexFunction" -> Identity] === First[lines]],
  True,
  TestID -> "RandomProtoInfiniteLine-Identity-preserves-first-member"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    BlockRandom[RandomProtoInfiniteLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17] ===
      BlockRandom[RandomProtoInfiniteLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17] &&
    ProtoInfiniteLineQ[g, BlockRandom[RandomProtoInfiniteLine[g, 6, 7, RandomSeeding -> None ], RandomSeeding -> 17]]],
  True,
  TestID -> "RandomProtoInfiniteLine-default-is-seeded-and-valid"
]

VerificationTest[
  Length @ DeleteDuplicates @ Table[
    BlockRandom[RandomProtoInfiniteLine[GridGraph[{4, 4}], 6, 7, RandomSeeding -> None ], RandomSeeding -> s],
    {s, 1, 8}] > 1,
  True,
  TestID -> "RandomProtoInfiniteLine-default-varies-across-seeds"
]

VerificationTest[
  With[{g = Graph[
      {"a", "b", "s", "u", "v", "p", "t"},
      Join[
        {UndirectedEdge["a", "b"]},
        Flatten[Table[UndirectedEdge[x, y], {x, {"a", "b"}}, {y, {"s", "u", "v", "p", "t"}}]],
        {UndirectedEdge["s", "u"], UndirectedEdge["s", "v"], UndirectedEdge["u", "p"],
         UndirectedEdge["v", "p"], UndirectedEdge["p", "t"]}]],
      line = {"a", "b"}, p = "p"},
    {all = Replace[RandomProtoParallel[g, line, p, All], w_Graph :> {w}]},
    {RandomProtoParallel[g, line, p, Automatic, "NextVertexFunction" -> Identity] === First[all],
     AllTrue[all, ProtoParallelQ[g, line, #] &],
     Length[all] > 1}],
  {True, True, True},
  TestID -> "RandomProtoParallel-Identity-preserves-first-member"
]

VerificationTest[
  With[{g = Graph[
      {"a", "b", "s", "u", "v", "p", "t"},
      Join[
        {UndirectedEdge["a", "b"]},
        Flatten[Table[UndirectedEdge[x, y], {x, {"a", "b"}}, {y, {"s", "u", "v", "p", "t"}}]],
        {UndirectedEdge["s", "u"], UndirectedEdge["s", "v"], UndirectedEdge["u", "p"],
         UndirectedEdge["v", "p"], UndirectedEdge["p", "t"]}]],
      line = {"a", "b"}, p = "p"},
    {draw = BlockRandom[RandomProtoParallel[g, line, p, RandomSeeding -> None ], RandomSeeding -> 17]},
    {draw === BlockRandom[RandomProtoParallel[g, line, p, RandomSeeding -> None ], RandomSeeding -> 17],
     ProtoParallelQ[g, line, draw],
     Length @ DeleteDuplicates @ Table[
       BlockRandom[RandomProtoParallel[g, line, p, RandomSeeding -> None ], RandomSeeding -> s], {s, 1, 8}] > 1}],
  {True, True, True},
  TestID -> "RandomProtoParallel-default-is-seeded-and-valid"
]

VerificationTest[
  With[{g = Graph[
      {"a", "b", "s", "u", "v", "p", "t"},
      Join[
        {UndirectedEdge["a", "b"]},
        Flatten[Table[UndirectedEdge[x, y], {x, {"a", "b"}}, {y, {"s", "u", "v", "p", "t"}}]],
        {UndirectedEdge["s", "u"], UndirectedEdge["s", "v"], UndirectedEdge["u", "p"],
         UndirectedEdge["v", "p"], UndirectedEdge["p", "t"]}]],
      line = {"a", "b"}, p = "p"},
    {all = Replace[RandomProtoParallel[g, line, p, All], w_Graph :> {w}]},
    {pruned = Replace[
       RandomProtoParallel[g, line, p, All,
         "NextVertexFunction" -> (cands |-> If[MatchQ[First[cands], {_String, _String}], cands, Take[cands, 1]])],
       w_Graph :> {w}]},
    Length[pruned] < Length[all] && AllTrue[pruned, MemberQ[all, #] &]],
  True,
  TestID -> "RandomProtoParallel-All-honors-pruning-function"
]

walkSequence = ProtoGeometry`PackageScope`walkSequence;
protoSpread  = ProtoGeometry`PackageScope`protoSpread;

(* ===== LineCount ===== *)

VerificationTest[
  LineCount[PathGraph[Range[5]]],
  1,
  TestID -> "LineCount-PathGraph-5"
]

VerificationTest[
  LineCount[CompleteGraph[4]],
  6,
  TestID -> "LineCount-CompleteGraph4-equals-edges"
]

VerificationTest[
  LineCount[PathGraph[Range[7]]],
  1,
  TestID -> "LineCount-PathGraph-7"
]

(* ===== UniversalLineQ ===== *)

(* the path is a single universal line; C4 has one (antipodes 1, 3 span the whole cycle); C5 has none (every line covers at
   most 4 of 5) *)

VerificationTest[
  UniversalLineQ[ PathGraph @ Range[ 5 ] ],
  True,
  TestID -> "UniversalLineQ-path"
]

VerificationTest[
  UniversalLineQ[ CycleGraph[ 4 ], { 1, 3 } ],
  True,
  TestID -> "UniversalLineQ-C4-pair"
]

VerificationTest[
  UniversalLineQ[ CycleGraph[ 4 ] ],
  True,
  TestID -> "UniversalLineQ-C4"
]

VerificationTest[
  UniversalLineQ[ CycleGraph[ 5 ] ],
  False,
  TestID -> "UniversalLineQ-C5-none"
]

(* the line through u, v is read off the distance matrix, so a graph with no universal line is decided in polynomial time *)
VerificationTest[
  TimeConstrained[ UniversalLineQ[ CycleGraph[ 15 ] ], 3 ],
  False,
  TestID -> "UniversalLineQ-polynomial-odd-cycle"
]

(* on the 3 x 4 grid the universal lines are spanned by the 17 edges and the 2 long diagonals *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 4 } ] }, Count[ Subsets[ VertexList @ g, { 2 } ], p_ /; UniversalLineQ[ g, p ] ] ],
  19,
  TestID -> "UniversalLineQ-grid-3x4-pairs"
]

VerificationTest[
  MatchQ[ UniversalLineQ[ CycleGraph[ 4 ], { 1, 9 } ], _UniversalLineQ ],
  True,
  TestID -> "UniversalLineQ-non-vertex-stays-unevaluated"
]

(* ===== ProtoParallelQ: l1 parallel to l2 is one-sided, the parallels of RandomProtoParallel pass ===== *)

(* on the 6 x 6 grid the piece {2, 3, 4} of the first row is at distance 2 from the third row, so it is parallel to the row; the
   row is not at constant distance from the piece, so it is not parallel to the piece *)
VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ], piece = { 2, 3, 4 }, row = Range[ 13, 18 ] },
    { ProtoParallelQ[ g, piece, row ], ProtoParallelQ[ g, row, piece ], ProtoParallelQ[ g, Range[ 1, 6 ], row ],
      ProtoParallelQ[ GraphDistanceMatrix @ g, piece, row ], ProtoParallelQ[ GraphDistanceMatrix @ g, row, piece ] } ],
  { True, False, True, True, False },
  TestID -> "ProtoParallelQ-one-sided"
]

(* the parallel through a vertex two rows above the first row is the third row, and it is parallel to the first *)
VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] }, { parallel = RandomProtoParallel[ g, Range[ 1, 6 ], 14, RandomSeeding -> 1 ] },
    { VertexList @ parallel, ProtoParallelQ[ g, parallel, Range[ 1, 6 ] ] } ],
  { Range[ 13, 18 ], True },
  TestID -> "ProtoParallelQ-accepts-RandomProtoParallel"
]

(* the empty set is disjoint from every set and at constant distance from it, and every set is at constant distance Infinity
   from the empty set and from a set in another component *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { ProtoParallelQ[ g, { 1, 2, 3, 4 }, { } ], ProtoParallelQ[ g, { }, { 1, 2, 3, 4 } ], ProtoParallelQ[ GraphDistanceMatrix @ g, { 1, 2, 3, 4 }, { } ],
      ProtoParallelQ[ Graph[ { 1 <-> 2, 3 <-> 4 } ], { 1, 2 }, { 3, 4 } ] } ],
  { True, True, True, True },
  TestID -> "ProtoParallelQ-empty-line-and-other-component"
]

(* ===== FindProtoPerpendicular: the feet of an even base are its two centre vertices ===== *)

(* on C7 the vertices 1 and 4 of the line 1, 2, 3, 4 are both at distance 2 from 6, so the base 1, ..., 4 has the centre vertices 2 and 3;
   the perpendiculars through them do not depend on the orientation of the line *)
VerificationTest[
  Sort[ VertexList /@ FindProtoPerpendicular[ CycleGraph[ 7 ], #, 6, All ] ] & /@ { { 1, 2, 3, 4 }, { 4, 3, 2, 1 } },
  { { { 2, 1, 7, 6 }, { 3, 4, 5, 6 } }, { { 2, 1, 7, 6 }, { 3, 4, 5, 6 } } },
  TestID -> "FindProtoPerpendicular-even-base-both-centres"
]

(* ===== ProtoPerpendicularQ: lines meet in exactly one vertex, the answer is a Boolean ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], row = Range[ 11, 15 ] },
    Table[ { ProtoPerpendicularQ[ g, row, row, Method -> m ], ProtoPerpendicularQ[ g, row, { 3, 8, 13, 14, 15 }, Method -> m ] },
      { m, { "Projection", "Coordinate", "Arclength", "Alexandrov" } } ] ],
  ConstantArray[ { False, False }, 4 ],
  TestID -> "ProtoPerpendicularQ-sharing-two-vertices-False"
]

(* removing the centre of a star cuts every arc: the four arclength angles are all infinite, hence equal; on the cross with the
   chord 1 <-> 3 one arc survives and the angles differ *)
VerificationTest[
  { ProtoPerpendicularQ[ StarGraph[ 5 ], { 2, 1, 3 }, { 4, 1, 5 }, Method -> "Arclength" ],
    ProtoPerpendicularQ[ Graph[ { 0 <-> 1, 0 <-> 2, 0 <-> 3, 0 <-> 4, 1 <-> 3 } ], { 1, 0, 2 }, { 3, 0, 4 }, Method -> "Arclength" ] },
  { True, False },
  TestID -> "ProtoPerpendicularQ-Arclength-cut-arcs-Boolean"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    ProtoPerpendicularQ[ g, Range[ 11, 15 ], { 3, 8, 13, 18, 23 }, Method -> "Arclength" ] ],
  True,
  TestID -> "ProtoPerpendicularQ-Arclength-grid-cross"
]

(* ===== FindProtoPerpendicular: the tangent foot ===== *)

(* 13 is at distance 2 from the first row of the 5 x 5 grid, and the ball of radius 2 about it meets the row only in the foot 3 *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { perps = Replace[ FindProtoPerpendicular[ g, Range[ 1, 5 ], 13, All, "Radius" -> 2 ], w_Graph :> { w } ] },
    { MemberQ[ VertexList /@ perps, { 3, 8, 13, 18, 23 } ], AllTrue[ perps, SubsetQ[ VertexList @ #, { 3, 13 } ] & ] } ],
  { True, True },
  TestID -> "FindProtoPerpendicular-Radius-keeps-the-tangent-foot"
]

(* the staircase 6, 7, 12, 13, 18, 19, 24, 25 has 7 and 13 at distance 2 from 3; the midpoint of that base along the line is 12, at
   distance 3, so the ball of radius 2 about 3 holds no foot *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], line = { 6, 7, 12, 13, 18, 19, 24, 25 } },
    { FindProtoPerpendicular[ g, line, 3, All, "Radius" -> 2 ],
      MemberQ[ Flatten[ { FindProtoPerpendicular[ g, line, 3, All ] } ], w_ /; MemberQ[ VertexList @ w, 12 ] ] } ],
  { { }, True },
  TestID -> "FindProtoPerpendicular-Radius-midpoint-along-the-line"
]

(* ===== FindProtoCommonLine ===== *)

(* count-less is the one line as a path graph; All is the lone bundle, here the
   same carrier since the path has exactly one line; a bounded count is a List *)

VerificationTest[
  walkSequence @ FindProtoCommonLine[PathGraph[Range[5]], {1, 3}],
  {1, 2, 3, 4, 5},
  TestID -> "FindProtoCommonLine-PathGraph-default-1"
]

VerificationTest[
  protoSpread @ FindProtoCommonLine[PathGraph[Range[5]], {1, 3}, All],
  {{1, 2, 3, 4, 5}},
  TestID -> "FindProtoCommonLine-PathGraph-All"
]

VerificationTest[
  { MatchQ[#, {_Graph}], walkSequence /@ # } & @
    FindProtoCommonLine[PathGraph[Range[5]], {1, 3}, UpTo[3]],
  { True, {{1, 2, 3, 4, 5}} },
  TestID -> "FindProtoCommonLine-PathGraph-UpTo-soft"
]

VerificationTest[
  FindProtoCommonLine[PathGraph[Range[5]], {1, 3}, 2],
  { },
  TestID -> "FindProtoCommonLine-strict-fails-when-too-few"
]

VerificationTest[
  walkSequence @ FindProtoCommonLine[PathGraph[Range[5]], {1, 5, 3}],
  {1, 2, 3, 4, 5},
  TestID -> "FindProtoCommonLine-three-collinear-vertices"
]

VerificationTest[
  Length @ protoSpread @ FindProtoCommonLine[CycleGraph[6], {1, 4}, All],
  2,
  TestID -> "FindProtoCommonLine-CycleGraph6-antipode-two-lines"
]

VerificationTest[
  With[{result = protoSpread @ FindProtoCommonLine[GridGraph[{3, 3}], {1, 9, 5}, All]},
    Length @ result >= 1 && AllTrue[result, SubsetQ[#, {1, 9, 5}] &]
  ],
  True,
  TestID -> "FindProtoCommonLine-GridGraph-diagonal"
]

(* ===== FindProtoCommonLine multi-anchor (density entries) ===== *)

VerificationTest[
  protoSpread @ FindProtoCommonLine[PathGraph[Range[5]], {<| 1 -> 1, 3 -> 1 |>}, All],
  {{1, 2, 3, 4, 5}},
  TestID -> "FindProtoCommonLine-density-anchor"
]

VerificationTest[
  protoSpread @ FindProtoCommonLine[PathGraph[Range[5]], {<| 1 -> 1, 3 -> 1 |>, 5}, All],
  {{1, 2, 3, 4, 5}},
  TestID -> "FindProtoCommonLine-mixed-anchor"
]

(* ===== a prolonged path grows both sides in turn, at most k vertices per side ===== *)

VerificationTest[
  RandomProtoInfiniteLine[CycleGraph[12], {1, 2}],
  {10, 11, 12, 1, 2, 3, 4},
  TestID -> "RandomProtoInfiniteLine-balanced"
]

VerificationTest[
  {RandomProtoInfiniteLine[CycleGraph[12], {1, 2}, UpTo[1], All], RandomProtoInfiniteLine[PathGraph[Range[9]], {2, 3}, UpTo[3], All]},
  {{{12, 1, 2, 3}}, {{1, 2, 3, 4, 5, 6}}},
  TestID -> "RandomProtoInfiniteLine-side-budget"
]

VerificationTest[
  {RandomProtoInfiniteLine[CycleGraph[12], 1, 2, UpTo[1], All], RandomProtoInfiniteLine[PathGraph[Range[9]], 4, 6, UpTo[1], Automatic]},
  {{{12, 1, 2, 3}}, {3, 4, 5, 6, 7}},
  TestID -> "RandomProtoInfiniteLine-side-budget-two-points"
]

VerificationTest[
  {RandomProtoInfiniteLine[CycleGraph[12], ProtoInfiniteLine[{1, 2}], UpTo[1], All], RandomProtoInfiniteLine[PathGraph[Range[9]], ProtoInfiniteLine[4, 6], UpTo[1], All],
   RandomProtoInfiniteLine[PathGraph[Range[9]], ProtoInfiniteLine[5], UpTo[2], All]},
  {{{12, 1, 2, 3}}, {{3, 4, 5, 6, 7}}, {{3, 4, 5, 6, 7}, {7, 6, 5, 4, 3}}},
  TestID -> "RandomProtoInfiniteLine-side-budget-tokens"
]

VerificationTest[
  With[{g = CycleGraph[4], obj = ProtoInfiniteLine[1, 2]},
    {Sort[RandomProtoInfiniteLine[g, obj, 2, "NextVertexFunction" -> RandomChoice, RandomSeeding -> 17]],
     RandomProtoInfiniteLine[g, obj, 3, "NextVertexFunction" -> RandomChoice]}],
  {{{1, 2, 3}, {4, 1, 2}}, {}},
  TestID -> "RandomProtoInfiniteLine-samples-both-cycle-atoms-without-retries"
]

VerificationTest[
  With[{g = Graph[{1, 2, 3}, {1 <-> 2}], obj = ProtoInfiniteLine[1, 2]},
    With[{atoms = ProtoMeasurement[g, obj, "Graph"]},
      {Length[atoms], VertexList /@ atoms, AllTrue[atoms, AcyclicGraphQ],
       RandomProtoInfiniteLine[g, obj, All], ProtoMeasurement[g, ProtoInfiniteLine[1, 3], "Graph"],
       RandomProtoInfiniteLine[g, ProtoInfiniteLine[3], All]}]],
  {1, {{1, 2}}, True, {{1, 2}}, {}, {{3}}},
  TestID -> "ProtoInfiniteLine-atoms-stay-in-the-anchor-component"
]

(* The first random choice is the end pair. Compare to the exact weights
   on each seed, independently of any empirical frequency threshold. *)
VerificationTest[
  With[{g = Graph[{1 <-> 2, 2 <-> 3, 2 <-> 4, 3 <-> 5, 4 <-> 5, 2 <-> 6}],
        tokens = {ProtoInfiniteLine[1, 2], ProtoInfiniteLine[{1, 2}],
                  ProtoInfiniteLine[PathGraph[{1, 2}, DirectedEdges -> True]]},
        members = {{1, 2, 3, 5}, {1, 2, 4, 5}, {1, 2, 6}}},
    AllTrue[tokens, token |-> Sort[RandomProtoInfiniteLine[g, token, All]] === Sort[members] &&
      AllTrue[{Automatic, RandomChoice}, method |->
        Sort[RandomProtoInfiniteLine[g, token, UpTo[4], "NextVertexFunction" -> method,
             RandomSeeding -> 9]] === Sort[members] &&
        With[{weights = If[method === Automatic, {2, 1}, {1, 1}]},
          AllTrue[Range[24], seed |->
            Last[RandomProtoInfiniteLine[g, token, "NextVertexFunction" -> method, RandomSeeding -> seed]] ===
            BlockRandom[RandomChoice[weights -> {5, 6}], RandomSeeding -> seed]]]]]],
  True,
  TestID -> "RandomProtoInfiniteLine-equivalent-germs-share-the-selected-law"
]

VerificationTest[
  With[{g = CycleGraph[4]},
    {RandomProtoInfiniteLine[g, ProtoInfiniteLine[{1, 2, 3}], All],
     RandomProtoInfiniteLine[g, ProtoInfiniteLine[{1, 2, 3, 4}], All],
     RandomProtoInfiniteLine[g, ProtoInfiniteLine[{1, 3}], All]}],
  {{{1, 2, 3}}, {}, {}},
  TestID -> "RandomProtoInfiniteLine-germ-prescribes-only-a-geodesic-middle"
]

EndTestSection[]
