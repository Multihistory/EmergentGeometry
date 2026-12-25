BeginTestSection["ProtoMeasurement"]

(* ===== the counts on the graph are the counts of the members ===== *)

(* the cardinality is the number of members, and the members are the geodesics *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {ProtoMeasurement[g, ProtoSegment[1, 9], "Cardinality"],
     Length[RandomProtoSegment[ g, ProtoSegment[1, 9], All ]],
     Length[FindPath[g, 1, 9, {4}, All]]}],
  {6, 6, 6},
  TestID -> "ProtoMeasurement-Cardinality-counts-the-members"
]

(* the vertex density counts the members through each vertex *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    ProtoMeasurement[g, ProtoSegment[1, 16], "VertexDensity"] ===
      KeySort[Counts[Catenate[RandomProtoSegment[ g, ProtoSegment[1, 16], All ]]]]],
  True,
  TestID -> "ProtoMeasurement-VertexDensity-is-the-occupation"
]

(* the edge density counts the members through each arrow *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {members = RandomProtoSegment[ g, ProtoSegment[1, 16], All ]},
    ProtoMeasurement[g, ProtoSegment[1, 16], "EdgeDensity"] ===
      KeySort[Counts[Catenate[Apply[DirectedEdge, Partition[#, 2, 1], {1}] & /@ members]]]],
  True,
  TestID -> "ProtoMeasurement-EdgeDensity-is-the-arrow-occupation"
]

(* every member of a segment has the same length, and the total edge mass is length times count *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {ProtoMeasurement[g, ProtoSegment[1, 16], "Length"] === GraphDistance[g, 1, 16],
     Total[ProtoMeasurement[g, ProtoSegment[1, 16], "EdgeDensity"]] ==
       ProtoMeasurement[g, ProtoSegment[1, 16], "Length"] ProtoMeasurement[g, ProtoSegment[1, 16], "Cardinality"]}],
  {True, True},
  TestID -> "ProtoMeasurement-Length-and-total-edge-mass"
]

(* the rays out of a vertex may end on several layers, and then the length is the list of the
   lengths present; one number when the members share it *)
VerificationTest[
  {ProtoMeasurement[PathGraph[Range[7]], ProtoHalfLine[3, 3], "Length"],
   ProtoMeasurement[GridGraph[{3, 3}], ProtoHalfLine[5, 5], "Length"]},
  {{2, 4}, 2},
  TestID -> "ProtoMeasurement-Length-lists-differing-lengths"
]

(* ===== the two measures of the support ===== *)

(* a row of the 3 x 3 grid: every vertex of it has a neighbour outside *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    ProtoMeasurement[g, ProtoSegment[1, 3], {"CountingMeasure", "RiemannianMeasure"}]],
  <|"CountingMeasure" -> 3, "RiemannianMeasure" -> 0|>,
  TestID -> "ProtoMeasurement-measures-of-a-boundary-row"
]

(* the interval from corner to corner fills the grid, so nothing of it touches the outside *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    ProtoMeasurement[g, ProtoSegment[1, 9], {"CountingMeasure", "RiemannianMeasure"}]],
  <|"CountingMeasure" -> 9, "RiemannianMeasure" -> 9|>,
  TestID -> "ProtoMeasurement-measures-of-a-filling-interval"
]

(* ===== a List of region heads reads off one distance matrix what the heads read one by one ===== *)

(* balls, shells, bands, tubes about a vertex, a set and a segment, under the three readings; a list holding a sliced solid or a profile is
   read head by head *)
VerificationTest[
  With[{g = GridGraph[{7, 7}],
        regions = {ProtoBall[25, 2], ProtoBall[25, 2.5], ProtoBall[{1, 49}, 3], ProtoShell[25, 3], ProtoShell[25, {1, 2}],
          ProtoBall[25, {1.5, 3}], ProtoTube[25, 1], ProtoTube[{1, 49}, 2], ProtoTube[ProtoSegment[1, 49], 1],
          ProtoTube[ProtoSegment[25, 3], {1, 2}]},
        solids = {ProtoCylinder[Range[8, 14], 1], ProtoCone[{1, 9, 17, 25}, 1], ProtoTube[{1, 9, 17}, {0, 1, 2}]}},
    Table[{ProtoMeasurement[g, regions, prop] === (ProtoMeasurement[g, #, prop] & /@ regions),
        ProtoMeasurement[g, Join[regions, solids], prop] === (ProtoMeasurement[g, #, prop] & /@ Join[regions, solids])},
      {prop, {"VertexDensity", "CountingMeasure", "RiemannianMeasure"}}]],
  ConstantArray[True, {3, 2}],
  TestID -> "ProtoMeasurement-region-list-agrees-with-the-heads"
]

(* a segment between components has no interval, so its tube is empty; the other component is out of every ball *)
VerificationTest[
  With[{g = Graph[{1 <-> 2, 2 <-> 3, 4 <-> 5}]},
    ProtoMeasurement[g, {ProtoTube[ProtoSegment[1, 4], 1], ProtoBall[1, 5], ProtoShell[4, 1]}, "CountingMeasure"]],
  {0, 3, 1},
  TestID -> "ProtoMeasurement-region-list-on-a-disconnected-graph"
]

(* ===== faithfulness ===== *)

(* segments, rays and lines carry a theorem; circles and arcs need (W), and this band of the circle is cut by its seam into pieces *)
VerificationTest[
  Replace[
    With[{g = GridGraph[{5, 5}]},
    ProtoMeasurement[g, #, "Faithful"] & /@
      {ProtoSegment[1, 25], ProtoHalfLine[1, 2], ProtoInfiniteLine[1, 2], ProtoCircle[13, 3], ProtoArc[13, {3, 11}]}],
    HoldPattern[ ProtoMeasurement[ _Graph, _, "Faithful" ] ] :> Missing[ "NotCertified" ], { 0, Infinity } ],
  {True, True, True, Missing[ "NotCertified" ], Missing[ "NotCertified" ]},
  TestID -> "ProtoMeasurement-Faithful-per-head"
]

(* ===== the calling shapes ===== *)

(* a list of properties gives an association, All gives every property *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {Keys[ProtoMeasurement[g, ProtoSegment[1, 9], {"Length", "Cardinality"}]],
     Keys[ProtoMeasurement[g, ProtoSegment[1, 9], All]]}],
  {{"Length", "Cardinality"},
   {"Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph",
    "CountingMeasure", "RiemannianMeasure"}},
  TestID -> "ProtoMeasurement-property-list-and-All"
]

(* a list of heads measures each *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    ProtoMeasurement[g, {ProtoSegment[1, 3], ProtoSegment[1, 9]}, "Cardinality"]],
  {1, 6},
  TestID -> "ProtoMeasurement-list-of-heads"
]

(* ===== NamedConstructionSampler: the count contract ===== *)

(* the default draw changes with the random state, and a seed makes it reproducible *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ProtoSegment[1, 9]},
    With[{draws = BlockRandom[Table[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], {10}], RandomSeeding -> 1]},
      {draws === BlockRandom[Table[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, RandomSeeding -> None ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, RandomSeeding -> None ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], {10}], RandomSeeding -> 1],
       Length[DeleteDuplicates[draws]] > 1}]],
  {True, True},
  TestID -> "NamedConstructionSampler-default-draw-is-random-and-seeded"
]

(* a finite draw contains distinct members, and UpTo exhausts a smaller class *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ProtoSegment[1, 9]},
    {members = BlockRandom[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, 3, RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, 3, RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, 3, RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, 3, RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, 3, RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, 3, RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, 3, RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, 3, RandomSeeding -> None ], token_ProtoBall :> { }, token_ProtoShell :> { }, token_ProtoSphere :> RandomProtoSphere[ g, token, 3, RandomSeeding -> None ], token_ProtoTube :> { }, token_ProtoCylinder :> { }, token_ProtoCone :> { }, token_ProtoSolidOfRevolution :> { }, token_ProtoBallHull :> { }, token_ProtoConvexHull :> { }, token_ProtoQuadric :> { }, token_ProtoWalk :> RandomProtoWalk[ g, token, 3, RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, 3, RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, 3, RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], RandomSeeding -> 9],
     upTo = BlockRandom[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoSegment :> RandomProtoSegment[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoCircle :> RandomProtoCircle[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoArc :> RandomProtoArc[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoPlane :> RandomProtoPlane[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, UpTo[100], RandomSeeding -> None ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], RandomSeeding -> 9]},
    {Length[members], DuplicateFreeQ[members], AllTrue[members, ProtoMemberQ[g, obj, #] &],
     Length[upTo], DuplicateFreeQ[upTo], Sort[upTo] === Sort[FindPath[g, 1, 9, {4}, All]]}],
  {3, True, True, 6, True, True},
  TestID -> "NamedConstructionSampler-counts-are-distinct-and-UpTo-exhausts"
]

(* All keeps the enumeration order; Identity keeps the old first member *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ProtoSegment[1, 9]},
    {paths = Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]},
    {paths === Sort[FindPath[g, 1, 9, {4}, All]],
     Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoSegment :> RandomProtoSegment[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoCircle :> RandomProtoCircle[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoArc :> RandomProtoArc[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoPlane :> RandomProtoPlane[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All, "NextVertexFunction" -> Identity ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ] === paths,
     Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, "NextVertexFunction" -> Identity ], token_ProtoSegment :> RandomProtoSegment[ g, token, "NextVertexFunction" -> Identity ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, "NextVertexFunction" -> Identity ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, "NextVertexFunction" -> Identity ], token_ProtoCircle :> RandomProtoCircle[ g, token, "NextVertexFunction" -> Identity ], token_ProtoArc :> RandomProtoArc[ g, token, "NextVertexFunction" -> Identity ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, "NextVertexFunction" -> Identity ], token_ProtoPlane :> RandomProtoPlane[ g, token, "NextVertexFunction" -> Identity ], token_ProtoBall :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoShell :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSphere :> RandomProtoSphere[ g, token, "NextVertexFunction" -> Identity ], token_ProtoTube :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCylinder :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoCone :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoSolidOfRevolution :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoBallHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoConvexHull :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoQuadric :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoWalk :> RandomProtoWalk[ g, token, "NextVertexFunction" -> Identity ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, "NextVertexFunction" -> Identity ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, "NextVertexFunction" -> Identity ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ] === First[paths]}],
  {True, True, True},
  TestID -> "NamedConstructionSampler-All-and-Identity-are-deterministic"
]

(* strict counts return no result when there are too few members *)
VerificationTest[
  RandomProtoSegment[ CycleGraph[6], ProtoSegment[1, 4], 3 ],
  { },
  TestID -> "NamedConstructionSampler-strict-shortfall"
]

(* an empty family gives the empty shape *)
VerificationTest[
  With[{g = Graph[{1, 2}, {}]},
    {RandomProtoSegment[ g, ProtoSegment[1, 2] ], RandomProtoSegment[ g, ProtoSegment[1, 2], All ],
     ProtoMeasurement[g, ProtoSegment[1, 2], "Cardinality"]}],
  {{}, {}, 0},
  TestID -> "NamedConstructionSampler-empty-family"
]

(* a vertex is its own segment *)
VerificationTest[
  RandomProtoSegment[ GridGraph[{3, 3}], ProtoSegment[5, 5], All ],
  {{5}},
  TestID -> "NamedConstructionSampler-degenerate-segment"
]

(* ===== ProtoMemberQ ===== *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {obj = ProtoSegment[1, 9]},
    {AllTrue[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ], ProtoMemberQ[g, obj, #] &],
     ProtoMemberQ[g, obj, {1, 2, 5}],
     ProtoMemberQ[g, obj, {1, 2, 3, 6, 5, 8, 9}]}],
  {True, False, False},
  TestID -> "ProtoMemberQ-accepts-exactly-the-members"
]

(* ===== support and thickening ===== *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {Sort[VertexList[ProtoMeasurement[g, ProtoSegment[1, 3], "Subgraph"]]],
     Sort[VertexList[NeighborhoodGraph[g, Keys @ ProtoMeasurement[g, ProtoSegment[1, 3], "VertexDensity"], 1]]]}],
  {{1, 2, 3}, {1, 2, 3, 4, 5, 6}},
  TestID -> "ProtoMeasurement-support-and-built-in-thickening"
]

(* ===== list-valued vertex labels ===== *)

(* a vertex label may itself be a List, so every lookup goes through Key *)
VerificationTest[
  With[{g = Graph[Map[{Quotient[# - 1, 3] + 1, Mod[# - 1, 3] + 1} &, EdgeList[GridGraph[{3, 3}]], {2}]]},
    {obj = ProtoSegment[{1, 1}, {3, 3}]},
    {ProtoMeasurement[g, obj, "Cardinality"], Length[Replace[ obj, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ]],
     Lookup[ProtoMeasurement[g, obj, "VertexDensity"], Key[{2, 2}]]}],
  {6, 6, 4},
  TestID -> "ProtoMeasurement-list-valued-vertex-labels"
]

(* ===== ProtoIntersection / ProtoUnion ===== *)

(* the meeting point of a segment and a circle: the density counts the pairs (geodesic, circle)
   meeting at v, so it is the product of the two occupations on the common vertices *)
VerificationTest[
  With[{g = GridGraph[{9, 9}], c = 41},
    {seg = ProtoSegment[41, 59], cir = ProtoCircle[c, {2, 3}]},
    {ds = ProtoMeasurement[g, seg, "VertexDensity"],
     dc = ProtoMeasurement[g, cir, "VertexDensity"]},
    {meet = ProtoMeasurement[g, ProtoIntersection[seg, cir], "VertexDensity"]},
    {Keys @ meet === Sort @ Intersection[Keys @ ds, Keys @ dc],
     Values @ meet === (Lookup[ds, Key @ #] Lookup[dc, Key @ #] & /@ Keys @ meet),
     meet =!= <||>}],
  {True, True, True},
  TestID -> "ProtoIntersection-segment-meets-circle-density"
]

(* two triangles of the grid meeting at a corner: 3 x 3 geodesics through 8, 6 x 6 through 13 *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ProtoMeasurement[g, ProtoIntersection[ProtoSegment[1, 13], ProtoSegment[5, 13]], "VertexDensity"]],
  <|3 -> 1, 8 -> 9, 13 -> 36|>,
  TestID -> "ProtoIntersection-two-triangles-of-the-grid"
]

(* the union takes the joint support and the sum of the occupations *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {a = ProtoSegment[1, 13], b = ProtoSegment[13, 25]},
    {both = ProtoMeasurement[g, ProtoUnion[a, b], "VertexDensity"]},
    both === KeySort @ Merge[{ProtoMeasurement[g, a, "VertexDensity"],
                              ProtoMeasurement[g, b, "VertexDensity"]}, Total]],
  True,
  TestID -> "ProtoUnion-density-is-the-sum"
]

(* so is its edge density, the sum of its parts', for two crossing segments; an intersection has no edge density *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {a = ProtoSegment[1, 25], b = ProtoSegment[5, 21]},
    {both = ProtoMeasurement[g, ProtoUnion[a, b], "EdgeDensity"]},
    {both === KeySort @ Merge[{ProtoMeasurement[g, a, "EdgeDensity"],
                               ProtoMeasurement[g, b, "EdgeDensity"]}, Total],
     FreeQ[both, _Missing],
     Head @ ProtoMeasurement[g, ProtoIntersection[a, b], "EdgeDensity"],
     Keys @ ProtoMeasurement[g, ProtoUnion[a, b], All]}],
  {True, True, ProtoMeasurement, {"VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure"}},
  TestID -> "ProtoUnion-edge-density-is-the-sum"
]

(* the volumes of an intersection and a union read the same support the density does *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {a = ProtoSegment[1, 13], b = ProtoSegment[13, 25]},
    {ProtoMeasurement[g, ProtoUnion[a, b], "CountingMeasure"] ===
       Length @ Union[Keys @ ProtoMeasurement[g, a, "VertexDensity"],
                      Keys @ ProtoMeasurement[g, b, "VertexDensity"]],
     ProtoMeasurement[g, ProtoIntersection[a, b], "CountingMeasure"],
     Sort @ VertexList @ ProtoMeasurement[g, ProtoIntersection[a, b], "Subgraph"]}],
  {True, 1, {13}},
  TestID -> "ProtoIntersection-volumes-off-the-support"
]

(* an intersection has no members, so All lists only the properties it has *)
VerificationTest[
  Keys @ ProtoMeasurement[GridGraph[{5, 5}],
    ProtoIntersection[ProtoSegment[1, 25], ProtoSegment[5, 21]], All],
  {"VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure"},
  TestID -> "ProtoIntersection-All-lists-its-own-properties"
]

(* a density is its own vertex density, signed or not *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ProtoMeasurement[g, #, "VertexDensity"] & /@ {<|14 -> 1, 12 -> -1|>, <|13 -> 2, 7 -> 1|>}],
  {<|12 -> -1, 14 -> 1|>, <|7 -> 1, 13 -> 2|>},
  TestID -> "ProtoMeasurement-density-is-its-own-vertex-density"
]

(* the union of signed densities is the sum, a cancelled mass kept as 0; the difference of two balls is the union with a negative *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ProtoMeasurement[g, ProtoUnion[<|12 -> 1, 13 -> 2|>, <|13 -> -2, 14 -> -1|>], "VertexDensity"],
     ProtoMeasurement[g, ProtoUnion[ProtoBall[12, 1], - ProtoMeasurement[g, ProtoBall[14, 1], "VertexDensity"]], "VertexDensity"]}],
  {<|12 -> 1, 13 -> 0, 14 -> -1|>, <|7 -> 1, 9 -> -1, 11 -> 1, 12 -> 1, 13 -> 0, 14 -> -1, 15 -> -1, 17 -> 1, 19 -> -1|>},
  TestID -> "ProtoUnion-signed-density-is-the-sum"
]

(* the intersection of signed densities is the product on the common support, also beside a region *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ProtoMeasurement[g, ProtoIntersection[<|12 -> 1, 13 -> 2|>, <|13 -> -2, 14 -> -1|>], "VertexDensity"],
     ProtoMeasurement[g, ProtoIntersection[ProtoBall[13, 1], <|13 -> -2, 14 -> -1, 1 -> 5|>], "VertexDensity"]}],
  {<|13 -> -4|>, <|13 -> -2, 14 -> -1|>},
  TestID -> "ProtoIntersection-signed-density-is-the-product"
]

(* heads on heads are inert without a graph *)
VerificationTest[
  {ProtoIntersection[ProtoSegment[1, 5], ProtoCircle[1, 2]],
   ProtoUnion[ProtoSegment[1, 5], ProtoCircle[1, 2]]},
  {ProtoIntersection[ProtoSegment[1, 5], ProtoCircle[1, 2]],
   ProtoUnion[ProtoSegment[1, 5], ProtoCircle[1, 2]]},
  TestID -> "ProtoIntersection-on-heads-stays-inert"
]

(* a head without a graph is read by its search at the defaults *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {Keys @ ProtoMeasurement[ g, ProtoShell[13, 2], "VertexDensity" ] === Keys @ ProtoMeasurement[ g, ProtoShell[ 13, 2 ], "VertexDensity" ],
     MemberQ[{ Keys @ ProtoMeasurement[ g, ProtoBall[13, 1], "VertexDensity" ] }, Keys @ ProtoMeasurement[ g, ProtoBall[13, 1], "VertexDensity" ]],
     RandomProtoPoint[ g, ProtoPoint[13], All ],
     RandomProtoWalk[ g, ProtoWalk[1, 2, 3] ], RandomProtoWalk[ g, ProtoWalk[1, 3], All ],
     Length @ { Keys @ ProtoMeasurement[ g, ProtoShell[13, 2], "VertexDensity" ] }}],
  {True, True, {13}, {1, 2, 3}, {}, 1},
  TestID -> "NamedConstructionSampler-token-heads-read-by-their-searches"
]

(* a scene circle reads its second argument as a radius, the head as a point *)
VerificationTest[
  With[{g = GridGraph[{7, 7}]},
    {({ graph, token } |-> ( instance |-> instance[[ 1 ]][ syntheticTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { syntheticTarget }, { syntheticTarget == token } ], graph, All ])[g, ProtoCircle[25, {2, 3}]] ===
       RandomProtoCircle[ g, ProtoCircle[25, {2, 3}], All ],
     ({ graph, token } |-> ( instance |-> instance[[ 1 ]][ syntheticTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { syntheticTarget }, { syntheticTarget == token } ], graph, All ])[g, ProtoCircle[25, {2, 3}, "Branches" -> 1]] ===
       RandomProtoCircle[ g, ProtoCircle[25, {2, 3}], UpTo[1] ]}],
  {True, True},
  TestID -> "NamedConstructionSampler-scene-circle-is-by-radius"
]

(* the circle and the closed arc carry the two measures through the support of their vertex density, like every head;
   the band {2, 3} is thin, so every vertex of its circle touches the complement *)
VerificationTest[
  With[{g = GridGraph[{9, 9}]},
    {circle = ProtoCircle[41, {2, 3}], closed = ProtoArc[41, {23, 23}, "RadiusDelta" -> 1]},
    {ProtoMeasurement[g, circle, "CountingMeasure"] === Length @ ProtoMeasurement[g, circle, "VertexDensity"],
     KeyTake[ProtoMeasurement[g, circle, All], {"CountingMeasure", "RiemannianMeasure"}],
     ProtoMeasurement[g, closed, {"CountingMeasure", "RiemannianMeasure"}]}],
  {True, <|"CountingMeasure" -> 16, "RiemannianMeasure" -> 0|>, <|"CountingMeasure" -> 16, "RiemannianMeasure" -> 0|>},
  TestID -> "ProtoMeasurement-two-measures-on-circle-and-closed-arc"
]


geodesicGraph = vertices |-> PathGraph[ vertices, DirectedEdges -> True ];
g33 = GridGraph[ { 3, 3 } ];


(* ===================== ProtoMeasurement ===================== *)

(* ProtoMeasurement is the marginal of any shape to the vertex set with respect to the
   counting measure -- the anchor rule made public.  Raw masses, not a normalisation:
   Total, Merge, KeyMap and KeySelect are the density's own algebra, and dividing by
   Total is the caller's one-liner.  A family of two sets: the shared vertices carry 2 *)
VerificationTest[
  ProtoMeasurement[ g33, { { 1, 2, 3 }, { 2, 3, 4 } }, "VertexDensity" ],
  <| 1 -> 1, 2 -> 2, 3 -> 2, 4 -> 1 |>,
  TestID -> "ProtoMeasurement-family-of-sets-sums-multiplicities"
]

(* one walk: every vertex visited exactly once maps to 1 *)
VerificationTest[
  ProtoMeasurement[ g33, geodesicGraph @ { 1, 2, 3 }, "VertexDensity" ],
  <| 1 -> 1, 2 -> 1, 3 -> 1 |>,
  TestID -> "ProtoMeasurement-single-realisation-all-one"
]

(* a bundle: the total mass is the total length of its realisations, since every
   realisation contributes each of its vertices once *)
VerificationTest[
  With[ { reps = { { 1, 2, 3, 6, 9 }, { 1, 4, 7, 8, 9 }, { 1, 2, 5, 8, 9 } } },
    Total @ Values @ ProtoMeasurement[ g33, geodesicGraph /@ reps, "VertexDensity" ] === Total[ Length /@ reps ] ],
  True,
  TestID -> "ProtoMeasurement-total-mass-is-total-length"
]

(* an interval DAG gives its occupation, the segment's vertex density, list-valued labels included *)
VerificationTest[
  With[ { gList = Graph[ Map[ { Quotient[ # - 1, 3 ] + 1, Mod[ # - 1, 3 ] + 1 } &, EdgeList @ g33, { 2 } ] ] },
    { ProtoMeasurement[ g33, ProtoMeasurement[ g33, ProtoSegment[ 1, 9 ], "Graph" ], "VertexDensity" ] ===
        ProtoMeasurement[ g33, ProtoSegment[ 1, 9 ], "VertexDensity" ],
      ProtoMeasurement[ gList, ProtoMeasurement[ gList, ProtoSegment[ { 1, 1 }, { 3, 3 } ], "Graph" ], "VertexDensity" ][ { 2, 2 } ] } ],
  { True, 4 },
  TestID -> "ProtoMeasurement-interval-DAG-is-the-occupation"
]

(* the empty class yields the empty density *)
VerificationTest[
  ProtoMeasurement[ g33, { }, "VertexDensity" ],
  <||>,
  TestID -> "ProtoMeasurement-empty-class"
]

(* a density is already the marginal, so ProtoMeasurement is the identity on it up to
   key order -- the guarantee that two built by different routes compare SameQ *)
VerificationTest[
  ProtoMeasurement[ g33, <| 2 -> 3, 1 -> 1 |>, "VertexDensity" ],
  <| 1 -> 1, 2 -> 3 |>,
  TestID -> "ProtoMeasurement-density-is-key-sorted-identity"
]

(* Counts promotes a list, Keys demotes a density: the two steps ProtoMeasurement sits
   between, and the reason there is no second coercion in the API *)
VerificationTest[
  With[ { ball = Keys @ ProtoMeasurement[ g33, ProtoBall[5, 1], "VertexDensity" ] },
    Keys @ ProtoMeasurement[ g33, ball, "VertexDensity" ] === Union[ ball ] &&
      ProtoMeasurement[ g33, ball, "VertexDensity" ] === KeySort @ Counts @ ball ],
  True,
  TestID -> "ProtoMeasurement-Counts-promotes-Keys-demotes"
]

(* a bare vertex is the unit mass, even where the label is itself a List: only the
   graph tells a list-labelled vertex from a two-element set *)
VerificationTest[
  With[ { g = GridGraph[ { 2, 2 }, VertexLabels -> None ] },
    { ProtoMeasurement[ g33, 5, "VertexDensity" ],
      ProtoMeasurement[ TessellationGraph[ { 4, 4 }, 1 ], { 1, 1 }, "VertexDensity" ] } ],
  { <| 5 -> 1 |>, <| { 1, 1 } -> 1 |> },
  TestID -> "ProtoMeasurement-vertex-is-unit-mass"
]

(* normalising is the caller's, and both readings the old measure head carried are
   one division away *)
VerificationTest[
  With[ { d = ProtoMeasurement[ g33, <| 1 -> 3, 2 -> 1 |>, "VertexDensity" ] },
    { Max @ Values[ d / Max @ Values @ d ], Total @ Values[ d / Total @ Values @ d ] } ],
  { 1, 1 },
  TestID -> "ProtoMeasurement-normalisations-are-one-division-away"
]

(* ===== the shape reader ===== *)

(* the three rows of the ontology, on a graph whose vertices are integers *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], w = PathGraph[ { 1, 2, 3 }, DirectedEdges -> True ] },
    { ProtoMeasurement[ g, 5, "VertexDensity" ], ProtoMeasurement[ g, { 1, 2 }, "VertexDensity" ], ProtoMeasurement[ g, <| 1 -> 2 |>, "VertexDensity" ], ProtoMeasurement[ g, w, "VertexDensity" ] } ],
  { <| 5 -> 1 |>, <| 1 -> 1, 2 -> 1 |>, <| 1 -> 2 |>, <| 1 -> 1, 2 -> 1, 3 -> 1 |> },
  TestID -> "shape-reader-three-rows"
]

(* the substrate is not decoration: on a graph whose vertex labels are themselves
   lists, only the graph separates a point from a two-element multiset *)
VerificationTest[
  With[ { t = Graph[ { { 1, 1 }, { 2, 1 } }, { { 1, 1 } <-> { 2, 1 } } ],
          g = GridGraph[ { 3, 3 } ] },
    { ProtoMeasurement[ t, { 1, 1 }, "VertexDensity" ], ProtoMeasurement[ g, { 1, 1 }, "VertexDensity" ] } ],
  { <| { 1, 1 } -> 1 |>, <| 1 -> 2 |> },
  TestID -> "shape-reader-is-graph-relative"
]

(* a vertex a graph does not have is neither a point nor -- being an atom -- a multiset *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { VertexQ[ g, 99 ], Head[ ProtoMeasurement[ g, 99, "VertexDensity" ] ] } ],
  { False, ProtoMeasurement },
  TestID -> "shape-reader-off-substrate-vertex"
]

(* a family of realisations reads as its vertex occupation, the sum of the per-member
   Counts, rather than a unit mass -- RandomProtoSegment[g, p, q] no longer wraps its
   family in a DAG (EuclideanInertHeads), so the occupation is just Merge/Total *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { paths = RandomProtoSegment[ g, 1, 9, All ] },
      ProtoMeasurement[ g, paths, "VertexDensity" ] === KeySort @ Merge[ Counts /@ paths, Total ] ] ],
  True,
  TestID -> "walk-anchor-reads-as-occupation"
]

(* the multiset layer is a headless <| atom -> weight |> Association: repetition in
   a list reads as mass, and Keys is the step down to the support *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 4 ] },
    { Counts[ { 1, 1, 2 } ],
      ProtoMeasurement[ g, { 1, 1, 2 }, "VertexDensity" ],
      Keys @ ProtoMeasurement[ g, { 1, 1, 2 }, "VertexDensity" ] } ],
  { <| 1 -> 2, 2 -> 1 |>,
    <| 1 -> 2, 2 -> 1 |>,
    { 1, 2 } },
  TestID -> "multiset-layer-is-a-headless-association"
]

