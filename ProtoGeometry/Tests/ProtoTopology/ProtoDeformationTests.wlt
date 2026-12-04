BeginTestSection[ "ProtoDeformations" ]
Begin[ "ProtoGeometry`Tests`" ]

square = CycleGraph[ 4 ];
ladder = Graph[ { 1 <-> 2, 2 <-> 3, 4 <-> 5, 5 <-> 6, 1 <-> 4, 2 <-> 5, 3 <-> 6 } ];
doubleSquare = Graph[ { 1 <-> 2, 2 <-> 3, 1 <-> 4, 4 <-> 5, 5 <-> 2, 2 <-> 6, 6 <-> 7, 7 <-> 3 } ];
grid = Graph[ Tuples[ Range[ 0, 2 ], 2 ], Join[
    Catenate @ Table[ UndirectedEdge[ { x, y }, { x + 1, y } ], { x, 0, 1 }, { y, 0, 2 } ],
    Catenate @ Table[ UndirectedEdge[ { x, y }, { x, y + 1 } ], { x, 0, 2 }, { y, 0, 1 } ] ] ];
gridReference = { { 0, 0 }, { 1, 0 }, { 2, 0 } };
gridPaths = FindPath[ grid, First @ gridReference, Last @ gridReference, 6, All ];
gridObject = ProtoGeometry`ProtoDeformation[ gridReference, UpTo[ 4 ], "TubeRadius" -> 2 ];
ladderObject = ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, UpTo[ 2 ] ];

VerificationTest[
  Head @ ProtoGeometry`ProtoDeformation[ { 1, 2 }, UpTo[ 2 ] ],
  ProtoGeometry`ProtoDeformation,
  TestID -> "Deformation-inert-specification" ]

VerificationTest[
  ProtoGeometry`RandomProtoDeformation[ square, ProtoGeometry`ProtoDeformation[ { 1, 2 }, { 2 } ], All ],
  { { 1, 4, 3, 2 } },
  TestID -> "Deformation-square-detour-allows-inward-final-step" ]

VerificationTest[
  Sort @ ProtoGeometry`RandomProtoDeformation[ square, ProtoGeometry`ProtoDeformation[ { 1, 2 }, UpTo[ 2 ] ], All ],
  { { 1, 2 }, { 1, 4, 3, 2 } },
  TestID -> "Deformation-reference-and-longer-square-detour" ]

VerificationTest[
  { ProtoGeometry`RandomProtoDeformation[ square, ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, UpTo[ 10 ], "TubeRadius" -> 0 ], All ],
    ProtoMeasurement[ square, ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, { 2 }, "TubeRadius" -> 0 ], "Cardinality" ] },
  { { { 1, 2, 3 } }, 0 },
  TestID -> "Deformation-zero-tube-is-reference-even-with-positive-budget" ]

VerificationTest[
  ( ProtoGeometry`RandomProtoDeformation[ square, ProtoGeometry`ProtoDeformation[ #, UpTo[ 2 ], "TubeRadius" -> 0 ], All ] & ) /@
    { { 1, 2, 3 }, { 1, 4, 3 } },
  { { { 1, 2, 3 } }, { { 1, 4, 3 } } },
  TestID -> "Deformation-family-uses-reference-not-only-endpoints" ]

VerificationTest[
  Sort @ ProtoGeometry`RandomProtoDeformation[ CycleGraph[ 6 ], ProtoGeometry`ProtoDeformation[ { 1, 2, 3, 4 }, { 0 }, "TubeRadius" -> 2 ], All ],
  { { 1, 2, 3, 4 }, { 1, 6, 5, 4 } },
  TestID -> "Deformation-metric-neighbourhood-can-cross-six-cycle-homotopy-classes" ]

VerificationTest[
  With[ { object = ProtoGeometry`ProtoDeformation[ { 2 }, UpTo[ 6 ] ] },
    { ProtoMeasurement[ square, object, "Cardinality" ], ProtoGeometry`RandomProtoDeformation[ square, object, All ],
      ProtoMeasurement[ square, object, "VertexDensity" ], ProtoMeasurement[ square, object, "EdgeDensity" ],
      ProtoMemberQ[ square, object, { 2, 1, 2 } ] } ],
  { 1, { { 2 } }, <| 2 -> 1 |>, <| |>, False },
  TestID -> "Deformation-constant-reference-excludes-every-nonconstant-loop" ]

VerificationTest[
  ( ProtoMeasurement[ CompleteGraph[ 3 ], ProtoGeometry`ProtoDeformation[ { 1, 2 }, { # } ], "Cardinality" ] & ) /@ { 0, 1, 2, 3 },
  { 1, 1, 0, 0 },
  TestID -> "Deformation-triangle-odd-excess-and-simple-length-limit" ]

VerificationTest[
  { ProtoMeasurement[ ladder, ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, { 1, 2 } ], "Cardinality" ],
    ProtoMeasurement[ ladder, ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, { 2 } ], "Length" ],
    ProtoMeasurement[ ladder, ladderObject, "Length" ],
    Lookup[ ProtoMeasurement[ ladder, ladderObject, "CountsByExcess" ], { 0, 1, 2 } ] },
  { 3, 4, { 2, 4 }, { 1, 0, 3 } },
  TestID -> "Deformation-exact-range-and-up-to-excess-specifications" ]

VerificationTest[
  { ProtoGeometry`RandomProtoDeformation[ doubleSquare, ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, { 4 } ], All ],
    ProtoMeasurement[ doubleSquare, ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, UpTo[ 4 ] ], "Cardinality" ] },
  { { { 1, 4, 5, 2, 6, 7, 3 } }, 4 },
  TestID -> "Deformation-allows-two-separated-simple-excursions" ]

