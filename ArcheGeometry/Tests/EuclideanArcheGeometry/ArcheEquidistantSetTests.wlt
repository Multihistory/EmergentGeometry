VerificationTest[
  NameQ[ "System`ArcheEquidistantSet" ],
  False,
  TestID -> "equidistant-no-system-collision"
]

VerificationTest[
  ArcheMeasurement[ CompleteGraph[ 4 ], ArcheEquidistantSet[ { 1, 2, 3 } ], "VertexDensity" ],
  <| 4 -> 1 |>,
  TestID -> "equidistant-three-anchor-locus"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    ArcheMeasurement[ graph, ArcheEquidistantSet[ { 1, 3 } ], "VertexDensity" ] ===
      ArcheMeasurement[ graph, ArchePerpendicularBisector[ 1, 3 ], "VertexDensity" ] ],
  True,
  TestID -> "equidistant-two-anchors-are-bisector"
]

VerificationTest[
  With[ { graph = CompleteGraph[ 5 ] },
    ArcheMeasurement[ graph, ArcheEquidistantSet[ { 1, 2, 3, 4 } ], "VertexDensity" ] ===
      ArcheMeasurement[ graph, ArcheIntersection[ ArchePerpendicularBisector[ 1, 2 ],
        ArchePerpendicularBisector[ 2, 3 ], ArchePerpendicularBisector[ 3, 4 ] ], "VertexDensity" ] ],
  True,
  TestID -> "equidistant-is-intersection-of-bisectors"
]

VerificationTest[
  With[ { graph = Graph[ { 1, 2, 3 }, { UndirectedEdge[ 1, 2 ] } ] },
    { ArcheMeasurement[ graph, ArcheEquidistantSet[ { 1 } ], "VertexDensity" ],
      ArcheMeasurement[ graph, ArcheEquidistantSet[ { 1, 1 } ], "VertexDensity" ],
      ArcheMeasurement[ graph, ArcheEquidistantSet[ { 1, 3 } ], "VertexDensity" ] } ],
  { <| 1 -> 1, 2 -> 1 |>, <| 1 -> 1, 2 -> 1 |>, <| |> },
  TestID -> "equidistant-finite-distance-components"
]

VerificationTest[
  ArcheMeasurement[ Graph[ { 3, 1, 2 }, { } ], ArcheEquidistantSet[ { } ], "VertexDensity" ],
  <| 3 -> 1, 1 -> 1, 2 -> 1 |>,
  TestID -> "equidistant-empty-anchors-all-vertices"
]

VerificationTest[
  ArcheMeasurement[ Graph[ { }, { } ], ArcheEquidistantSet[ { } ], "CountingMeasure" ],
  0,
  TestID -> "equidistant-empty-graph"
]

VerificationTest[
  With[ { graph = PathGraph[ { 1, 2 } ], object = ArcheEquidistantSet[ { 1, 2 } ] },
    { ArcheMeasurement[ graph, object, "Cardinality" ], ArcheMeasurement[ graph, object, "CountingMeasure" ],
      ArcheMemberQ[ graph, object, { } ] } ],
  { 1, 0, True },
  TestID -> "equidistant-empty-locus-one-object"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ArcheEquidistantSet[ { 1, 3 } ] },
    { ArcheMemberQ[ graph, object, { 4, 2, 4 } ], ArcheMemberQ[ graph, object, { 2 } ],
      ArcheMeasurement[ graph, object, "CountingMeasure" ], VertexList @ ArcheMeasurement[ graph, object, "Subgraph" ] } ],
  { True, False, 2, { 2, 4 } },
  TestID -> "equidistant-whole-set-membership-and-measures"
]

VerificationTest[
  ArcheMeasurement[ PathGraph[ Range[ 4 ] ], ArcheEquidistantSet[ { 1 } ], "RiemannianMeasure" ],
  4,
  TestID -> "equidistant-component-interior-measure"
]

VerificationTest[
  With[ { graph = Graph[ { { }, { 1 }, { 2 } },
      { UndirectedEdge[ { }, { 1 } ], UndirectedEdge[ { 1 }, { 2 } ] } ] },
    ArcheMeasurement[ graph, ArcheEquidistantSet[ { { }, { 2 } } ], "VertexDensity" ] ],
  <| { 1 } -> 1 |>,
  TestID -> "equidistant-list-and-empty-list-labels"
]

VerificationTest[
  With[ { label = ArcheEquidistantSet[ { 99 } ] },
    ArcheMeasurement[ Graph[ { label }, { } ], label, "VertexDensity" ] ],
  <| ArcheEquidistantSet[ { 99 } ] -> 1 |>,
  TestID -> "equidistant-object-headed-vertex-is-literal"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ], object = ArcheEquidistantSet[ { 1, 99 } ] },
    Head /@ Map[ property |-> ArcheMeasurement[ graph, object, property ],
      { "VertexDensity", "Cardinality", "CountingMeasure", "Subgraph", "RiemannianMeasure", All } ] ],
  ConstantArray[ ArcheMeasurement, 6 ],
  TestID -> "equidistant-invalid-anchors-stay-unevaluated"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ], DirectedEdges -> True ] },
    Head @ ArcheMeasurement[ graph, ArcheEquidistantSet[ { 1, 2 } ], "CountingMeasure" ] ],
  ArcheMeasurement,
  TestID -> "equidistant-directed-graph-unsupported"
]

