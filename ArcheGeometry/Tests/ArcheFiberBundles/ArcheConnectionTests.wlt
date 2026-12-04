BeginTestSection[ "ArcheConnection" ]

VerificationTest[
  ArcheConnection[ x ],
  ArcheConnection[ x ],
  TestID -> "ArcheConnection-head-is-inert"
]

VerificationTest[
  { ArcheConnectionQ[ unknown, ArcheConnection[ { } ] ], RandomArcheConnection[ unknown ],
    ArcheHorizontalLift[ unknown, ArcheConnection[ { } ], 1, { 1 } ],
    ArcheParallelTransport[ unknown, ArcheConnection[ { } ], { 1 } ],
    ArcheHolonomy[ unknown, ArcheConnection[ { } ], { 1 } ] },
  { ArcheConnectionQ[ unknown, ArcheConnection[ { } ] ], RandomArcheConnection[ unknown ],
    ArcheHorizontalLift[ unknown, ArcheConnection[ { } ], 1, { 1 } ],
    ArcheParallelTransport[ unknown, ArcheConnection[ { } ], { 1 } ],
    ArcheHolonomy[ unknown, ArcheConnection[ { } ], { 1 } ] },
  TestID -> "ArcheConnection-unsupported-context-stays-unevaluated"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CompleteGraph[ 4 ], <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    ArcheConnectionQ[ fib, # ] & /@ {
      ArcheConnection[ { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ] } ],
      ArcheConnection[ { UndirectedEdge[ 4, 2 ], UndirectedEdge[ 3, 1 ] } ],
      ArcheConnection[ { } ],
      ArcheConnection[ { UndirectedEdge[ 1, 3 ] } ],
      ArcheConnection[ { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 1, 4 ], UndirectedEdge[ 2, 4 ] } ],
      ArcheConnection[ { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 3, 4 ] } ],
      ArcheConnection[ { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 3, 1 ], UndirectedEdge[ 2, 4 ] } ],
      ArcheConnection[ { UndirectedEdge[ 1, 5 ] } ] } ],
  { True, True, False, False, False, False, False, False },
  TestID -> "ArcheConnectionQ-perfect-matchings-over-whole-fibers"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ { 1, 2, 3, 4 }, { UndirectedEdge[ 1, 3 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { connection = ArcheConnection[ { UndirectedEdge[ 1, 3 ] } ] },
    { ArcheConnectionQ[ fib, connection ], RandomArcheConnection[ fib ], RandomArcheConnection[ fib, All ],
      Head @ ArcheParallelTransport[ fib, connection, { "p", "q" } ] } ],
  { False, { }, { }, ArcheParallelTransport },
  TestID -> "ArcheConnection-isolated-fiber-vertices-obstruct-completeness"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 5 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4, 5 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q", 5 -> "q" |> ] },
    { RandomArcheConnection[ fib ], RandomArcheConnection[ fib, 1 ], RandomArcheConnection[ fib, UpTo[ 2 ] ],
      RandomArcheConnection[ fib, All ] } ],
  { { }, { }, { }, { } },
  TestID -> "RandomArcheConnection-unequal-neighboring-fibers"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ], UndirectedEdge @@@ { { 1, 4 }, { 2, 4 }, { 3, 5 }, { 3, 6 } } ],
      <| 1 -> "p", 2 -> "p", 3 -> "p", 4 -> "q", 5 -> "q", 6 -> "q" |> ] },
    { Min @ VertexDegree @ ArcheTotalSpace @ fib, RandomArcheConnection[ fib, All ] } ],
  { 1, { } },
  TestID -> "RandomArcheConnection-Hall-obstruction-without-isolated-vertices"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { members = RandomArcheConnection[ fib, All ] },
    { Length @ members, DuplicateFreeQ @ members, ArcheConnectionQ[ fib, members ],
      RandomArcheConnection[ fib, 2, "NextVertexFunction" -> Identity ] === members,
      RandomArcheConnection[ fib, 3 ], Length @ RandomArcheConnection[ fib, UpTo[ 3 ] ],
      RandomArcheConnection[ fib, 0 ], RandomArcheConnection[ fib, UpTo[ 0 ] ] } ],
  { 2, True, True, True, { }, 2, { }, { } },
  TestID -> "RandomArcheConnection-count-contract-on-two-matchings"
]

