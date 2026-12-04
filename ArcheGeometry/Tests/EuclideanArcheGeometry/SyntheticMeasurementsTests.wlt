VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"VertexDensity"],
  <|2->1,4->1|>,
  TestID -> "T5-ArcheMidpointVertexDensity"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"Cardinality"],
  2,
  TestID -> "T5-ArcheMidpointCardinality"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"CountingMeasure"],
  2,
  TestID -> "T5-ArcheMidpointCountingMeasure"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"RiemannianMeasure"],
  0,
  TestID -> "T5-ArcheMidpointRiemannianMeasure"
]

VerificationTest[
  VertexList[ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"Subgraph"]],
  {2,4},
  TestID -> "T5-ArcheMidpointsubgraph"
]

VerificationTest[
  ArcheMemberQ[CycleGraph[4],ArcheMidpoint[1,3],2],
  True,
  TestID -> "T5-ArcheMidpointmember"
]

VerificationTest[
  ArcheMemberQ[CycleGraph[4],ArcheMidpoint[1,3],1],
  False,
  TestID -> "T5-ArcheMidpointnonmember"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"Graph"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheMidpointunsupportedGraph"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"EdgeDensity"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheMidpointunsupportedEdgeDensity"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"Length"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheMidpointunsupportedLength"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"Area"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheMidpointunsupportedArea"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3],"Volume"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheMidpointunsupportedVolume"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheMidpoint[1,3], "VertexDensity" ],
  <|2->1,4->1|>,
  TestID -> "T5-ArcheMidpointdensity"
]

VerificationTest[
  ArcheDistance[CycleGraph[4],ArcheMidpoint[1,3],1],
  1,
  TestID -> "T5-ArcheMidpointdistance"
]

VerificationTest[
  With[{g=CycleGraph[4]},SeedRandom[831];With[{expected=RandomInteger[100000]},SeedRandom[831];ArcheMeasurement[g,ArcheMidpoint[1,3],All];ArcheMemberQ[g,ArcheMidpoint[1,3],2];ArcheDistance[g,ArcheMidpoint[1,3],1];RandomInteger[100000]===expected]],
  True,
  TestID -> "T5-ArcheMidpointrng"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"VertexDensity"],
  <|2->1,4->1|>,
  TestID -> "T5-ArchePerpendicularBisectorVertexDensity"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"Cardinality"],
  1,
  TestID -> "T5-ArchePerpendicularBisectorCardinality"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"CountingMeasure"],
  2,
  TestID -> "T5-ArchePerpendicularBisectorCountingMeasure"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"RiemannianMeasure"],
  0,
  TestID -> "T5-ArchePerpendicularBisectorRiemannianMeasure"
]

VerificationTest[
  VertexList[ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"Subgraph"]],
  {2,4},
  TestID -> "T5-ArchePerpendicularBisectorsubgraph"
]

VerificationTest[
  ArcheMemberQ[CycleGraph[4],ArchePerpendicularBisector[1,3],{2,4}],
  True,
  TestID -> "T5-ArchePerpendicularBisectormember"
]

VerificationTest[
  ArcheMemberQ[CycleGraph[4],ArchePerpendicularBisector[1,3],{2}],
  False,
  TestID -> "T5-ArchePerpendicularBisectornonmember"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"Graph"]],
  ArcheMeasurement,
  TestID -> "T5-ArchePerpendicularBisectorunsupportedGraph"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"EdgeDensity"]],
  ArcheMeasurement,
  TestID -> "T5-ArchePerpendicularBisectorunsupportedEdgeDensity"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"Length"]],
  ArcheMeasurement,
  TestID -> "T5-ArchePerpendicularBisectorunsupportedLength"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"Area"]],
  ArcheMeasurement,
  TestID -> "T5-ArchePerpendicularBisectorunsupportedArea"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3],"Volume"]],
  ArcheMeasurement,
  TestID -> "T5-ArchePerpendicularBisectorunsupportedVolume"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArchePerpendicularBisector[1,3], "VertexDensity" ],
  <|2->1,4->1|>,
  TestID -> "T5-ArchePerpendicularBisectordensity"
]

VerificationTest[
  ArcheDistance[CycleGraph[4],ArchePerpendicularBisector[1,3],1],
  1,
  TestID -> "T5-ArchePerpendicularBisectordistance"
]

VerificationTest[
  With[{g=CycleGraph[4]},SeedRandom[831];With[{expected=RandomInteger[100000]},SeedRandom[831];ArcheMeasurement[g,ArchePerpendicularBisector[1,3],All];ArcheMemberQ[g,ArchePerpendicularBisector[1,3],{2,4}];ArcheDistance[g,ArchePerpendicularBisector[1,3],1];RandomInteger[100000]===expected]],
  True,
  TestID -> "T5-ArchePerpendicularBisectorrng"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"VertexDensity"],
  <|2->1,4->1|>,
  TestID -> "T5-ArcheRegionNearestVertexDensity"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"Cardinality"],
  2,
  TestID -> "T5-ArcheRegionNearestCardinality"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"CountingMeasure"],
  2,
  TestID -> "T5-ArcheRegionNearestCountingMeasure"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"RiemannianMeasure"],
  0,
  TestID -> "T5-ArcheRegionNearestRiemannianMeasure"
]

