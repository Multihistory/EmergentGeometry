BeginTestSection[ "ArcheFiberedGraph" ]

VerificationTest[
  { ArcheFiberedGraph[ total, projection ], ArcheFiberedGraph[ total, projection ] },
  { ArcheFiberedGraph[ total, projection ], ArcheFiberedGraph[ total, projection ] },
  TestID -> "InfraFiberedGraph-both-description-heads-are-inert"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[
      Graph[ { { "a", 1 }, { "a", 2 }, { "b", 1 }, { "isolated", 1 } },
        { UndirectedEdge[ { "a", 1 }, { "b", 1 } ] } ],
      AssociationThread[ { { "a", 1 }, { "a", 2 }, { "b", 1 }, { "isolated", 1 } },
        { { "base", 1 }, { "base", 1 }, { "base", 2 }, { "base", 3 } } ] ] },
    ArcheEdgeLiftMultiplicity[ fib ] ],
  AssociationThread[ { { "a", 1 }, { "a", 2 }, { "b", 1 }, { "isolated", 1 } },
    { Association[ { "base", 2 } -> 1 ], Association[ { "base", 2 } -> 0 ],
      Association[ { "base", 1 } -> 1 ], <| |> } ],
  TestID -> "InfraEdgeLiftMultiplicity-literal-list-keys-zeros-and-isolated-base-point"
]

VerificationTest[
  With[ { vertices = { Blank[ Integer ], Alternatives[ "left", "right" ], f[ "end" ] } },
    { fib = ArcheFiberedGraph[ Graph[ vertices, { UndirectedEdge @@ Take[ vertices, 2 ] } ],
        AssociationThread[ vertices, { "p", "q", "q" } ] ] },
    { ArcheEdgeLiftMultiplicity[ fib ] === AssociationThread[ vertices, { <| "q" -> 1 |>, <| "p" -> 1 |>, <| "p" -> 0 |> } ],
      ArcheAtMostOneEdgeLiftQ[ fib ], ArcheFibrationQ[ fib ],
      ArcheBundleMorphismQ[ fib, fib, AssociationThread[ vertices, vertices ] ] } ],
  { True, True, False, True },
  TestID -> "InfraFiberedGraph-patternlike-labels-are-literal"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ],
        { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 1, 3 ], UndirectedEdge[ 1, 4 ], UndirectedEdge[ 2, 3 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    ArcheEdgeLiftMultiplicity[ fib ] ],
  <| 1 -> <| "q" -> 2 |>, 2 -> <| "q" -> 1 |>, 3 -> <| "p" -> 2 |>, 4 -> <| "p" -> 1 |> |>,
  TestID -> "InfraEdgeLiftMultiplicity-counts-transverse-neighbors-only"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 3 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { ArcheFiberedGraphQ[ fib ], ArcheEqualFiberSizesQ[ fib ], ArcheIsomorphicFibersQ[ fib ],
      ArcheAtMostOneEdgeLiftQ[ fib ], ArcheFibrationQ[ fib ], ArcheUniqueEdgeLiftingQ[ fib ], ArcheCoveringQ[ fib ] } ],
  { True, True, True, True, False, False, False },
  TestID -> "InfraAtMostOneEdgeLiftQ-partial-matching-does-not-assert-existence"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ],
        { UndirectedEdge[ 1, 4 ], UndirectedEdge[ 2, 4 ], UndirectedEdge[ 3, 5 ], UndirectedEdge[ 3, 6 ] } ],
      AssociationThread[ Range[ 6 ], { "p", "p", "p", "q", "q", "q" } ] ] },
    { ArcheFibrationQ[ fib ], ArcheEqualFiberSizesQ[ fib ], ArcheIsomorphicFibersQ[ fib ],
      ArcheUniqueEdgeLiftingQ[ fib ], RandomArcheConnection[ fib ] } ],
  { True, True, True, False, { } },
  TestID -> "InfraFibrationQ-Hall-obstruction-to-a-complete-connection"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ],
        { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 3, 5 ], UndirectedEdge[ 4, 6 ] } ],
      AssociationThread[ Range[ 6 ], { "a", "b", "c", "c", "d", "d" } ] ] },
    { ArcheUniqueEdgeLiftingQ[ fib ], ArcheCoveringQ[ fib ],
      ArcheEqualFiberSizesQ[ fib ], ArcheIsomorphicFibersQ[ fib ], ArcheFiberBundleQ[ fib ] } ],
  { True, True, False, False, False },
  TestID -> "InfraUniqueEdgeLiftingQ-size-equality-is-componentwise"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 2 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { ArcheEqualFiberSizesQ[ fib ], ArcheIsomorphicFibersQ[ fib ], ArcheUniqueEdgeLiftingQ[ fib ] } ],
  { True, False, True },
  TestID -> "InfraEqualFiberSizesQ-does-not-imply-isomorphic-fibers"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ],
        { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ], UndirectedEdge[ 4, 5 ], UndirectedEdge[ 5, 6 ],
          UndirectedEdge[ 1, 5 ], UndirectedEdge[ 2, 4 ], UndirectedEdge[ 3, 6 ] } ],
      AssociationThread[ Range[ 6 ], { "p", "p", "p", "q", "q", "q" } ] ] },
    { ArcheUniqueEdgeLiftingQ[ fib ], ArcheIsomorphicFibersQ[ fib ], ArcheFiberBundleQ[ fib ] } ],
  { True, True, False },
  TestID -> "InfraFiberBundleQ-requires-the-actual-transport-to-preserve-adjacency"
]