VerificationTest[
  BlockRandom[
    With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
        <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
      SeedRandom[ 318 ];
      With[ { first = RandomArcheConnection[ fib, RandomSeeding -> None ] },
        SeedRandom[ 318 ];
        { Head @ first, ArcheConnectionQ[ fib, first ], first === RandomArcheConnection[ fib, Automatic, RandomSeeding -> None ] } ] ] ],
  { ArcheConnection, True, True },
  TestID -> "RandomArcheConnection-single-shape-and-ambient-seed"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ { }, { } ], <| |> ] },
    { RandomArcheConnection[ fib ], RandomArcheConnection[ fib, All ], RandomArcheConnection[ fib, 2 ],
      RandomArcheConnection[ fib, UpTo[ 2 ] ], ArcheConnectionQ[ fib, ArcheConnection[ { } ] ],
      ArcheConnectionQ[ fib, { ArcheConnection[ { } ] } ], ArcheConnectionQ[ fib, { } ],
      ArcheTrivialMonodromyQ[ fib, ArcheConnection[ { } ] ], ArcheTrivialMonodromyQ[ fib, { } ] } ],
  { ArcheConnection[ { } ], { ArcheConnection[ { } ] }, { }, { ArcheConnection[ { } ] }, True, True, False, True, False },
  TestID -> "RandomArcheConnection-unique-empty-connection-is-not-absence"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ { 1, 2, 3 }, { UndirectedEdge[ 1, 2 ] } ], <| 1 -> "p", 2 -> "p", 3 -> "q" |> ] },
    { RandomArcheConnection[ fib, All ], ArcheConnectionQ[ fib, ArcheConnection[ { } ] ],
      ArcheParallelTransport[ fib, ArcheConnection[ { } ], { "p" } ],
      ArcheHolonomy[ fib, ArcheConnection[ { } ], { "q" } ] } ],
  { { ArcheConnection[ { } ] }, True, <| 1 -> 1, 2 -> 2 |>, Cycles[ { } ] },
  TestID -> "ArcheConnection-isolated-base-fibers-need-no-horizontal-edges"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ], UndirectedEdge @@@ Join[
        Tuples[ { { 1, 2 }, { 3, 4 } } ], Tuples[ { { 3, 4 }, { 5, 6 } } ] ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q", 5 -> "r", 6 -> "r" |> ] },
    { members = RandomArcheConnection[ fib, All ] },
    { Length @ members, DuplicateFreeQ @ members, ArcheConnectionQ[ fib, members ], ArcheTrivialMonodromyQ[ fib, members ] } ],
  { 4, True, True, True },
  TestID -> "RandomArcheConnection-independent-edge-matchings-multiply"
]