VerificationTest[
  Sort @ ProtoGeometry`RandomProtoDeformation[ grid, ProtoGeometry`ProtoDeformation[ gridReference, { 4 }, "TubeRadius" -> 2 ], All ],
  Sort @ Select[ gridPaths, Length[ # ] == 7 & ],
  TestID -> "Deformation-excess-four-agrees-with-independent-simple-path-enumeration" ]

VerificationTest[
  Sort @ ProtoGeometry`RandomProtoDeformation[ grid, gridObject, All ],
  Sort @ gridPaths,
  TestID -> "Deformation-full-small-grid-family-agrees-with-built-in-simple-paths" ]

VerificationTest[
  { ProtoMeasurement[ grid, gridObject, "Cardinality" ],
    KeySort @ ProtoMeasurement[ grid, gridObject, "VertexDensity" ],
    KeySort @ ProtoMeasurement[ grid, gridObject, "EdgeDensity" ] },
  { Length @ gridPaths, KeySort @ Counts @ Catenate @ gridPaths,
    KeySort @ Counts @ Catenate[ ( DirectedEdge @@@ Partition[ #, 2, 1 ] ) & /@ gridPaths ] },
  TestID -> "Deformation-dynamic-count-and-densities-match-independent-enumeration" ]

VerificationTest[
  With[ { repeated = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 }, { 0, 0 }, { 1, 0 }, { 2, 0 } } },
    { ProtoMemberQ[ grid, gridObject, repeated ],
      MemberQ[ ProtoGeometry`RandomProtoDeformation[ grid, gridObject, All ], repeated ] } ],
  { False, False },
  TestID -> "Deformation-excess-four-rejects-nonbacktracking-square-loop" ]

VerificationTest[
  ProtoMemberQ[ square, ProtoGeometry`ProtoDeformation[ { 1, 2 }, UpTo[ 2 ] ], # ] & /@
    { { 1, 2 }, { 1, 4, 3, 2 }, { 1, 4, 1, 2 }, { 2, 1 }, { 1, 3, 2 }, { 1 }, { } },
  { True, True, False, False, False, False, False },
  TestID -> "Deformation-membership-checks-simplicity-endpoints-and-edges" ]

VerificationTest[
  With[ { graph = Graph[ { { 1 }, { 2 }, { 3 } },
        { UndirectedEdge[ { 1 }, { 2 } ], UndirectedEdge[ { 2 }, { 3 } ] } ],
      reference = { { 1 }, { 2 }, { 3 } } },
    { object = ProtoGeometry`ProtoDeformation[ reference, UpTo[ 4 ] ] },
    { ProtoGeometry`RandomProtoDeformation[ graph, object, All ], ProtoMeasurement[ graph, object, "VertexDensity" ],
      ProtoMemberQ[ graph, object, reference ] } ],
  { { { { 1 }, { 2 }, { 3 } } }, <| { 1 } -> 1, { 2 } -> 1, { 3 } -> 1 |>, True },
  TestID -> "Deformation-list-valued-vertices-remain-atomic-labels" ]

VerificationTest[
  With[ { graph = Graph[ { "a" <-> "b", "b" <-> "c", "c" <-> "d", "d" <-> "a" } ],
      object = ProtoGeometry`ProtoDeformation[ { "a", "b" }, UpTo[ 2 ] ] },
    { Sort @ ProtoGeometry`RandomProtoDeformation[ graph, object, All ],
      ProtoMeasurement[ graph, object, "Cardinality" ] } ],
  { { { "a", "b" }, { "a", "d", "c", "b" } }, 2 },
  TestID -> "Deformation-string-vertex-labels" ]

VerificationTest[
  With[ { graph = Graph[ { 1 <-> 2, 2 <-> 3, 10 <-> 11 } ],
      object = ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, UpTo[ 4 ], "TubeRadius" -> Infinity ] },
    { ProtoGeometry`RandomProtoDeformation[ graph, object, All ], ProtoMeasurement[ graph, object, "Cardinality" ] } ],
  { { { 1, 2, 3 } }, 1 },
  TestID -> "Deformation-disconnected-components-do-not-enter-state-space" ]

