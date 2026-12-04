BeginTestSection[ "ForwardDeformations" ]

VerificationTest[
  Head @ ArcheForwardDeformation[ { 1, 2, 3 }, UpTo[ 2 ] ],
  ArcheForwardDeformation,
  TestID -> "ForwardDeformation-inert-token"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], reference = { 1, 2, 3 } },
    { FindArcheForwardDeformation[ graph, ArcheForwardDeformation[ reference, UpTo[ 3 ], "TubeRadius" -> 0 ], All ],
      ArcheMeasurement[ graph, ArcheForwardDeformation[ reference, { 0 }, "TubeRadius" -> 0 ], "Cardinality" ],
      ArcheMeasurement[ graph, ArcheForwardDeformation[ reference, { 1 }, "TubeRadius" -> 0 ], "Cardinality" ] } ],
  { { { 1, 2, 3 } }, 1, 0 },
  TestID -> "ForwardDeformation-zero-tube-is-reference"
]

VerificationTest[
  Sort @ FindArcheForwardDeformation[ CycleGraph[ 4 ], ArcheForwardDeformation[ { 1, 2, 3 }, { 0 } ], All ],
  { { 1, 2, 3 }, { 1, 4, 3 } },
  TestID -> "ForwardDeformation-zero-excess-can-have-other-geodesics"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    FindArcheForwardDeformation[ graph,
      ArcheForwardDeformation[ #, UpTo[ 2 ], "TubeRadius" -> 0 ], All ] & /@ { { 1, 2, 3 }, { 1, 4, 3 } } ],
  { { { 1, 2, 3 } }, { { 1, 4, 3 } } },
  TestID -> "ForwardDeformation-family-depends-on-reference"
]

VerificationTest[
  With[ { graph = CompleteGraph[ 3 ] },
    { ArcheMeasurement[ graph, ArcheForwardDeformation[ { 1, 2 }, { 2 } ], "Cardinality" ],
      FindArcheForwardDeformation[ graph,
        ArcheForwardDeformation[ { 1, 2 }, { 2 }, "FirstArrival" -> False ], All ] } ],
  { 0, { { 1, 2, 3, 2 } } },
  TestID -> "ForwardDeformation-first-arrival-is-explicit"
]

VerificationTest[
  With[ { graph = Graph[ { 1 <-> 2, 1 <-> 3, 2 <-> 3, 2 <-> 4, 3 <-> 4 } ],
      object = ArcheForwardDeformation[ { 1, 2, 4 }, UpTo[ 4 ] ] },
    { ArcheMeasurement[ graph, object, "Cardinality" ],
      Length @ FindArcheForwardDeformation[ graph, object, All ],
      ArcheMeasurement[ graph, object, "Length" ],
      AllTrue[ ArcheMeasurement[ graph, object, "Graph" ], AcyclicGraphQ ] } ],
  { 10, 10, { 2, 3, 4, 5, 6 }, True },
  TestID -> "ForwardDeformation-trellis-counts-transverse-repetitions"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ArcheForwardDeformation[ { 1, 2, 3 }, { 0 } ] },
    { Length @ FindArcheForwardDeformation[ graph, object ],
      Length @ FindArcheForwardDeformation[ graph, object, 2 ],
      FindArcheForwardDeformation[ graph, object, 3 ],
      Length @ FindArcheForwardDeformation[ graph, object, UpTo[ 3 ] ] } ],
  { 3, 2, { }, 2 },
  TestID -> "ForwardDeformation-finder-count-contract"
]

VerificationTest[
  { ArcheMeasurement[ PathGraph[ Range[ 3 ] ], ArcheForwardDeformation[ { 2 }, UpTo[ 2 ] ], "Cardinality" ],
    FindArcheForwardDeformation[ PathGraph[ Range[ 3 ] ], ArcheForwardDeformation[ { 2 }, { 0 } ], All ] },
  { 1, { { 2 } } },
  TestID -> "ForwardDeformation-constant-reference"
]

