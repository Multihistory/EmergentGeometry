VerificationTest[
  NameQ[ "System`ProtoEquidistantSet" ],
  False,
  TestID -> "equidistant-no-system-collision"
]

VerificationTest[
  ProtoMeasurement[ CompleteGraph[ 4 ], ProtoEquidistantSet[ { 1, 2, 3 } ], "VertexDensity" ],
  <| 4 -> 1 |>,
  TestID -> "equidistant-three-anchor-locus"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    ProtoMeasurement[ graph, ProtoEquidistantSet[ { 1, 3 } ], "VertexDensity" ] ===
      ProtoMeasurement[ graph, ProtoPerpendicularBisector[ 1, 3 ], "VertexDensity" ] ],
  True,
  TestID -> "equidistant-two-anchors-are-bisector"
]

VerificationTest[
  With[ { graph = CompleteGraph[ 5 ] },
    ProtoMeasurement[ graph, ProtoEquidistantSet[ { 1, 2, 3, 4 } ], "VertexDensity" ] ===
      ProtoMeasurement[ graph, ProtoIntersection[ ProtoPerpendicularBisector[ 1, 2 ],
        ProtoPerpendicularBisector[ 2, 3 ], ProtoPerpendicularBisector[ 3, 4 ] ], "VertexDensity" ] ],
  True,
  TestID -> "equidistant-is-intersection-of-bisectors"
]

VerificationTest[
  With[ { graph = Graph[ { 1, 2, 3 }, { UndirectedEdge[ 1, 2 ] } ] },
    { ProtoMeasurement[ graph, ProtoEquidistantSet[ { 1 } ], "VertexDensity" ],
      ProtoMeasurement[ graph, ProtoEquidistantSet[ { 1, 1 } ], "VertexDensity" ],
      ProtoMeasurement[ graph, ProtoEquidistantSet[ { 1, 3 } ], "VertexDensity" ] } ],
  { <| 1 -> 1, 2 -> 1 |>, <| 1 -> 1, 2 -> 1 |>, <| |> },
  TestID -> "equidistant-finite-distance-components"
]

VerificationTest[
  ProtoMeasurement[ Graph[ { 3, 1, 2 }, { } ], ProtoEquidistantSet[ { } ], "VertexDensity" ],
  <| 3 -> 1, 1 -> 1, 2 -> 1 |>,
  TestID -> "equidistant-empty-anchors-all-vertices"
]

VerificationTest[
  ProtoMeasurement[ Graph[ { }, { } ], ProtoEquidistantSet[ { } ], "CountingMeasure" ],
  0,
  TestID -> "equidistant-empty-graph"
]

VerificationTest[
  With[ { graph = PathGraph[ { 1, 2 } ], object = ProtoEquidistantSet[ { 1, 2 } ] },
    { ProtoMeasurement[ graph, object, "Cardinality" ], ProtoMeasurement[ graph, object, "CountingMeasure" ],
      ProtoMemberQ[ graph, object, { } ] } ],
  { 1, 0, True },
  TestID -> "equidistant-empty-locus-one-object"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ProtoEquidistantSet[ { 1, 3 } ] },
    { ProtoMemberQ[ graph, object, { 4, 2, 4 } ], ProtoMemberQ[ graph, object, { 2 } ],
      ProtoMeasurement[ graph, object, "CountingMeasure" ], VertexList @ ProtoMeasurement[ graph, object, "Subgraph" ] } ],
  { True, False, 2, { 2, 4 } },
  TestID -> "equidistant-whole-set-membership-and-measures"
]

VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 4 ] ], ProtoEquidistantSet[ { 1 } ], "RiemannianMeasure" ],
  4,
  TestID -> "equidistant-component-interior-measure"
]

VerificationTest[
  With[ { graph = Graph[ { { }, { 1 }, { 2 } },
      { UndirectedEdge[ { }, { 1 } ], UndirectedEdge[ { 1 }, { 2 } ] } ] },
    ProtoMeasurement[ graph, ProtoEquidistantSet[ { { }, { 2 } } ], "VertexDensity" ] ],
  <| { 1 } -> 1 |>,
  TestID -> "equidistant-list-and-empty-list-labels"
]