VerificationTest[
  With[ { total = GraphProduct[ CompleteGraph[ 2 ], CycleGraph[ 3 ], "Cartesian" ] },
    { fib = ArcheFiberedGraph[ total, Last ] },
    { ArcheFiberBundleQ[ fib ], ArcheUniqueEdgeLiftingQ[ fib ], ArcheCoveringQ[ fib ] } ],
  { True, True, False },
  TestID -> "InfraCoveringQ-excludes-vertical-edges"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 6 ], point |-> Mod[ point, 3, 1 ] ] },
    { ArcheFiberBundleQ[ fib ], ArcheCoveringQ[ fib ],
      ArcheTrivialMonodromyQ[ fib, ArcheConnection[ EdgeList @ ArcheTotalSpace[ fib ] ] ] } ],
  { True, True, False },
  TestID -> "InfraFiberBundleQ-allows-twisted-coverings"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ { }, { } ], <| |> ],
      predicates = { ArcheFiberedGraphQ, ArcheEqualFiberSizesQ, ArcheIsomorphicFibersQ,
        ArcheFibrationQ, ArcheAtMostOneEdgeLiftQ, ArcheUniqueEdgeLiftingQ, ArcheCoveringQ, ArcheFiberBundleQ } },
    { ( #[ fib ] & /@ predicates ), ( #[ { fib } ] & /@ predicates ), ( #[ { } ] & /@ predicates ),
      ArcheEdgeLiftMultiplicity[ fib ] } ],
  { ConstantArray[ True, 8 ], ConstantArray[ True, 8 ], ConstantArray[ False, 8 ], <| |> },
  TestID -> "InfraFiberedGraph-predicates-empty-object-and-counted-families"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 3 ], Identity ],
      predicates = { ArcheFiberedGraphQ, ArcheEqualFiberSizesQ, ArcheIsomorphicFibersQ,
        ArcheFibrationQ, ArcheAtMostOneEdgeLiftQ, ArcheUniqueEdgeLiftingQ, ArcheCoveringQ, ArcheFiberBundleQ } },
    And @@ ( #[ { fib, symbolic } ] === #[ symbolic ] & /@ predicates ) ],
  True,
  TestID -> "InfraFiberedGraph-predicate-families-preserve-undecided-members"
]

VerificationTest[
  With[ { missing = ArcheFiberedGraph[ PathGraph[ Range[ 3 ] ], <| 1 -> "p", 2 -> "q" |> ],
      extra = ArcheFiberedGraph[ PathGraph[ Range[ 3 ] ], <| 1 -> "p", 2 -> "q", 3 -> "r", 4 -> "s" |> ] },
    { Head @ ArcheProjection[ missing ], Head @ ArcheBaseSpace[ missing ],
      Head @ ArcheFiberedGraphQ[ missing ], Head @ ArcheEqualFiberSizesQ[ extra ],
      Head @ ArcheEdgeLiftMultiplicity[ extra ] } ],
  { ArcheProjection, ArcheBaseSpace, ArcheFiberedGraphQ, ArcheEqualFiberSizesQ,
    ArcheEdgeLiftMultiplicity },
  TestID -> "InfraFiberedGraph-malformed-projections-remain-unevaluated"
]

VerificationTest[
  With[ { directed = Graph[ { 1 -> 2 } ], weighted = Graph[ CycleGraph[ 3 ], EdgeWeight -> { 1, 2, 3 } ] },
    Map[ graph |-> With[ { fib = ArcheFiberedGraph[ graph, Identity ] },
      { Head @ ArcheTotalSpace[ fib ], Head @ ArcheFiberedGraphQ[ fib ], Head @ RandomArcheFiberedGraph[ graph ] } ],
      { directed, weighted } ] ],
  ConstantArray[ { ArcheTotalSpace, ArcheFiberedGraphQ, RandomArcheFiberedGraph }, 2 ],
  TestID -> "InfraFiberedGraph-unsupported-graph-domains-remain-unevaluated"
]

VerificationTest[
  With[ { base = CycleGraph[ 4 ] },
    { fib = RandomArcheFiberedGraph[ base ] },
    { Head[ fib ], ArcheFiberedGraphQ[ fib ], VertexCount @ ArcheTotalSpace[ fib ],
      VertexList[ ArcheBaseSpace[ fib ] ] === VertexList[ base ] &&
        Sort[ Sort /@ ( List @@@ EdgeList @ ArcheBaseSpace[ fib ] ) ] === Sort[ Sort /@ ( List @@@ EdgeList[ base ] ) ],
      ArcheCoveringQ[ fib ] } ],
  { ArcheFiberedGraph, True, 4, True, True },
  TestID -> "RandomInfraFiberedGraph-default"
]

VerificationTest[
  With[ { fib = RandomArcheFiberedGraph[ PathGraph[ { "p", "q" } ],
      "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 1 } ] },
    { ArcheFiberedGraphQ[ fib ], ArcheFibrationQ[ fib ], ArcheAtMostOneEdgeLiftQ[ fib ],
      EdgeCount @ ArcheTotalSpace[ fib ] } ],
  { True, False, True, 1 },
  TestID -> "RandomInfraFiberedGraph-general-class-does-not-force-lifting"
]

VerificationTest[
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 4 ],
      "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> { 2 }, "HorizontalEdgeCount" -> { 1 } ] },
    { VertexCount /@ Values @ ArcheFibers[ fib ], EdgeCount /@ Values @ ArcheFibers[ fib ],
      EdgeCount @ ArcheTotalSpace[ fib ] } ],
  { ConstantArray[ 3, 4 ], ConstantArray[ 2, 4 ], 12 },
  TestID -> "RandomInfraFiberedGraph-singleton-counts-are-exact"
]

VerificationTest[
  SeedRandom[ 31 ];
  With[ { expected = Table[ RandomInteger[ { 1, 7 } ], { 15 } ] },
    SeedRandom[ 31 ];
    With[ { fib = RandomArcheFiberedGraph[ Graph[ Range[ 15 ], { } ], "VerticalVertexCount" -> 7, RandomSeeding -> None ] },
      VertexCount /@ Values @ ArcheFibers[ fib ] === expected ] ],
  True,
  TestID -> "RandomInfraFiberedGraph-scalar-vertex-count-is-uniform-positive-upper-bound"
]

VerificationTest[
  SeedRandom[ 42 ];
  With[ { expected = Table[ RandomInteger[ { 5, 7 } ], { 15 } ] },
    SeedRandom[ 42 ];
    With[ { fib = RandomArcheFiberedGraph[ Graph[ Range[ 15 ], { } ], "VerticalVertexCount" -> { 5, 7 }, RandomSeeding -> None ] },
      VertexCount /@ Values @ ArcheFibers[ fib ] === expected ] ],
  True,
  TestID -> "RandomInfraFiberedGraph-range-vertex-count-is-inclusive-discrete-uniform"
]

