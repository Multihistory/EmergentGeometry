BeginTestSection[ "ProtoFiberedGraph" ]

VerificationTest[
  { ProtoFiberedGraph[ total, projection ], ProtoFiberedGraph[ total, projection ] },
  { ProtoFiberedGraph[ total, projection ], ProtoFiberedGraph[ total, projection ] },
  TestID -> "ProtoFiberedGraph-both-description-heads-are-inert"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[
      Graph[ { { "a", 1 }, { "a", 2 }, { "b", 1 }, { "isolated", 1 } },
        { UndirectedEdge[ { "a", 1 }, { "b", 1 } ] } ],
      AssociationThread[ { { "a", 1 }, { "a", 2 }, { "b", 1 }, { "isolated", 1 } },
        { { "base", 1 }, { "base", 1 }, { "base", 2 }, { "base", 3 } } ] ] },
    ProtoEdgeLiftMultiplicity[ fib ] ],
  AssociationThread[ { { "a", 1 }, { "a", 2 }, { "b", 1 }, { "isolated", 1 } },
    { Association[ { "base", 2 } -> 1 ], Association[ { "base", 2 } -> 0 ],
      Association[ { "base", 1 } -> 1 ], <| |> } ],
  TestID -> "ProtoEdgeLiftMultiplicity-literal-list-keys-zeros-and-isolated-base-point"
]

VerificationTest[
  With[ { vertices = { Blank[ Integer ], Alternatives[ "left", "right" ], f[ "end" ] } },
    { fib = ProtoFiberedGraph[ Graph[ vertices, { UndirectedEdge @@ Take[ vertices, 2 ] } ],
        AssociationThread[ vertices, { "p", "q", "q" } ] ] },
    { ProtoEdgeLiftMultiplicity[ fib ] === AssociationThread[ vertices, { <| "q" -> 1 |>, <| "p" -> 1 |>, <| "p" -> 0 |> } ],
      ProtoAtMostOneEdgeLiftQ[ fib ], ProtoFibrationQ[ fib ],
      ProtoBundleMorphismQ[ fib, fib, AssociationThread[ vertices, vertices ] ] } ],
  { True, True, False, True },
  TestID -> "ProtoFiberedGraph-patternlike-labels-are-literal"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ],
        { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 1, 3 ], UndirectedEdge[ 1, 4 ], UndirectedEdge[ 2, 3 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    ProtoEdgeLiftMultiplicity[ fib ] ],
  <| 1 -> <| "q" -> 2 |>, 2 -> <| "q" -> 1 |>, 3 -> <| "p" -> 2 |>, 4 -> <| "p" -> 1 |> |>,
  TestID -> "ProtoEdgeLiftMultiplicity-counts-transverse-neighbors-only"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 3 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { ProtoFiberedGraphQ[ fib ], ProtoEqualFiberSizesQ[ fib ], ProtoIsomorphicFibersQ[ fib ],
      ProtoAtMostOneEdgeLiftQ[ fib ], ProtoFibrationQ[ fib ], ProtoUniqueEdgeLiftingQ[ fib ], ProtoCoveringQ[ fib ] } ],
  { True, True, True, True, False, False, False },
  TestID -> "ProtoAtMostOneEdgeLiftQ-partial-matching-does-not-assert-existence"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ],
        { UndirectedEdge[ 1, 4 ], UndirectedEdge[ 2, 4 ], UndirectedEdge[ 3, 5 ], UndirectedEdge[ 3, 6 ] } ],
      AssociationThread[ Range[ 6 ], { "p", "p", "p", "q", "q", "q" } ] ] },
    { ProtoFibrationQ[ fib ], ProtoEqualFiberSizesQ[ fib ], ProtoIsomorphicFibersQ[ fib ],
      ProtoUniqueEdgeLiftingQ[ fib ], RandomProtoConnection[ fib ] } ],
  { True, True, True, False, { } },
  TestID -> "ProtoFibrationQ-Hall-obstruction-to-a-complete-connection"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ],
        { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 3, 5 ], UndirectedEdge[ 4, 6 ] } ],
      AssociationThread[ Range[ 6 ], { "a", "b", "c", "c", "d", "d" } ] ] },
    { ProtoUniqueEdgeLiftingQ[ fib ], ProtoCoveringQ[ fib ],
      ProtoEqualFiberSizesQ[ fib ], ProtoIsomorphicFibersQ[ fib ], ProtoFiberBundleQ[ fib ] } ],
  { True, True, False, False, False },
  TestID -> "ProtoUniqueEdgeLiftingQ-size-equality-is-componentwise"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 2 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { ProtoEqualFiberSizesQ[ fib ], ProtoIsomorphicFibersQ[ fib ], ProtoUniqueEdgeLiftingQ[ fib ] } ],
  { True, False, True },
  TestID -> "ProtoEqualFiberSizesQ-does-not-imply-isomorphic-fibers"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ],
        { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ], UndirectedEdge[ 4, 5 ], UndirectedEdge[ 5, 6 ],
          UndirectedEdge[ 1, 5 ], UndirectedEdge[ 2, 4 ], UndirectedEdge[ 3, 6 ] } ],
      AssociationThread[ Range[ 6 ], { "p", "p", "p", "q", "q", "q" } ] ] },
    { ProtoUniqueEdgeLiftingQ[ fib ], ProtoIsomorphicFibersQ[ fib ], ProtoFiberBundleQ[ fib ] } ],
  { True, True, False },
  TestID -> "ProtoFiberBundleQ-requires-the-actual-transport-to-preserve-adjacency"
]