VerificationTest[
  MatchQ[ ArcheMeasurement[ CompleteGraph[ 3 ], ArcheForwardDeformation[ { 1, 2, 3 }, { 0 } ], "Graph" ], _ArcheMeasurement ],
  True,
  TestID -> "ForwardDeformation-nongeodesic-reference-is-nonmatch"
]

VerificationTest[
  MatchQ[ ArcheMeasurement[ CycleGraph[ 4 ],
    ArcheForwardDeformation[ { 1, 2, 3 }, { 0 }, "UnknownOption" -> 1 ], "Graph" ], _ArcheMeasurement ],
  True,
  TestID -> "ForwardDeformation-unknown-option-is-nonmatch"
]

VerificationTest[
  MapThread[
    { graph, reference, matrix } |-> Table[
      ArcheMeasurement[ graph, ArcheForwardDeformation[ reference, { excess }, "TubeRadius" -> Infinity ], "Cardinality" ] ==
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
      object = ArcheForwardDeformation[ { 1, 2, 4 }, UpTo[ 2 ] ] },
    { walks = FindArcheForwardDeformation[ graph, object, All ],
      vertices = ArcheMeasurement[ graph, object, "VertexDensity" ],
      edges = ArcheMeasurement[ graph, object, "EdgeDensity" ] },
    { vertices === KeySort @ Counts @ Catenate @ walks,
      edges === KeySort @ Counts @ Catenate[ ( DirectedEdge @@@ Partition[ #, 2, 1 ] ) & /@ walks ],
      Total @ Values @ vertices == Total[ Length /@ walks ],
      Total @ Values @ edges == Total[ Length /@ walks ] - Length @ walks } ],
  { True, True, True, True },
  TestID -> "ForwardDeformation-projected-densities-match-walk-multiplicities"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ArcheForwardDeformation[ { 1, 2, 3 }, { 0 }, "TubeRadius" -> 0 ] },
    ArcheMemberQ[ graph, object, # ] & /@ { { 1, 2, 3 }, { 1, 4, 3 }, { 1, 2 }, { 1, 3 }, { } } ],
  { True, False, False, False, False },
  TestID -> "ForwardDeformation-membership-tests-projected-walk"
]

VerificationTest[
  With[ { graph = Graph[ { { 1 }, { 2 }, { 3 } }, { UndirectedEdge[ { 1 }, { 2 } ], UndirectedEdge[ { 2 }, { 3 } ] } ],
      object = ArcheForwardDeformation[ { { 1 }, { 2 }, { 3 } }, { 0 } ] },
    { ArcheMeasurement[ graph, object, "VertexDensity" ],
      ArcheMeasurement[ graph, object, "EdgeDensity" ],
      ArcheMemberQ[ graph, object, { { 1 }, { 2 }, { 3 } } ] } ],
  { <| { 1 } -> 1, { 2 } -> 1, { 3 } -> 1 |>,
    <| DirectedEdge[ { 1 }, { 2 } ] -> 1, DirectedEdge[ { 2 }, { 3 } ] -> 1 |>, True },
  TestID -> "ForwardDeformation-projection-preserves-list-valued-labels"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ArcheForwardDeformation[ { 1, 2, 3 }, { 0 }, "TubeRadius" -> 0 ] },
    { values = ArcheMeasurement[ graph, object, All ] },
    { Keys @ values, AllTrue[ Values @ values, FreeQ[ _ArcheMeasurement ] ],
      VertexList @ values[ "Subgraph" ], values[ "CountingMeasure" ] } ],
  { { "Graph", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" },
    True, { 1, 2, 3 }, 3 },
  TestID -> "ForwardDeformation-all-measurements-project-to-substrate"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ], object = ArcheForwardDeformation[ { 2 }, { 0 } ] },
    { ArcheMeasurement[ graph, object, "VertexDensity" ], ArcheMeasurement[ graph, object, "EdgeDensity" ],
      ArcheMemberQ[ graph, object, { 2 } ] } ],
  { <| 2 -> 1 |>, <| |>, True },
  TestID -> "ForwardDeformation-constant-member-and-densities"
]

EndTestSection[ ]