VerificationTest[
  SeedRandom[ 2 ];
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 5 ], "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> 99, RandomSeeding -> None ] },
    AllTrue[ EdgeCount /@ Values @ ArcheFibers[ fib ], Between[ { 0, 3 } ] ] ],
  True,
  TestID -> "RandomInfraFiberedGraph-scalar-edge-cap-respects-capacity"
]

VerificationTest[
  With[ { base = CycleGraph[ 3 ] },
    Head /@ {
      RandomArcheFiberedGraph[ base, "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> { 4 } ],
      RandomArcheFiberedGraph[ base, "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> { 0, 4 } ],
      RandomArcheFiberedGraph[ base, "VerticalVertexCount" -> { 2, 4 }, "VerticalEdgeCount" -> { 2 } ] } ],
  ConstantArray[ RandomArcheFiberedGraph, 3 ],
  TestID -> "RandomInfraFiberedGraph-infeasible-exact-and-range-counts-are-not-clipped"
]

VerificationTest[
  SeedRandom[ 9 ];
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 6 ], Properties -> { "EqualFiberSizes" },
      "VerticalVertexCount" -> { 2, 5 }, "VerticalEdgeCount" -> 4, RandomSeeding -> None ] },
    { ArcheEqualFiberSizesQ[ fib ], AllTrue[ VertexCount /@ Values @ ArcheFibers[ fib ], Between[ { 2, 5 } ] ] } ],
  { True, True },
  TestID -> "RandomInfraFiberedGraph-equal-fiber-sizes-share-one-draw"
]

VerificationTest[
  SeedRandom[ 4 ];
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 5 ], Properties -> { "IsomorphicFibers" },
      "VerticalVertexCount" -> { 3, 5 }, "VerticalEdgeCount" -> { 1, 3 }, RandomSeeding -> None ] },
    { ArcheEqualFiberSizesQ[ fib ], ArcheIsomorphicFibersQ[ fib ] } ],
  { True, True },
  TestID -> "RandomInfraFiberedGraph-isomorphic-fibers-share-a-template"
]

VerificationTest[
  SeedRandom[ 13 ];
  With[ { first = RandomArcheFiberedGraph[ CycleGraph[ 4 ],
      Properties -> { "IsomorphicFibers", "Fibration" }, "VerticalVertexCount" -> { 3, 4 }, RandomSeeding -> None ] },
    SeedRandom[ 13 ];
    first === RandomArcheFiberedGraph[ CycleGraph[ 4 ],
      Properties -> { "Fibration", "IsomorphicFibers", "Fibration" }, "VerticalVertexCount" -> { 3, 4 }, RandomSeeding -> None ] ],
  True,
  TestID -> "RandomInfraFiberedGraph-properties-are-an-order-independent-conjunction"
]