VerificationTest[
  With[ { total = GraphProduct[ CompleteGraph[ 2 ], CycleGraph[ 3 ], "Cartesian" ] },
    { fib = ProtoFiberedGraph[ total, Last ] },
    { ProtoFiberBundleQ[ fib ], ProtoUniqueEdgeLiftingQ[ fib ], ProtoCoveringQ[ fib ] } ],
  { True, True, False },
  TestID -> "ProtoCoveringQ-excludes-vertical-edges"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 6 ], point |-> Mod[ point, 3, 1 ] ] },
    { ProtoFiberBundleQ[ fib ], ProtoCoveringQ[ fib ],
      ProtoTrivialMonodromyQ[ fib, ProtoConnection[ EdgeList @ ProtoTotalSpace[ fib ] ] ] } ],
  { True, True, False },
  TestID -> "ProtoFiberBundleQ-allows-twisted-coverings"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ { }, { } ], <| |> ],
      predicates = { ProtoFiberedGraphQ, ProtoEqualFiberSizesQ, ProtoIsomorphicFibersQ,
        ProtoFibrationQ, ProtoAtMostOneEdgeLiftQ, ProtoUniqueEdgeLiftingQ, ProtoCoveringQ, ProtoFiberBundleQ } },
    { ( #[ fib ] & /@ predicates ), ( #[ { fib } ] & /@ predicates ), ( #[ { } ] & /@ predicates ),
      ProtoEdgeLiftMultiplicity[ fib ] } ],
  { ConstantArray[ True, 8 ], ConstantArray[ True, 8 ], ConstantArray[ False, 8 ], <| |> },
  TestID -> "ProtoFiberedGraph-predicates-empty-object-and-counted-families"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 3 ], Identity ],
      predicates = { ProtoFiberedGraphQ, ProtoEqualFiberSizesQ, ProtoIsomorphicFibersQ,
        ProtoFibrationQ, ProtoAtMostOneEdgeLiftQ, ProtoUniqueEdgeLiftingQ, ProtoCoveringQ, ProtoFiberBundleQ } },
    And @@ ( #[ { fib, symbolic } ] === #[ symbolic ] & /@ predicates ) ],
  True,
  TestID -> "ProtoFiberedGraph-predicate-families-preserve-undecided-members"
]

VerificationTest[
  With[ { missing = ProtoFiberedGraph[ PathGraph[ Range[ 3 ] ], <| 1 -> "p", 2 -> "q" |> ],
      extra = ProtoFiberedGraph[ PathGraph[ Range[ 3 ] ], <| 1 -> "p", 2 -> "q", 3 -> "r", 4 -> "s" |> ] },
    { Head @ ProtoProjection[ missing ], Head @ ProtoBaseSpace[ missing ],
      Head @ ProtoFiberedGraphQ[ missing ], Head @ ProtoEqualFiberSizesQ[ extra ],
      Head @ ProtoEdgeLiftMultiplicity[ extra ] } ],
  { ProtoProjection, ProtoBaseSpace, ProtoFiberedGraphQ, ProtoEqualFiberSizesQ,
    ProtoEdgeLiftMultiplicity },
  TestID -> "ProtoFiberedGraph-malformed-projections-remain-unevaluated"
]

VerificationTest[
  With[ { directed = Graph[ { 1 -> 2 } ], weighted = Graph[ CycleGraph[ 3 ], EdgeWeight -> { 1, 2, 3 } ] },
    Map[ graph |-> With[ { fib = ProtoFiberedGraph[ graph, Identity ] },
      { Head @ ProtoTotalSpace[ fib ], Head @ ProtoFiberedGraphQ[ fib ], Head @ RandomProtoFiberedGraph[ graph ] } ],
      { directed, weighted } ] ],
  ConstantArray[ { ProtoTotalSpace, ProtoFiberedGraphQ, RandomProtoFiberedGraph }, 2 ],
  TestID -> "ProtoFiberedGraph-unsupported-graph-domains-remain-unevaluated"
]

VerificationTest[
  With[ { base = CycleGraph[ 4 ] },
    { fib = RandomProtoFiberedGraph[ base ] },
    { Head[ fib ], ProtoFiberedGraphQ[ fib ], VertexCount @ ProtoTotalSpace[ fib ],
      VertexList[ ProtoBaseSpace[ fib ] ] === VertexList[ base ] &&
        Sort[ Sort /@ ( List @@@ EdgeList @ ProtoBaseSpace[ fib ] ) ] === Sort[ Sort /@ ( List @@@ EdgeList[ base ] ) ],
      ProtoCoveringQ[ fib ] } ],
  { ProtoFiberedGraph, True, 4, True, True },
  TestID -> "RandomProtoFiberedGraph-default"
]

VerificationTest[
  With[ { fib = RandomProtoFiberedGraph[ PathGraph[ { "p", "q" } ],
      "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 1 } ] },
    { ProtoFiberedGraphQ[ fib ], ProtoFibrationQ[ fib ], ProtoAtMostOneEdgeLiftQ[ fib ],
      EdgeCount @ ProtoTotalSpace[ fib ] } ],
  { True, False, True, 1 },
  TestID -> "RandomProtoFiberedGraph-general-class-does-not-force-lifting"
]

VerificationTest[
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 4 ],
      "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> { 2 }, "HorizontalEdgeCount" -> { 1 } ] },
    { VertexCount /@ Values @ ProtoFibers[ fib ], EdgeCount /@ Values @ ProtoFibers[ fib ],
      EdgeCount @ ProtoTotalSpace[ fib ] } ],
  { ConstantArray[ 3, 4 ], ConstantArray[ 2, 4 ], 12 },
  TestID -> "RandomProtoFiberedGraph-singleton-counts-are-exact"
]

VerificationTest[
  SeedRandom[ 31 ];
  With[ { expected = Table[ RandomInteger[ { 1, 7 } ], { 15 } ] },
    SeedRandom[ 31 ];
    With[ { fib = RandomProtoFiberedGraph[ Graph[ Range[ 15 ], { } ], "VerticalVertexCount" -> 7, RandomSeeding -> None ] },
      VertexCount /@ Values @ ProtoFibers[ fib ] === expected ] ],
  True,
  TestID -> "RandomProtoFiberedGraph-scalar-vertex-count-is-uniform-positive-upper-bound"
]

VerificationTest[
  SeedRandom[ 42 ];
  With[ { expected = Table[ RandomInteger[ { 5, 7 } ], { 15 } ] },
    SeedRandom[ 42 ];
    With[ { fib = RandomProtoFiberedGraph[ Graph[ Range[ 15 ], { } ], "VerticalVertexCount" -> { 5, 7 }, RandomSeeding -> None ] },
      VertexCount /@ Values @ ProtoFibers[ fib ] === expected ] ],
  True,
  TestID -> "RandomProtoFiberedGraph-range-vertex-count-is-inclusive-discrete-uniform"
]

