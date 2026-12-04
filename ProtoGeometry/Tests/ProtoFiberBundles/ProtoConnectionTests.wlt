BeginTestSection[ "ProtoConnection" ]

VerificationTest[
  ProtoConnection[ x ],
  ProtoConnection[ x ],
  TestID -> "ProtoConnection-head-is-inert"
]

VerificationTest[
  { ProtoConnectionQ[ unknown, ProtoConnection[ { } ] ], RandomProtoConnection[ unknown ],
    ProtoHorizontalLift[ unknown, ProtoConnection[ { } ], 1, { 1 } ],
    ProtoParallelTransport[ unknown, ProtoConnection[ { } ], { 1 } ],
    ProtoHolonomy[ unknown, ProtoConnection[ { } ], { 1 } ] },
  { ProtoConnectionQ[ unknown, ProtoConnection[ { } ] ], RandomProtoConnection[ unknown ],
    ProtoHorizontalLift[ unknown, ProtoConnection[ { } ], 1, { 1 } ],
    ProtoParallelTransport[ unknown, ProtoConnection[ { } ], { 1 } ],
    ProtoHolonomy[ unknown, ProtoConnection[ { } ], { 1 } ] },
  TestID -> "ProtoConnection-unsupported-context-stays-unevaluated"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CompleteGraph[ 4 ], <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    ProtoConnectionQ[ fib, # ] & /@ {
      ProtoConnection[ { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ] } ],
      ProtoConnection[ { UndirectedEdge[ 4, 2 ], UndirectedEdge[ 3, 1 ] } ],
      ProtoConnection[ { } ],
      ProtoConnection[ { UndirectedEdge[ 1, 3 ] } ],
      ProtoConnection[ { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 1, 4 ], UndirectedEdge[ 2, 4 ] } ],
      ProtoConnection[ { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 3, 4 ] } ],
      ProtoConnection[ { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 3, 1 ], UndirectedEdge[ 2, 4 ] } ],
      ProtoConnection[ { UndirectedEdge[ 1, 5 ] } ] } ],
  { True, True, False, False, False, False, False, False },
  TestID -> "ProtoConnectionQ-perfect-matchings-over-whole-fibers"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ { 1, 2, 3, 4 }, { UndirectedEdge[ 1, 3 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { connection = ProtoConnection[ { UndirectedEdge[ 1, 3 ] } ] },
    { ProtoConnectionQ[ fib, connection ], RandomProtoConnection[ fib ], RandomProtoConnection[ fib, All ],
      Head @ ProtoParallelTransport[ fib, connection, { "p", "q" } ] } ],
  { False, { }, { }, ProtoParallelTransport },
  TestID -> "ProtoConnection-isolated-fiber-vertices-obstruct-completeness"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 5 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4, 5 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q", 5 -> "q" |> ] },
    { RandomProtoConnection[ fib ], RandomProtoConnection[ fib, 1 ], RandomProtoConnection[ fib, UpTo[ 2 ] ],
      RandomProtoConnection[ fib, All ] } ],
  { { }, { }, { }, { } },
  TestID -> "RandomProtoConnection-unequal-neighboring-fibers"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ], UndirectedEdge @@@ { { 1, 4 }, { 2, 4 }, { 3, 5 }, { 3, 6 } } ],
      <| 1 -> "p", 2 -> "p", 3 -> "p", 4 -> "q", 5 -> "q", 6 -> "q" |> ] },
    { Min @ VertexDegree @ ProtoTotalSpace @ fib, RandomProtoConnection[ fib, All ] } ],
  { 1, { } },
  TestID -> "RandomProtoConnection-Hall-obstruction-without-isolated-vertices"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { members = RandomProtoConnection[ fib, All ] },
    { Length @ members, DuplicateFreeQ @ members, ProtoConnectionQ[ fib, members ],
      RandomProtoConnection[ fib, 2, "NextVertexFunction" -> Identity ] === members,
      RandomProtoConnection[ fib, 3 ], Length @ RandomProtoConnection[ fib, UpTo[ 3 ] ],
      RandomProtoConnection[ fib, 0 ], RandomProtoConnection[ fib, UpTo[ 0 ] ] } ],
  { 2, True, True, True, { }, 2, { }, { } },
  TestID -> "RandomProtoConnection-count-contract-on-two-matchings"
]

