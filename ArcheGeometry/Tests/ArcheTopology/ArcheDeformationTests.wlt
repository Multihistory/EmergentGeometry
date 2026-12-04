BeginTestSection[ "ArcheDeformations" ]
Begin[ "ArcheGeometry`Tests`" ]

square = CycleGraph[ 4 ];
ladder = Graph[ { 1 <-> 2, 2 <-> 3, 4 <-> 5, 5 <-> 6, 1 <-> 4, 2 <-> 5, 3 <-> 6 } ];
doubleSquare = Graph[ { 1 <-> 2, 2 <-> 3, 1 <-> 4, 4 <-> 5, 5 <-> 2, 2 <-> 6, 6 <-> 7, 7 <-> 3 } ];
grid = Graph[ Tuples[ Range[ 0, 2 ], 2 ], Join[
    Catenate @ Table[ UndirectedEdge[ { x, y }, { x + 1, y } ], { x, 0, 1 }, { y, 0, 2 } ],
    Catenate @ Table[ UndirectedEdge[ { x, y }, { x, y + 1 } ], { x, 0, 2 }, { y, 0, 1 } ] ] ];
gridReference = { { 0, 0 }, { 1, 0 }, { 2, 0 } };
gridPaths = FindPath[ grid, First @ gridReference, Last @ gridReference, 6, All ];
gridObject = ArcheGeometry`ArcheDeformation[ gridReference, UpTo[ 4 ], "TubeRadius" -> 2 ];
ladderObject = ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, UpTo[ 2 ] ];

VerificationTest[
  Head @ ArcheGeometry`ArcheDeformation[ { 1, 2 }, UpTo[ 2 ] ],
  ArcheGeometry`ArcheDeformation,
  TestID -> "Deformation-inert-specification" ]

VerificationTest[
  ArcheGeometry`RandomArcheDeformation[ square, ArcheGeometry`ArcheDeformation[ { 1, 2 }, { 2 } ], All ],
  { { 1, 4, 3, 2 } },
  TestID -> "Deformation-square-detour-allows-inward-final-step" ]

VerificationTest[
  Sort @ ArcheGeometry`RandomArcheDeformation[ square, ArcheGeometry`ArcheDeformation[ { 1, 2 }, UpTo[ 2 ] ], All ],
  { { 1, 2 }, { 1, 4, 3, 2 } },
  TestID -> "Deformation-reference-and-longer-square-detour" ]

VerificationTest[
  { ArcheGeometry`RandomArcheDeformation[ square, ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, UpTo[ 10 ], "TubeRadius" -> 0 ], All ],
    ArcheMeasurement[ square, ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, { 2 }, "TubeRadius" -> 0 ], "Cardinality" ] },
  { { { 1, 2, 3 } }, 0 },
  TestID -> "Deformation-zero-tube-is-reference-even-with-positive-budget" ]

VerificationTest[
  ( ArcheGeometry`RandomArcheDeformation[ square, ArcheGeometry`ArcheDeformation[ #, UpTo[ 2 ], "TubeRadius" -> 0 ], All ] & ) /@
    { { 1, 2, 3 }, { 1, 4, 3 } },
  { { { 1, 2, 3 } }, { { 1, 4, 3 } } },
  TestID -> "Deformation-family-uses-reference-not-only-endpoints" ]

VerificationTest[
  Sort @ ArcheGeometry`RandomArcheDeformation[ CycleGraph[ 6 ], ArcheGeometry`ArcheDeformation[ { 1, 2, 3, 4 }, { 0 }, "TubeRadius" -> 2 ], All ],
  { { 1, 2, 3, 4 }, { 1, 6, 5, 4 } },
  TestID -> "Deformation-metric-neighbourhood-can-cross-six-cycle-homotopy-classes" ]

VerificationTest[
  With[ { object = ArcheGeometry`ArcheDeformation[ { 2 }, UpTo[ 6 ] ] },
    { ArcheMeasurement[ square, object, "Cardinality" ], ArcheGeometry`RandomArcheDeformation[ square, object, All ],
      ArcheMeasurement[ square, object, "VertexDensity" ], ArcheMeasurement[ square, object, "EdgeDensity" ],
      ArcheMemberQ[ square, object, { 2, 1, 2 } ] } ],
  { 1, { { 2 } }, <| 2 -> 1 |>, <| |>, False },
  TestID -> "Deformation-constant-reference-excludes-every-nonconstant-loop" ]

VerificationTest[
  ( ArcheMeasurement[ CompleteGraph[ 3 ], ArcheGeometry`ArcheDeformation[ { 1, 2 }, { # } ], "Cardinality" ] & ) /@ { 0, 1, 2, 3 },
  { 1, 1, 0, 0 },
  TestID -> "Deformation-triangle-odd-excess-and-simple-length-limit" ]

VerificationTest[
  { ArcheMeasurement[ ladder, ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, { 1, 2 } ], "Cardinality" ],
    ArcheMeasurement[ ladder, ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, { 2 } ], "Length" ],
    ArcheMeasurement[ ladder, ladderObject, "Length" ],
    Lookup[ ArcheMeasurement[ ladder, ladderObject, "CountsByExcess" ], { 0, 1, 2 } ] },
  { 3, 4, { 2, 4 }, { 1, 0, 3 } },
  TestID -> "Deformation-exact-range-and-up-to-excess-specifications" ]

VerificationTest[
  { ArcheGeometry`RandomArcheDeformation[ doubleSquare, ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, { 4 } ], All ],
    ArcheMeasurement[ doubleSquare, ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, UpTo[ 4 ] ], "Cardinality" ] },
  { { { 1, 4, 5, 2, 6, 7, 3 } }, 4 },
  TestID -> "Deformation-allows-two-separated-simple-excursions" ]