VerificationTest[
  SeedRandom[ 2 ];
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 5 ], "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> 99, RandomSeeding -> None ] },
    AllTrue[ EdgeCount /@ Values @ ProtoFibers[ fib ], Between[ { 0, 3 } ] ] ],
  True,
  TestID -> "RandomProtoFiberedGraph-scalar-edge-cap-respects-capacity"
]

VerificationTest[
  With[ { base = CycleGraph[ 3 ] },
    Head /@ {
      RandomProtoFiberedGraph[ base, "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> { 4 } ],
      RandomProtoFiberedGraph[ base, "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> { 0, 4 } ],
      RandomProtoFiberedGraph[ base, "VerticalVertexCount" -> { 2, 4 }, "VerticalEdgeCount" -> { 2 } ] } ],
  ConstantArray[ RandomProtoFiberedGraph, 3 ],
  TestID -> "RandomProtoFiberedGraph-infeasible-exact-and-range-counts-are-not-clipped"
]

VerificationTest[
  SeedRandom[ 9 ];
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 6 ], Properties -> { "EqualFiberSizes" },
      "VerticalVertexCount" -> { 2, 5 }, "VerticalEdgeCount" -> 4, RandomSeeding -> None ] },
    { ProtoEqualFiberSizesQ[ fib ], AllTrue[ VertexCount /@ Values @ ProtoFibers[ fib ], Between[ { 2, 5 } ] ] } ],
  { True, True },
  TestID -> "RandomProtoFiberedGraph-equal-fiber-sizes-share-one-draw"
]

VerificationTest[
  SeedRandom[ 4 ];
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 5 ], Properties -> { "IsomorphicFibers" },
      "VerticalVertexCount" -> { 3, 5 }, "VerticalEdgeCount" -> { 1, 3 }, RandomSeeding -> None ] },
    { ProtoEqualFiberSizesQ[ fib ], ProtoIsomorphicFibersQ[ fib ] } ],
  { True, True },
  TestID -> "RandomProtoFiberedGraph-isomorphic-fibers-share-a-template"
]

VerificationTest[
  SeedRandom[ 13 ];
  With[ { first = RandomProtoFiberedGraph[ CycleGraph[ 4 ],
      Properties -> { "IsomorphicFibers", "Fibration" }, "VerticalVertexCount" -> { 3, 4 }, RandomSeeding -> None ] },
    SeedRandom[ 13 ];
    first === RandomProtoFiberedGraph[ CycleGraph[ 4 ],
      Properties -> { "Fibration", "IsomorphicFibers", "Fibration" }, "VerticalVertexCount" -> { 3, 4 }, RandomSeeding -> None ] ],
  True,
  TestID -> "RandomProtoFiberedGraph-properties-are-an-order-independent-conjunction"
]

VerificationTest[
  SeedRandom[ 6 ];
  With[ { fib = RandomProtoFiberedGraph[ PathGraph[ { "p", "q" } ], Properties -> { "Fibration" },
      "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 4 }, RandomSeeding -> None ] },
    { ProtoFibrationQ[ fib ], EdgeCount @ ProtoTotalSpace[ fib ], VertexCount @ ProtoBaseSpace[ fib ] } ],
  { True, 4, 2 },
  TestID -> "RandomProtoFiberedGraph-fibration-construction-covers-every-endpoint"
]

VerificationTest[
  SeedRandom[ 27 ];
  With[ { samples = Table[
      RandomProtoFiberedGraph[ PathGraph[ { 1, 2 } ], Properties -> { "Fibration" },
        "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 4 }, RandomSeeding -> None ], { 60 } ] },
    { And @@ ( ProtoFibrationQ /@ samples ), AnyTrue[ samples, RandomProtoConnection[ #, RandomSeeding -> None ] === { } & ] } ],
  { True, True },
  TestID -> "RandomProtoFiberedGraph-weak-fibrations-include-Hall-obstructions"
]

VerificationTest[
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 4 ], Properties -> { "AtMostOneEdgeLift" },
      "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 2 } ] },
    { ProtoAtMostOneEdgeLiftQ[ fib ], ProtoFibrationQ[ fib ], EdgeCount @ ProtoTotalSpace[ fib ] } ],
  { True, False, 8 },
  TestID -> "RandomProtoFiberedGraph-partial-matchings"
]

VerificationTest[
  SeedRandom[ 21 ];
  With[ { base = Graph[ Range[ 4 ], { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 3, 4 ] } ] },
    { fib = RandomProtoFiberedGraph[ base, Properties -> { "UniqueEdgeLifting" }, "VerticalVertexCount" -> { 2, 5 }, RandomSeeding -> None ] },
    { counts = VertexCount /@ Values @ ProtoFibers[ fib ] },
    { ProtoUniqueEdgeLiftingQ[ fib ], counts[[ 1 ]] == counts[[ 2 ]], counts[[ 3 ]] == counts[[ 4 ]],
      AllTrue[ counts, Between[ { 2, 5 } ] ] } ],
  { True, True, True, True },
  TestID -> "RandomProtoFiberedGraph-unique-lifting-couples-sizes-by-base-component"
]

VerificationTest[
  SeedRandom[ 18 ];
  With[ { first = RandomProtoFiberedGraph[ CycleGraph[ 3 ], Properties -> { "UniqueEdgeLifting" },
      "VerticalVertexCount" -> { 2, 4 }, RandomSeeding -> None ] },
    SeedRandom[ 18 ];
    first === RandomProtoFiberedGraph[ CycleGraph[ 3 ], Properties -> { "AtMostOneEdgeLift", "Fibration" },
      "VerticalVertexCount" -> { 2, 4 }, RandomSeeding -> None ] ],
  True,
  TestID -> "RandomProtoFiberedGraph-unique-lifting-is-existence-and-at-most-one"
]

VerificationTest[
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 4 ], Properties -> { "Covering" },
      "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> 9 ] },
    { ProtoCoveringQ[ fib ], EdgeCount /@ Values @ ProtoFibers[ fib ] } ],
  { True, { 0, 0, 0, 0 } },
  TestID -> "RandomProtoFiberedGraph-covering-restricts-scalar-vertical-cap-to-zero"
]

VerificationTest[
  Head @ RandomProtoFiberedGraph[ CycleGraph[ 4 ], Properties -> { "Covering" },
    "VerticalVertexCount" -> { 3 }, "VerticalEdgeCount" -> { 1 } ],
  RandomProtoFiberedGraph,
  TestID -> "RandomProtoFiberedGraph-covering-cannot-override-an-exact-positive-vertical-count"
]

VerificationTest[
  SeedRandom[ 19 ];
  And @@ Table[
    ProtoFiberBundleQ @ RandomProtoFiberedGraph[ CycleGraph[ 3 ], Properties -> { "FiberBundle" },
      "VerticalVertexCount" -> { 4 }, "VerticalEdgeCount" -> { 3 }, RandomSeeding -> None ], { 12 } ],
  True,
  TestID -> "RandomProtoFiberedGraph-bundle-transports-are-fiber-automorphisms"
]

VerificationTest[
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 4 ], "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> All ] },
    { ProtoFibrationQ[ fib ], ProtoUniqueEdgeLiftingQ[ fib ], EdgeCount @ ProtoTotalSpace[ fib ] } ],
  { True, False, 36 },
  TestID -> "RandomProtoFiberedGraph-All-means-complete-transverse-joins"
]

VerificationTest[
  { Head @ RandomProtoFiberedGraph[ CycleGraph[ 3 ], Properties -> { "UniqueEdgeLifting" },
      "VerticalVertexCount" -> { 2 }, "HorizontalEdgeCount" -> All ],
    ProtoUniqueEdgeLiftingQ @ RandomProtoFiberedGraph[ CycleGraph[ 3 ],
      Properties -> { "UniqueEdgeLifting" }, "HorizontalEdgeCount" -> All ] },
  { RandomProtoFiberedGraph, True },
  TestID -> "RandomProtoFiberedGraph-complete-joins-must-be-compatible-with-properties"
]

VerificationTest[
  SeedRandom[ 8 ];
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 6 ], Properties -> { "Fibration" },
      "VerticalVertexCount" -> { 3, 4 }, "HorizontalEdgeCount" -> { 4, 6 }, RandomSeeding -> None ] },
    { projection = ProtoProjection[ fib ], total = ProtoTotalSpace[ fib ] },
    { ProtoFibrationQ[ fib ],
      AllTrue[ EdgeList @ ProtoBaseSpace[ fib ], edge |->
        Count[ EdgeList[ total ], candidate_ /;
          Sort[ Lookup[ projection, Key /@ List @@ candidate ] ] === Sort[ List @@ edge ] ] >= 4 &&
        Count[ EdgeList[ total ], candidate_ /;
          Sort[ Lookup[ projection, Key /@ List @@ candidate ] ] === Sort[ List @@ edge ] ] <= 6 ] } ],
  { True, True },
  TestID -> "RandomProtoFiberedGraph-explicit-horizontal-range-is-realized-without-clipping"
]

