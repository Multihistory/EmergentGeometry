BeginTestSection["ArcheMeasurement"]

(* ===== the counts on the graph are the counts of the members ===== *)

(* the cardinality is the number of members, and the members are the geodesics *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {ArcheMeasurement[g, ArcheSegment[1, 9], "Cardinality"],
     Length[RandomArcheSegment[ g, ArcheSegment[1, 9], All ]],
     Length[FindPath[g, 1, 9, {4}, All]]}],
  {6, 6, 6},
  TestID -> "ArcheMeasurement-Cardinality-counts-the-members"
]

(* the vertex density counts the members through each vertex *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    ArcheMeasurement[g, ArcheSegment[1, 16], "VertexDensity"] ===
      KeySort[Counts[Catenate[RandomArcheSegment[ g, ArcheSegment[1, 16], All ]]]]],
  True,
  TestID -> "ArcheMeasurement-VertexDensity-is-the-occupation"
]

(* the edge density counts the members through each arrow *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {members = RandomArcheSegment[ g, ArcheSegment[1, 16], All ]},
    ArcheMeasurement[g, ArcheSegment[1, 16], "EdgeDensity"] ===
      KeySort[Counts[Catenate[Apply[DirectedEdge, Partition[#, 2, 1], {1}] & /@ members]]]],
  True,
  TestID -> "ArcheMeasurement-EdgeDensity-is-the-arrow-occupation"
]

(* every member of a segment has the same length, and the total edge mass is length times count *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {ArcheMeasurement[g, ArcheSegment[1, 16], "Length"] === GraphDistance[g, 1, 16],
     Total[ArcheMeasurement[g, ArcheSegment[1, 16], "EdgeDensity"]] ==
       ArcheMeasurement[g, ArcheSegment[1, 16], "Length"] ArcheMeasurement[g, ArcheSegment[1, 16], "Cardinality"]}],
  {True, True},
  TestID -> "ArcheMeasurement-Length-and-total-edge-mass"
]

(* the rays out of a vertex may end on several layers, and then the length is the list of the
   lengths present; one number when the members share it *)
VerificationTest[
  {ArcheMeasurement[PathGraph[Range[7]], ArcheHalfLine[3, 3], "Length"],
   ArcheMeasurement[GridGraph[{3, 3}], ArcheHalfLine[5, 5], "Length"]},
  {{2, 4}, 2},
  TestID -> "ArcheMeasurement-Length-lists-differing-lengths"
]

(* ===== the two measures of the support ===== *)

(* a row of the 3 x 3 grid: every vertex of it has a neighbour outside *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    ArcheMeasurement[g, ArcheSegment[1, 3], {"CountingMeasure", "RiemannianMeasure"}]],
  <|"CountingMeasure" -> 3, "RiemannianMeasure" -> 0|>,
  TestID -> "ArcheMeasurement-measures-of-a-boundary-row"
]

(* the interval from corner to corner fills the grid, so nothing of it touches the outside *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    ArcheMeasurement[g, ArcheSegment[1, 9], {"CountingMeasure", "RiemannianMeasure"}]],
  <|"CountingMeasure" -> 9, "RiemannianMeasure" -> 9|>,
  TestID -> "ArcheMeasurement-measures-of-a-filling-interval"
]

(* ===== a List of region heads reads off one distance matrix what the heads read one by one ===== *)

(* balls, shells, bands, tubes about a vertex, a set and a segment, under the three readings; a list holding a sliced solid or a profile is
   read head by head *)
VerificationTest[
  With[{g = GridGraph[{7, 7}],
        regions = {ArcheBall[25, 2], ArcheBall[25, 2.5], ArcheBall[{1, 49}, 3], ArcheShell[25, 3], ArcheShell[25, {1, 2}],
          ArcheBall[25, {1.5, 3}], ArcheTube[25, 1], ArcheTube[{1, 49}, 2], ArcheTube[ArcheSegment[1, 49], 1],
          ArcheTube[ArcheSegment[25, 3], {1, 2}]},
        solids = {ArcheCylinder[Range[8, 14], 1], ArcheCone[{1, 9, 17, 25}, 1], ArcheTube[{1, 9, 17}, {0, 1, 2}]}},
    Table[{ArcheMeasurement[g, regions, prop] === (ArcheMeasurement[g, #, prop] & /@ regions),
        ArcheMeasurement[g, Join[regions, solids], prop] === (ArcheMeasurement[g, #, prop] & /@ Join[regions, solids])},
      {prop, {"VertexDensity", "CountingMeasure", "RiemannianMeasure"}}]],
  ConstantArray[True, {3, 2}],
  TestID -> "ArcheMeasurement-region-list-agrees-with-the-heads"
]

(* a segment between components has no interval, so its tube is empty; the other component is out of every ball *)
VerificationTest[
  With[{g = Graph[{1 <-> 2, 2 <-> 3, 4 <-> 5}]},
    ArcheMeasurement[g, {ArcheTube[ArcheSegment[1, 4], 1], ArcheBall[1, 5], ArcheShell[4, 1]}, "CountingMeasure"]],
  {0, 3, 1},
  TestID -> "ArcheMeasurement-region-list-on-a-disconnected-graph"
]

(* ===== faithfulness ===== *)

(* Circle families have exact carriers; an open arc has its own faithfulness contract. *)
VerificationTest[
  Replace[
    With[{g = GridGraph[{5, 5}]},
    ArcheMeasurement[g, #, "Faithful"] & /@
      {ArcheSegment[1, 25], ArcheHalfLine[1, 2], ArcheInfiniteLine[1, 2], ArcheCircle[13, 3], ArcheArc[13, {3, 11}]}],
    HoldPattern[ ArcheMeasurement[ _Graph, _, "Faithful" ] ] :> Missing[ "NotCertified" ], { 0, Infinity } ],
  {True, True, True, True, Missing[ "NotCertified" ]},
  TestID -> "ArcheMeasurement-Faithful-per-head"
]

(* ===== the calling shapes ===== *)

(* a list of properties gives an association, All gives every property *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {Keys[ArcheMeasurement[g, ArcheSegment[1, 9], {"Length", "Cardinality"}]],
     Keys[ArcheMeasurement[g, ArcheSegment[1, 9], All]]}],
  {{"Length", "Cardinality"},
   {"Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph",
    "CountingMeasure", "RiemannianMeasure"}},
  TestID -> "ArcheMeasurement-property-list-and-All"
]

(* a list of heads measures each *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    ArcheMeasurement[g, {ArcheSegment[1, 3], ArcheSegment[1, 9]}, "Cardinality"]],
  {1, 6},
  TestID -> "ArcheMeasurement-list-of-heads"
]

(* ===== NamedConstructionSampler: the count contract ===== *)

(* the default draw changes with the random state, and a seed makes it reproducible *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ArcheSegment[1, 9]},
    With[{draws = BlockRandom[Table[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, RandomSeeding -> None ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token, RandomSeeding -> None ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], {10}], RandomSeeding -> 1]},
      {draws === BlockRandom[Table[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, RandomSeeding -> None ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token, RandomSeeding -> None ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], {10}], RandomSeeding -> 1],
       Length[DeleteDuplicates[draws]] > 1}]],
  {True, True},
  TestID -> "NamedConstructionSampler-default-draw-is-random-and-seeded"
]

(* a finite draw contains distinct members, and UpTo exhausts a smaller class *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ArcheSegment[1, 9]},
    {members = BlockRandom[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, 3, RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, 3, RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, 3, RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, 3, RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, 3, RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, 3, RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, 3, RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, 3, RandomSeeding -> None ], token_ArcheBall :> { }, token_ArcheShell :> { }, token_ArcheSphere :> RandomArcheSphere[ g, token, 3, RandomSeeding -> None ], token_ArcheTube :> { }, token_ArcheCylinder :> { }, token_ArcheCone :> { }, token_ArcheSolidOfRevolution :> { }, token_ArcheBallHull :> { }, token_ArcheConvexHull :> { }, token_ArcheQuadric :> { }, token_ArcheWalk :> RandomArcheWalk[ g, token, 3, RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, 3, RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, 3, RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], RandomSeeding -> 9],
     upTo = BlockRandom[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheSegment :> RandomArcheSegment[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheCircle :> RandomArcheCircle[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheArc :> RandomArcheArc[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, UpTo[100], RandomSeeding -> None ], token_ArchePlane :> RandomArchePlane[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, UpTo[100], RandomSeeding -> None ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], RandomSeeding -> 9]},
    {Length[members], DuplicateFreeQ[members], AllTrue[members, ArcheMemberQ[g, obj, #] &],
     Length[upTo], DuplicateFreeQ[upTo], Sort[upTo] === Sort[FindPath[g, 1, 9, {4}, All]]}],
  {3, True, True, 6, True, True},
  TestID -> "NamedConstructionSampler-counts-are-distinct-and-UpTo-exhausts"
]

(* All keeps the enumeration order; Identity keeps the old first member *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], obj = ArcheSegment[1, 9]},
    {paths = Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]},
    {paths === Sort[FindPath[g, 1, 9, {4}, All]],
     Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheSegment :> RandomArcheSegment[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheCircle :> RandomArcheCircle[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheArc :> RandomArcheArc[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All, "NextVertexFunction" -> Identity ], token_ArchePlane :> RandomArchePlane[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All, "NextVertexFunction" -> Identity ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ] === paths,
     Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, "NextVertexFunction" -> Identity ], token_ArcheSegment :> RandomArcheSegment[ g, token, "NextVertexFunction" -> Identity ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, "NextVertexFunction" -> Identity ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, "NextVertexFunction" -> Identity ], token_ArcheCircle :> RandomArcheCircle[ g, token, "NextVertexFunction" -> Identity ], token_ArcheArc :> RandomArcheArc[ g, token, "NextVertexFunction" -> Identity ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, "NextVertexFunction" -> Identity ], token_ArchePlane :> RandomArchePlane[ g, token, "NextVertexFunction" -> Identity ], token_ArcheBall :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheShell :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSphere :> RandomArcheSphere[ g, token, "NextVertexFunction" -> Identity ], token_ArcheTube :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCylinder :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheCone :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheSolidOfRevolution :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheBallHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheConvexHull :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheQuadric :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheWalk :> RandomArcheWalk[ g, token, "NextVertexFunction" -> Identity ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, "NextVertexFunction" -> Identity ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, "NextVertexFunction" -> Identity ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ] === First[paths]}],
  {True, True, True},
  TestID -> "NamedConstructionSampler-All-and-Identity-are-deterministic"
]