VerificationTest[
  Sort @ ArcheGeometry`RandomArcheDeformation[ grid, ArcheGeometry`ArcheDeformation[ gridReference, { 4 }, "TubeRadius" -> 2 ], All ],
  Sort @ Select[ gridPaths, Length[ # ] == 7 & ],
  TestID -> "Deformation-excess-four-agrees-with-independent-simple-path-enumeration" ]

VerificationTest[
  Sort @ ArcheGeometry`RandomArcheDeformation[ grid, gridObject, All ],
  Sort @ gridPaths,
  TestID -> "Deformation-full-small-grid-family-agrees-with-built-in-simple-paths" ]

VerificationTest[
  { ArcheMeasurement[ grid, gridObject, "Cardinality" ],
    KeySort @ ArcheMeasurement[ grid, gridObject, "VertexDensity" ],
    KeySort @ ArcheMeasurement[ grid, gridObject, "EdgeDensity" ] },
  { Length @ gridPaths, KeySort @ Counts @ Catenate @ gridPaths,
    KeySort @ Counts @ Catenate[ ( DirectedEdge @@@ Partition[ #, 2, 1 ] ) & /@ gridPaths ] },
  TestID -> "Deformation-dynamic-count-and-densities-match-independent-enumeration" ]

VerificationTest[
  With[ { repeated = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 }, { 0, 0 }, { 1, 0 }, { 2, 0 } } },
    { ArcheMemberQ[ grid, gridObject, repeated ],
      MemberQ[ ArcheGeometry`RandomArcheDeformation[ grid, gridObject, All ], repeated ] } ],
  { False, False },
  TestID -> "Deformation-excess-four-rejects-nonbacktracking-square-loop" ]

VerificationTest[
  ArcheMemberQ[ square, ArcheGeometry`ArcheDeformation[ { 1, 2 }, UpTo[ 2 ] ], # ] & /@
    { { 1, 2 }, { 1, 4, 3, 2 }, { 1, 4, 1, 2 }, { 2, 1 }, { 1, 3, 2 }, { 1 }, { } },
  { True, True, False, False, False, False, False },
  TestID -> "Deformation-membership-checks-simplicity-endpoints-and-edges" ]

VerificationTest[
  With[ { graph = Graph[ { { 1 }, { 2 }, { 3 } },
        { UndirectedEdge[ { 1 }, { 2 } ], UndirectedEdge[ { 2 }, { 3 } ] } ],
      reference = { { 1 }, { 2 }, { 3 } } },
    { object = ArcheGeometry`ArcheDeformation[ reference, UpTo[ 4 ] ] },
    { ArcheGeometry`RandomArcheDeformation[ graph, object, All ], ArcheMeasurement[ graph, object, "VertexDensity" ],
      ArcheMemberQ[ graph, object, reference ] } ],
  { { { { 1 }, { 2 }, { 3 } } }, <| { 1 } -> 1, { 2 } -> 1, { 3 } -> 1 |>, True },
  TestID -> "Deformation-list-valued-vertices-remain-atomic-labels" ]

VerificationTest[
  With[ { graph = Graph[ { "a" <-> "b", "b" <-> "c", "c" <-> "d", "d" <-> "a" } ],
      object = ArcheGeometry`ArcheDeformation[ { "a", "b" }, UpTo[ 2 ] ] },
    { Sort @ ArcheGeometry`RandomArcheDeformation[ graph, object, All ],
      ArcheMeasurement[ graph, object, "Cardinality" ] } ],
  { { { "a", "b" }, { "a", "d", "c", "b" } }, 2 },
  TestID -> "Deformation-string-vertex-labels" ]

VerificationTest[
  With[ { graph = Graph[ { 1 <-> 2, 2 <-> 3, 10 <-> 11 } ],
      object = ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, UpTo[ 4 ], "TubeRadius" -> Infinity ] },
    { ArcheGeometry`RandomArcheDeformation[ graph, object, All ], ArcheMeasurement[ graph, object, "Cardinality" ] } ],
  { { { 1, 2, 3 } }, 1 },
  TestID -> "Deformation-disconnected-components-do-not-enter-state-space" ]