VerificationTest[
  With[ { base = CycleGraph[ 3 ] },
    Head /@ {
      RandomProtoFiberedGraph[ base, Properties -> { "Fibration" },
        "VerticalVertexCount" -> { 3, 4 }, "HorizontalEdgeCount" -> { 2, 4 } ],
      RandomProtoFiberedGraph[ base, "VerticalVertexCount" -> { 2, 3 }, "HorizontalEdgeCount" -> { 1, 5 } ],
      RandomProtoFiberedGraph[ base, Properties -> { "UniqueEdgeLifting" },
        "VerticalVertexCount" -> { 3, 5 }, "HorizontalEdgeCount" -> { 4 } ],
      RandomProtoFiberedGraph[ base, Properties -> { "Fibration" },
        "VerticalVertexCount" -> { 2, 4 }, "HorizontalEdgeCount" -> 3 ] } ],
  ConstantArray[ RandomProtoFiberedGraph, 4 ],
  TestID -> "RandomProtoFiberedGraph-horizontal-specifications-must-fit-every-permitted-size"
]

VerificationTest[
  SeedRandom[ 5 ];
  ProtoFibrationQ @ RandomProtoFiberedGraph[ CycleGraph[ 8 ], Properties -> { "Fibration" },
    "VerticalVertexCount" -> { 2, 4 }, "HorizontalEdgeCount" -> 4, RandomSeeding -> None ],
  True,
  TestID -> "RandomProtoFiberedGraph-horizontal-scalar-cap-adapts-to-actual-sizes"
]

VerificationTest[
  With[ { base = Graph[ { { "p", 1 }, { "q", 2 }, { "isolated", 3 } },
        { UndirectedEdge[ { "p", 1 }, { "q", 2 } ] } ] },
    { fib = RandomProtoFiberedGraph[ base, "VerticalVertexCount" -> { 2 }, "HorizontalEdgeCount" -> { 1 } ] },
    { VertexList @ ProtoBaseSpace[ fib ] === VertexList[ base ],
      EdgeList @ ProtoBaseSpace[ fib ] === EdgeList[ base ],
      VertexCount @ ProtoFiber[ fib, { "isolated", 3 } ] } ],
  { True, True, 2 },
  TestID -> "RandomProtoFiberedGraph-preserves-literal-base-labels-and-isolated-points"
]

VerificationTest[
  With[ { fib = RandomProtoFiberedGraph[ Graph[ { }, { } ], Properties -> { "FiberBundle" },
      "VerticalVertexCount" -> { 3, 5 }, "VerticalEdgeCount" -> { 99 }, "HorizontalEdgeCount" -> { 999 } ] },
    { ProtoFiberedGraphQ[ fib ], ProtoFiberBundleQ[ fib ], VertexCount @ ProtoTotalSpace[ fib ], ProtoProjection[ fib ] } ],
  { True, True, 0, <| |> },
  TestID -> "RandomProtoFiberedGraph-empty-base-has-no-count-constraints-to-realize"
]