(* the ANCHOR RULE: a vertex, a vertex list, a density and a walk graph all coerce
   to one 0-d density on bare vertices, so every construction reads its anchors
   through a single step *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 4 ] },
    { ProtoMeasurement[ g, 1, "VertexDensity" ],
      ProtoMeasurement[ g, <| 1 -> 1, 2 -> 1 |>, "VertexDensity" ], ProtoMeasurement[ g, { 1, 1, 2 }, "VertexDensity" ],
      ProtoMeasurement[ g, <| 1 -> 3 |>, "VertexDensity" ], ProtoMeasurement[ g, PathGraph[ { 1, 2, 3 }, DirectedEdges -> True ], "VertexDensity" ] } ],
  { <| 1 -> 1 |>,
    <| 1 -> 1, 2 -> 1 |>,
    <| 1 -> 2, 2 -> 1 |>,
    <| 1 -> 3 |>,
    <| 1 -> 1, 2 -> 1, 3 -> 1 |> },
  TestID -> "anchor-rule-coerces-everything-to-a-density"
]

(* the density algebra is the Association's own -- Keys, Values, Total, and division
   for either normalisation.  No engine call is involved, which is the point *)
VerificationTest[
  With[ { p = <| 1 -> 3, 2 -> 1 |> },
    { Keys @ p, Values @ p, Total @ p, p / Total @ p, p / Max @ Values @ p } ],
  { { 1, 2 }, { 3, 1 }, 4, <| 1 -> 3/4, 2 -> 1/4 |>, <| 1 -> 1, 2 -> 1/3 |> },
  TestID -> "density-algebra-is-the-Association-s-own"
]