(* strict counts return no result when there are too few members *)
VerificationTest[
  RandomArcheSegment[ CycleGraph[6], ArcheSegment[1, 4], 3 ],
  { },
  TestID -> "NamedConstructionSampler-strict-shortfall"
]

(* an empty family gives the empty shape *)
VerificationTest[
  With[{g = Graph[{1, 2}, {}]},
    {RandomArcheSegment[ g, ArcheSegment[1, 2] ], RandomArcheSegment[ g, ArcheSegment[1, 2], All ],
     ArcheMeasurement[g, ArcheSegment[1, 2], "Cardinality"]}],
  {{}, {}, 0},
  TestID -> "NamedConstructionSampler-empty-family"
]

(* a vertex is its own segment *)
VerificationTest[
  RandomArcheSegment[ GridGraph[{3, 3}], ArcheSegment[5, 5], All ],
  {{5}},
  TestID -> "NamedConstructionSampler-degenerate-segment"
]

(* ===== ArcheMemberQ ===== *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]}, {obj = ArcheSegment[1, 9]},
    {AllTrue[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ], ArcheMemberQ[g, obj, #] &],
     ArcheMemberQ[g, obj, {1, 2, 5}],
     ArcheMemberQ[g, obj, {1, 2, 3, 6, 5, 8, 9}]}],
  {True, False, False},
  TestID -> "ArcheMemberQ-accepts-exactly-the-members"
]