VerificationTest[
  With[ { fib = RandomProtoFiberedGraph[ Graph[ { "p", "q" }, { } ],
      Properties -> { "UniqueEdgeLifting" }, "VerticalVertexCount" -> { 3 }, "HorizontalEdgeCount" -> { 0 } ] },
    { VertexCount @ ProtoTotalSpace[ fib ], EdgeCount @ ProtoTotalSpace[ fib ], ProtoUniqueEdgeLiftingQ[ fib ] } ],
  { 6, 0, True },
  TestID -> "RandomProtoFiberedGraph-edgeless-base-has-no-horizontal-count-constraint"
]

VerificationTest[
  With[ { base = CycleGraph[ 3 ] },
    Head /@ {
      RandomProtoFiberedGraph[ base, Properties -> { "UnknownProperty" } ],
      RandomProtoFiberedGraph[ base, Properties -> "Fibration" ],
      RandomProtoFiberedGraph[ base, "UnknownOption" -> 1 ],
      RandomProtoFiberedGraph[ base, "VerticalVertexCount" -> 3. ],
      RandomProtoFiberedGraph[ base, "VerticalVertexCount" -> { 0 } ],
      RandomProtoFiberedGraph[ base, "VerticalVertexCount" -> { 3, 2 } ],
      RandomProtoFiberedGraph[ base, "HorizontalEdgeCount" -> { 0 } ],
      RandomProtoFiberedGraph[ base, "VerticalEdgeCount" -> -1 ] } ],
  ConstantArray[ RandomProtoFiberedGraph, 8 ],
  TestID -> "RandomProtoFiberedGraph-unsupported-options-remain-unevaluated"
]

VerificationTest[
  With[ { fib = RandomProtoFiberedGraph[ CycleGraph[ 3 ],
      { "VerticalVertexCount" -> { 2 }, "VerticalVertexCount" -> { 3 } } ] },
    VertexCount @ ProtoTotalSpace[ fib ] ],
  6,
  TestID -> "RandomProtoFiberedGraph-standard-option-lists-and-first-duplicate"
]

VerificationTest[
  SeedRandom[ 77 ];
  With[ { first = RandomProtoFiberedGraph[ CycleGraph[ 4 ], "VerticalVertexCount" -> { 2, 4 }, "VerticalEdgeCount" -> 3, RandomSeeding -> None ] },
    SeedRandom[ 77 ];
    first === RandomProtoFiberedGraph[ CycleGraph[ 4 ], "VerticalVertexCount" -> { 2, 4 }, "VerticalEdgeCount" -> 3, RandomSeeding -> None ] ],
  True,
  TestID -> "RandomProtoFiberedGraph-uses-the-ambient-random-stream"
]

VerificationTest[
  Trace[ RandomProtoFiberedGraph[ CycleGraph[ 3 ], "VerticalVertexCount" -> { 2 } ],
    HoldPattern[ GraphEmbedding[ ___ ] ], TraceInternal -> True ],
  { },
  TestID -> "RandomProtoFiberedGraph-generation-does-not-compute-a-layout"
]

VerificationTest[
  With[ { tagged = Graph[ { 1, 2 }, { UndirectedEdge[ 1, 2, "tag" ] } ] },
    { fib = ProtoFiberedGraph[ tagged, Identity ] },
    { Head @ ProtoTotalSpace[ fib ], Head @ ProtoFiberedGraphQ[ fib ], Head @ ProtoEdgeLiftMultiplicity[ fib ],
      Head @ RandomProtoFiberedGraph[ tagged ] } ],
  { ProtoTotalSpace, ProtoFiberedGraphQ, ProtoEdgeLiftMultiplicity, RandomProtoFiberedGraph },
  TestID -> "ProtoFiberedGraph-tagged-edges-remain-unevaluated"
]

(* Translated from ProtoGaugeTheory Tests/FiberedGraph.wlt at e5dc83b *)

(* ===== the head and the primitives ===== *)

VerificationTest[
  ProtoFiberedGraph[x, y],
  ProtoFiberedGraph[x, y],
  TestID -> "ProtoFiberedGraph-head-is-inert"
]

VerificationTest[
  With[{fib = ProtoFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]]},
    {VertexCount[ProtoTotalSpace[fib]], ProtoProjection[fib] === AssociationMap[Mod[#, 4, 1] &, Range[8]]}],
  {8, True},
  TestID -> "ProtoFiberedGraph-projection-as-function"
]

VerificationTest[
  With[{fib = ProtoFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]]},
    {EdgeList[ProtoFiber[fib, 1]], Sort[VertexList[ProtoFiber[fib, 1]]], Keys[ProtoFibers[fib]], VertexCount /@ Values[ProtoFibers[fib]]}],
  {{}, {1, 5}, {1, 2, 3, 4}, {2, 2, 2, 2}},
  TestID -> "ProtoFiber-preimage-of-a-base-vertex"
]

VerificationTest[
  {ProtoFibrationQ[foo], ProtoFiberBundleQ[foo], ProtoBaseSpace[foo]},
  {ProtoFibrationQ[foo], ProtoFiberBundleQ[foo], ProtoBaseSpace[foo]},
  TestID -> "ProtoFibrationQ-not-a-fibration-stays-unevaluated"
]

(* ===== RandomProtoFibration ===== *)

VerificationTest[
  SeedRandom[1];
  With[{fib = RandomProtoFibration[CycleGraph[4], RandomSeeding -> None ]},
    {ProtoFibrationQ[fib], IsomorphicGraphQ[ProtoBaseSpace[fib], CycleGraph[4]], Length[ProtoFibers[fib]]}],
  {True, True, 4},
  TestID -> "RandomProtoFibration-default"
]

VerificationTest[
  With[{fib = RandomProtoFibration[CycleGraph[5]]},
    {Head[fib], GraphQ[ProtoTotalSpace[fib]], AssociationQ[ProtoProjection[fib]]}],
  {ProtoFiberedGraph, True, True},
  TestID -> "RandomProtoFibration-BasicOutput"
]

VerificationTest[
  VertexCount[ProtoTotalSpace[RandomProtoFibration[CycleGraph[5], "VerticalVertices" -> 3]]],
  15,
  TestID -> "RandomProtoFibration-FiberSize"
]

