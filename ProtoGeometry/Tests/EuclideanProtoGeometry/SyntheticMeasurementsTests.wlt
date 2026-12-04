VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"VertexDensity"],
  <|2->1,4->1|>,
  TestID -> "T5-ProtoMidpointVertexDensity"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"Cardinality"],
  2,
  TestID -> "T5-ProtoMidpointCardinality"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"CountingMeasure"],
  2,
  TestID -> "T5-ProtoMidpointCountingMeasure"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"RiemannianMeasure"],
  0,
  TestID -> "T5-ProtoMidpointRiemannianMeasure"
]

VerificationTest[
  VertexList[ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"Subgraph"]],
  {2,4},
  TestID -> "T5-ProtoMidpointsubgraph"
]

VerificationTest[
  ProtoMemberQ[CycleGraph[4],ProtoMidpoint[1,3],2],
  True,
  TestID -> "T5-ProtoMidpointmember"
]

VerificationTest[
  ProtoMemberQ[CycleGraph[4],ProtoMidpoint[1,3],1],
  False,
  TestID -> "T5-ProtoMidpointnonmember"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"Graph"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoMidpointunsupportedGraph"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"EdgeDensity"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoMidpointunsupportedEdgeDensity"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"Length"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoMidpointunsupportedLength"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"Area"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoMidpointunsupportedArea"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3],"Volume"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoMidpointunsupportedVolume"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoMidpoint[1,3], "VertexDensity" ],
  <|2->1,4->1|>,
  TestID -> "T5-ProtoMidpointdensity"
]

VerificationTest[
  ProtoDistance[CycleGraph[4],ProtoMidpoint[1,3],1],
  1,
  TestID -> "T5-ProtoMidpointdistance"
]

VerificationTest[
  With[{g=CycleGraph[4]},SeedRandom[831];With[{expected=RandomInteger[100000]},SeedRandom[831];ProtoMeasurement[g,ProtoMidpoint[1,3],All];ProtoMemberQ[g,ProtoMidpoint[1,3],2];ProtoDistance[g,ProtoMidpoint[1,3],1];RandomInteger[100000]===expected]],
  True,
  TestID -> "T5-ProtoMidpointrng"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"VertexDensity"],
  <|2->1,4->1|>,
  TestID -> "T5-ProtoPerpendicularBisectorVertexDensity"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"Cardinality"],
  1,
  TestID -> "T5-ProtoPerpendicularBisectorCardinality"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"CountingMeasure"],
  2,
  TestID -> "T5-ProtoPerpendicularBisectorCountingMeasure"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"RiemannianMeasure"],
  0,
  TestID -> "T5-ProtoPerpendicularBisectorRiemannianMeasure"
]

VerificationTest[
  VertexList[ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"Subgraph"]],
  {2,4},
  TestID -> "T5-ProtoPerpendicularBisectorsubgraph"
]

VerificationTest[
  ProtoMemberQ[CycleGraph[4],ProtoPerpendicularBisector[1,3],{2,4}],
  True,
  TestID -> "T5-ProtoPerpendicularBisectormember"
]

VerificationTest[
  ProtoMemberQ[CycleGraph[4],ProtoPerpendicularBisector[1,3],{2}],
  False,
  TestID -> "T5-ProtoPerpendicularBisectornonmember"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"Graph"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoPerpendicularBisectorunsupportedGraph"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"EdgeDensity"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoPerpendicularBisectorunsupportedEdgeDensity"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"Length"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoPerpendicularBisectorunsupportedLength"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"Area"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoPerpendicularBisectorunsupportedArea"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3],"Volume"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoPerpendicularBisectorunsupportedVolume"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoPerpendicularBisector[1,3], "VertexDensity" ],
  <|2->1,4->1|>,
  TestID -> "T5-ProtoPerpendicularBisectordensity"
]

VerificationTest[
  ProtoDistance[CycleGraph[4],ProtoPerpendicularBisector[1,3],1],
  1,
  TestID -> "T5-ProtoPerpendicularBisectordistance"
]

VerificationTest[
  With[{g=CycleGraph[4]},SeedRandom[831];With[{expected=RandomInteger[100000]},SeedRandom[831];ProtoMeasurement[g,ProtoPerpendicularBisector[1,3],All];ProtoMemberQ[g,ProtoPerpendicularBisector[1,3],{2,4}];ProtoDistance[g,ProtoPerpendicularBisector[1,3],1];RandomInteger[100000]===expected]],
  True,
  TestID -> "T5-ProtoPerpendicularBisectorrng"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"VertexDensity"],
  <|2->1,4->1|>,
  TestID -> "T5-ProtoRegionNearestVertexDensity"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"Cardinality"],
  2,
  TestID -> "T5-ProtoRegionNearestCardinality"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"CountingMeasure"],
  2,
  TestID -> "T5-ProtoRegionNearestCountingMeasure"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"RiemannianMeasure"],
  0,
  TestID -> "T5-ProtoRegionNearestRiemannianMeasure"
]