VerificationTest[
  With[ { label = ProtoEquidistantSet[ { 99 } ] },
    ProtoMeasurement[ Graph[ { label }, { } ], label, "VertexDensity" ] ],
  <| ProtoEquidistantSet[ { 99 } ] -> 1 |>,
  TestID -> "equidistant-object-headed-vertex-is-literal"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ], object = ProtoEquidistantSet[ { 1, 99 } ] },
    Head /@ Map[ property |-> ProtoMeasurement[ graph, object, property ],
      { "VertexDensity", "Cardinality", "CountingMeasure", "Subgraph", "RiemannianMeasure", All } ] ],
  ConstantArray[ ProtoMeasurement, 6 ],
  TestID -> "equidistant-invalid-anchors-stay-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ], DirectedEdges -> True ] },
    Head @ ProtoMeasurement[ graph, ProtoEquidistantSet[ { 1, 2 } ], "CountingMeasure" ] ],
  ProtoMeasurement,
  TestID -> "equidistant-directed-graph-unsupported"
]

VerificationTest[
  With[ { graph = Graph[ { 1, 2 }, { UndirectedEdge[ 1, 2 ] }, EdgeWeight -> { 1 } ] },
    Head @ ProtoMeasurement[ graph, ProtoEquidistantSet[ { 1, 2 } ], "VertexDensity" ] ],
  ProtoMeasurement,
  TestID -> "equidistant-weighted-graph-unsupported"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    ( instance |-> instance[[ 1 ]][ locus ] ) /@
      RandomProtoSceneInstance[ ProtoScene[ { locus }, { locus == ProtoEquidistantSet[ { 1, 3 } ] } ], graph, All ] ],
  { { 2, 4 } },
  TestID -> "equidistant-scene-one-vertex-set"
]

VerificationTest[
  With[ { graph = CompleteGraph[ 4 ] },
    ( instance |-> instance[[ 1 ]][ locus ] ) /@
      RandomProtoSceneInstance[ ProtoScene[ { locus }, { locus == ProtoEquidistantSet[ { 1, 2, 3 } ] } ], graph, All ] ],
  { { 4 } },
  TestID -> "equidistant-scene-three-centres-one-vertex-set"
]

VerificationTest[
  RandomProtoPoint[ CycleGraph[ 4 ], ProtoPoint[ ProtoEquidistantSet[ { 1, 3 } ] ], All ],
  { 2, 4 },
  TestID -> "equidistant-explicit-point-sampling"
]

VerificationTest[
  GraphQ[ ProtoSubstrateHighlight[ CycleGraph[ 4 ], { ProtoEquidistantSet[ { 1, 3 } ] } ] ],
  True,
  TestID -> "equidistant-highlighter"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], scene = ProtoScene[ { locus }, { locus == ProtoEquidistantSet[ { 1, 3 } ] } ] },
    GraphQ[ ProtoScenePlot[ scene, graph, RandomProtoSceneInstance[ scene, graph ] ] ] ],
  True,
  TestID -> "equidistant-scene-plot"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    BlockRandom[ ProtoMeasurement[ graph, ProtoEquidistantSet[ { 1, 3 } ], All ]; RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ===
      BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "equidistant-readers-preserve-random-state"
]


VerificationTest[
  ProtoMeasurement[ CycleGraph[ 4 ], ProtoEquidistantSet[ { 1, 3 } ], { "Cardinality", "CountingMeasure" } ],
  <| "Cardinality" -> 1, "CountingMeasure" -> 2 |>,
  TestID -> "equidistant-property-list"
]

VerificationTest[
  Head @ ProtoMeasurement[ CycleGraph[ 4 ], ProtoEquidistantSet[ { 1, 3 } ], { "CountingMeasure", "Length" } ],
  ProtoMeasurement,
  TestID -> "equidistant-unsupported-property-list-stays-unevaluated"
]