(* the measure is CONSTRUCTED at a projection off a family, never carried by it:
   the endpoints are a set-level fact (every geodesic of the family shares them),
   the midpoint a genuine density *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], s = RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ] },
    { Union[ First /@ s ], Union[ Last /@ s ], ProtoMeasurement[ g, ProtoSegment[ 1, 9 ], "Midpoint" ] } ],
  { { 1 }, { 9 }, <| 3 -> 1, 5 -> 4, 7 -> 1 |> },
  TestID -> "Measure-constructed-at-projection"
]

(* a bounded count is a prefix of the whole class, and a strict count fails on
   under-supply rather than returning fewer *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { Length @ RandomProtoSegment[ g, 1, 16, UpTo[ 2 ] ],
      SubsetQ[ RandomProtoSegment[ g, 1, 16, All ],
               RandomProtoSegment[ g, 1, 16, UpTo[ 2 ] ] ],
      RandomProtoSegment[ g, 1, 16, 1000 ] } ],
  { 2, True, { } },
  TestID -> "bounded-count-is-a-prefix"
]

(* the count contract on RandomProtoSegment: count-less is ONE vertex list, a bounded
   count a List of them, All the whole class -- no DAG any more (EuclideanInertHeads) *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { MatchQ[ RandomProtoSegment[ g, 1, 9 ], { __Integer } ],
      MatchQ[ RandomProtoSegment[ g, 1, 9, 1 ], { { __Integer } } ],
      MatchQ[ RandomProtoSegment[ g, 1, 9, UpTo[ 100 ] ], { { __Integer } .. } ],
      MatchQ[ RandomProtoSegment[ g, 1, 9, All ], { { __Integer } .. } ],
      Length @ RandomProtoSegment[ g, 1, 9, All ] === 6,
      RandomProtoSegment[ g, 1, 9, 7 ] === { } } ],
  { True, True, True, True, True, True },
  TestID -> "RandomProtoSegment-count-contract"
]