VerificationTest[
  VertexList[ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"Subgraph"]],
  {2,4},
  TestID -> "T5-ArcheRegionNearestsubgraph"
]

VerificationTest[
  ArcheMemberQ[CycleGraph[4],ArcheRegionNearest[{2,4},1],2],
  True,
  TestID -> "T5-ArcheRegionNearestmember"
]

VerificationTest[
  ArcheMemberQ[CycleGraph[4],ArcheRegionNearest[{2,4},1],1],
  False,
  TestID -> "T5-ArcheRegionNearestnonmember"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"Graph"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheRegionNearestunsupportedGraph"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"EdgeDensity"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheRegionNearestunsupportedEdgeDensity"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"Length"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheRegionNearestunsupportedLength"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"Area"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheRegionNearestunsupportedArea"
]

VerificationTest[
  Head[ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1],"Volume"]],
  ArcheMeasurement,
  TestID -> "T5-ArcheRegionNearestunsupportedVolume"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[{2,4},1], "VertexDensity" ],
  <|2->1,4->1|>,
  TestID -> "T5-ArcheRegionNearestdensity"
]

VerificationTest[
  ArcheDistance[CycleGraph[4],ArcheRegionNearest[{2,4},1],1],
  1,
  TestID -> "T5-ArcheRegionNearestdistance"
]

VerificationTest[
  With[{g=CycleGraph[4]},SeedRandom[831];With[{expected=RandomInteger[100000]},SeedRandom[831];ArcheMeasurement[g,ArcheRegionNearest[{2,4},1],All];ArcheMemberQ[g,ArcheRegionNearest[{2,4},1],2];ArcheDistance[g,ArcheRegionNearest[{2,4},1],1];RandomInteger[100000]===expected]],
  True,
  TestID -> "T5-ArcheRegionNearestrng"
]

VerificationTest[
  ArcheMeasurement[Graph[{1,2},{}],ArcheMidpoint[1,2],"VertexDensity"],
  <||>,
  TestID -> "T5-emptyVertexDensity"
]

VerificationTest[
  ArcheMeasurement[Graph[{1,2},{}],ArcheMidpoint[1,2],"Cardinality"],
  0,
  TestID -> "T5-emptyCardinality"
]

VerificationTest[
  ArcheMeasurement[Graph[{1,2},{}],ArcheMidpoint[1,2],"CountingMeasure"],
  0,
  TestID -> "T5-emptyCountingMeasure"
]

VerificationTest[
  ArcheMeasurement[Graph[{1,2},{}],ArcheMidpoint[1,2],"RiemannianMeasure"],
  0,
  TestID -> "T5-emptyRiemannianMeasure"
]

VerificationTest[
  VertexCount[ArcheMeasurement[Graph[{1,2},{}],ArcheMidpoint[1,2],"Subgraph"]],
  0,
  TestID -> "T5-empty-subgraph"
]

VerificationTest[
  ArcheMemberQ[Graph[{1,2},{}],ArcheMidpoint[1,2],1],
  False,
  TestID -> "T5-empty-member"
]

VerificationTest[
  ArcheDistance[Graph[{1,2},{}],ArcheMidpoint[1,2],1],
  Infinity,
  TestID -> "T5-empty-distance"
]

VerificationTest[
  ArcheDistance[Graph[{1,2},{}],{1},{2}],
  Infinity,
  TestID -> "T5-disconnected-distance"
]

VerificationTest[
  ArcheDistance[PathGraph[Range[4]],<|1->0,4->2|>,1],
  3,
  TestID -> "T5-distance-nonzero"
]

VerificationTest[
  ArcheDistance[PathGraph[Range[4]],{1,2},{3,4}],
  1,
  TestID -> "T5-region-distance"
]

VerificationTest[
  ArcheDistance[PathGraph[Range[4]],{1,2},{3,4},"Aggregation"->Max],
  3,
  TestID -> "T5-distance-max"
]

VerificationTest[
  ArcheDistance[PathGraph[Range[4]],ArcheBall[1,1],4],
  2,
  TestID -> "T5-old-region-distance"
]

VerificationTest[
  Head[ArcheDistance[PathGraph[{1,2}],99,1]],
  ArcheDistance,
  TestID -> "T5-invalid-distance"
]

VerificationTest[
  Head[ArcheMemberQ[CycleGraph[4],ArcheMidpoint[1,3],99]],
  ArcheMemberQ,
  TestID -> "T5-invalid-member"
]