(* ===== FindProtoEquidistantSet ===== *)

(* Every vertex of the equidistant set sees all anchors at one common distance. *)
VerificationTest[
  With[ { g = GridGraph[ {5, 5} ] },
    AllTrue[ FindProtoEquidistantSet[ g, {1, 5, 21} ],
      v |-> SameQ @@ ( GraphDistance[ g, #, v ] & /@ {1, 5, 21} ) ] ],
  True,
  TestID -> "FindProtoEquidistantSet-all-equidistant"
]

(* E(p1, ..., pn) == intersection of the n-1 consecutive perpendicular bisectors. *)
VerificationTest[
  Module[ { g = GridGraph[ {4, 4, 4} ], ps = {1, 5, 21} },
    Sort @ FindProtoEquidistantSet[ g, ps ] ===
      Sort[ Intersection @@ MapThread[
        {a, b} |-> Select[ VertexList[ g ], v |-> GraphDistance[ g, a, v ] == GraphDistance[ g, b, v ] ],
        { Most[ ps ], Rest[ ps ] } ] ] ],
  True,
  TestID -> "FindProtoEquidistantSet-consecutive-bisector-identity"
]

(* For n == 2 the strict set is the window {0, 0} perpendicular bisector. *)
VerificationTest[
  With[ { g = GridGraph[ {5, 5} ] },
    Sort @ FindProtoEquidistantSet[ g, {1, 25} ] ===
      Sort @ First @ FindProtoBisectingHyperplane[ g, 1, 25, {0, 0}, All ] ],
  True,
  TestID -> "FindProtoEquidistantSet-n2-equals-bisector"
]

(* Three corners of the square grid meet at the centre. *)
VerificationTest[
  FindProtoEquidistantSet[ GridGraph[ {5, 5} ], {1, 5, 21} ],
  {13},
  TestID -> "FindProtoEquidistantSet-three-corners-centre"
]

(* Output is the sorted vertex list. *)
VerificationTest[
  FindProtoEquidistantSet[ GridGraph[ {5, 5} ], {1, 5, 21} ],
  { 13 },
  TestID -> "FindProtoEquidistantSet-shape"
]

(* Widening the window can only grow the set (the strict set is a subset). *)
VerificationTest[
  With[ { g = GridGraph[ {5, 5} ] },
    SubsetQ[ FindProtoEquidistantSet[ g, {1, 25}, {-1, 1} ],
             FindProtoEquidistantSet[ g, {1, 25} ] ] ],
  True,
  TestID -> "FindProtoEquidistantSet-window-monotone"
]

VerificationTest[
  With[ { p = { 1, 10 }, q = { 2, 20 }, outside = { 3, 30 } },
    { g = Graph[ { p, q, outside }, { UndirectedEdge[ p, q ] } ] },
    { FindProtoEquidistantSet[ g, { p } ],
      Keys @ ProtoMeasurement[ g, ProtoEquidistantSet[ { p } ], "VertexDensity" ],
      FindProtoEquidistantSet[ g, { p, q }, { -1, 0 } ] } ],
  { { { 1, 10 }, { 2, 20 } }, { { 1, 10 }, { 2, 20 } }, { { 1, 10 } } },
  TestID -> "equidistant-locus-uses-finite-distances-with-list-labels"
]

VerificationTest[
  With[ { g = Graph[ Range[ 4 ], { 1 <-> 2, 3 <-> 4 } ] },
    Table[ { FindProtoEquidistantSet[ g, anchors ],
        Keys @ ProtoMeasurement[ g, ProtoEquidistantSet[ anchors ], "VertexDensity" ] },
      { anchors, { { }, { 1, 1 }, { 1, 3 } } } ] ],
  { { Range[ 4 ], Range[ 4 ] }, { { 1, 2 }, { 1, 2 } }, { { }, { } } },
  TestID -> "equidistant-empty-repeated-and-separated-anchors"
]