VerificationTest[
  With[ { dag = ProtoMeasurement[ grid, gridObject, "Graph" ] },
    { source = First @ Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ],
      sink = First @ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] },
    { AcyclicGraphQ @ dag, Sort @ VertexOutComponent[ dag, source ] === Sort @ VertexList @ dag,
      Sort @ VertexInComponent[ dag, sink ] === Sort @ VertexList @ dag } ],
  { True, True, True },
  TestID -> "Deformation-graph-is-acyclic-and-pruned-at-both-ends" ]

VerificationTest[
  With[ { paths = ProtoGeometry`RandomProtoDeformation[ grid, gridObject, All ],
      density = ProtoMeasurement[ grid, gridObject, "VertexDensity" ],
      edges = ProtoMeasurement[ grid, gridObject, "EdgeDensity" ] },
    { DuplicateFreeQ @ paths, AllTrue[ paths, DuplicateFreeQ ],
      Lookup[ density, Key @ First @ gridReference ] == Length @ paths,
      Lookup[ density, Key @ Last @ gridReference ] == Length @ paths,
      Total @ Values @ density == Total[ Length /@ paths ],
      Total @ Values @ edges == Total[ Length /@ paths ] - Length @ paths } ],
  { True, True, True, True, True, True },
  TestID -> "Deformation-acceptance-is-once-per-simple-path-and-density-is-occupancy" ]

VerificationTest[
  { ProtoMemberQ[ ladder, ladderObject, ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject ] ],
    Length @ ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, 4 ],
    ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, 5 ],
    Length @ ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, UpTo[ 5 ] ],
    ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, 0 ],
    ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, UpTo[ 0 ] ] },
  { True, 4, { }, 4, { }, { } },
  TestID -> "Deformation-sampler-automatic-strict-up-to-and-zero-counts" ]

VerificationTest[
  With[ { object = ProtoGeometry`ProtoDeformation[ { 1, 2 }, { 1 } ] },
    { ProtoMeasurement[ square, object, "Cardinality" ], ProtoMeasurement[ square, object, "Length" ],
      VertexCount @ ProtoMeasurement[ square, object, "Graph" ], ProtoGeometry`RandomProtoDeformation[ square, object ],
      ProtoGeometry`RandomProtoDeformation[ square, object, All ] } ],
  { 0, { }, 0, { }, { } },
  TestID -> "Deformation-empty-family-remains-distinct-from-unknown" ]