VerificationTest[
  With[ { dag = ArcheMeasurement[ grid, gridObject, "Graph" ] },
    { source = First @ Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ],
      sink = First @ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] },
    { AcyclicGraphQ @ dag, Sort @ VertexOutComponent[ dag, source ] === Sort @ VertexList @ dag,
      Sort @ VertexInComponent[ dag, sink ] === Sort @ VertexList @ dag } ],
  { True, True, True },
  TestID -> "Deformation-graph-is-acyclic-and-pruned-at-both-ends" ]

VerificationTest[
  With[ { paths = ArcheGeometry`RandomArcheDeformation[ grid, gridObject, All ],
      density = ArcheMeasurement[ grid, gridObject, "VertexDensity" ],
      edges = ArcheMeasurement[ grid, gridObject, "EdgeDensity" ] },
    { DuplicateFreeQ @ paths, AllTrue[ paths, DuplicateFreeQ ],
      Lookup[ density, Key @ First @ gridReference ] == Length @ paths,
      Lookup[ density, Key @ Last @ gridReference ] == Length @ paths,
      Total @ Values @ density == Total[ Length /@ paths ],
      Total @ Values @ edges == Total[ Length /@ paths ] - Length @ paths } ],
  { True, True, True, True, True, True },
  TestID -> "Deformation-acceptance-is-once-per-simple-path-and-density-is-occupancy" ]

VerificationTest[
  { ArcheMemberQ[ ladder, ladderObject, ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject ] ],
    Length @ ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, 4 ],
    ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, 5 ],
    Length @ ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, UpTo[ 5 ] ],
    ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, 0 ],
    ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, UpTo[ 0 ] ] },
  { True, 4, { }, 4, { }, { } },
  TestID -> "Deformation-sampler-automatic-strict-up-to-and-zero-counts" ]

VerificationTest[
  With[ { object = ArcheGeometry`ArcheDeformation[ { 1, 2 }, { 1 } ] },
    { ArcheMeasurement[ square, object, "Cardinality" ], ArcheMeasurement[ square, object, "Length" ],
      VertexCount @ ArcheMeasurement[ square, object, "Graph" ], ArcheGeometry`RandomArcheDeformation[ square, object ],
      ArcheGeometry`RandomArcheDeformation[ square, object, All ] } ],
  { 0, { }, 0, { }, { } },
  TestID -> "Deformation-empty-family-remains-distinct-from-unknown" ]