(* ===================== the interval DAG carries the family it stands for ===================== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    ProtoMeasurement[ g, ProtoMeasurement[ g, ProtoSegment[ 1, 16 ], "Graph" ], "VertexDensity" ] ===
      ProtoMeasurement[ g, ProtoSegment[ 1, 16 ], "VertexDensity" ] ],
  True,
  TestID -> "DAG-equals-enumerated-density"
]

(* both parities of d(1, t) *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Keys @ ProtoMeasurement[ g, ProtoSegment[ 1, # ], "Midpoint" ] & /@ { 16, 12 } ],
  { { 4, 7, 10, 13 }, { 3, 4, 6, 7, 9, 10 } },
  TestID -> "Midpoint-both-parities"
]


VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ProtoMeasurement[ graph, object[ ], "Cardinality" ] },
        HoldComplete[ result ] === HoldComplete[ ProtoMeasurement[ graph, object[ ], "Cardinality" ] ] ] ] ],
  True,
  TestID -> "ProtoMeasurement-Cardinality-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ProtoMeasurement[ graph, object[ ], "Length" ] },
        HoldComplete[ result ] === HoldComplete[ ProtoMeasurement[ graph, object[ ], "Length" ] ] ] ] ],
  True,
  TestID -> "ProtoMeasurement-Length-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ProtoMeasurement[ graph, object[ ], "VertexDensity" ] },
        HoldComplete[ result ] === HoldComplete[ ProtoMeasurement[ graph, object[ ], "VertexDensity" ] ] ] ] ],
  True,
  TestID -> "ProtoMeasurement-VertexDensity-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ProtoMeasurement[ graph, object[ ], "EdgeDensity" ] },
        HoldComplete[ result ] === HoldComplete[ ProtoMeasurement[ graph, object[ ], "EdgeDensity" ] ] ] ] ],
  True,
  TestID -> "ProtoMeasurement-EdgeDensity-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ProtoMeasurement[ graph, object[ ], "Subgraph" ] },
        HoldComplete[ result ] === HoldComplete[ ProtoMeasurement[ graph, object[ ], "Subgraph" ] ] ] ] ],
  True,
  TestID -> "ProtoMeasurement-Subgraph-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ProtoMeasurement[ graph, object[ ], "CountingMeasure" ] },
        HoldComplete[ result ] === HoldComplete[ ProtoMeasurement[ graph, object[ ], "CountingMeasure" ] ] ] ] ],
  True,
  TestID -> "ProtoMeasurement-CountingMeasure-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ProtoMeasurement[ graph, object[ ], "RiemannianMeasure" ] },
        HoldComplete[ result ] === HoldComplete[ ProtoMeasurement[ graph, object[ ], "RiemannianMeasure" ] ] ] ] ],
  True,
  TestID -> "ProtoMeasurement-RiemannianMeasure-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ProtoMemberQ[ graph, object[ ], { 1, 2 } ] },
        HoldComplete[ result ] === HoldComplete[ ProtoMemberQ[ graph, object[ ], { 1, 2 } ] ] ] ] ],
  True,
  TestID -> "ProtoMemberQ-without-graph-stays-unevaluated"
]