(* ===== support and thickening ===== *)

VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    {Sort[VertexList[ArcheMeasurement[g, ArcheSegment[1, 3], "Subgraph"]]],
     Sort[VertexList[NeighborhoodGraph[g, Keys @ ArcheMeasurement[g, ArcheSegment[1, 3], "VertexDensity"], 1]]]}],
  {{1, 2, 3}, {1, 2, 3, 4, 5, 6}},
  TestID -> "ArcheMeasurement-support-and-built-in-thickening"
]

(* ===== list-valued vertex labels ===== *)

(* a vertex label may itself be a List, so every lookup goes through Key *)
VerificationTest[
  With[{g = Graph[Map[{Quotient[# - 1, 3] + 1, Mod[# - 1, 3] + 1} &, EdgeList[GridGraph[{3, 3}]], {2}]]},
    {obj = ArcheSegment[{1, 1}, {3, 3}]},
    {ArcheMeasurement[g, obj, "Cardinality"], Length[Replace[ obj, { token_ArchePoint :> RandomArchePoint[ g, token, All ], token_ArcheSegment :> RandomArcheSegment[ g, token, All ], token_ArcheHalfLine :> RandomArcheHalfLine[ g, token, All ], token_ArcheInfiniteLine :> RandomArcheInfiniteLine[ g, token, All ], token_ArcheCircle :> RandomArcheCircle[ g, token, All ], token_ArcheArc :> RandomArcheArc[ g, token, All ], token_ArcheRegularPolygon :> RandomArcheRegularPolygon[ g, token, All ], token_ArchePlane :> RandomArchePlane[ g, token, All ], token_ArcheBall :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheShell :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSphere :> RandomArcheSphere[ g, token, All ], token_ArcheTube :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCylinder :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheCone :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheSolidOfRevolution :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheBallHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheConvexHull :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheQuadric :> { Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] }, token_ArcheWalk :> RandomArcheWalk[ g, token, All ], token_ArcheGeodesic :> RandomArcheGeodesic[ g, token, All ], token_ArcheEllipse :> RandomArcheEllipse[ g, token, All ], token_ArcheIntersection :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ], token_ArcheUnion :> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] } ]],
     Lookup[ArcheMeasurement[g, obj, "VertexDensity"], Key[{2, 2}]]}],
  {6, 6, 4},
  TestID -> "ArcheMeasurement-list-valued-vertex-labels"
]

(* ===== ArcheIntersection / ArcheUnion ===== *)

(* the meeting point of a segment and a circle: the density counts the pairs (geodesic, circle)
   meeting at v, so it is the product of the two occupations on the common vertices *)
VerificationTest[
  With[{g = GridGraph[{9, 9}], c = 41},
    {seg = ArcheSegment[41, 59], cir = ArcheCircle[c, {2, 3}]},
    {ds = ArcheMeasurement[g, seg, "VertexDensity"],
     dc = ArcheMeasurement[g, cir, "VertexDensity"]},
    {meet = ArcheMeasurement[g, ArcheIntersection[seg, cir], "VertexDensity"]},
    {Keys @ meet === Sort @ Intersection[Keys @ ds, Keys @ dc],
     Values @ meet === (Lookup[ds, Key @ #] Lookup[dc, Key @ #] & /@ Keys @ meet),
     meet =!= <||>}],
  {True, True, True},
  TestID -> "ArcheIntersection-segment-meets-circle-density"
]

(* two triangles of the grid meeting at a corner: 3 x 3 geodesics through 8, 6 x 6 through 13 *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ArcheMeasurement[g, ArcheIntersection[ArcheSegment[1, 13], ArcheSegment[5, 13]], "VertexDensity"]],
  <|3 -> 1, 8 -> 9, 13 -> 36|>,
  TestID -> "ArcheIntersection-two-triangles-of-the-grid"
]

(* the union takes the joint support and the sum of the occupations *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {a = ArcheSegment[1, 13], b = ArcheSegment[13, 25]},
    {both = ArcheMeasurement[g, ArcheUnion[a, b], "VertexDensity"]},
    both === KeySort @ Merge[{ArcheMeasurement[g, a, "VertexDensity"],
                              ArcheMeasurement[g, b, "VertexDensity"]}, Total]],
  True,
  TestID -> "ArcheUnion-density-is-the-sum"
]

(* so is its edge density, the sum of its parts', for two crossing segments; an intersection has no edge density *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {a = ArcheSegment[1, 25], b = ArcheSegment[5, 21]},
    {both = ArcheMeasurement[g, ArcheUnion[a, b], "EdgeDensity"]},
    {both === KeySort @ Merge[{ArcheMeasurement[g, a, "EdgeDensity"],
                               ArcheMeasurement[g, b, "EdgeDensity"]}, Total],
     FreeQ[both, _Missing],
     Head @ ArcheMeasurement[g, ArcheIntersection[a, b], "EdgeDensity"],
     Keys @ ArcheMeasurement[g, ArcheUnion[a, b], All]}],
  {True, True, ArcheMeasurement, {"VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure"}},
  TestID -> "ArcheUnion-edge-density-is-the-sum"
]

(* the volumes of an intersection and a union read the same support the density does *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {a = ArcheSegment[1, 13], b = ArcheSegment[13, 25]},
    {ArcheMeasurement[g, ArcheUnion[a, b], "CountingMeasure"] ===
       Length @ Union[Keys @ ArcheMeasurement[g, a, "VertexDensity"],
                      Keys @ ArcheMeasurement[g, b, "VertexDensity"]],
     ArcheMeasurement[g, ArcheIntersection[a, b], "CountingMeasure"],
     Sort @ VertexList @ ArcheMeasurement[g, ArcheIntersection[a, b], "Subgraph"]}],
  {True, 1, {13}},
  TestID -> "ArcheIntersection-volumes-off-the-support"
]