VerificationTest[
  BlockRandom[
    With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
        <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
      SeedRandom[ 318 ];
      With[ { first = RandomProtoConnection[ fib, RandomSeeding -> None ] },
        SeedRandom[ 318 ];
        { Head @ first, ProtoConnectionQ[ fib, first ], first === RandomProtoConnection[ fib, Automatic, RandomSeeding -> None ] } ] ] ],
  { ProtoConnection, True, True },
  TestID -> "RandomProtoConnection-single-shape-and-ambient-seed"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ { }, { } ], <| |> ] },
    { RandomProtoConnection[ fib ], RandomProtoConnection[ fib, All ], RandomProtoConnection[ fib, 2 ],
      RandomProtoConnection[ fib, UpTo[ 2 ] ], ProtoConnectionQ[ fib, ProtoConnection[ { } ] ],
      ProtoConnectionQ[ fib, { ProtoConnection[ { } ] } ], ProtoConnectionQ[ fib, { } ],
      ProtoTrivialMonodromyQ[ fib, ProtoConnection[ { } ] ], ProtoTrivialMonodromyQ[ fib, { } ] } ],
  { ProtoConnection[ { } ], { ProtoConnection[ { } ] }, { }, { ProtoConnection[ { } ] }, True, True, False, True, False },
  TestID -> "RandomProtoConnection-unique-empty-connection-is-not-absence"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ { 1, 2, 3 }, { UndirectedEdge[ 1, 2 ] } ], <| 1 -> "p", 2 -> "p", 3 -> "q" |> ] },
    { RandomProtoConnection[ fib, All ], ProtoConnectionQ[ fib, ProtoConnection[ { } ] ],
      ProtoParallelTransport[ fib, ProtoConnection[ { } ], { "p" } ],
      ProtoHolonomy[ fib, ProtoConnection[ { } ], { "q" } ] } ],
  { { ProtoConnection[ { } ] }, True, <| 1 -> 1, 2 -> 2 |>, Cycles[ { } ] },
  TestID -> "ProtoConnection-isolated-base-fibers-need-no-horizontal-edges"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ], UndirectedEdge @@@ Join[
        Tuples[ { { 1, 2 }, { 3, 4 } } ], Tuples[ { { 3, 4 }, { 5, 6 } } ] ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q", 5 -> "r", 6 -> "r" |> ] },
    { members = RandomProtoConnection[ fib, All ] },
    { Length @ members, DuplicateFreeQ @ members, ProtoConnectionQ[ fib, members ], ProtoTrivialMonodromyQ[ fib, members ] } ],
  { 4, True, True, True },
  TestID -> "RandomProtoConnection-independent-edge-matchings-multiply"
]