VerificationTest[
  SeedRandom[ 6 ];
  With[ { fib = RandomArcheFiberedGraph[ PathGraph[ { "p", "q" } ], Properties -> { "Fibration" },
      "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 4 }, RandomSeeding -> None ] },
    { ArcheFibrationQ[ fib ], EdgeCount @ ArcheTotalSpace[ fib ], VertexCount @ ArcheBaseSpace[ fib ] } ],
  { True, 4, 2 },
  TestID -> "RandomInfraFiberedGraph-fibration-construction-covers-every-endpoint"
]

VerificationTest[
  SeedRandom[ 27 ];
  With[ { samples = Table[
      RandomArcheFiberedGraph[ PathGraph[ { 1, 2 } ], Properties -> { "Fibration" },
        "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 4 }, RandomSeeding -> None ], { 60 } ] },
    { And @@ ( ArcheFibrationQ /@ samples ), AnyTrue[ samples, RandomArcheConnection[ #, RandomSeeding -> None ] === { } & ] } ],
  { True, True },
  TestID -> "RandomInfraFiberedGraph-weak-fibrations-include-Hall-obstructions"
]

VerificationTest[
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 4 ], Properties -> { "AtMostOneEdgeLift" },
      "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 2 } ] },
    { ArcheAtMostOneEdgeLiftQ[ fib ], ArcheFibrationQ[ fib ], EdgeCount @ ArcheTotalSpace[ fib ] } ],
  { True, False, 8 },
  TestID -> "RandomInfraFiberedGraph-partial-matchings"
]

VerificationTest[
  SeedRandom[ 21 ];
  With[ { base = Graph[ Range[ 4 ], { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 3, 4 ] } ] },
    { fib = RandomArcheFiberedGraph[ base, Properties -> { "UniqueEdgeLifting" }, "VerticalVertexCount" -> { 2, 5 }, RandomSeeding -> None ] },
    { counts = VertexCount /@ Values @ ArcheFibers[ fib ] },
    { ArcheUniqueEdgeLiftingQ[ fib ], counts[[ 1 ]] == counts[[ 2 ]], counts[[ 3 ]] == counts[[ 4 ]],
      AllTrue[ counts, Between[ { 2, 5 } ] ] } ],
  { True, True, True, True },
  TestID -> "RandomInfraFiberedGraph-unique-lifting-couples-sizes-by-base-component"
]

VerificationTest[
  SeedRandom[ 18 ];
  With[ { first = RandomArcheFiberedGraph[ CycleGraph[ 3 ], Properties -> { "UniqueEdgeLifting" },
      "VerticalVertexCount" -> { 2, 4 }, RandomSeeding -> None ] },
    SeedRandom[ 18 ];
    first === RandomArcheFiberedGraph[ CycleGraph[ 3 ], Properties -> { "AtMostOneEdgeLift", "Fibration" },
      "VerticalVertexCount" -> { 2, 4 }, RandomSeeding -> None ] ],
  True,
  TestID -> "RandomInfraFiberedGraph-unique-lifting-is-existence-and-at-most-one"
]

VerificationTest[
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 4 ], Properties -> { "Covering" },
      "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> 9 ] },
    { ArcheCoveringQ[ fib ], EdgeCount /@ Values @ ArcheFibers[ fib ] } ],
  { True, { 0, 0, 0, 0 } },
  TestID -> "RandomInfraFiberedGraph-covering-restricts-scalar-vertical-cap-to-zero"
]

VerificationTest[
  Head @ RandomArcheFiberedGraph[ CycleGraph[ 4 ], Properties -> { "Covering" },
    "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> { 1 } ],
  RandomArcheFiberedGraph,
  TestID -> "RandomInfraFiberedGraph-covering-cannot-override-an-exact-positive-vertical-count"
]

VerificationTest[
  SeedRandom[ 19 ];
  And @@ Table[
    ArcheFiberBundleQ @ RandomArcheFiberedGraph[ CycleGraph[ 3 ], Properties -> { "FiberBundle" },
      "VerticalVertexCount" -> { 4 }, "VerticalEdgeCount" -> { 3 }, RandomSeeding -> None ], { 12 } ],
  True,
  TestID -> "RandomInfraFiberedGraph-bundle-transports-are-fiber-automorphisms"
]

VerificationTest[
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 4 ], "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> All ] },
    { ArcheFibrationQ[ fib ], ArcheUniqueEdgeLiftingQ[ fib ], EdgeCount @ ArcheTotalSpace[ fib ] } ],
  { True, False, 36 },
  TestID -> "RandomInfraFiberedGraph-All-means-complete-transverse-joins"
]

VerificationTest[
  { Head @ RandomArcheFiberedGraph[ CycleGraph[ 3 ], Properties -> { "UniqueEdgeLifting" },
      "VerticalVertexCount" -> { 2 }, "HorizontalEdgeCount" -> All ],
    ArcheUniqueEdgeLiftingQ @ RandomArcheFiberedGraph[ CycleGraph[ 3 ],
      Properties -> { "UniqueEdgeLifting" }, "HorizontalEdgeCount" -> All ] },
  { RandomArcheFiberedGraph, True },
  TestID -> "RandomInfraFiberedGraph-complete-joins-must-be-compatible-with-properties"
]

VerificationTest[
  SeedRandom[ 8 ];
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 6 ], Properties -> { "Fibration" },
      "VerticalVertexCount" -> { 3, 4 }, "HorizontalEdgeCount" -> { 4, 6 }, RandomSeeding -> None ] },
    { projection = ArcheProjection[ fib ], total = ArcheTotalSpace[ fib ] },
    { ArcheFibrationQ[ fib ],
      AllTrue[ EdgeList @ ArcheBaseSpace[ fib ], edge |->
        Count[ EdgeList[ total ], candidate_ /;
          Sort[ Lookup[ projection, Key /@ List @@ candidate ] ] === Sort[ List @@ edge ] ] >= 4 &&
        Count[ EdgeList[ total ], candidate_ /;
          Sort[ Lookup[ projection, Key /@ List @@ candidate ] ] === Sort[ List @@ edge ] ] <= 6 ] } ],
  { True, True },
  TestID -> "RandomInfraFiberedGraph-explicit-horizontal-range-is-realized-without-clipping"
]

VerificationTest[
  With[ { base = CycleGraph[ 3 ] },
    Head /@ {
      RandomArcheFiberedGraph[ base, Properties -> { "Fibration" },
        "VerticalVertexCount" -> { 3, 4 }, "HorizontalEdgeCount" -> { 2, 4 } ],
      RandomArcheFiberedGraph[ base, "VerticalVertexCount" -> { 2, 3 }, "HorizontalEdgeCount" -> { 1, 5 } ],
      RandomArcheFiberedGraph[ base, Properties -> { "UniqueEdgeLifting" },
        "VerticalVertexCount" -> { 3, 5 }, "HorizontalEdgeCount" -> { 4 } ],
      RandomArcheFiberedGraph[ base, Properties -> { "Fibration" },
        "VerticalVertexCount" -> { 2, 4 }, "HorizontalEdgeCount" -> 3 ] } ],
  ConstantArray[ RandomArcheFiberedGraph, 4 ],
  TestID -> "RandomInfraFiberedGraph-horizontal-specifications-must-fit-every-permitted-size"
]

VerificationTest[
  SeedRandom[ 5 ];
  ArcheFibrationQ @ RandomArcheFiberedGraph[ CycleGraph[ 8 ], Properties -> { "Fibration" },
    "VerticalVertexCount" -> { 2, 4 }, "HorizontalEdgeCount" -> 4, RandomSeeding -> None ],
  True,
  TestID -> "RandomInfraFiberedGraph-horizontal-scalar-cap-adapts-to-actual-sizes"
]

VerificationTest[
  With[ { base = Graph[ { { "p", 1 }, { "q", 2 }, { "isolated", 3 } },
        { UndirectedEdge[ { "p", 1 }, { "q", 2 } ] } ] },
    { fib = RandomArcheFiberedGraph[ base, "VerticalVertexCount" -> { 2 }, "HorizontalEdgeCount" -> { 1 } ] },
    { VertexList @ ArcheBaseSpace[ fib ] === VertexList[ base ],
      EdgeList @ ArcheBaseSpace[ fib ] === EdgeList[ base ],
      VertexCount @ ArcheFiber[ fib, { "isolated", 3 } ] } ],
  { True, True, 2 },
  TestID -> "RandomInfraFiberedGraph-preserves-literal-base-labels-and-isolated-points"
]

VerificationTest[
  With[ { fib = RandomArcheFiberedGraph[ Graph[ { }, { } ], Properties -> { "FiberBundle" },
      "VerticalVertexCount" -> { 3, 5 }, "VerticalEdgeCount" -> { 99 }, "HorizontalEdgeCount" -> { 999 } ] },
    { ArcheFiberedGraphQ[ fib ], ArcheFiberBundleQ[ fib ], VertexCount @ ArcheTotalSpace[ fib ], ArcheProjection[ fib ] } ],
  { True, True, 0, <| |> },
  TestID -> "RandomInfraFiberedGraph-empty-base-has-no-count-constraints-to-realize"
]