VerificationTest[
  BlockRandom[
    With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
        <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
      SeedRandom[ 792 ];
      With[ { reference = RandomInteger[ 10 ^ 9, 4 ] },
        SeedRandom[ 792 ];
        RandomArcheConnection[ fib, All, RandomSeeding -> None ];
        With[ { allQuiet = RandomInteger[ 10 ^ 9, 4 ] === reference },
          SeedRandom[ 792 ];
          RandomArcheConnection[ fib, "NextVertexFunction" -> Identity, RandomSeeding -> None ];
          { allQuiet, RandomInteger[ 10 ^ 9, 4 ] === reference } ] ] ] ],
  { True, True },
  TestID -> "RandomArcheConnection-All-and-Identity-do-not-draw"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { Sort @ RandomArcheConnection[ fib, All, "NextVertexFunction" -> Reverse ] === Sort @ RandomArcheConnection[ fib, All ],
      Length @ RandomArcheConnection[ fib, All, "NextVertexFunction" -> ( Take[ #, UpTo[ 1 ] ] & ) ],
      ArcheConnectionQ[ fib, RandomArcheConnection[ fib, "NextVertexFunction" -> First ] ],
      RandomArcheConnection[ fib, 2, "NextVertexFunction" -> First ] } ],
  { True, 1, True, { } },
  TestID -> "RandomArcheConnection-ordering-and-pruned-search-tree"
]

VerificationTest[
  BlockRandom[
    SeedRandom[ 29 ];
    With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
        <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
      { ArcheConnectionQ[ fib, RandomArcheConnection[ fib, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ] ],
        Length @ RandomArcheConnection[ fib, UpTo[ 3 ], "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
        RandomArcheConnection[ fib, 2, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
        Head @ RandomArcheConnection[ fib, All, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ] } ] ],
  { True, 1, { }, RandomArcheConnection },
  TestID -> "RandomArcheConnection-RandomChoice-keeps-one-route"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { Head @ RandomArcheConnection[ fib, "UnknownOption" -> True ],
      Head @ RandomArcheConnection[ fib, "NextVertexFunction" -> "UnknownOrdering" ],
      Head @ RandomArcheConnection[ fib, "NextVertexFunction" -> ( "not-a-candidate" & ) ],
      Head @ RandomArcheConnection[ fib, "NextVertexFunction" -> ( Join[ #, # ] & ) ],
      Head @ RandomArcheConnection[ fib, -1 ], Quiet[ Head @ RandomArcheConnection[ fib, UpTo[ -1 ] ], UpTo::innf ] } ],
  ConstantArray[ RandomArcheConnection, 6 ],
  TestID -> "RandomArcheConnection-unsupported-options-counts-and-callbacks-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { Length @ RandomArcheConnection[ fib, All, "NextVertexFunction" -> Identity, "NextVertexFunction" -> RandomChoice ],
      Head @ RandomArcheConnection[ fib, All, "NextVertexFunction" -> RandomChoice, "NextVertexFunction" -> Identity ] } ],
  { 2, RandomArcheConnection },
  TestID -> "RandomArcheConnection-first-duplicate-option-wins"
]

VerificationTest[
  With[ { vertices = { { }, { 1 }, vertex[ 2 ], vertex[ 3 ] },
      projection = <| { } -> { "p" }, { 1 } -> { "p" }, vertex[ 2 ] -> base[ "q" ], vertex[ 3 ] -> base[ "q" ] |> },
    { fib = ArcheFiberedGraph[ Graph[ vertices,
        UndirectedEdge @@@ Tuples[ { Take[ vertices, 2 ], Drop[ vertices, 2 ] } ] ], projection ] },
    { connection = RandomArcheConnection[ fib, "NextVertexFunction" -> First ] },
    { Length @ RandomArcheConnection[ fib, All ], ArcheConnectionQ[ fib, connection ],
      ArcheParallelTransport[ fib, connection, { { "p" }, base[ "q" ] } ],
      ArcheHorizontalLift[ fib, connection, { }, { { "p" }, base[ "q" ], { "p" } } ] } ],
  { 2, True, <| { } -> vertex[ 2 ], { 1 } -> vertex[ 3 ] |>, { { }, vertex[ 2 ], { } } },
  TestID -> "ArcheConnection-literal-list-and-expression-labels"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ { { 1 }, { 2 }, { 3 }, { 4 } },
      UndirectedEdge @@@ Tuples[ { { { 1 }, { 2 } }, { { 3 }, { 4 } } } ] ],
      <| { 1 } -> "p", { 2 } -> "p", { 3 } -> "q", { 4 } -> "q" |> ] },
    { connection = RandomArcheConnection[ fib, "NextVertexFunction" -> First ] },
    { ArcheConnectionQ[ fib, connection ], ArcheHorizontalLift[ fib, connection, { 1 }, { "p", "q" } ] } ],
  { True, { { 1 }, { 3 } } },
  TestID -> "RandomArcheConnection-callback-list-vertex-is-one-candidate"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ArcheConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { ArcheHorizontalLift[ fib, connection, 1, { 1, 2, 3, 4, 1 } ],
      ArcheHorizontalLift[ fib, connection, 1, { 1, 2, 1, 2 } ],
      ArcheHorizontalLift[ fib, connection, 1, { 1 } ],
      ArcheParallelTransport[ fib, connection, { 1, 2, 3, 4, 1 } ] } ],
  { { 1, 2, 3, 4, 5 }, { 1, 2, 1, 2 }, { 1 }, <| 1 -> 5, 5 -> 1 |> },
  TestID -> "ArcheHorizontalLift-preserves-walk-order-and-repeated-visits"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ArcheConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { firstWalk = { 1, 2, 3 }, secondWalk = { 3, 4, 1 } },
    { firstTransport = ArcheParallelTransport[ fib, connection, firstWalk ],
      secondTransport = ArcheParallelTransport[ fib, connection, secondWalk ],
      joined = ArcheParallelTransport[ fib, connection, Join[ firstWalk, Rest @ secondWalk ] ],
      reversed = ArcheParallelTransport[ fib, connection, Reverse @ firstWalk ] },
    { And @@ KeyValueMap[ { source, target } |-> Lookup[ joined, Key @ source ] === Lookup[ secondTransport, Key @ target ],
        firstTransport ],
      And @@ KeyValueMap[ { source, target } |-> Lookup[ reversed, Key @ target ] === source, firstTransport ],
      ArcheParallelTransport[ fib, connection, { 1 } ] } ],
  { True, True, <| 1 -> 1, 5 -> 5 |> },
  TestID -> "ArcheParallelTransport-identity-composition-and-inverse-laws"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ArcheConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { Head @ ArcheHorizontalLift[ fib, connection, 2, { 1, 2 } ],
      Head @ ArcheHorizontalLift[ fib, connection, 1, { 1, 3 } ],
      Head @ ArcheHorizontalLift[ fib, connection, 1, { } ],
      Head @ ArcheParallelTransport[ fib, connection, { 1, 3 } ],
      Head @ ArcheParallelTransport[ fib, connection, { } ],
      Head @ ArcheHolonomy[ fib, connection, { 1, 2, 3 } ],
      Head @ ArcheParallelTransport[ fib, ArcheConnection[ { } ], { 1 } ] } ],
  { ArcheHorizontalLift, ArcheHorizontalLift, ArcheHorizontalLift, ArcheParallelTransport, ArcheParallelTransport,
    ArcheHolonomy, ArcheParallelTransport },
  TestID -> "ArcheConnection-readers-reject-invalid-walks-starts-and-incomplete-connections"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CompleteGraph[ 4 ], <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ],
      connection = ArcheConnection[ UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ] },
    { ArcheConnectionQ[ fib, connection ],
      Head @ ArcheHorizontalLift[ fib, connection, 1, { "p", "q" } ],
      Head @ ArcheParallelTransport[ fib, connection, { "p", "q" } ],
      Head @ ArcheHolonomy[ fib, connection, { "p", "q", "p" } ] } ],
  { False, ArcheHorizontalLift, ArcheParallelTransport, ArcheHolonomy },
  TestID -> "ArcheConnection-readers-never-select-an-ambiguous-lift"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ArcheConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { ArcheHolonomy[ fib, connection, { 1, 2, 3, 4, 1 } ], ArcheHolonomy[ fib, connection, { 1, 2, 1 } ],
      ArcheHolonomy[ fib, connection, { 1 } ], ArcheTrivialMonodromyQ[ fib, connection ] } ],
  { Cycles[ { { 1, 2 } } ], Cycles[ { } ], Cycles[ { } ], False },
  TestID -> "ArcheHolonomy-twisted-double-cover-and-identity-walk"
]

