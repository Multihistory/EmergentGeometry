BeginTestSection[ "ForwardDeformations" ]

VerificationTest[
  Head @ ProtoForwardDeformation[ { 1, 2, 3 }, UpTo[ 2 ] ],
  ProtoForwardDeformation,
  TestID -> "ForwardDeformation-inert-token"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], reference = { 1, 2, 3 } },
    { FindProtoForwardDeformation[ graph, ProtoForwardDeformation[ reference, UpTo[ 3 ], "TubeRadius" -> 0 ], All ],
      ProtoMeasurement[ graph, ProtoForwardDeformation[ reference, { 0 }, "TubeRadius" -> 0 ], "Cardinality" ],
      ProtoMeasurement[ graph, ProtoForwardDeformation[ reference, { 1 }, "TubeRadius" -> 0 ], "Cardinality" ] } ],
  { { { 1, 2, 3 } }, 1, 0 },
  TestID -> "ForwardDeformation-zero-tube-is-reference"
]

VerificationTest[
  Sort @ FindProtoForwardDeformation[ CycleGraph[ 4 ], ProtoForwardDeformation[ { 1, 2, 3 }, { 0 } ], All ],
  { { 1, 2, 3 }, { 1, 4, 3 } },
  TestID -> "ForwardDeformation-zero-excess-can-have-other-geodesics"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    FindProtoForwardDeformation[ graph,
      ProtoForwardDeformation[ #, UpTo[ 2 ], "TubeRadius" -> 0 ], All ] & /@ { { 1, 2, 3 }, { 1, 4, 3 } } ],
  { { { 1, 2, 3 } }, { { 1, 4, 3 } } },
  TestID -> "ForwardDeformation-family-depends-on-reference"
]

VerificationTest[
  With[ { graph = CompleteGraph[ 3 ] },
    { ProtoMeasurement[ graph, ProtoForwardDeformation[ { 1, 2 }, { 2 } ], "Cardinality" ],
      FindProtoForwardDeformation[ graph,
        ProtoForwardDeformation[ { 1, 2 }, { 2 }, "FirstArrival" -> False ], All ] } ],
  { 0, { { 1, 2, 3, 2 } } },
  TestID -> "ForwardDeformation-first-arrival-is-explicit"
]

VerificationTest[
  With[ { graph = Graph[ { 1 <-> 2, 1 <-> 3, 2 <-> 3, 2 <-> 4, 3 <-> 4 } ],
      object = ProtoForwardDeformation[ { 1, 2, 4 }, UpTo[ 4 ] ] },
    { ProtoMeasurement[ graph, object, "Cardinality" ],
      Length @ FindProtoForwardDeformation[ graph, object, All ],
      ProtoMeasurement[ graph, object, "Length" ],
      AllTrue[ ProtoMeasurement[ graph, object, "Graph" ], AcyclicGraphQ ] } ],
  { 10, 10, { 2, 3, 4, 5, 6 }, True },
  TestID -> "ForwardDeformation-trellis-counts-transverse-repetitions"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ProtoForwardDeformation[ { 1, 2, 3 }, { 0 } ] },
    { Length @ FindProtoForwardDeformation[ graph, object ],
      Length @ FindProtoForwardDeformation[ graph, object, 2 ],
      FindProtoForwardDeformation[ graph, object, 3 ],
      Length @ FindProtoForwardDeformation[ graph, object, UpTo[ 3 ] ] } ],
  { 3, 2, { }, 2 },
  TestID -> "ForwardDeformation-finder-count-contract"
]

VerificationTest[
  { ProtoMeasurement[ PathGraph[ Range[ 3 ] ], ProtoForwardDeformation[ { 2 }, UpTo[ 2 ] ], "Cardinality" ],
    FindProtoForwardDeformation[ PathGraph[ Range[ 3 ] ], ProtoForwardDeformation[ { 2 }, { 0 } ], All ] },
  { 1, { { 2 } } },
  TestID -> "ForwardDeformation-constant-reference"
]

VerificationTest[
  MatchQ[ ProtoMeasurement[ CompleteGraph[ 3 ], ProtoForwardDeformation[ { 1, 2, 3 }, { 0 } ], "Graph" ], _ProtoMeasurement ],
  True,
  TestID -> "ForwardDeformation-nongeodesic-reference-is-nonmatch"
]

VerificationTest[
  MatchQ[ ProtoMeasurement[ CycleGraph[ 4 ],
    ProtoForwardDeformation[ { 1, 2, 3 }, { 0 }, "UnknownOption" -> 1 ], "Graph" ], _ProtoMeasurement ],
  True,
  TestID -> "ForwardDeformation-unknown-option-is-nonmatch"
]