(* an intersection has no members, so All lists only the properties it has *)
VerificationTest[
  Keys @ ArcheMeasurement[GridGraph[{5, 5}],
    ArcheIntersection[ArcheSegment[1, 25], ArcheSegment[5, 21]], All],
  {"VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure"},
  TestID -> "ArcheIntersection-All-lists-its-own-properties"
]

(* a density is its own vertex density, signed or not *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    ArcheMeasurement[g, #, "VertexDensity"] & /@ {<|14 -> 1, 12 -> -1|>, <|13 -> 2, 7 -> 1|>}],
  {<|12 -> -1, 14 -> 1|>, <|7 -> 1, 13 -> 2|>},
  TestID -> "ArcheMeasurement-density-is-its-own-vertex-density"
]

(* the union of signed densities is the sum, a cancelled mass kept as 0; the difference of two balls is the union with a negative *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ArcheMeasurement[g, ArcheUnion[<|12 -> 1, 13 -> 2|>, <|13 -> -2, 14 -> -1|>], "VertexDensity"],
     ArcheMeasurement[g, ArcheUnion[ArcheBall[12, 1], - ArcheMeasurement[g, ArcheBall[14, 1], "VertexDensity"]], "VertexDensity"]}],
  {<|12 -> 1, 13 -> 0, 14 -> -1|>, <|7 -> 1, 9 -> -1, 11 -> 1, 12 -> 1, 13 -> 0, 14 -> -1, 15 -> -1, 17 -> 1, 19 -> -1|>},
  TestID -> "ArcheUnion-signed-density-is-the-sum"
]

(* the intersection of signed densities is the product on the common support, also beside a region *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {ArcheMeasurement[g, ArcheIntersection[<|12 -> 1, 13 -> 2|>, <|13 -> -2, 14 -> -1|>], "VertexDensity"],
     ArcheMeasurement[g, ArcheIntersection[ArcheBall[13, 1], <|13 -> -2, 14 -> -1, 1 -> 5|>], "VertexDensity"]}],
  {<|13 -> -4|>, <|13 -> -2, 14 -> -1|>},
  TestID -> "ArcheIntersection-signed-density-is-the-product"
]