VerificationTest[
  With[ { total = Graph[ { 1, 7, 4, 2, 3, 5, 6, 8, 9 }, EdgeList @ CycleGraph[ 9 ] ] },
    { fib = ArcheFiberedGraph[ total, vertex |-> Mod[ vertex, 3, 1 ] ], connection = ArcheConnection[ EdgeList @ total ] },
    { VertexList @ ArcheFiber[ fib, 1 ], PermutationList[ ArcheHolonomy[ fib, connection, { 1, 2, 3, 1 } ], 3 ] } ],
  { { 1, 7, 4 }, { 3, 1, 2 } },
  TestID -> "ArcheHolonomy-indexes-in-the-declared-fiber-vertex-order"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ GraphProduct[ CompleteGraph[ 3 ], CycleGraph[ 4 ], "Cartesian" ], Last ] },
    { connection = RandomArcheConnection[ fib, "NextVertexFunction" -> Identity ] },
    { ArcheConnectionQ[ fib, connection ], ArcheHolonomy[ fib, connection, { 1, 2, 3, 4, 1 } ],
      ArcheTrivialMonodromyQ[ fib, connection ] } ],
  { True, Cycles[ { } ], True },
  TestID -> "ArcheTrivialMonodromyQ-product-bundle-has-trivial-global-monodromy"
]