VerificationTest[
  BlockRandom[
    With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
        <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
      SeedRandom[ 792 ];
      With[ { reference = RandomInteger[ 10 ^ 9, 4 ] },
        SeedRandom[ 792 ];
        RandomProtoConnection[ fib, All, RandomSeeding -> None ];
        With[ { allQuiet = RandomInteger[ 10 ^ 9, 4 ] === reference },
          SeedRandom[ 792 ];
          RandomProtoConnection[ fib, "NextVertexFunction" -> Identity, RandomSeeding -> None ];
          { allQuiet, RandomInteger[ 10 ^ 9, 4 ] === reference } ] ] ] ],
  { True, True },
  TestID -> "RandomProtoConnection-All-and-Identity-do-not-draw"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { Sort @ RandomProtoConnection[ fib, All, "NextVertexFunction" -> Reverse ] === Sort @ RandomProtoConnection[ fib, All ],
      Length @ RandomProtoConnection[ fib, All, "NextVertexFunction" -> ( Take[ #, UpTo[ 1 ] ] & ) ],
      ProtoConnectionQ[ fib, RandomProtoConnection[ fib, "NextVertexFunction" -> First ] ],
      RandomProtoConnection[ fib, 2, "NextVertexFunction" -> First ] } ],
  { True, 1, True, { } },
  TestID -> "RandomProtoConnection-ordering-and-pruned-search-tree"
]

VerificationTest[
  BlockRandom[
    SeedRandom[ 29 ];
    With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
        <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
      { ProtoConnectionQ[ fib, RandomProtoConnection[ fib, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ] ],
        Length @ RandomProtoConnection[ fib, UpTo[ 3 ], "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
        RandomProtoConnection[ fib, 2, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
        Head @ RandomProtoConnection[ fib, All, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ] } ] ],
  { True, 1, { }, RandomProtoConnection },
  TestID -> "RandomProtoConnection-RandomChoice-keeps-one-route"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { Head @ RandomProtoConnection[ fib, "UnknownOption" -> True ],
      Head @ RandomProtoConnection[ fib, "NextVertexFunction" -> "UnknownOrdering" ],
      Head @ RandomProtoConnection[ fib, "NextVertexFunction" -> ( "not-a-candidate" & ) ],
      Head @ RandomProtoConnection[ fib, "NextVertexFunction" -> ( Join[ #, # ] & ) ],
      Head @ RandomProtoConnection[ fib, -1 ], Quiet[ Head @ RandomProtoConnection[ fib, UpTo[ -1 ] ], UpTo::innf ] } ],
  ConstantArray[ RandomProtoConnection, 6 ],
  TestID -> "RandomProtoConnection-unsupported-options-counts-and-callbacks-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ] },
    { Length @ RandomProtoConnection[ fib, All, "NextVertexFunction" -> Identity, "NextVertexFunction" -> RandomChoice ],
      Head @ RandomProtoConnection[ fib, All, "NextVertexFunction" -> RandomChoice, "NextVertexFunction" -> Identity ] } ],
  { 2, RandomProtoConnection },
  TestID -> "RandomProtoConnection-first-duplicate-option-wins"
]

VerificationTest[
  With[ { vertices = { { }, { 1 }, vertex[ 2 ], vertex[ 3 ] },
      projection = <| { } -> { "p" }, { 1 } -> { "p" }, vertex[ 2 ] -> base[ "q" ], vertex[ 3 ] -> base[ "q" ] |> },
    { fib = ProtoFiberedGraph[ Graph[ vertices,
        UndirectedEdge @@@ Tuples[ { Take[ vertices, 2 ], Drop[ vertices, 2 ] } ] ], projection ] },
    { connection = RandomProtoConnection[ fib, "NextVertexFunction" -> First ] },
    { Length @ RandomProtoConnection[ fib, All ], ProtoConnectionQ[ fib, connection ],
      ProtoParallelTransport[ fib, connection, { { "p" }, base[ "q" ] } ],
      ProtoHorizontalLift[ fib, connection, { }, { { "p" }, base[ "q" ], { "p" } } ] } ],
  { 2, True, <| { } -> vertex[ 2 ], { 1 } -> vertex[ 3 ] |>, { { }, vertex[ 2 ], { } } },
  TestID -> "ProtoConnection-literal-list-and-expression-labels"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ { { 1 }, { 2 }, { 3 }, { 4 } },
      UndirectedEdge @@@ Tuples[ { { { 1 }, { 2 } }, { { 3 }, { 4 } } } ] ],
      <| { 1 } -> "p", { 2 } -> "p", { 3 } -> "q", { 4 } -> "q" |> ] },
    { connection = RandomProtoConnection[ fib, "NextVertexFunction" -> First ] },
    { ProtoConnectionQ[ fib, connection ], ProtoHorizontalLift[ fib, connection, { 1 }, { "p", "q" } ] } ],
  { True, { { 1 }, { 3 } } },
  TestID -> "RandomProtoConnection-callback-list-vertex-is-one-candidate"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ProtoConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { ProtoHorizontalLift[ fib, connection, 1, { 1, 2, 3, 4, 1 } ],
      ProtoHorizontalLift[ fib, connection, 1, { 1, 2, 1, 2 } ],
      ProtoHorizontalLift[ fib, connection, 1, { 1 } ],
      ProtoParallelTransport[ fib, connection, { 1, 2, 3, 4, 1 } ] } ],
  { { 1, 2, 3, 4, 5 }, { 1, 2, 1, 2 }, { 1 }, <| 1 -> 5, 5 -> 1 |> },
  TestID -> "ProtoHorizontalLift-preserves-walk-order-and-repeated-visits"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ProtoConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { firstWalk = { 1, 2, 3 }, secondWalk = { 3, 4, 1 } },
    { firstTransport = ProtoParallelTransport[ fib, connection, firstWalk ],
      secondTransport = ProtoParallelTransport[ fib, connection, secondWalk ],
      joined = ProtoParallelTransport[ fib, connection, Join[ firstWalk, Rest @ secondWalk ] ],
      reversed = ProtoParallelTransport[ fib, connection, Reverse @ firstWalk ] },
    { And @@ KeyValueMap[ { source, target } |-> Lookup[ joined, Key @ source ] === Lookup[ secondTransport, Key @ target ],
        firstTransport ],
      And @@ KeyValueMap[ { source, target } |-> Lookup[ reversed, Key @ target ] === source, firstTransport ],
      ProtoParallelTransport[ fib, connection, { 1 } ] } ],
  { True, True, <| 1 -> 1, 5 -> 5 |> },
  TestID -> "ProtoParallelTransport-identity-composition-and-inverse-laws"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ProtoConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { Head @ ProtoHorizontalLift[ fib, connection, 2, { 1, 2 } ],
      Head @ ProtoHorizontalLift[ fib, connection, 1, { 1, 3 } ],
      Head @ ProtoHorizontalLift[ fib, connection, 1, { } ],
      Head @ ProtoParallelTransport[ fib, connection, { 1, 3 } ],
      Head @ ProtoParallelTransport[ fib, connection, { } ],
      Head @ ProtoHolonomy[ fib, connection, { 1, 2, 3 } ],
      Head @ ProtoParallelTransport[ fib, ProtoConnection[ { } ], { 1 } ] } ],
  { ProtoHorizontalLift, ProtoHorizontalLift, ProtoHorizontalLift, ProtoParallelTransport, ProtoParallelTransport,
    ProtoHolonomy, ProtoParallelTransport },
  TestID -> "ProtoConnection-readers-reject-invalid-walks-starts-and-incomplete-connections"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CompleteGraph[ 4 ], <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ],
      connection = ProtoConnection[ UndirectedEdge @@@ Tuples[ { { 1, 2 }, { 3, 4 } } ] ] },
    { ProtoConnectionQ[ fib, connection ],
      Head @ ProtoHorizontalLift[ fib, connection, 1, { "p", "q" } ],
      Head @ ProtoParallelTransport[ fib, connection, { "p", "q" } ],
      Head @ ProtoHolonomy[ fib, connection, { "p", "q", "p" } ] } ],
  { False, ProtoHorizontalLift, ProtoParallelTransport, ProtoHolonomy },
  TestID -> "ProtoConnection-readers-never-select-an-ambiguous-lift"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ProtoConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { ProtoHolonomy[ fib, connection, { 1, 2, 3, 4, 1 } ], ProtoHolonomy[ fib, connection, { 1, 2, 1 } ],
      ProtoHolonomy[ fib, connection, { 1 } ], ProtoTrivialMonodromyQ[ fib, connection ] } ],
  { Cycles[ { { 1, 2 } } ], Cycles[ { } ], Cycles[ { } ], False },
  TestID -> "ProtoHolonomy-twisted-double-cover-and-identity-walk"
]