VerificationTest[
  With[ { graph = Graph[ { 1, 2 }, { UndirectedEdge[ 1, 2 ] }, EdgeWeight -> { 1 } ] },
    Head @ ArcheMeasurement[ graph, ArcheEquidistantSet[ { 1, 2 } ], "VertexDensity" ] ],
  ArcheMeasurement,
  TestID -> "equidistant-weighted-graph-unsupported"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    ( instance |-> instance[[ 1 ]][ locus ] ) /@
      RandomArcheSceneInstance[ ArcheScene[ { locus }, { locus == ArcheEquidistantSet[ { 1, 3 } ] } ], graph, All ] ],
  { { 2, 4 } },
  TestID -> "equidistant-scene-one-vertex-set"
]

VerificationTest[
  With[ { graph = CompleteGraph[ 4 ] },
    ( instance |-> instance[[ 1 ]][ locus ] ) /@
      RandomArcheSceneInstance[ ArcheScene[ { locus }, { locus == ArcheEquidistantSet[ { 1, 2, 3 } ] } ], graph, All ] ],
  { { 4 } },
  TestID -> "equidistant-scene-three-centres-one-vertex-set"
]

VerificationTest[
  RandomArchePoint[ CycleGraph[ 4 ], ArchePoint[ ArcheEquidistantSet[ { 1, 3 } ] ], All ],
  { 2, 4 },
  TestID -> "equidistant-explicit-point-sampling"
]

VerificationTest[
  GraphQ[ ArcheSubstrateHighlight[ CycleGraph[ 4 ], { ArcheEquidistantSet[ { 1, 3 } ] } ] ],
  True,
  TestID -> "equidistant-highlighter"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], scene = ArcheScene[ { locus }, { locus == ArcheEquidistantSet[ { 1, 3 } ] } ] },
    GraphQ[ ArcheScenePlot[ scene, graph, RandomArcheSceneInstance[ scene, graph ] ] ] ],
  True,
  TestID -> "equidistant-scene-plot"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    BlockRandom[ ArcheMeasurement[ graph, ArcheEquidistantSet[ { 1, 3 } ], All ]; RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ===
      BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "equidistant-readers-preserve-random-state"
]


VerificationTest[
  ArcheMeasurement[ CycleGraph[ 4 ], ArcheEquidistantSet[ { 1, 3 } ], { "Cardinality", "CountingMeasure" } ],
  <| "Cardinality" -> 1, "CountingMeasure" -> 2 |>,
  TestID -> "equidistant-property-list"
]

VerificationTest[
  Head @ ArcheMeasurement[ CycleGraph[ 4 ], ArcheEquidistantSet[ { 1, 3 } ], { "CountingMeasure", "Length" } ],
  ArcheMeasurement,
  TestID -> "equidistant-unsupported-property-list-stays-unevaluated"
]

(* ===== FindArcheEquidistantSet ===== *)

(* Every vertex of the equidistant set sees all anchors at one common distance. *)
VerificationTest[
  With[ { g = GridGraph[ {5, 5} ] },
    AllTrue[ FindArcheEquidistantSet[ g, {1, 5, 21} ],
      v |-> SameQ @@ ( GraphDistance[ g, #, v ] & /@ {1, 5, 21} ) ] ],
  True,
  TestID -> "FindArcheEquidistantSet-all-equidistant"
]

(* E(p1, ..., pn) == intersection of the n-1 consecutive perpendicular bisectors. *)
VerificationTest[
  Module[ { g = GridGraph[ {4, 4, 4} ], ps = {1, 5, 21} },
    Sort @ FindArcheEquidistantSet[ g, ps ] ===
      Sort[ Intersection @@ MapThread[
        {a, b} |-> Select[ VertexList[ g ], v |-> GraphDistance[ g, a, v ] == GraphDistance[ g, b, v ] ],
        { Most[ ps ], Rest[ ps ] } ] ] ],
  True,
  TestID -> "FindArcheEquidistantSet-consecutive-bisector-identity"
]

(* For n == 2 the strict set is the window {0, 0} perpendicular bisector. *)
VerificationTest[
  With[ { g = GridGraph[ {5, 5} ] },
    Sort @ FindArcheEquidistantSet[ g, {1, 25} ] ===
      Sort @ First @ FindArcheBisectingHyperplane[ g, 1, 25, {0, 0}, All ] ],
  True,
  TestID -> "FindArcheEquidistantSet-n2-equals-bisector"
]

(* Three corners of the square grid meet at the centre. *)
VerificationTest[
  FindArcheEquidistantSet[ GridGraph[ {5, 5} ], {1, 5, 21} ],
  {13},
  TestID -> "FindArcheEquidistantSet-three-corners-centre"
]

(* Output is the sorted vertex list. *)
VerificationTest[
  FindArcheEquidistantSet[ GridGraph[ {5, 5} ], {1, 5, 21} ],
  { 13 },
  TestID -> "FindArcheEquidistantSet-shape"
]

(* Widening the window can only grow the set (the strict set is a subset). *)
VerificationTest[
  With[ { g = GridGraph[ {5, 5} ] },
    SubsetQ[ FindArcheEquidistantSet[ g, {1, 25}, {-1, 1} ],
             FindArcheEquidistantSet[ g, {1, 25} ] ] ],
  True,
  TestID -> "FindArcheEquidistantSet-window-monotone"
]

VerificationTest[
  With[ { p = { 1, 10 }, q = { 2, 20 }, outside = { 3, 30 } },
    { g = Graph[ { p, q, outside }, { UndirectedEdge[ p, q ] } ] },
    { FindArcheEquidistantSet[ g, { p } ],
      Keys @ ArcheMeasurement[ g, ArcheEquidistantSet[ { p } ], "VertexDensity" ],
      FindArcheEquidistantSet[ g, { p, q }, { -1, 0 } ] } ],
  { { { 1, 10 }, { 2, 20 } }, { { 1, 10 }, { 2, 20 } }, { { 1, 10 } } },
  TestID -> "equidistant-locus-uses-finite-distances-with-list-labels"
]