(* heads on heads are inert without a graph *)
VerificationTest[
  {ArcheIntersection[ArcheSegment[1, 5], ArcheCircle[1, 2]],
   ArcheUnion[ArcheSegment[1, 5], ArcheCircle[1, 2]]},
  {ArcheIntersection[ArcheSegment[1, 5], ArcheCircle[1, 2]],
   ArcheUnion[ArcheSegment[1, 5], ArcheCircle[1, 2]]},
  TestID -> "ArcheIntersection-on-heads-stays-inert"
]

(* a head without a graph is read by its search at the defaults *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {Keys @ ArcheMeasurement[ g, ArcheShell[13, 2], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheShell[ 13, 2 ], "VertexDensity" ],
     MemberQ[{ Keys @ ArcheMeasurement[ g, ArcheBall[13, 1], "VertexDensity" ] }, Keys @ ArcheMeasurement[ g, ArcheBall[13, 1], "VertexDensity" ]],
     RandomArchePoint[ g, ArchePoint[13], All ],
     RandomArcheWalk[ g, ArcheWalk[1, 2, 3] ], RandomArcheWalk[ g, ArcheWalk[1, 3], All ],
     Length @ { Keys @ ArcheMeasurement[ g, ArcheShell[13, 2], "VertexDensity" ] }}],
  {True, True, {13}, {1, 2, 3}, {}, 1},
  TestID -> "NamedConstructionSampler-token-heads-read-by-their-searches"
]

(* a scene circle reads its second argument as a radius, the head as a point *)
VerificationTest[
  With[{g = GridGraph[{7, 7}]},
    {({ graph, token } |-> ( instance |-> instance[[ 1 ]][ syntheticTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { syntheticTarget }, { syntheticTarget == token } ], graph, All ])[g, ArcheCircle[25, {2, 3}]] ===
       RandomArcheCircle[ g, ArcheCircle[25, {2, 3}], All ],
     ({ graph, token } |-> ( instance |-> instance[[ 1 ]][ syntheticTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { syntheticTarget }, { syntheticTarget == token } ], graph, All ])[g, ArcheCircle[25, {2, 3}, "Branches" -> 1]] ===
       RandomArcheCircle[ g, ArcheCircle[25, {2, 3}], UpTo[1] ]}],
  {True, True},
  TestID -> "NamedConstructionSampler-scene-circle-is-by-radius"
]

(* the circle and the closed arc carry the two measures through the support of their vertex density, like every head;
   the band {2, 3} is thin, so every vertex of its circle touches the complement *)
VerificationTest[
  With[{g = GridGraph[{9, 9}]},
    {circle = ArcheCircle[41, {2, 3}], closed = ArcheArc[41, {23, 23}, "RadiusDelta" -> 1]},
    {ArcheMeasurement[g, circle, "CountingMeasure"] === Length @ ArcheMeasurement[g, circle, "VertexDensity"],
     KeyTake[ArcheMeasurement[g, circle, All], {"CountingMeasure", "RiemannianMeasure"}],
     ArcheMeasurement[g, closed, {"CountingMeasure", "RiemannianMeasure"}]}],
  {True, <|"CountingMeasure" -> 16, "RiemannianMeasure" -> 0|>, <|"CountingMeasure" -> 16, "RiemannianMeasure" -> 0|>},
  TestID -> "ArcheMeasurement-two-measures-on-circle-and-closed-arc"
]


geodesicGraph = vertices |-> PathGraph[ vertices, DirectedEdges -> True ];
g33 = GridGraph[ { 3, 3 } ];


(* ===================== ArcheMeasurement ===================== *)