(* ===== a List of vertices is one vertex set ===== *)

(* every property reads a vertex list as one set: the corner square of the 3 x 3 grid has one interior vertex *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ProtoMeasurement[ g, { 1, 2, 4, 5 }, "CountingMeasure" ], ProtoMeasurement[ g, { 1, 2, 4, 5 }, "RiemannianMeasure" ],
      VertexList @ ProtoMeasurement[ g, { 1, 2, 4, 5 }, "Subgraph" ] } ],
  { 4, 1, { 1, 2, 4, 5 } },
  TestID -> "ProtoMeasurement-vertex-list-is-one-set"
]

(* a list of properties and All on a vertex list; the density keeps the multiplicity of a repeated vertex *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ProtoMeasurement[ g, { 1, 2, 2 }, { "VertexDensity", "CountingMeasure" } ], Keys @ ProtoMeasurement[ g, { 1, 2 }, All ] } ],
  { <| "VertexDensity" -> <| 1 -> 1, 2 -> 2 |>, "CountingMeasure" -> 2 |>, { "VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } },
  TestID -> "ProtoMeasurement-vertex-list-property-list-and-All"
]

(* a density has the properties of a set: All on the corner square's density gives its four set readings *)
VerificationTest[
  With[ { readings = ProtoMeasurement[ GridGraph[ { 3, 3 } ], <| 1 -> 1, 2 -> 1, 4 -> 1, 5 -> 2 |>, All ] },
    { Keys @ readings, readings[ "CountingMeasure" ], readings[ "RiemannianMeasure" ], VertexList @ readings[ "Subgraph" ] } ],
  { { "VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" }, 4, 1, { 1, 2, 4, 5 } },
  TestID -> "ProtoMeasurement-density-All-is-the-set-readings"
]

VerificationTest[
  With[ { g = PathGraph[ { 1, 2 } ], density = <| 1 -> -1, 2 -> 0 |> },
    { ProtoMeasurement[ g, density, "VertexDensity" ],
      ProtoMeasurement[ g, density, "CountingMeasure" ],
      ProtoMeasurement[ g, density, "RiemannianMeasure" ],
      VertexList @ ProtoMeasurement[ g, density, "Subgraph" ],
      ProtoDistance[ g, density, 2 ],
      ProtoGeometricTest[ g, ProtoGeometricAssertion[ { 2, density }, "Member" ] ],
      ProtoMeasurement[ g, ProtoUnion[ density, <| 1 -> 1 |> ], "CountingMeasure" ] } ],
  { <| 1 -> -1, 2 -> 0 |>, 1, 0, { 1 }, 1, False, 0 },
  TestID -> "ProtoMeasurement-nonzero-support-agrees-with-distance-and-membership"
]

VerificationTest[
  With[ { p = { 1, 10 }, q = { 2, 20 } },
    { g = PathGraph[ { p, q } ], carrier = Graph[ { p, q }, { DirectedEdge[ p, q ] } ] },
    ProtoMeasurement[ g, carrier, "VertexDensity" ] ],
  <| { 1, 10 } -> 1, { 2, 20 } -> 1 |>,
  TestID -> "ProtoMeasurement-preserves-position-shaped-substrate-labels"
]

VerificationTest[
  With[ { g = PathGraph[ { 1, 2 } ] },
    Table[
      With[ { regions = { ProtoTube[ d, 0 ], ProtoBall[ d, 0 ], ProtoShell[ d, 0 ] } },
        { ProtoMeasurement[ g, #, "CountingMeasure" ] & /@ regions,
          ProtoMeasurement[ g, regions, "CountingMeasure" ],
          ProtoMeasurement[ g, ProtoTube[ d, 0, Method -> "Balls" ], "CountingMeasure" ],
          ProtoBoundary[ g, d ], ProtoInterior[ g, d ],
          ProtoUnion[ g, d, { 1 } ], ProtoIntersection[ g, d, { 2 } ] } ],
      { d, { <| 1 -> 1 |>, <| 1 -> 1, 2 -> 0 |> } } ] ],
  ConstantArray[ { { 1, 1, 1 }, { 1, 1, 1 }, 1, { 1 }, { }, { 1 }, { } }, 2 ],
  TestID -> "ProtoMeasurement-zero-extension-preserves-regions-and-their-batch"
]

VerificationTest[
  With[ { p = { 1, 10 }, q = { 2, 20 } },
    { g = PathGraph[ { p, q } ], d = <| p -> -1, q -> 0 |> },
    { ProtoMeasurement[ g, ProtoSegment[ d, q ], "Length" ],
      ProtoMeasurement[ g, ProtoSegment[ q, d ], "Length" ],
      FindBallCover[ g, 0, d ], BallCoverNumber[ g, 0, d ],
      BallCoverQ[ g, 0, { p }, d ], BallCoverQ[ g, 0, { }, d ],
      ProtoMeasurement[ g, ProtoIntegral[ 1 &, d ], "Value" ],
      ProtoMeasurement[ g, ProtoIntegral[ <| p -> 3, q -> 8 |>, d ], "Value" ],
      ProtoMeasurement[ g, ProtoIntegral[ <| DirectedEdge[ p, q ] -> 1 |>, d ], "Flux" ] } ],
  { 1, 1, { { 1, 10 } }, 1, True, False, 1, 3, -1 },
  TestID -> "ProtoMeasurement-signed-support-on-pair-labels"
]

VerificationTest[
  With[ { g = PathGraph[ { 1, 2 } ] },
    Table[
      { ProtoMeasurement[ g, ProtoTube[ d, 1 ], "CountingMeasure" ],
        ProtoMeasurement[ g, { ProtoTube[ d, 1 ] }, "CountingMeasure" ],
        ProtoMeasurement[ g, ProtoSegment[ d, 2 ], "Cardinality" ],
        ProtoMeasurement[ g, ProtoSegment[ 1, d ], "Length" ],
        BallCoverNumber[ g, 0, d ], BallCoverQ[ g, 0, { }, d ],
        ProtoMeasurement[ g, ProtoIntegral[ 1 &, d ], "Value" ] },
      { d, { <| |>, <| 1 -> 0, 2 -> 0. |> } } ] ],
  ConstantArray[ { 0, { 0 }, 0, { }, 0, True, 0 }, 2 ],
  TestID -> "ProtoMeasurement-empty-support-has-no-segments"
]

EndTestSection[]