VerificationTest[
  Sort[DeleteDuplicates[Values[ProtoProjection[RandomProtoFibration[CycleGraph[5], "VerticalVertices" -> 3]]]]],
  Range[5],
  TestID -> "RandomProtoFibration-ProjectionSurjective"
]

VerificationTest[
  VertexCount /@ Values[ProtoFibers[RandomProtoFibration[CycleGraph[5], "VerticalVertices" -> 3]]],
  {3, 3, 3, 3, 3},
  TestID -> "RandomProtoFibration-UniformFibers"
]

VerificationTest[
  SeedRandom[42];
  AllTrue[VertexCount /@ Values[ProtoFibers[RandomProtoFibration[CycleGraph[5], "VerticalVertices" -> {1, 4}, RandomSeeding -> None ]]], Between[{1, 4}]],
  True,
  TestID -> "RandomProtoFibration-RandomFiberSizes"
]

VerificationTest[
  EdgeCount[ProtoTotalSpace[RandomProtoFibration[CycleGraph[5], "VerticalVertices" -> 3, "VerticalEdges" -> 2]]] > 15,
  True,
  TestID -> "RandomProtoFibration-VerticalEdges"
]

VerificationTest[
  SeedRandom[3];
  Equal @@ (VertexCount /@ Values[ProtoFibers[RandomProtoFibration[CycleGraph[5], "VerticalVertices" -> {1, 4}, "IsomorphicFibers" -> True, RandomSeeding -> None ]]]),
  True,
  TestID -> "RandomProtoFibration-IsomorphicFibers-SameSize"
]

VerificationTest[
  With[{fibers = Values[ProtoFibers[RandomProtoFibration[CycleGraph[5], "VerticalVertices" -> 3, "VerticalEdges" -> 2, "IsomorphicFibers" -> True]]]},
    AllTrue[Rest[fibers], IsomorphicGraphQ[First[fibers], #] &]],
  True,
  TestID -> "RandomProtoFibration-IsomorphicFibers-IsomorphicGraphs"
]

VerificationTest[
  Trace[ RandomProtoFibration[ GridGraph[ { 3, 3 } ], "VerticalVertices" -> 2 ],
    HoldPattern[ GraphEmbedding[ ___ ] ], TraceInternal -> True ],
  { },
  TestID -> "RandomProtoFibration-structural-generation-has-no-embedding"
]

(* ===== ProtoBaseSpace ===== *)

VerificationTest[
  IsomorphicGraphQ[ProtoBaseSpace[RandomProtoFibration[CycleGraph[5], "VerticalVertices" -> 3]], CycleGraph[5]],
  True,
  TestID -> "ProtoBaseSpace-CycleGraph"
]

VerificationTest[
  IsomorphicGraphQ[ProtoBaseSpace[RandomProtoFibration[GridGraph[{3, 3}], "VerticalVertices" -> 2]], GridGraph[{3, 3}]],
  True,
  TestID -> "ProtoBaseSpace-GridGraph"
]

VerificationTest[
  IsomorphicGraphQ[ProtoBaseSpace[RandomProtoFibration[CompleteGraph[4], "VerticalVertices" -> 2]], CompleteGraph[4]],
  True,
  TestID -> "ProtoBaseSpace-CompleteGraph"
]

(* ===== isomorphic fibers ===== *)

VerificationTest[
  ProtoFiberBundleQ[RandomProtoFibration[CycleGraph[4], "VerticalVertices" -> 3, "VerticalEdges" -> 0]],
  True,
  TestID -> "ProtoFiberBundleQ-UniformEmptyFibers"
]

VerificationTest[
  ProtoFiberBundleQ[ProtoFiberedGraph[Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 2], UndirectedEdge[3, 4]}], <|1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b"|>]],
  True,
  TestID -> "ProtoFiberBundleQ-IsomorphicEdgeFibers"
]

VerificationTest[
  ProtoFiberBundleQ[ProtoFiberedGraph[Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 2]}], <|1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b"|>]],
  False,
  TestID -> "ProtoFiberBundleQ-NonIsomorphicFibers"
]

VerificationTest[
  Equal @@ (VertexCount /@ Values[ProtoFibers[ProtoFiberedGraph[Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 2]}], <|1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b"|>]]]),
  True,
  TestID -> "ProtoFibers-SameVertexCountOnly"
]

(* ===== ProtoFibrationQ: edge lifting ===== *)

VerificationTest[
  ProtoFibrationQ[ProtoFiberedGraph[
    Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 3], UndirectedEdge[1, 4], UndirectedEdge[2, 3], UndirectedEdge[2, 4]}],
    <|1 -> "u", 2 -> "u", 3 -> "v", 4 -> "v"|>]],
  True,
  TestID -> "ProtoFibrationQ-CompleteBipartiteFibers"
]

VerificationTest[
  ProtoFibrationQ[ProtoFiberedGraph[Graph[{1, 2, 3}, {UndirectedEdge[1, 3]}], <|1 -> "u", 2 -> "u", 3 -> "v"|>]],
  False,
  TestID -> "ProtoFibrationQ-MissingLift"
]

VerificationTest[
  ProtoFibrationQ[RandomProtoFibration[CycleGraph[4], "VerticalVertices" -> 2, "HorizontalEdgesDensity" -> 1]],
  True,
  TestID -> "ProtoFibrationQ-DiagonalFibration"
]

(* two lifts of each base edge: a fibration, not a fiber bundle *)
VerificationTest[
  With[{fib = ProtoFiberedGraph[
      Graph[{1, 2, 3, 4}, {UndirectedEdge[1, 3], UndirectedEdge[1, 4], UndirectedEdge[2, 3], UndirectedEdge[2, 4]}],
      <|1 -> "u", 2 -> "u", 3 -> "v", 4 -> "v"|>]},
    {ProtoFibrationQ[fib], ProtoFiberBundleQ[fib]}],
  {True, False},
  TestID -> "ProtoFiberBundleQ-two-lifts"
]

(* ===== ProtoFiberBundleQ: edgewise fiber products ===== *)