VerificationTest[
  With[ { total = Graph[ { 1, 7, 4, 2, 3, 5, 6, 8, 9 }, EdgeList @ CycleGraph[ 9 ] ] },
    { fib = ProtoFiberedGraph[ total, vertex |-> Mod[ vertex, 3, 1 ] ], connection = ProtoConnection[ EdgeList @ total ] },
    { VertexList @ ProtoFiber[ fib, 1 ], PermutationList[ ProtoHolonomy[ fib, connection, { 1, 2, 3, 1 } ], 3 ] } ],
  { { 1, 7, 4 }, { 3, 1, 2 } },
  TestID -> "ProtoHolonomy-indexes-in-the-declared-fiber-vertex-order"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ GraphProduct[ CompleteGraph[ 3 ], CycleGraph[ 4 ], "Cartesian" ], Last ] },
    { connection = RandomProtoConnection[ fib, "NextVertexFunction" -> Identity ] },
    { ProtoConnectionQ[ fib, connection ], ProtoHolonomy[ fib, connection, { 1, 2, 3, 4, 1 } ],
      ProtoTrivialMonodromyQ[ fib, connection ] } ],
  { True, Cycles[ { } ], True },
  TestID -> "ProtoTrivialMonodromyQ-product-bundle-has-trivial-global-monodromy"
]