VerificationTest[
  MapThread[
    { graph, reference, matrix } |-> Table[
      ProtoMeasurement[ graph, ProtoForwardDeformation[ reference, { excess }, "TubeRadius" -> Infinity ], "Cardinality" ] ==
        MatrixPower[ matrix, Length @ reference - 1 + excess ][[ 1, Last @ reference ]],
      { excess, 0, 3 } ],
    { { CompleteGraph[ 3 ], CycleGraph[ 4 ], Graph[ { 1 <-> 2, 1 <-> 3, 2 <-> 3, 2 <-> 4, 3 <-> 4 } ] },
      { { 1, 2 }, { 1, 2, 3 }, { 1, 2, 4 } },
      { { { 0, 1, 1 }, { 0, 0, 0 }, { 0, 1, 0 } },
        { { 0, 1, 0, 1 }, { 0, 0, 1, 0 }, { 0, 0, 0, 0 }, { 0, 0, 1, 0 } },
        { { 0, 1, 1, 0 }, { 0, 0, 1, 1 }, { 0, 1, 0, 1 }, { 0, 0, 0, 0 } } } } ],
  ConstantArray[ True, { 3, 4 } ],
  TestID -> "ForwardDeformation-counts-match-independent-transfer-matrices"
]

VerificationTest[
  With[ { graph = Graph[ { 1 <-> 2, 1 <-> 3, 2 <-> 3, 2 <-> 4, 3 <-> 4 } ],
      object = ProtoForwardDeformation[ { 1, 2, 4 }, UpTo[ 2 ] ] },
    { walks = FindProtoForwardDeformation[ graph, object, All ],
      vertices = ProtoMeasurement[ graph, object, "VertexDensity" ],
      edges = ProtoMeasurement[ graph, object, "EdgeDensity" ] },
    { vertices === KeySort @ Counts @ Catenate @ walks,
      edges === KeySort @ Counts @ Catenate[ ( DirectedEdge @@@ Partition[ #, 2, 1 ] ) & /@ walks ],
      Total @ Values @ vertices == Total[ Length /@ walks ],
      Total @ Values @ edges == Total[ Length /@ walks ] - Length @ walks } ],
  { True, True, True, True },
  TestID -> "ForwardDeformation-projected-densities-match-walk-multiplicities"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ProtoForwardDeformation[ { 1, 2, 3 }, { 0 }, "TubeRadius" -> 0 ] },
    ProtoMemberQ[ graph, object, # ] & /@ { { 1, 2, 3 }, { 1, 4, 3 }, { 1, 2 }, { 1, 3 }, { } } ],
  { True, False, False, False, False },
  TestID -> "ForwardDeformation-membership-tests-projected-walk"
]

VerificationTest[
  With[ { graph = Graph[ { { 1 }, { 2 }, { 3 } }, { UndirectedEdge[ { 1 }, { 2 } ], UndirectedEdge[ { 2 }, { 3 } ] } ],
      object = ProtoForwardDeformation[ { { 1 }, { 2 }, { 3 } }, { 0 } ] },
    { ProtoMeasurement[ graph, object, "VertexDensity" ],
      ProtoMeasurement[ graph, object, "EdgeDensity" ],
      ProtoMemberQ[ graph, object, { { 1 }, { 2 }, { 3 } } ] } ],
  { <| { 1 } -> 1, { 2 } -> 1, { 3 } -> 1 |>,
    <| DirectedEdge[ { 1 }, { 2 } ] -> 1, DirectedEdge[ { 2 }, { 3 } ] -> 1 |>, True },
  TestID -> "ForwardDeformation-projection-preserves-list-valued-labels"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ProtoForwardDeformation[ { 1, 2, 3 }, { 0 }, "TubeRadius" -> 0 ] },
    { values = ProtoMeasurement[ graph, object, All ] },
    { Keys @ values, AllTrue[ Values @ values, FreeQ[ _ProtoMeasurement ] ],
      VertexList @ values[ "Subgraph" ], values[ "CountingMeasure" ] } ],
  { { "Graph", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" },
    True, { 1, 2, 3 }, 3 },
  TestID -> "ForwardDeformation-all-measurements-project-to-substrate"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ], object = ProtoForwardDeformation[ { 2 }, { 0 } ] },
    { ProtoMeasurement[ graph, object, "VertexDensity" ], ProtoMeasurement[ graph, object, "EdgeDensity" ],
      ProtoMemberQ[ graph, object, { 2 } ] } ],
  { <| 2 -> 1 |>, <| |>, True },
  TestID -> "ForwardDeformation-constant-member-and-densities"
]

EndTestSection[ ]