VerificationTest[
  Head[ArcheMeasurement[PathGraph[{1,2}],ArcheMidpoint[1,99],"CountingMeasure"]],
  ArcheMeasurement,
  TestID -> "T5-nonmatch59"
]

VerificationTest[
  Head[ArcheMeasurement[PathGraph[{1,2}],ArcheMidpoint[1,99], "VertexDensity" ]],
  ArcheMeasurement,
  TestID -> "T5-nonmatch60"
]

VerificationTest[
  Head[ArcheMeasurement[PathGraph[{1,2},DirectedEdges->True],ArcheMidpoint[1,2],"VertexDensity"]],
  ArcheMeasurement,
  TestID -> "T5-nonmatch61"
]

VerificationTest[
  With[{g=Graph[{{},{1},{2}},{UndirectedEdge[{},{1}],UndirectedEdge[{1},{2}]}]}, {ArcheMeasurement[g,ArcheMidpoint[{},{2}], "VertexDensity" ],ArcheMemberQ[g,ArcheMidpoint[{},{2}],{1}],ArcheDistance[g,{}, {2}]}],
  {<|{1}->1|>,True,2},
  TestID -> "T5-list-labels"
]

VerificationTest[
  With[{g=Graph[{ArcheMidpoint[1,2],x},{UndirectedEdge[ArcheMidpoint[1,2],x]}]}, {ArcheMeasurement[g,ArcheMidpoint[1,2], "VertexDensity" ],ArcheDistance[g,ArcheMidpoint[1,2],x]}],
  {<|ArcheMidpoint[1,2]->1|>,1},
  TestID -> "T5-inert-label"
]

VerificationTest[
  ArcheMeasurement[PathGraph[Range[4]],ArchePerpendicularBisector[1,1],"RiemannianMeasure"],
  4,
  TestID -> "T5-full-component-interior"
]

VerificationTest[
  ArcheMeasurement[PathGraph[{1,2}],ArcheSegment[1,2],"Midpoint"],
  <|1->1,2->1|>,
  TestID -> "T5-old-midpoint"
]

VerificationTest[
  ArcheMeasurement[CycleGraph[4],ArcheRegionNearest[ArcheMidpoint[1,3],1], "VertexDensity" ],
  <|2->1,4->1|>,
  TestID -> "T5-nested-nearest"
]

VerificationTest[
  ArcheDistance[PathGraph[Range[4]],PathGraph[{1,2}],4],
  2,
  TestID -> "T5-raw-graph-distance"
]

VerificationTest[
  ArcheMeasurement[PathGraph[Range[3]],ArcheSegment[1,3,1],"Length"],
  4,
  TestID -> "T5-repeated-traversal-length"
]

VerificationTest[
  With[{g=Graph[{{},{1},{2}},{UndirectedEdge[{},{1}],UndirectedEdge[{1},{2}]}]}, {ArcheMemberQ[g,ArcheMidpoint[{},{}],{}],ArcheMeasurement[g,ArchePerpendicularBisector[{1},{1}],"RiemannianMeasure"]}],
  {True,3},
  TestID -> "T5-empty-list-member-interior"
]

VerificationTest[
  ArcheDistance[Graph[{},{}],{},{}],
  Infinity,
  TestID -> "T5-empty-graph-distance"
]



VerificationTest[
  With[ { graph = CompleteGraph[ 4 ] },
    FindArcheEquidistantSet[ graph, { 1, 2, 3 } ] ===
      Keys @ ArcheMeasurement[ graph,
        ArcheIntersection[ ArchePerpendicularBisector[ 1, 2 ], ArchePerpendicularBisector[ 2, 3 ] ], "VertexDensity" ] ],
  True,
  TestID -> "bisector-multipoint-intersection"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    ( instance |-> instance[[ 1 ]][ region ] ) /@
      RandomArcheSceneInstance[ ArcheScene[ { region }, { region == ArchePerpendicularBisector[ 1, 3 ] } ], graph, All ] ],
  { { 2, 4 } },
  TestID -> "bisector-scene-one-locus"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    RandomArchePoint[ graph, ArchePoint[ ArchePerpendicularBisector[ 1, 3 ] ], All ] ],
  { 2, 4 },
  TestID -> "bisector-explicit-point-family"
]


VerificationTest[
  With[ { graph = PathGraph[ { 1, 2 } ] },
    { ArcheMeasurement[ graph, ArchePerpendicularBisector[ 1, 2 ], "Cardinality" ],
      ArcheMeasurement[ graph, ArchePerpendicularBisector[ 1, 2 ], "CountingMeasure" ],
      ArcheMemberQ[ graph, ArchePerpendicularBisector[ 1, 2 ], { } ] } ],
  { 1, 0, True },
  TestID -> "bisector-empty-locus-is-one-set"
]