(* ArcheMeasurement is the marginal of any shape to the vertex set with respect to the
   counting measure -- the anchor rule made public.  Raw masses, not a normalisation:
   Total, Merge, KeyMap and KeySelect are the density's own algebra, and dividing by
   Total is the caller's one-liner.  A family of two sets: the shared vertices carry 2 *)
VerificationTest[
  ArcheMeasurement[ g33, { { 1, 2, 3 }, { 2, 3, 4 } }, "VertexDensity" ],
  <| 1 -> 1, 2 -> 2, 3 -> 2, 4 -> 1 |>,
  TestID -> "ArcheMeasurement-family-of-sets-sums-multiplicities"
]

(* one walk: every vertex visited exactly once maps to 1 *)
VerificationTest[
  ArcheMeasurement[ g33, geodesicGraph @ { 1, 2, 3 }, "VertexDensity" ],
  <| 1 -> 1, 2 -> 1, 3 -> 1 |>,
  TestID -> "ArcheMeasurement-single-realisation-all-one"
]

(* a bundle: the total mass is the total length of its realisations, since every
   realisation contributes each of its vertices once *)
VerificationTest[
  With[ { reps = { { 1, 2, 3, 6, 9 }, { 1, 4, 7, 8, 9 }, { 1, 2, 5, 8, 9 } } },
    Total @ Values @ ArcheMeasurement[ g33, geodesicGraph /@ reps, "VertexDensity" ] === Total[ Length /@ reps ] ],
  True,
  TestID -> "ArcheMeasurement-total-mass-is-total-length"
]

(* an interval DAG gives its occupation, the segment's vertex density, list-valued labels included *)
VerificationTest[
  With[ { gList = Graph[ Map[ { Quotient[ # - 1, 3 ] + 1, Mod[ # - 1, 3 ] + 1 } &, EdgeList @ g33, { 2 } ] ] },
    { ArcheMeasurement[ g33, ArcheMeasurement[ g33, ArcheSegment[ 1, 9 ], "Graph" ], "VertexDensity" ] ===
        ArcheMeasurement[ g33, ArcheSegment[ 1, 9 ], "VertexDensity" ],
      ArcheMeasurement[ gList, ArcheMeasurement[ gList, ArcheSegment[ { 1, 1 }, { 3, 3 } ], "Graph" ], "VertexDensity" ][ { 2, 2 } ] } ],
  { True, 4 },
  TestID -> "ArcheMeasurement-interval-DAG-is-the-occupation"
]

(* the empty class yields the empty density *)
VerificationTest[
  ArcheMeasurement[ g33, { }, "VertexDensity" ],
  <||>,
  TestID -> "ArcheMeasurement-empty-class"
]

(* a density is already the marginal, so ArcheMeasurement is the identity on it up to
   key order -- the guarantee that two built by different routes compare SameQ *)
VerificationTest[
  ArcheMeasurement[ g33, <| 2 -> 3, 1 -> 1 |>, "VertexDensity" ],
  <| 1 -> 1, 2 -> 3 |>,
  TestID -> "ArcheMeasurement-density-is-key-sorted-identity"
]

(* Counts promotes a list, Keys demotes a density: the two steps ArcheMeasurement sits
   between, and the reason there is no second coercion in the API *)
VerificationTest[
  With[ { ball = Keys @ ArcheMeasurement[ g33, ArcheBall[5, 1], "VertexDensity" ] },
    Keys @ ArcheMeasurement[ g33, ball, "VertexDensity" ] === Union[ ball ] &&
      ArcheMeasurement[ g33, ball, "VertexDensity" ] === KeySort @ Counts @ ball ],
  True,
  TestID -> "ArcheMeasurement-Counts-promotes-Keys-demotes"
]

(* a bare vertex is the unit mass, even where the label is itself a List: only the
   graph tells a list-labelled vertex from a two-element set *)
VerificationTest[
  With[ { g = GridGraph[ { 2, 2 }, VertexLabels -> None ] },
    { ArcheMeasurement[ g33, 5, "VertexDensity" ],
      ArcheMeasurement[ TessellationGraph[ { 4, 4 }, 1 ], { 1, 1 }, "VertexDensity" ] } ],
  { <| 5 -> 1 |>, <| { 1, 1 } -> 1 |> },
  TestID -> "ArcheMeasurement-vertex-is-unit-mass"
]

(* normalising is the caller's, and both readings the old measure head carried are
   one division away *)
VerificationTest[
  With[ { d = ArcheMeasurement[ g33, <| 1 -> 3, 2 -> 1 |>, "VertexDensity" ] },
    { Max @ Values[ d / Max @ Values @ d ], Total @ Values[ d / Total @ Values @ d ] } ],
  { 1, 1 },
  TestID -> "ArcheMeasurement-normalisations-are-one-division-away"
]

(* ===== the shape reader ===== *)

(* the three rows of the ontology, on a graph whose vertices are integers *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], w = PathGraph[ { 1, 2, 3 }, DirectedEdges -> True ] },
    { ArcheMeasurement[ g, 5, "VertexDensity" ], ArcheMeasurement[ g, { 1, 2 }, "VertexDensity" ], ArcheMeasurement[ g, <| 1 -> 2 |>, "VertexDensity" ], ArcheMeasurement[ g, w, "VertexDensity" ] } ],
  { <| 5 -> 1 |>, <| 1 -> 1, 2 -> 1 |>, <| 1 -> 2 |>, <| 1 -> 1, 2 -> 1, 3 -> 1 |> },
  TestID -> "shape-reader-three-rows"
]

(* the substrate is not decoration: on a graph whose vertex labels are themselves
   lists, only the graph separates a point from a two-element multiset *)
VerificationTest[
  With[ { t = Graph[ { { 1, 1 }, { 2, 1 } }, { { 1, 1 } <-> { 2, 1 } } ],
          g = GridGraph[ { 3, 3 } ] },
    { ArcheMeasurement[ t, { 1, 1 }, "VertexDensity" ], ArcheMeasurement[ g, { 1, 1 }, "VertexDensity" ] } ],
  { <| { 1, 1 } -> 1 |>, <| 1 -> 2 |> },
  TestID -> "shape-reader-is-graph-relative"
]

(* a vertex a graph does not have is neither a point nor -- being an atom -- a multiset *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { VertexQ[ g, 99 ], Head[ ArcheMeasurement[ g, 99, "VertexDensity" ] ] } ],
  { False, ArcheMeasurement },
  TestID -> "shape-reader-off-substrate-vertex"
]

(* a family of realisations reads as its vertex occupation, the sum of the per-member
   Counts, rather than a unit mass -- RandomArcheSegment[g, p, q] no longer wraps its
   family in a DAG (EuclideanInertHeads), so the occupation is just Merge/Total *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { paths = RandomArcheSegment[ g, 1, 9, All ] },
      ArcheMeasurement[ g, paths, "VertexDensity" ] === KeySort @ Merge[ Counts /@ paths, Total ] ] ],
  True,
  TestID -> "walk-anchor-reads-as-occupation"
]

(* the multiset layer is a headless <| atom -> weight |> Association: repetition in
   a list reads as mass, and Keys is the step down to the support *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 4 ] },
    { Counts[ { 1, 1, 2 } ],
      ArcheMeasurement[ g, { 1, 1, 2 }, "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, { 1, 1, 2 }, "VertexDensity" ] } ],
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
    { ArcheMeasurement[ g, 1, "VertexDensity" ],
      ArcheMeasurement[ g, <| 1 -> 1, 2 -> 1 |>, "VertexDensity" ], ArcheMeasurement[ g, { 1, 1, 2 }, "VertexDensity" ],
      ArcheMeasurement[ g, <| 1 -> 3 |>, "VertexDensity" ], ArcheMeasurement[ g, PathGraph[ { 1, 2, 3 }, DirectedEdges -> True ], "VertexDensity" ] } ],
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
  With[ { g = GridGraph[ { 3, 3 } ], s = RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ] },
    { Union[ First /@ s ], Union[ Last /@ s ], ArcheMeasurement[ g, ArcheSegment[ 1, 9 ], "Midpoint" ] } ],
  { { 1 }, { 9 }, <| 3 -> 1, 5 -> 4, 7 -> 1 |> },
  TestID -> "Measure-constructed-at-projection"
]