VerificationTest[
  With[ { samples = ArcheGeometry`RandomArcheDeformation[ grid, gridObject, 5, RandomSeeding -> 531 ] },
    { samples === ArcheGeometry`RandomArcheDeformation[ grid, gridObject, 5, RandomSeeding -> 531 ],
      Length @ samples, DuplicateFreeQ @ samples, AllTrue[ samples, ArcheMemberQ[ grid, gridObject, # ] & ] } ],
  { True, 5, True, True },
  TestID -> "Deformation-seeded-sampling-is-repeatable-distinct-and-valid" ]

VerificationTest[
  BlockRandom[
    SeedRandom[ 713 ];
    With[ { expected = RandomInteger[ 10^9 ] },
      SeedRandom[ 713 ];
      ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, 2, RandomSeeding -> 919 ];
      RandomInteger[ 10^9 ] === expected ] ],
  True,
  TestID -> "Deformation-explicit-seed-restores-ambient-random-stream" ]

VerificationTest[
  BlockRandom[
    SeedRandom[ 717 ];
    With[ { expected = RandomInteger[ 10^9 ] },
      SeedRandom[ 717 ];
      ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, All, RandomSeeding -> None ];
      RandomInteger[ 10^9 ] === expected ] ],
  True,
  TestID -> "Deformation-all-enumeration-does-not-draw-random-numbers" ]

VerificationTest[
  BlockRandom[
    SeedRandom[ 719 ];
    With[ { expected = RandomInteger[ 10^9 ] },
      SeedRandom[ 719 ];
      ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, 2, "NextVertexFunction" -> Identity, RandomSeeding -> None ];
      RandomInteger[ 10^9 ] === expected ] ],
  True,
  TestID -> "Deformation-identity-selection-does-not-draw-random-numbers" ]

VerificationTest[
  ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, 4, "NextVertexFunction" -> Identity ] ===
    ArcheGeometry`RandomArcheDeformation[ ladder, ladderObject, All ],
  True,
  TestID -> "Deformation-deterministic-rank-order-agrees-with-all" ]

VerificationTest[
  With[ { object = ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, UpTo[ 2 ], "MaxStates" -> 1 ] },
    { MatchQ[ ArcheMeasurement[ ladder, object, "Cardinality" ], _ArcheMeasurement ],
      ArcheMemberQ[ ladder, object, { 1, 2, 3 } ] } ],
  { True, True },
  TestID -> "Deformation-state-budget-is-unknown-count-not-empty-family" ]

VerificationTest[
  MatchQ[ ArcheMeasurement[ CompleteGraph[ 3 ], ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, UpTo[ 2 ] ], "Graph" ],
    _ArcheMeasurement ],
  True,
  TestID -> "Deformation-nonshortest-reference-is-nonmatch" ]

VerificationTest[
  With[ { object = ArcheGeometry`ArcheDeformation[ { 1, 2, 3 }, UpTo[ 2 ], "TubeRadius" -> 0 ] },
    ArcheMemberQ[ square, object, # ] & /@ { { 1, 2, 3 }, { 1, 4, 3 } } ],
  { True, False },
  TestID -> "Deformation-membership-respects-reference-tube" ]

VerificationTest[
  With[ { graph = Graph @ Catenate @ Table[
        { UndirectedEdge[ index - 1, 70 + 2 index - 1 ], UndirectedEdge[ 70 + 2 index - 1, index ],
          UndirectedEdge[ index - 1, 70 + 2 index ], UndirectedEdge[ 70 + 2 index, index ] }, { index, 1, 70 } ],
      reference = Join[ Catenate @ Table[ { index - 1, 70 + 2 index - 1 }, { index, 1, 70 } ], { 70 } ] },
    { object = ArcheGeometry`ArcheDeformation[ reference, { 0 } ] },
    { samples = ArcheGeometry`RandomArcheDeformation[ graph, object, 3, RandomSeeding -> 123 ] },
    { ArcheMeasurement[ graph, object, "Cardinality" ], Length @ samples, DuplicateFreeQ @ samples,
      AllTrue[ samples, ArcheMemberQ[ graph, object, # ] & ] } ],
  { 2^70, 3, True, True },
  TestID -> "Deformation-arbitrary-precision-ranks-sample-huge-family-without-enumeration" ]

VerificationTest[
  BlockRandom[
    SeedRandom[ 727 ];
    With[ { expectedNext = RandomInteger[ 10^9 ] },
      SeedRandom[ 727 ];
      With[ { first = ArcheGeometry`RandomArcheDeformation[
            ladder, ladderObject, 3, RandomSeeding -> Inherited ],
          second = ArcheGeometry`RandomArcheDeformation[
            ladder, ladderObject, 3, RandomSeeding -> Inherited ],
          expected = BlockRandom[ ArcheGeometry`RandomArcheDeformation[
            ladder, ladderObject, 3, RandomSeeding -> None ] ] },
        { first === second, first === expected, RandomInteger[ 10^9 ] === expectedNext } ] ] ],
  { True, True, True },
  TestID -> "Deformation-inherited-seed-clones-current-stream-and-restores-it" ]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    ArcheGeometry`ArcheMeasurement[ graph, ArcheGeometry`ArcheSegment[ 1, 3 ], { "Cardinality", "Length" } ] ],
  <| "Cardinality" -> 2, "Length" -> 2 |>,
  TestID -> "Deformation-public-load-preserves-segment-readings" ]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ], object = ArcheGeometry`ArcheDeformation[ { 1, 2 }, UpTo[ 2 ], "MaxStates" -> 1 ] },
    { MatchQ[ ArcheGeometry`ArcheMeasurement[ graph, object, "Cardinality" ], _ArcheGeometry`ArcheMeasurement ],
      ArcheGeometry`ArcheMemberQ[ graph, object, { 1, 4, 3, 2 } ] } ],
  { True, True },
  TestID -> "Deformation-public-budget-preserves-membership" ]

End[ ]
EndTestSection[ ]