VerificationTest[
  With[ { samples = ProtoGeometry`RandomProtoDeformation[ grid, gridObject, 5, RandomSeeding -> 531 ] },
    { samples === ProtoGeometry`RandomProtoDeformation[ grid, gridObject, 5, RandomSeeding -> 531 ],
      Length @ samples, DuplicateFreeQ @ samples, AllTrue[ samples, ProtoMemberQ[ grid, gridObject, # ] & ] } ],
  { True, 5, True, True },
  TestID -> "Deformation-seeded-sampling-is-repeatable-distinct-and-valid" ]

VerificationTest[
  BlockRandom[
    SeedRandom[ 713 ];
    With[ { expected = RandomInteger[ 10^9 ] },
      SeedRandom[ 713 ];
      ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, 2, RandomSeeding -> 919 ];
      RandomInteger[ 10^9 ] === expected ] ],
  True,
  TestID -> "Deformation-explicit-seed-restores-ambient-random-stream" ]

VerificationTest[
  BlockRandom[
    SeedRandom[ 717 ];
    With[ { expected = RandomInteger[ 10^9 ] },
      SeedRandom[ 717 ];
      ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, All, RandomSeeding -> None ];
      RandomInteger[ 10^9 ] === expected ] ],
  True,
  TestID -> "Deformation-all-enumeration-does-not-draw-random-numbers" ]

VerificationTest[
  BlockRandom[
    SeedRandom[ 719 ];
    With[ { expected = RandomInteger[ 10^9 ] },
      SeedRandom[ 719 ];
      ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, 2, "NextVertexFunction" -> Identity, RandomSeeding -> None ];
      RandomInteger[ 10^9 ] === expected ] ],
  True,
  TestID -> "Deformation-identity-selection-does-not-draw-random-numbers" ]

VerificationTest[
  ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, 4, "NextVertexFunction" -> Identity ] ===
    ProtoGeometry`RandomProtoDeformation[ ladder, ladderObject, All ],
  True,
  TestID -> "Deformation-deterministic-rank-order-agrees-with-all" ]

VerificationTest[
  With[ { object = ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, UpTo[ 2 ], "MaxStates" -> 1 ] },
    { MatchQ[ ProtoMeasurement[ ladder, object, "Cardinality" ], _ProtoMeasurement ],
      ProtoMemberQ[ ladder, object, { 1, 2, 3 } ] } ],
  { True, True },
  TestID -> "Deformation-state-budget-is-unknown-count-not-empty-family" ]

VerificationTest[
  MatchQ[ ProtoMeasurement[ CompleteGraph[ 3 ], ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, UpTo[ 2 ] ], "Graph" ],
    _ProtoMeasurement ],
  True,
  TestID -> "Deformation-nonshortest-reference-is-nonmatch" ]

VerificationTest[
  With[ { object = ProtoGeometry`ProtoDeformation[ { 1, 2, 3 }, UpTo[ 2 ], "TubeRadius" -> 0 ] },
    ProtoMemberQ[ square, object, # ] & /@ { { 1, 2, 3 }, { 1, 4, 3 } } ],
  { True, False },
  TestID -> "Deformation-membership-respects-reference-tube" ]

VerificationTest[
  With[ { graph = Graph @ Catenate @ Table[
        { UndirectedEdge[ index - 1, 70 + 2 index - 1 ], UndirectedEdge[ 70 + 2 index - 1, index ],
          UndirectedEdge[ index - 1, 70 + 2 index ], UndirectedEdge[ 70 + 2 index, index ] }, { index, 1, 70 } ],
      reference = Join[ Catenate @ Table[ { index - 1, 70 + 2 index - 1 }, { index, 1, 70 } ], { 70 } ] },
    { object = ProtoGeometry`ProtoDeformation[ reference, { 0 } ] },
    { samples = ProtoGeometry`RandomProtoDeformation[ graph, object, 3, RandomSeeding -> 123 ] },
    { ProtoMeasurement[ graph, object, "Cardinality" ], Length @ samples, DuplicateFreeQ @ samples,
      AllTrue[ samples, ProtoMemberQ[ graph, object, # ] & ] } ],
  { 2^70, 3, True, True },
  TestID -> "Deformation-arbitrary-precision-ranks-sample-huge-family-without-enumeration" ]

VerificationTest[
  BlockRandom[
    SeedRandom[ 727 ];
    With[ { expectedNext = RandomInteger[ 10^9 ] },
      SeedRandom[ 727 ];
      With[ { first = ProtoGeometry`RandomProtoDeformation[
            ladder, ladderObject, 3, RandomSeeding -> Inherited ],
          second = ProtoGeometry`RandomProtoDeformation[
            ladder, ladderObject, 3, RandomSeeding -> Inherited ],
          expected = BlockRandom[ ProtoGeometry`RandomProtoDeformation[
            ladder, ladderObject, 3, RandomSeeding -> None ] ] },
        { first === second, first === expected, RandomInteger[ 10^9 ] === expectedNext } ] ] ],
  { True, True, True },
  TestID -> "Deformation-inherited-seed-clones-current-stream-and-restores-it" ]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    ProtoGeometry`ProtoMeasurement[ graph, ProtoGeometry`ProtoSegment[ 1, 3 ], { "Cardinality", "Length" } ] ],
  <| "Cardinality" -> 2, "Length" -> 2 |>,
  TestID -> "Deformation-public-load-preserves-segment-readings" ]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ProtoGeometry`ProtoDeformation[ { 1, 2 }, UpTo[ 2 ], "MaxStates" -> 1 ] },
    { MatchQ[ ProtoGeometry`ProtoMeasurement[ graph, object, "Cardinality" ], _ProtoGeometry`ProtoMeasurement ],
      ProtoGeometry`ProtoMemberQ[ graph, object, { 1, 4, 3, 2 } ] } ],
  { True, True },
  TestID -> "Deformation-public-budget-preserves-membership" ]

End[ ]
EndTestSection[ ]