VerificationTest[
  With[ { fib = RandomArcheFiberedGraph[ Graph[ { "p", "q" }, { } ],
      Properties -> { "UniqueEdgeLifting" }, "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 0 } ] },
    { VertexCount @ ArcheTotalSpace[ fib ], EdgeCount @ ArcheTotalSpace[ fib ], ArcheUniqueEdgeLiftingQ[ fib ] } ],
  { 6, 0, True },
  TestID -> "RandomInfraFiberedGraph-edgeless-base-has-no-horizontal-count-constraint"
]

VerificationTest[
  With[ { base = CycleGraph[ 3 ] },
    Head /@ {
      RandomArcheFiberedGraph[ base, Properties -> { "UnknownProperty" } ],
      RandomArcheFiberedGraph[ base, Properties -> "Fibration" ],
      RandomArcheFiberedGraph[ base, "UnknownOption" -> 1 ],
      RandomArcheFiberedGraph[ base, "VerticalVertexCount" -> 3. ],
      RandomArcheFiberedGraph[ base, "VerticalVertexCount" -> { 0 } ],
      RandomArcheFiberedGraph[ base, "VerticalVertexCount" -> { 3, 2 } ],
      RandomArcheFiberedGraph[ base, "HorizontalEdgeCount" -> { 0 } ],
      RandomArcheFiberedGraph[ base, "VerticalEdgeCount" -> -1 ] } ],
  ConstantArray[ RandomArcheFiberedGraph, 8 ],
  TestID -> "RandomInfraFiberedGraph-unsupported-options-remain-unevaluated"
]

VerificationTest[
  With[ { fib = RandomArcheFiberedGraph[ CycleGraph[ 3 ],
      { "VerticalVertexCount" -> { 2 }, "VerticalVertexCount" -> { 3 } } ] },
    VertexCount @ ArcheTotalSpace[ fib ] ],
  6,
  TestID -> "RandomInfraFiberedGraph-standard-option-lists-and-first-duplicate"
]

VerificationTest[
  SeedRandom[ 77 ];
  With[ { first = RandomArcheFiberedGraph[ CycleGraph[ 4 ], "VerticalVertexCount" -> { 2, 4 }, "VerticalEdgeCount" -> 3, RandomSeeding -> None ] },
    SeedRandom[ 77 ];
    first === RandomArcheFiberedGraph[ CycleGraph[ 4 ], "VerticalVertexCount" -> { 2, 4 }, "VerticalEdgeCount" -> 3, RandomSeeding -> None ] ],
  True,
  TestID -> "RandomInfraFiberedGraph-uses-the-ambient-random-stream"
]

VerificationTest[
  Trace[ RandomArcheFiberedGraph[ CycleGraph[ 3 ], "VerticalVertexCount" -> { 2 } ],
    HoldPattern[ GraphEmbedding[ ___ ] ], TraceInternal -> True ],
  { },
  TestID -> "RandomInfraFiberedGraph-generation-does-not-compute-a-layout"
]

VerificationTest[
  With[ { tagged = Graph[ { 1, 2 }, { UndirectedEdge[ 1, 2, "tag" ] } ] },
    { fib = ArcheFiberedGraph[ tagged, Identity ] },
    { Head @ ArcheTotalSpace[ fib ], Head @ ArcheFiberedGraphQ[ fib ], Head @ ArcheEdgeLiftMultiplicity[ fib ],
      Head @ RandomArcheFiberedGraph[ tagged ] } ],
  { ArcheTotalSpace, ArcheFiberedGraphQ, ArcheEdgeLiftMultiplicity, RandomArcheFiberedGraph },
  TestID -> "InfraFiberedGraph-tagged-edges-remain-unevaluated"
]

(* Translated from ArcheGaugeTheory Tests/FiberedGraph.wlt at e5dc83b *)

(* ===== the head and the primitives ===== *)

VerificationTest[
  ArcheFiberedGraph[x, y],
  ArcheFiberedGraph[x, y],
  TestID -> "InfraFiberedGraph-head-is-inert"
]

VerificationTest[
  With[{fib = ArcheFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]]},
    {VertexCount[ArcheTotalSpace[fib]], ArcheProjection[fib] === AssociationMap[Mod[#, 4, 1] &, Range[8]]}],
  {8, True},
  TestID -> "InfraFiberedGraph-projection-as-function"
]

VerificationTest[
  With[{fib = ArcheFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]]},
    {EdgeList[ArcheFiber[fib, 1]], Sort[VertexList[ArcheFiber[fib, 1]]], Keys[ArcheFibers[fib]], VertexCount /@ Values[ArcheFibers[fib]]}],
  {{}, {1, 5}, {1, 2, 3, 4}, {2, 2, 2, 2}},
  TestID -> "InfraFiber-preimage-of-a-base-vertex"
]

VerificationTest[
  {ArcheFibrationQ[foo], ArcheFiberBundleQ[foo], ArcheBaseSpace[foo]},
  {ArcheFibrationQ[foo], ArcheFiberBundleQ[foo], ArcheBaseSpace[foo]},
  TestID -> "InfraFibrationQ-not-a-fibration-stays-unevaluated"
]

(* ===== RandomArcheFibration ===== *)

VerificationTest[
  SeedRandom[1];
  With[{fib = RandomArcheFibration[CycleGraph[4], RandomSeeding -> None ]},
    {ArcheFibrationQ[fib], IsomorphicGraphQ[ArcheBaseSpace[fib], CycleGraph[4]], Length[ArcheFibers[fib]]}],
  {True, True, 4},
  TestID -> "RandomInfraFibration-default"
]

VerificationTest[
  With[{fib = RandomArcheFibration[CycleGraph[5]]},
    {Head[fib], GraphQ[ArcheTotalSpace[fib]], AssociationQ[ArcheProjection[fib]]}],
  {ArcheFiberedGraph, True, True},
  TestID -> "RandomInfraFibration-BasicOutput"
]

VerificationTest[
  VertexCount[ArcheTotalSpace[RandomArcheFibration[CycleGraph[5], "VerticalVertices" -> 3]]],
  15,
  TestID -> "RandomInfraFibration-FiberSize"
]

VerificationTest[
  Sort[DeleteDuplicates[Values[ArcheProjection[RandomArcheFibration[CycleGraph[5], "VerticalVertices" -> 3]]]]],
  Range[5],
  TestID -> "RandomInfraFibration-ProjectionSurjective"
]

VerificationTest[
  VertexCount /@ Values[ArcheFibers[RandomArcheFibration[CycleGraph[5], "VerticalVertices" -> 3]]],
  {3, 3, 3, 3, 3},
  TestID -> "RandomInfraFibration-UniformFibers"
]

VerificationTest[
  SeedRandom[42];
  AllTrue[VertexCount /@ Values[ArcheFibers[RandomArcheFibration[CycleGraph[5], "VerticalVertices" -> {1, 4}, RandomSeeding -> None ]]], Between[{1, 4}]],
  True,
  TestID -> "RandomInfraFibration-RandomFiberSizes"
]

VerificationTest[
  EdgeCount[ArcheTotalSpace[RandomArcheFibration[CycleGraph[5], "VerticalVertices" -> 3, "VerticalEdges" -> 2]]] > 15,
  True,
  TestID -> "RandomInfraFibration-VerticalEdges"
]

VerificationTest[
  SeedRandom[3];
  Equal @@ (VertexCount /@ Values[ArcheFibers[RandomArcheFibration[CycleGraph[5], "VerticalVertices" -> {1, 4}, "IsomorphicFibers" -> True, RandomSeeding -> None ]]]),
  True,
  TestID -> "RandomInfraFibration-IsomorphicFibers-SameSize"
]

VerificationTest[
  With[{fibers = Values[ArcheFibers[RandomArcheFibration[CycleGraph[5], "VerticalVertices" -> 3, "VerticalEdges" -> 2, "IsomorphicFibers" -> True]]]},
    AllTrue[Rest[fibers], IsomorphicGraphQ[First[fibers], #] &]],
  True,
  TestID -> "RandomInfraFibration-IsomorphicFibers-IsomorphicGraphs"
]

VerificationTest[
  Trace[ RandomArcheFibration[ GridGraph[ { 3, 3 } ], "VerticalVertices" -> 2 ],
    HoldPattern[ GraphEmbedding[ ___ ] ], TraceInternal -> True ],
  { },
  TestID -> "RandomInfraFibration-structural-generation-has-no-embedding"
]

(* ===== ArcheBaseSpace ===== *)

VerificationTest[
  IsomorphicGraphQ[ArcheBaseSpace[RandomArcheFibration[CycleGraph[5], "VerticalVertices" -> 3]], CycleGraph[5]],
  True,
  TestID -> "InfraBaseSpace-CycleGraph"
]

VerificationTest[
  IsomorphicGraphQ[ArcheBaseSpace[RandomArcheFibration[GridGraph[{3, 3}], "VerticalVertices" -> 2]], GridGraph[{3, 3}]],
  True,
  TestID -> "InfraBaseSpace-GridGraph"
]

VerificationTest[
  IsomorphicGraphQ[ArcheBaseSpace[RandomArcheFibration[CompleteGraph[4], "VerticalVertices" -> 2]], CompleteGraph[4]],
  True,
  TestID -> "InfraBaseSpace-CompleteGraph"
]

(* ===== isomorphic fibers ===== *)

VerificationTest[
  ArcheFiberBundleQ[RandomArcheFibration[CycleGraph[4], "VerticalVertices" -> 3, "VerticalEdges" -> 0]],
  True,
  TestID -> "InfraFiberBundleQ-UniformEmptyFibers"
]

VerificationTest[
  ArcheFiberBundleQ[ArcheFiberedGraph[Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 2], UndirectedEdge[3, 4]}], <|1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b"|>]],
  True,
  TestID -> "InfraFiberBundleQ-IsomorphicEdgeFibers"
]

VerificationTest[
  ArcheFiberBundleQ[ArcheFiberedGraph[Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 2]}], <|1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b"|>]],
  False,
  TestID -> "InfraFiberBundleQ-NonIsomorphicFibers"
]

VerificationTest[
  Equal @@ (VertexCount /@ Values[ArcheFibers[ArcheFiberedGraph[Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 2]}], <|1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b"|>]]]),
  True,
  TestID -> "InfraFibers-SameVertexCountOnly"
]

(* ===== ArcheFibrationQ: edge lifting ===== *)

VerificationTest[
  ArcheFibrationQ[ArcheFiberedGraph[
    Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 3], UndirectedEdge[1, 4], UndirectedEdge[2, 3], UndirectedEdge[2, 4]}],
    <|1 -> "u", 2 -> "u", 3 -> "v", 4 -> "v"|>]],
  True,
  TestID -> "InfraFibrationQ-CompleteBipartiteFibers"
]

VerificationTest[
  ArcheFibrationQ[ArcheFiberedGraph[Graph[{1, 2, 3}, {UndirectedEdge[1, 3]}], <|1 -> "u", 2 -> "u", 3 -> "v"|>]],
  False,
  TestID -> "InfraFibrationQ-MissingLift"
]

VerificationTest[
  ArcheFibrationQ[RandomArcheFibration[CycleGraph[4], "VerticalVertices" -> 2, "HorizontalEdgesDensity" -> 1]],
  True,
  TestID -> "InfraFibrationQ-DiagonalFibration"
]

(* two lifts of each base edge: a fibration, not a fiber bundle *)
VerificationTest[
  With[{fib = ArcheFiberedGraph[
      Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 3], UndirectedEdge[1, 4], UndirectedEdge[2, 3], UndirectedEdge[2, 4]}],
      <|1 -> "u", 2 -> "u", 3 -> "v", 4 -> "v"|>]},
    {ArcheFibrationQ[fib], ArcheFiberBundleQ[fib]}],
  {True, False},
  TestID -> "InfraFiberBundleQ-two-lifts"
]