VerificationTest[
  With[ { total = Graph[ Range[ 12 ], Join[ EdgeList @ CycleGraph[ 8 ], UndirectedEdge @@@ { { 9, 10 }, { 10, 11 }, { 11, 12 } } ] ] },
    { fib = ArcheFiberedGraph[ total, <| 1 -> 1, 2 -> 2, 3 -> 3, 4 -> 4, 5 -> 1, 6 -> 2, 7 -> 3, 8 -> 4,
        9 -> "p", 10 -> "q", 11 -> "p", 12 -> "q" |> ],
      connection = ArcheConnection[ Join[ EdgeList @ CycleGraph[ 8 ], { UndirectedEdge[ 9, 10 ], UndirectedEdge[ 11, 12 ] } ] ] },
    { ArcheConnectionQ[ fib, connection ], ArcheTrivialMonodromyQ[ fib, connection ] } ],
  { True, False },
  TestID -> "ArcheTrivialMonodromyQ-checks-all-disconnected-base-components"
]

VerificationTest[
  BlockRandom[
    With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
        connection = ArcheConnection[ EdgeList @ CycleGraph[ 8 ] ] },
      SeedRandom[ 628 ];
      With[ { reference = RandomInteger[ 10 ^ 9, 4 ] },
        SeedRandom[ 628 ];
        ArcheHorizontalLift[ fib, connection, 1, { 1, 2, 3, 4, 1 } ];
        ArcheParallelTransport[ fib, connection, { 1, 2, 3, 4, 1 } ];
        ArcheHolonomy[ fib, connection, { 1, 2, 3, 4, 1 } ];
        ArcheTrivialMonodromyQ[ fib, connection ];
        RandomInteger[ 10 ^ 9, 4 ] === reference ] ] ],
  True,
  TestID -> "ArcheConnection-readers-consume-no-random-draws"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ { }, { } ], <| |> ] },
    { ArcheConnectionQ[ fib, { ArcheConnection[ { } ], unknown } ],
      ArcheTrivialMonodromyQ[ fib, { ArcheConnection[ { } ], unknown } ] } ],
  With[ { fib = ArcheFiberedGraph[ Graph[ { }, { } ], <| |> ] },
    { ArcheConnectionQ[ fib, unknown ], ArcheTrivialMonodromyQ[ fib, unknown ] } ],
  TestID -> "ArcheConnectionQ-collection-does-not-turn-undecided-members-into-False"
]