VerificationTest[
  With[{total = GraphProduct[PathGraph[{1, 2}], CompleteGraph[3], "Cartesian"]},
    ProtoFiberBundleQ[ProtoFiberedGraph[total, Last]]],
  True,
  TestID -> "ProtoFiberBundleQ-ProductBundle-over-triangle"
]

VerificationTest[
  With[{verts = Flatten[Table[{i, j}, {i, 3}, {j, 2}], 1]},
    {edges = {UndirectedEdge[{1, 1}, {2, 1}], UndirectedEdge[{1, 2}, {2, 2}],
      UndirectedEdge[{2, 1}, {3, 1}], UndirectedEdge[{2, 2}, {3, 2}],
      UndirectedEdge[{3, 1}, {1, 2}], UndirectedEdge[{3, 2}, {1, 1}]}},
    ProtoFiberBundleQ[ProtoFiberedGraph[Graph[verts, edges], First]]],
  True,
  TestID -> "ProtoFiberBundleQ-TwistedTriangle"
]

VerificationTest[
  With[{total = GraphProduct[CompleteGraph[3], CycleGraph[5], "Cartesian"]},
    ProtoFiberBundleQ[ProtoFiberedGraph[total, Last]]],
  True,
  TestID -> "ProtoFiberBundleQ-ProductBundle"
]

VerificationTest[
  With[{verts = Flatten[Table[{i, j}, {i, 5}, {j, 2}], 1]},
    {edges = Join[
      Flatten @ Table[UndirectedEdge[{i, j}, {Mod[i, 5] + 1, j}], {i, 4}, {j, 2}],
      {UndirectedEdge[{5, 1}, {1, 2}], UndirectedEdge[{5, 2}, {1, 1}]}]},
    ProtoFiberBundleQ[ProtoFiberedGraph[Graph[verts, edges], First]]],
  True,
  TestID -> "ProtoFiberBundleQ-MobiusBundle"
]

(* Nontrivial monodromy is compatible with edgewise local products. *)
VerificationTest[
  {ProtoFiberBundleQ[ProtoFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]]],
   ProtoFiberBundleQ[ProtoFiberedGraph[CycleGraph[6], i |-> Mod[i, 3, 1]]]},
  {True, True},
  TestID -> "ProtoFiberBundleQ-double-covers"
]

(* ===== ProtoBundleMorphismQ ===== *)

VerificationTest[
  SeedRandom[1];
  With[{fib = RandomProtoFibration[CycleGraph[4], RandomSeeding -> None ]},
    {ProtoBundleMorphismQ[fib, fib, Identity],
     With[{vertices = VertexList[ProtoTotalSpace[fib]]}, {map = AssociationThread[vertices, RandomChoice[vertices, Length[vertices]]]},
       {DuplicateFreeQ[Values[map]], ProtoBundleMorphismQ[fib, fib, map]}]}],
  {True, {False, False}},
  TestID -> "ProtoBundleMorphismQ-identity-and-a-random-non-injective-map"
]

VerificationTest[
  ProtoBundleMorphismQ[ProtoFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]], ProtoFiberedGraph[CycleGraph[4], Identity], i |-> Mod[i, 4, 1]],
  True,
  TestID -> "ProtoBundleMorphismQ-covering-onto-the-trivial-bundle"
]

VerificationTest[
  With[{fib = ProtoFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]]},
    {ProtoBundleMorphismQ[fib, fib, i |-> Mod[i + 2, 8, 1], p |-> Mod[p + 2, 4, 1]],
     ProtoBundleMorphismQ[fib, fib, i |-> Mod[i + 2, 8, 1]]}],
  {True, False},
  TestID -> "ProtoBundleMorphismQ-over-a-base-rotation"
]

VerificationTest[
  ProtoBundleMorphismQ[ProtoFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]], ProtoFiberedGraph[CycleGraph[8], i |-> Mod[i, 4, 1]], i |-> Mod[i + 1, 8, 1], p |-> Mod[p + 1, 4, 1]],
  True,
  TestID -> "ProtoBundleMorphismQ-deck-shift"
]

VerificationTest[
  With[ { total = Graph[ Range[ 6 ], { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ], UndirectedEdge[ 4, 5 ], UndirectedEdge[ 5, 6 ],
        UndirectedEdge[ 1, 5 ], UndirectedEdge[ 2, 4 ], UndirectedEdge[ 3, 6 ] } ] },
    ProtoFiberBundleQ[ ProtoFiberedGraph[ total, AssociationThread[ Range[ 6 ], { "p", "p", "p", "q", "q", "q" } ] ] ] ],
  False,
  TestID -> "ProtoFiberBundleQ-matching-must-preserve-fiber-adjacency"
]

VerificationTest[
  With[ { vertices = { { 1, "a" }, { 2, "b" }, { 3, "c" }, { 4, "d" } } },
    { projection = AssociationThread[ vertices, { { "p", 1 }, { "p", 1 }, { "q", 2 }, { "q", 2 } } ],
      total = Graph[ vertices, UndirectedEdge @@@ Partition[ vertices, 2, 1 ] ] },
    { fib = ProtoFiberedGraph[ total, projection ] },
    { ProtoProjection[ fib ] === projection,
      VertexList[ ProtoFiber[ fib, { "p", 1 } ] ] === Take[ vertices, 2 ],
      VertexList[ ProtoBaseSpace[ fib ] ] === { { "p", 1 }, { "q", 2 } },
      EdgeList[ ProtoBaseSpace[ fib ] ] === { UndirectedEdge[ { "p", 1 }, { "q", 2 } ] } } ],
  { True, True, True, True },
  TestID -> "ProtoFiberedGraph-literal-list-total-and-base-vertices"
]

VerificationTest[
  With[ { vertices = { Blank[ Integer ], Alternatives[ "left", "right" ], "end" } },
    { total = Graph[ vertices, UndirectedEdge @@@ Partition[ vertices, 2, 1 ] ],
      projection = AssociationThread[ vertices, { "p", "q", "q" } ] },
    { fib = ProtoFiberedGraph[ total, projection ] },
    { ProtoProjection[ fib ] === projection,
      VertexList[ ProtoFiber[ fib, "p" ] ] === Take[ vertices, 1 ],
      ProtoBundleMorphismQ[ fib, fib, AssociationThread[ vertices, vertices ] ] } ],
  { True, True, True },
  TestID -> "ProtoFiberedGraph-patternlike-vertices-are-literal"
]