(* ===== ArcheFiberBundleQ: edgewise fiber products ===== *)

VerificationTest[
  With[{total = GraphProduct[PathGraph[{1, 2}], CompleteGraph[3], "Cartesian"]},
    ArcheFiberBundleQ[ArcheFiberedGraph[total, Last]]],
  True,
  TestID -> "InfraFiberBundleQ-ProductBundle-over-triangle"
]

VerificationTest[
  With[{verts = Flatten[Table[{i, j}, {i, 3}, {j, 2}], 1]},
    {edges = {UndirectedEdge[{1, 1}, {2, 1}], UndirectedEdge[{1, 2}, {2, 2}],
      UndirectedEdge[{2, 1}, {3, 1}], UndirectedEdge[{2, 2}, {3, 2}],
      UndirectedEdge[{3, 1}, {1, 2}], UndirectedEdge[{3, 2}, {1, 1}]}},
    ArcheFiberBundleQ[ArcheFiberedGraph[Graph[verts, edges], First]]],
  True,
  TestID -> "InfraFiberBundleQ-TwistedTriangle"
]

VerificationTest[
  With[{total = GraphProduct[CompleteGraph[3], CycleGraph[5], "Cartesian"]},
    ArcheFiberBundleQ[ArcheFiberedGraph[total, Last]]],
  True,
  TestID -> "InfraFiberBundleQ-ProductBundle"
]