VerificationTest[
  With[ { projection = <| 1 -> "p", 2 -> "q" |> },
    Map[ graph |-> With[ { fib = ArcheFiberedGraph[ graph, projection ] },
      { Head @ RandomArcheConnection[ fib ], Head @ ArcheConnectionQ[ fib, ArcheConnection[ { } ] ] } ], {
      Graph[ { 1, 2 }, { DirectedEdge[ 1, 2 ] } ],
      Graph[ { 1, 2 }, { UndirectedEdge[ 1, 2 ] }, EdgeWeight -> { 2 } ],
      Graph[ { 1, 2 }, { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 1, 2 ] } ] } ] ],
  ConstantArray[ { RandomArcheConnection, ArcheConnectionQ }, 3 ],
  TestID -> "ArcheConnection-unsupported-graph-domains-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 6 ], vertex |-> Mod[ vertex, 3, 1 ] ],
      connection = ArcheConnection[ EdgeList @ CycleGraph[ 6 ] ] },
    { first = ArcheParallelTransport[ fib, connection, { 1, 2 } ],
      second = ArcheParallelTransport[ fib, connection, { 2, 3 } ],
      joined = ArcheParallelTransport[ fib, connection, { 1, 2, 3 } ],
      reverse = ArcheParallelTransport[ fib, connection, { 3, 2, 1 } ] },
    { ArcheConnectionQ[ fib, connection ], ArcheParallelTransport[ fib, connection, { 1 } ],
      And @@ KeyValueMap[ { source, target } |-> Lookup[ joined, Key @ source ] === Lookup[ second, Key @ target ], first ],
      And @@ KeyValueMap[ { source, target } |-> Lookup[ reverse, Key @ target ] === source, joined ],
      ArcheHorizontalLift[ fib, connection, 1, { 1, 2, 3, 1 } ],
      ArcheHolonomy[ fib, connection, { 1, 2, 3, 1 } ], ArcheTrivialMonodromyQ[ fib, connection ] } ],
  { True, <| 1 -> 1, 4 -> 4 |>, True, True, { 1, 2, 3, 4 }, Cycles[ { { 1, 2 } } ], False },
  TestID -> "ArcheConnection-general-fibered-graph-transport-and-holonomy-laws"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 3 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ],
      connection = ArcheConnection[ { UndirectedEdge[ 1, 3 ] } ] },
    { ArcheConnectionQ[ fib, connection ], RandomArcheConnection[ fib, All ],
      Head @ ArcheHorizontalLift[ fib, connection, 1, { "p", "q" } ],
      Head @ ArcheParallelTransport[ fib, connection, { "p", "q" } ] } ],
  { False, { }, ArcheHorizontalLift, ArcheParallelTransport },
  TestID -> "ArcheConnection-general-fibered-graph-still-requires-complete-matchings"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ArcheConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { ArcheTrivialMonodromyQ[ fib, connection ], ArcheTrivialMonodromyQ[ fib, ArcheConnection[ { } ] ], ArcheTrivialMonodromyQ[ fib, { } ] } ],
  { False, False, False },
  TestID -> "ArcheTrivialMonodromyQ-negative-cases"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ GraphProduct[ CompleteGraph[ 2 ], CycleGraph[ 4 ], "Cartesian" ], Last ] },
    { connection = RandomArcheConnection[ fib, "NextVertexFunction" -> Identity, RandomSeeding -> 7 ] },
    { ArcheTrivialMonodromyQ[ fib, connection ], ArcheTrivialMonodromyQ[ fib, { connection, connection } ] } ],
  { True, True },
  TestID -> "ArcheTrivialMonodromyQ-positive-and-list-cases"
]

VerificationTest[
  ArcheTrivialMonodromyQ[ unknown, ArcheConnection[ { } ] ],
  ArcheTrivialMonodromyQ[ unknown, ArcheConnection[ { } ] ],
  TestID -> "ArcheTrivialMonodromyQ-leaves-unsupported-contexts-unevaluated"
]

EndTestSection[ ]