VerificationTest[
  With[ { total = PathGraph[ Range[ 3 ] ] },
    { missing = ProtoFiberedGraph[ total, <| 1 -> "p", 2 -> "q" |> ],
      extra = ProtoFiberedGraph[ total, <| 1 -> "p", 2 -> "q", 3 -> "r", 4 -> "s" |> ] },
    { Head @ ProtoProjection[ missing ], Head @ ProtoProjection[ extra ],
      Head @ ProtoBaseSpace[ missing ], Head @ ProtoFibrationQ[ missing ], Head @ ProtoFiberBundleQ[ extra ] } ],
  { ProtoProjection, ProtoProjection, ProtoBaseSpace, ProtoFibrationQ, ProtoFiberBundleQ },
  TestID -> "ProtoFiberedGraph-malformed-projections-leave-predicates-unevaluated"
]

VerificationTest[
  With[ { directed = Graph[ { 1 -> 2 } ], weighted = Graph[ CycleGraph[ 3 ], EdgeWeight -> { 1, 2, 3 } ] },
    Map[ total |-> With[ { fib = ProtoFiberedGraph[ total, Identity ] },
      { Head @ ProtoTotalSpace[ fib ], Head @ ProtoBaseSpace[ fib ], Head @ RandomProtoFibration[ total ] } ],
      { directed, weighted } ] ],
  { { ProtoTotalSpace, ProtoBaseSpace, RandomProtoFibration }, { ProtoTotalSpace, ProtoBaseSpace, RandomProtoFibration } },
  TestID -> "ProtoFiberedGraph-directed-and-weighted-domain-is-unsupported"
]

VerificationTest[
  With[ { base = PathGraph[ Range[ 3 ] ] },
    { fib = RandomProtoFibration[ base, "VerticalVertices" -> 3, "VerticalEdges" -> 0,
        "HorizontalEdgesDensity" -> All ] },
    { EdgeCount @ ProtoTotalSpace[ fib ], EdgeList @ ProtoBaseSpace[ fib ] === EdgeList @ base,
      ProtoFibrationQ[ fib ], ProtoFiberBundleQ[ fib ] } ],
  { 18, True, True, False },
  TestID -> "RandomProtoFibration-complete-joins-preserve-requested-base"
]

VerificationTest[
  With[ { base = CycleGraph[ 4 ] },
    Head /@ { RandomProtoFibration[ base, "HorizontalEdgesRadius" -> 2 ],
      RandomProtoFibration[ base, "HorizontalEdgesDensity" -> 0 ],
      RandomProtoFibration[ base, "UnknownOption" -> True ],
      RandomProtoFibration[ base, "VerticalVertices" -> { 0, 2 } ],
      RandomProtoFibration[ base, "IsomorphicFibers" -> "Unknown" ] } ],
  ConstantArray[ RandomProtoFibration, 5 ],
  TestID -> "RandomProtoFibration-unsupported-options-remain-unevaluated"
]

VerificationTest[
  With[ { base = Graph[ { { "p", 1 }, { "q", 2 }, { "isolated", 3 } },
        { UndirectedEdge[ { "p", 1 }, { "q", 2 } ] } ] },
    { fib = RandomProtoFibration[ base, "VerticalVertices" -> 2, "HorizontalEdgesDensity" -> All ] },
    { VertexList @ ProtoBaseSpace[ fib ] === VertexList @ base,
      EdgeList @ ProtoBaseSpace[ fib ] === EdgeList @ base,
      VertexCount @ ProtoFiber[ fib, { "isolated", 3 } ], ProtoFibrationQ[ fib ] } ],
  { True, True, 2, True },
  TestID -> "RandomProtoFibration-preserves-isolated-and-list-base-vertices"
]

VerificationTest[
  With[ { fib = RandomProtoFibration[ Graph[ { }, { } ] ] },
    { VertexCount @ ProtoTotalSpace[ fib ], ProtoProjection[ fib ], VertexCount @ ProtoBaseSpace[ fib ],
      ProtoFibrationQ[ fib ], ProtoFiberBundleQ[ fib ] } ],
  { 0, <| |>, 0, True, True },
  TestID -> "RandomProtoFibration-empty-base"
]

VerificationTest[
  SeedRandom[ 17 ];
  With[ { expected = Table[ RandomInteger[ { 3, 5 } ], { 12 } ] },
    SeedRandom[ 17 ];
    With[ { fib = RandomProtoFibration[ Graph[ Range[ 12 ], { } ], "VerticalVertices" -> { 3, 5 }, RandomSeeding -> None ] },
      VertexCount /@ Values @ ProtoFibers[ fib ] === expected ] ],
  True,
  TestID -> "RandomProtoFibration-integer-range-is-discrete-uniform"
]

VerificationTest[
  With[ { fib = RandomProtoFibration[ CycleGraph[ 4 ], "VerticalVertices" -> 2, "VerticalVertices" -> 3 ] },
    VertexCount @ ProtoTotalSpace[ fib ] ],
  8,
  TestID -> "RandomProtoFibration-first-duplicate-option"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 6 ], point |-> Mod[ point, 3, 1 ] ] },
    { ProtoFibrationQ[ { } ], ProtoFiberBundleQ[ { } ], ProtoFibrationQ[ { fib } ], ProtoFiberBundleQ[ { fib } ] } ],
  { False, False, True, True },
  TestID -> "ProtoFiberedGraph-counted-predicate-shapes"
]

VerificationTest[
  With[ { base = CycleGraph[ 3 ] },
    { fib = RandomProtoFibration[ base, { "VerticalVertices" -> 2, "VerticalVertices" -> 3 } ] },
    { VertexCount @ ProtoTotalSpace[ fib ], IsomorphicGraphQ[ ProtoBaseSpace[ fib ], base ] } ],
  { 6, True },
  TestID -> "RandomProtoFibration-standard-option-list-and-first-duplicate"
]

EndTestSection[ ]