VerificationTest[
  With[ { total = Graph[ Range[ 12 ], Join[ EdgeList @ CycleGraph[ 8 ], UndirectedEdge @@@ { { 9, 10 }, { 10, 11 }, { 11, 12 } } ] ] },
    { fib = ProtoFiberedGraph[ total, <| 1 -> 1, 2 -> 2, 3 -> 3, 4 -> 4, 5 -> 1, 6 -> 2, 7 -> 3, 8 -> 4,
        9 -> "p", 10 -> "q", 11 -> "p", 12 -> "q" |> ],
      connection = ProtoConnection[ Join[ EdgeList @ CycleGraph[ 8 ], { UndirectedEdge[ 9, 10 ], UndirectedEdge[ 11, 12 ] } ] ] },
    { ProtoConnectionQ[ fib, connection ], ProtoTrivialMonodromyQ[ fib, connection ] } ],
  { True, False },
  TestID -> "ProtoTrivialMonodromyQ-checks-all-disconnected-base-components"
]

VerificationTest[
  BlockRandom[
    With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
        connection = ProtoConnection[ EdgeList @ CycleGraph[ 8 ] ] },
      SeedRandom[ 628 ];
      With[ { reference = RandomInteger[ 10 ^ 9, 4 ] },
        SeedRandom[ 628 ];
        ProtoHorizontalLift[ fib, connection, 1, { 1, 2, 3, 4, 1 } ];
        ProtoParallelTransport[ fib, connection, { 1, 2, 3, 4, 1 } ];
        ProtoHolonomy[ fib, connection, { 1, 2, 3, 4, 1 } ];
        ProtoTrivialMonodromyQ[ fib, connection ];
        RandomInteger[ 10 ^ 9, 4 ] === reference ] ] ],
  True,
  TestID -> "ProtoConnection-readers-consume-no-random-draws"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ { }, { } ], <| |> ] },
    { ProtoConnectionQ[ fib, { ProtoConnection[ { } ], unknown } ],
      ProtoTrivialMonodromyQ[ fib, { ProtoConnection[ { } ], unknown } ] } ],
  With[ { fib = ProtoFiberedGraph[ Graph[ { }, { } ], <| |> ] },
    { ProtoConnectionQ[ fib, unknown ], ProtoTrivialMonodromyQ[ fib, unknown ] } ],
  TestID -> "ProtoConnectionQ-collection-does-not-turn-undecided-members-into-False"
]