(* a bounded count is a prefix of the whole class, and a strict count fails on
   under-supply rather than returning fewer *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { Length @ RandomArcheSegment[ g, 1, 16, UpTo[ 2 ] ],
      SubsetQ[ RandomArcheSegment[ g, 1, 16, All ],
               RandomArcheSegment[ g, 1, 16, UpTo[ 2 ] ] ],
      RandomArcheSegment[ g, 1, 16, 1000 ] } ],
  { 2, True, { } },
  TestID -> "bounded-count-is-a-prefix"
]

(* the count contract on RandomArcheSegment: count-less is ONE vertex list, a bounded
   count a List of them, All the whole class -- no DAG any more (EuclideanInertHeads) *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { MatchQ[ RandomArcheSegment[ g, 1, 9 ], { __Integer } ],
      MatchQ[ RandomArcheSegment[ g, 1, 9, 1 ], { { __Integer } } ],
      MatchQ[ RandomArcheSegment[ g, 1, 9, UpTo[ 100 ] ], { { __Integer } .. } ],
      MatchQ[ RandomArcheSegment[ g, 1, 9, All ], { { __Integer } .. } ],
      Length @ RandomArcheSegment[ g, 1, 9, All ] === 6,
      RandomArcheSegment[ g, 1, 9, 7 ] === { } } ],
  { True, True, True, True, True, True },
  TestID -> "RandomArcheSegment-count-contract"
]

(* ===================== the interval DAG carries the family it stands for ===================== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    ArcheMeasurement[ g, ArcheMeasurement[ g, ArcheSegment[ 1, 16 ], "Graph" ], "VertexDensity" ] ===
      ArcheMeasurement[ g, ArcheSegment[ 1, 16 ], "VertexDensity" ] ],
  True,
  TestID -> "DAG-equals-enumerated-density"
]