VerificationTest[
  VertexList[ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"Subgraph"]],
  {2,4},
  TestID -> "T5-ProtoRegionNearestsubgraph"
]

VerificationTest[
  ProtoMemberQ[CycleGraph[4],ProtoRegionNearest[{2,4},1],2],
  True,
  TestID -> "T5-ProtoRegionNearestmember"
]

VerificationTest[
  ProtoMemberQ[CycleGraph[4],ProtoRegionNearest[{2,4},1],1],
  False,
  TestID -> "T5-ProtoRegionNearestnonmember"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"Graph"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoRegionNearestunsupportedGraph"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"EdgeDensity"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoRegionNearestunsupportedEdgeDensity"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"Length"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoRegionNearestunsupportedLength"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"Area"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoRegionNearestunsupportedArea"
]

VerificationTest[
  Head[ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1],"Volume"]],
  ProtoMeasurement,
  TestID -> "T5-ProtoRegionNearestunsupportedVolume"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[{2,4},1], "VertexDensity" ],
  <|2->1,4->1|>,
  TestID -> "T5-ProtoRegionNearestdensity"
]

VerificationTest[
  ProtoDistance[CycleGraph[4],ProtoRegionNearest[{2,4},1],1],
  1,
  TestID -> "T5-ProtoRegionNearestdistance"
]

VerificationTest[
  With[{g=CycleGraph[4]},SeedRandom[831];With[{expected=RandomInteger[100000]},SeedRandom[831];ProtoMeasurement[g,ProtoRegionNearest[{2,4},1],All];ProtoMemberQ[g,ProtoRegionNearest[{2,4},1],2];ProtoDistance[g,ProtoRegionNearest[{2,4},1],1];RandomInteger[100000]===expected]],
  True,
  TestID -> "T5-ProtoRegionNearestrng"
]

VerificationTest[
  ProtoMeasurement[Graph[{1,2},{}],ProtoMidpoint[1,2],"VertexDensity"],
  <||>,
  TestID -> "T5-emptyVertexDensity"
]

VerificationTest[
  ProtoMeasurement[Graph[{1,2},{}],ProtoMidpoint[1,2],"Cardinality"],
  0,
  TestID -> "T5-emptyCardinality"
]

VerificationTest[
  ProtoMeasurement[Graph[{1,2},{}],ProtoMidpoint[1,2],"CountingMeasure"],
  0,
  TestID -> "T5-emptyCountingMeasure"
]

VerificationTest[
  ProtoMeasurement[Graph[{1,2},{}],ProtoMidpoint[1,2],"RiemannianMeasure"],
  0,
  TestID -> "T5-emptyRiemannianMeasure"
]

VerificationTest[
  VertexCount[ProtoMeasurement[Graph[{1,2},{}],ProtoMidpoint[1,2],"Subgraph"]],
  0,
  TestID -> "T5-empty-subgraph"
]

VerificationTest[
  ProtoMemberQ[Graph[{1,2},{}],ProtoMidpoint[1,2],1],
  False,
  TestID -> "T5-empty-member"
]

VerificationTest[
  ProtoDistance[Graph[{1,2},{}],ProtoMidpoint[1,2],1],
  Infinity,
  TestID -> "T5-empty-distance"
]

VerificationTest[
  ProtoDistance[Graph[{1,2},{}],{1},{2}],
  Infinity,
  TestID -> "T5-disconnected-distance"
]

VerificationTest[
  ProtoDistance[PathGraph[Range[4]],<|1->0,4->2|>,1],
  3,
  TestID -> "T5-distance-nonzero"
]

VerificationTest[
  ProtoDistance[PathGraph[Range[4]],{1,2},{3,4}],
  1,
  TestID -> "T5-region-distance"
]

VerificationTest[
  ProtoDistance[PathGraph[Range[4]],{1,2},{3,4},"Aggregation"->Max],
  3,
  TestID -> "T5-distance-max"
]

VerificationTest[
  ProtoDistance[PathGraph[Range[4]],ProtoBall[1,1],4],
  2,
  TestID -> "T5-old-region-distance"
]

VerificationTest[
  Head[ProtoDistance[PathGraph[{1,2}],99,1]],
  ProtoDistance,
  TestID -> "T5-invalid-distance"
]

VerificationTest[
  Head[ProtoMemberQ[CycleGraph[4],ProtoMidpoint[1,3],99]],
  ProtoMemberQ,
  TestID -> "T5-invalid-member"
]