VerificationTest[
  With[{verts = Flatten[Table[{i, j}, {i, 5}, {j, 2}], 1]},
    {edges = Join[
      Flatten @ Table[UndirectedEdge[{i, j}, {Mod[i, 5] + 1, j}], {i, 4}, {j, 2}],
      {UndirectedEdge[{5, 1}, {1, 2}], UndirectedEdge[{5, 2}, {1, 1}]}]},
    ArcheFiberBundleQ[ArcheFiberedGraph[Graph[verts, edges], First]]],
  True,
  TestID -> "InfraFiberBundleQ-MobiusBundle"
]

(* Nontrivial monodromy is compatible with edgewise local products. *)
VerificationTest[
  {ArcheFiberBundleQ[ArcheFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]]],
   ArcheFiberBundleQ[ArcheFiberedGraph[CycleGraph[6], i |-> Mod[i, 3, 1]]]},
  {True, True},
  TestID -> "InfraFiberBundleQ-double-covers"
]

(* ===== ArcheBundleMorphismQ ===== *)

VerificationTest[
  SeedRandom[1];
  With[{fib = RandomArcheFibration[CycleGraph[4], RandomSeeding -> None ]},
    {ArcheBundleMorphismQ[fib, fib, Identity],
     With[{vertices = VertexList[ArcheTotalSpace[fib]]}, {map = AssociationThread[vertices, RandomChoice[vertices, Length[vertices]]]},
       {DuplicateFreeQ[Values[map]], ArcheBundleMorphismQ[fib, fib, map]}]}],
  {True, {False, False}},
  TestID -> "InfraBundleMorphismQ-identity-and-a-random-non-injective-map"
]

VerificationTest[
  ArcheBundleMorphismQ[ArcheFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]], ArcheFiberedGraph[CycleGraph[4], Identity], i |-> Mod[i, 4, 1]],
  True,
  TestID -> "InfraBundleMorphismQ-covering-onto-the-trivial-bundle"
]

VerificationTest[
  With[{fib = ArcheFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]]},
    {ArcheBundleMorphismQ[fib, fib, i |-> Mod[i + 2, 8, 1], p |-> Mod[p + 2, 4, 1]],
     ArcheBundleMorphismQ[fib, fib, i |-> Mod[i + 2, 8, 1]]}],
  {True, False},
  TestID -> "InfraBundleMorphismQ-over-a-base-rotation"
]

VerificationTest[
  ArcheBundleMorphismQ[ArcheFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]], ArcheFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]], i |-> Mod[i + 1, 8, 1], p |-> Mod[p + 1, 4, 1]],
  True,
  TestID -> "InfraBundleMorphismQ-deck-shift"
]

VerificationTest[
  With[ { total = Graph[ Range[ 6 ], { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ], UndirectedEdge[ 4, 5 ], UndirectedEdge[ 5, 6 ],
        UndirectedEdge[ 1, 5 ], UndirectedEdge[ 2, 4 ], UndirectedEdge[ 3, 6 ] } ] },
    ArcheFiberBundleQ[ ArcheFiberedGraph[ total, AssociationThread[ Range[ 6 ], { "p", "p", "p", "q", "q", "q" } ] ] ] ],
  False,
  TestID -> "InfraFiberBundleQ-matching-must-preserve-fiber-adjacency"
]

VerificationTest[
  With[ { vertices = { { 1, "a" }, { 2, "b" }, { 3, "c" }, { 4, "d" } } },
    { projection = AssociationThread[ vertices, { { "p", 1 }, { "p", 1 }, { "q", 2 }, { "q", 2 } } ],
      total = Graph[ vertices, UndirectedEdge @@@ Partition[ vertices, 2, 1 ] ] },
    { fib = ArcheFiberedGraph[ total, projection ] },
    { ArcheProjection[ fib ] === projection,
      VertexList[ ArcheFiber[ fib, { "p", 1 } ] ] === Take[ vertices, 2 ],
      VertexList[ ArcheBaseSpace[ fib ] ] === { { "p", 1 }, { "q", 2 } },
      EdgeList[ ArcheBaseSpace[ fib ] ] === { UndirectedEdge[ { "p", 1 }, { "q", 2 } ] } } ],
  { True, True, True, True },
  TestID -> "InfraFiberedGraph-literal-list-total-and-base-vertices"
]

VerificationTest[
  With[ { vertices = { Blank[ Integer ], Alternatives[ "left", "right" ], "end" } },
    { total = Graph[ vertices, UndirectedEdge @@@ Partition[ vertices, 2, 1 ] ],
      projection = AssociationThread[ vertices, { "p", "q", "q" } ] },
    { fib = ArcheFiberedGraph[ total, projection ] },
    { ArcheProjection[ fib ] === projection,
      VertexList[ ArcheFiber[ fib, "p" ] ] === Take[ vertices, 1 ],
      ArcheBundleMorphismQ[ fib, fib, AssociationThread[ vertices, vertices ] ] } ],
  { True, True, True },
  TestID -> "InfraFiberedGraph-patternlike-vertices-are-literal"
]