(* both parities of d(1, t) *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Keys @ ArcheMeasurement[ g, ArcheSegment[ 1, # ], "Midpoint" ] & /@ { 16, 12 } ],
  { { 4, 7, 10, 13 }, { 3, 4, 6, 7, 9, 10 } },
  TestID -> "Midpoint-both-parities"
]


VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ArcheMeasurement[ graph, object[ ], "Cardinality" ] },
        HoldComplete[ result ] === HoldComplete[ ArcheMeasurement[ graph, object[ ], "Cardinality" ] ] ] ] ],
  True,
  TestID -> "ArcheMeasurement-Cardinality-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ArcheMeasurement[ graph, object[ ], "Length" ] },
        HoldComplete[ result ] === HoldComplete[ ArcheMeasurement[ graph, object[ ], "Length" ] ] ] ] ],
  True,
  TestID -> "ArcheMeasurement-Length-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ArcheMeasurement[ graph, object[ ], "VertexDensity" ] },
        HoldComplete[ result ] === HoldComplete[ ArcheMeasurement[ graph, object[ ], "VertexDensity" ] ] ] ] ],
  True,
  TestID -> "ArcheMeasurement-VertexDensity-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ArcheMeasurement[ graph, object[ ], "EdgeDensity" ] },
        HoldComplete[ result ] === HoldComplete[ ArcheMeasurement[ graph, object[ ], "EdgeDensity" ] ] ] ] ],
  True,
  TestID -> "ArcheMeasurement-EdgeDensity-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ArcheMeasurement[ graph, object[ ], "Subgraph" ] },
        HoldComplete[ result ] === HoldComplete[ ArcheMeasurement[ graph, object[ ], "Subgraph" ] ] ] ] ],
  True,
  TestID -> "ArcheMeasurement-Subgraph-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ArcheMeasurement[ graph, object[ ], "CountingMeasure" ] },
        HoldComplete[ result ] === HoldComplete[ ArcheMeasurement[ graph, object[ ], "CountingMeasure" ] ] ] ] ],
  True,
  TestID -> "ArcheMeasurement-CountingMeasure-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ArcheMeasurement[ graph, object[ ], "RiemannianMeasure" ] },
        HoldComplete[ result ] === HoldComplete[ ArcheMeasurement[ graph, object[ ], "RiemannianMeasure" ] ] ] ] ],
  True,
  TestID -> "ArcheMeasurement-RiemannianMeasure-without-reading-stays-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Module[ { object },
      With[ { result = ArcheMemberQ[ graph, object[ ], { 1, 2 } ] },
        HoldComplete[ result ] === HoldComplete[ ArcheMemberQ[ graph, object[ ], { 1, 2 } ] ] ] ] ],
  True,
  TestID -> "ArcheMemberQ-without-graph-stays-unevaluated"
]

(* ===== a List of vertices is one vertex set ===== *)

(* every property reads a vertex list as one set: the corner square of the 3 x 3 grid has one interior vertex *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ArcheMeasurement[ g, { 1, 2, 4, 5 }, "CountingMeasure" ], ArcheMeasurement[ g, { 1, 2, 4, 5 }, "RiemannianMeasure" ],
      VertexList @ ArcheMeasurement[ g, { 1, 2, 4, 5 }, "Subgraph" ] } ],
  { 4, 1, { 1, 2, 4, 5 } },
  TestID -> "ArcheMeasurement-vertex-list-is-one-set"
]

(* a list of properties and All on a vertex list; the density keeps the multiplicity of a repeated vertex *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ArcheMeasurement[ g, { 1, 2, 2 }, { "VertexDensity", "CountingMeasure" } ], Keys @ ArcheMeasurement[ g, { 1, 2 }, All ] } ],
  { <| "VertexDensity" -> <| 1 -> 1, 2 -> 2 |>, "CountingMeasure" -> 2 |>, { "VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } },
  TestID -> "ArcheMeasurement-vertex-list-property-list-and-All"
]

(* a density has the properties of a set: All on the corner square's density gives its four set readings *)
VerificationTest[
  With[ { readings = ArcheMeasurement[ GridGraph[ { 3, 3 } ], <| 1 -> 1, 2 -> 1, 4 -> 1, 5 -> 2 |>, All ] },
    { Keys @ readings, readings[ "CountingMeasure" ], readings[ "RiemannianMeasure" ], VertexList @ readings[ "Subgraph" ] } ],
  { { "VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" }, 4, 1, { 1, 2, 4, 5 } },
  TestID -> "ArcheMeasurement-density-All-is-the-set-readings"
]

VerificationTest[
  With[ { g = PathGraph[ { 1, 2 } ], density = <| 1 -> -1, 2 -> 0 |> },
    { ArcheMeasurement[ g, density, "VertexDensity" ],
      ArcheMeasurement[ g, density, "CountingMeasure" ],
      ArcheMeasurement[ g, density, "RiemannianMeasure" ],
      VertexList @ ArcheMeasurement[ g, density, "Subgraph" ],
      ArcheDistance[ g, density, 2 ],
      ArcheGeometricTest[ g, ArcheGeometricAssertion[ { 2, density }, "Member" ] ],
      ArcheMeasurement[ g, ArcheUnion[ density, <| 1 -> 1 |> ], "CountingMeasure" ] } ],
  { <| 1 -> -1, 2 -> 0 |>, 1, 0, { 1 }, 1, False, 0 },
  TestID -> "ArcheMeasurement-nonzero-support-agrees-with-distance-and-membership"
]

VerificationTest[
  With[ { p = { 1, 10 }, q = { 2, 20 } },
    { g = PathGraph[ { p, q } ], carrier = Graph[ { p, q }, { DirectedEdge[ p, q ] } ] },
    ArcheMeasurement[ g, carrier, "VertexDensity" ] ],
  <| { 1, 10 } -> 1, { 2, 20 } -> 1 |>,
  TestID -> "ArcheMeasurement-preserves-position-shaped-substrate-labels"
]

EndTestSection[]