VerificationTest[
  Head[ProtoMeasurement[PathGraph[{1,2}],ProtoMidpoint[1,99],"CountingMeasure"]],
  ProtoMeasurement,
  TestID -> "T5-nonmatch59"
]

VerificationTest[
  Head[ProtoMeasurement[PathGraph[{1,2}],ProtoMidpoint[1,99], "VertexDensity" ]],
  ProtoMeasurement,
  TestID -> "T5-nonmatch60"
]

VerificationTest[
  Head[ProtoMeasurement[PathGraph[{1,2},DirectedEdges->True],ProtoMidpoint[1,2],"VertexDensity"]],
  ProtoMeasurement,
  TestID -> "T5-nonmatch61"
]

VerificationTest[
  With[{g=Graph[{{},{1},{2}},{UndirectedEdge[{},{1}],UndirectedEdge[{1},{2}]}]}, {ProtoMeasurement[g,ProtoMidpoint[{},{2}], "VertexDensity" ],ProtoMemberQ[g,ProtoMidpoint[{},{2}],{1}],ProtoDistance[g,{}, {2}]}],
  {<|{1}->1|>,True,2},
  TestID -> "T5-list-labels"
]

VerificationTest[
  With[{g=Graph[{ProtoMidpoint[1,2],x},{UndirectedEdge[ProtoMidpoint[1,2],x]}]}, {ProtoMeasurement[g,ProtoMidpoint[1,2], "VertexDensity" ],ProtoDistance[g,ProtoMidpoint[1,2],x]}],
  {<|ProtoMidpoint[1,2]->1|>,1},
  TestID -> "T5-inert-label"
]

VerificationTest[
  ProtoMeasurement[PathGraph[Range[4]],ProtoPerpendicularBisector[1,1],"RiemannianMeasure"],
  4,
  TestID -> "T5-full-component-interior"
]

VerificationTest[
  ProtoMeasurement[PathGraph[{1,2}],ProtoSegment[1,2],"Midpoint"],
  <|1->1,2->1|>,
  TestID -> "T5-old-midpoint"
]

VerificationTest[
  ProtoMeasurement[CycleGraph[4],ProtoRegionNearest[ProtoMidpoint[1,3],1], "VertexDensity" ],
  <|2->1,4->1|>,
  TestID -> "T5-nested-nearest"
]

VerificationTest[
  ProtoDistance[PathGraph[Range[4]],PathGraph[{1,2}],4],
  2,
  TestID -> "T5-raw-graph-distance"
]

VerificationTest[
  ProtoMeasurement[PathGraph[Range[3]],ProtoSegment[1,3,1],"Length"],
  4,
  TestID -> "T5-repeated-traversal-length"
]

VerificationTest[
  With[{g=Graph[{{},{1},{2}},{UndirectedEdge[{},{1}],UndirectedEdge[{1},{2}]}]}, {ProtoMemberQ[g,ProtoMidpoint[{},{}],{}],ProtoMeasurement[g,ProtoPerpendicularBisector[{1},{1}],"RiemannianMeasure"]}],
  {True,3},
  TestID -> "T5-empty-list-member-interior"
]

VerificationTest[
  ProtoDistance[Graph[{},{}],{},{}],
  Infinity,
  TestID -> "T5-empty-graph-distance"
]



VerificationTest[
  With[ { graph = CompleteGraph[ 4 ] },
    FindProtoEquidistantSet[ graph, { 1, 2, 3 } ] ===
      Keys @ ProtoMeasurement[ graph,
        ProtoIntersection[ ProtoPerpendicularBisector[ 1, 2 ], ProtoPerpendicularBisector[ 2, 3 ] ], "VertexDensity" ] ],
  True,
  TestID -> "bisector-multipoint-intersection"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    ( instance |-> instance[[ 1 ]][ region ] ) /@
      RandomProtoSceneInstance[ ProtoScene[ { region }, { region == ProtoPerpendicularBisector[ 1, 3 ] } ], graph, All ] ],
  { { 2, 4 } },
  TestID -> "bisector-scene-one-locus"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    RandomProtoPoint[ graph, ProtoPoint[ ProtoPerpendicularBisector[ 1, 3 ] ], All ] ],
  { 2, 4 },
  TestID -> "bisector-explicit-point-family"
]


VerificationTest[
  With[ { graph = PathGraph[ { 1, 2 } ] },
    { ProtoMeasurement[ graph, ProtoPerpendicularBisector[ 1, 2 ], "Cardinality" ],
      ProtoMeasurement[ graph, ProtoPerpendicularBisector[ 1, 2 ], "CountingMeasure" ],
      ProtoMemberQ[ graph, ProtoPerpendicularBisector[ 1, 2 ], { } ] } ],
  { 1, 0, True },
  TestID -> "bisector-empty-locus-is-one-set"
]