VerificationTest[
  With[ { total = PathGraph[ Range[ 3 ] ] },
    { missing = ArcheFiberedGraph[ total, <| 1 -> "p", 2 -> "q" |> ],
      extra = ArcheFiberedGraph[ total, <| 1 -> "p", 2 -> "q", 3 -> "r", 4 -> "s" |> ] },
    { Head @ ArcheProjection[ missing ], Head @ ArcheProjection[ extra ],
      Head @ ArcheBaseSpace[ missing ], Head @ ArcheFibrationQ[ missing ], Head @ ArcheFiberBundleQ[ extra ] } ],
  { ArcheProjection, ArcheProjection, ArcheBaseSpace, ArcheFibrationQ, ArcheFiberBundleQ },
  TestID -> "InfraFiberedGraph-malformed-projections-leave-predicates-unevaluated"
]

VerificationTest[
  With[ { directed = Graph[ { 1 -> 2 } ], weighted = Graph[ CycleGraph[ 3 ], EdgeWeight -> { 1, 2, 3 } ] },
    Map[ total |-> With[ { fib = ArcheFiberedGraph[ total, Identity ] },
      { Head @ ArcheTotalSpace[ fib ], Head @ ArcheBaseSpace[ fib ], Head @ RandomArcheFibration[ total ] } ],
      { directed, weighted } ] ],
  { { ArcheTotalSpace, ArcheBaseSpace, RandomArcheFibration }, { ArcheTotalSpace, ArcheBaseSpace, RandomArcheFibration } },
  TestID -> "InfraFiberedGraph-directed-and-weighted-domain-is-unsupported"
]

VerificationTest[
  With[ { base = PathGraph[ Range[ 3 ] ] },
    { fib = RandomArcheFibration[ base, "VerticalVertices" -> 3, "VerticalEdges" -> 0,
        "HorizontalEdgesDensity" -> All ] },
    { EdgeCount @ ArcheTotalSpace[ fib ], EdgeList @ ArcheBaseSpace[ fib ] === EdgeList @ base,
      ArcheFibrationQ[ fib ], ArcheFiberBundleQ[ fib ] } ],
  { 18, True, True, False },
  TestID -> "RandomInfraFibration-complete-joins-preserve-requested-base"
]

VerificationTest[
  With[ { base = CycleGraph[ 4 ] },
    Head /@ { RandomArcheFibration[ base, "HorizontalEdgesRadius" -> 2 ],
      RandomArcheFibration[ base, "HorizontalEdgesDensity" -> 0 ],
      RandomArcheFibration[ base, "UnknownOption" -> True ],
      RandomArcheFibration[ base, "VerticalVertices" -> { 0, 2 } ],
      RandomArcheFibration[ base, "IsomorphicFibers" -> "Unknown" ] } ],
  ConstantArray[ RandomArcheFibration, 5 ],
  TestID -> "RandomInfraFibration-unsupported-options-remain-unevaluated"
]

VerificationTest[
  With[ { base = Graph[ { { "p", 1 }, { "q", 2 }, { "isolated", 3 } },
        { UndirectedEdge[ { "p", 1 }, { "q", 2 } ] } ] },
    { fib = RandomArcheFibration[ base, "VerticalVertices" -> 2, "HorizontalEdgesDensity" -> All ] },
    { VertexList @ ArcheBaseSpace[ fib ] === VertexList @ base,
      EdgeList @ ArcheBaseSpace[ fib ] === EdgeList @ base,
      VertexCount @ ArcheFiber[ fib, { "isolated", 3 } ], ArcheFibrationQ[ fib ] } ],
  { True, True, 2, True },
  TestID -> "RandomInfraFibration-preserves-isolated-and-list-base-vertices"
]

VerificationTest[
  With[ { fib = RandomArcheFibration[ Graph[ { }, { } ] ] },
    { VertexCount @ ArcheTotalSpace[ fib ], ArcheProjection[ fib ], VertexCount @ ArcheBaseSpace[ fib ],
      ArcheFibrationQ[ fib ], ArcheFiberBundleQ[ fib ] } ],
  { 0, <| |>, 0, True, True },
  TestID -> "RandomInfraFibration-empty-base"
]

VerificationTest[
  SeedRandom[ 17 ];
  With[ { expected = Table[ RandomInteger[ { 3, 5 } ], { 12 } ] },
    SeedRandom[ 17 ];
    With[ { fib = RandomArcheFibration[ Graph[ Range[ 12 ], { } ], "VerticalVertices" -> { 3, 5 }, RandomSeeding -> None ] },
      VertexCount /@ Values @ ArcheFibers[ fib ] === expected ] ],
  True,
  TestID -> "RandomInfraFibration-integer-range-is-discrete-uniform"
]

VerificationTest[
  With[ { fib = RandomArcheFibration[ CycleGraph[ 4 ], "VerticalVertices" -> 2, "VerticalVertices" -> 3 ] },
    VertexCount @ ArcheTotalSpace[ fib ] ],
  8,
  TestID -> "RandomInfraFibration-first-duplicate-option"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 6 ], point |-> Mod[ point, 3, 1 ] ] },
    { ArcheFibrationQ[ { } ], ArcheFiberBundleQ[ { } ], ArcheFibrationQ[ { fib } ], ArcheFiberBundleQ[ { fib } ] } ],
  { False, False, True, True },
  TestID -> "InfraFiberedGraph-counted-predicate-shapes"
]

VerificationTest[
  With[ { base = CycleGraph[ 3 ] },
    { fib = RandomArcheFibration[ base, { "VerticalVertices" -> 2, "VerticalVertices" -> 3 } ] },
    { VertexCount @ ArcheTotalSpace[ fib ], IsomorphicGraphQ[ ArcheBaseSpace[ fib ], base ] } ],
  { 6, True },
  TestID -> "RandomInfraFibration-standard-option-list-and-first-duplicate"
]

EndTestSection[ ]