VerificationTest[
  With[ { projection = <| 1 -> "p", 2 -> "q" |> },
    Map[ graph |-> With[ { fib = ProtoFiberedGraph[ graph, projection ] },
      { Head @ RandomProtoConnection[ fib ], Head @ ProtoConnectionQ[ fib, ProtoConnection[ { } ] ] } ], {
      Graph[ { 1, 2 }, { DirectedEdge[ 1, 2 ] } ],
      Graph[ { 1, 2 }, { UndirectedEdge[ 1, 2 ] }, EdgeWeight -> { 2 } ],
      Graph[ { 1, 2 }, { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 1, 2 ] } ] } ] ],
  ConstantArray[ { RandomProtoConnection, ProtoConnectionQ }, 3 ],
  TestID -> "ProtoConnection-unsupported-graph-domains-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 6 ], vertex |-> Mod[ vertex, 3, 1 ] ],
      connection = ProtoConnection[ EdgeList @ CycleGraph[ 6 ] ] },
    { first = ProtoParallelTransport[ fib, connection, { 1, 2 } ],
      second = ProtoParallelTransport[ fib, connection, { 2, 3 } ],
      joined = ProtoParallelTransport[ fib, connection, { 1, 2, 3 } ],
      reverse = ProtoParallelTransport[ fib, connection, { 3, 2, 1 } ] },
    { ProtoConnectionQ[ fib, connection ], ProtoParallelTransport[ fib, connection, { 1 } ],
      And @@ KeyValueMap[ { source, target } |-> Lookup[ joined, Key @ source ] === Lookup[ second, Key @ target ], first ],
      And @@ KeyValueMap[ { source, target } |-> Lookup[ reverse, Key @ target ] === source, joined ],
      ProtoHorizontalLift[ fib, connection, 1, { 1, 2, 3, 1 } ],
      ProtoHolonomy[ fib, connection, { 1, 2, 3, 1 } ], ProtoTrivialMonodromyQ[ fib, connection ] } ],
  { True, <| 1 -> 1, 4 -> 4 |>, True, True, { 1, 2, 3, 4 }, Cycles[ { { 1, 2 } } ], False },
  TestID -> "ProtoConnection-general-fibered-graph-transport-and-holonomy-laws"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 3 ] } ],
      <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ],
      connection = ProtoConnection[ { UndirectedEdge[ 1, 3 ] } ] },
    { ProtoConnectionQ[ fib, connection ], RandomProtoConnection[ fib, All ],
      Head @ ProtoHorizontalLift[ fib, connection, 1, { "p", "q" } ],
      Head @ ProtoParallelTransport[ fib, connection, { "p", "q" } ] } ],
  { False, { }, ProtoHorizontalLift, ProtoParallelTransport },
  TestID -> "ProtoConnection-general-fibered-graph-still-requires-complete-matchings"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], vertex |-> Mod[ vertex, 4, 1 ] ],
      connection = ProtoConnection[ EdgeList @ CycleGraph[ 8 ] ] },
    { ProtoTrivialMonodromyQ[ fib, connection ], ProtoTrivialMonodromyQ[ fib, ProtoConnection[ { } ] ], ProtoTrivialMonodromyQ[ fib, { } ] } ],
  { False, False, False },
  TestID -> "ProtoTrivialMonodromyQ-negative-cases"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ GraphProduct[ CompleteGraph[ 2 ], CycleGraph[ 4 ], "Cartesian" ], Last ] },
    { connection = RandomProtoConnection[ fib, "NextVertexFunction" -> Identity, RandomSeeding -> 7 ] },
    { ProtoTrivialMonodromyQ[ fib, connection ], ProtoTrivialMonodromyQ[ fib, { connection, connection } ] } ],
  { True, True },
  TestID -> "ProtoTrivialMonodromyQ-positive-and-list-cases"
]

VerificationTest[
  ProtoTrivialMonodromyQ[ unknown, ProtoConnection[ { } ] ],
  ProtoTrivialMonodromyQ[ unknown, ProtoConnection[ { } ] ],
  TestID -> "ProtoTrivialMonodromyQ-leaves-unsupported-contexts-unevaluated"
]

EndTestSection[ ]
