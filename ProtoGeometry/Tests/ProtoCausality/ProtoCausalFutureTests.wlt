BeginTestSection["ProtoCausalFuture"]

Needs[ "ProtoGeometry`" ]

$twoSource = Graph[ { 1 -> 3, 2 -> 4, 3 -> 4, 4 -> 5 } ];

$diamond = Graph[ Flatten @ Table[
  Select[ { { i, j } -> { i + 1, j }, { i, j } -> { i, j + 1 } }, Max @ Last @ # <= 3 & ],
  { i, 0, 3 }, { j, 0, 3 } ] ];

$cylinder = Graph[ Flatten @ Table[
  { { k, t } -> { k, t + 1 }, { k, t } -> { Mod[ k + 1, 3 ], t + 1 } },
  { k, 0, 2 }, { t, 0, 2 } ] ];

$fixtures = <| "TwoSource" -> $twoSource, "Diamond" -> $diamond, "Cylinder" -> $cylinder |>;

$tau = { g, v, e } |-> Max[ Length /@ FindPath[ g, v, e, Infinity, All ] ] - 1;

$upSetQ = g |-> AllTrue[ VertexList @ g, v |->
  With[ { cone = Keys @ ProtoMeasurement[ g, ProtoCausalFuture[ v ], "VertexDensity" ] },
    MemberQ[ cone, v ] && SubsetQ[ cone, Catenate[ VertexOutComponent[ g, { # }, 1 ] & /@ cone ] ] ] ];

$downSetQ = g |-> AllTrue[ VertexList @ g, v |->
  With[ { cone = Keys @ ProtoMeasurement[ g, ProtoCausalPast[ v ], "VertexDensity" ] },
    MemberQ[ cone, v ] && SubsetQ[ cone, Catenate[ VertexInComponent[ g, { # }, 1 ] & /@ cone ] ] ] ];

$futureCutQ = g |-> AllTrue[ VertexList @ g, v |->
  With[ { future = VertexOutComponent[ g, { v } ] },
    AllTrue[ Range[ 0, VertexCount @ g ], t |->
      Keys @ ProtoMeasurement[ g, ProtoCausalFuture[ v, t ], "VertexDensity" ] ===
        Sort @ Select[ future, e |-> $tau[ g, v, e ] <= t ] ] ] ];

$pastCutQ = g |-> AllTrue[ VertexList @ g, v |->
  With[ { past = VertexInComponent[ g, { v } ] },
    AllTrue[ Range[ 0, VertexCount @ g ], t |->
      Keys @ ProtoMeasurement[ g, ProtoCausalPast[ v, t ], "VertexDensity" ] ===
        Sort @ Select[ past, e |-> $tau[ g, e, v ] <= t ] ] ] ];

$subgraphQ = g |-> AllTrue[ VertexList @ g, v |->
  IsomorphicGraphQ[ ProtoMeasurement[ g, ProtoCausalFuture[ v ], "Subgraph" ], VertexOutComponentGraph[ g, { v } ] ] &&
    ProtoMeasurement[ g, ProtoCausalFuture[ v ], "CountingMeasure" ] == VertexCount @ VertexOutComponentGraph[ g, { v } ] ];

$randomPointsQ = { g, head } |-> With[ { support = Keys @ ProtoMeasurement[ g, head, "VertexDensity" ] },
  { points = RandomProtoPoint[ g, head, Min[ 3, Length @ support ] ] },
  Length @ points == Min[ 3, Length @ support ] && DuplicateFreeQ @ points && SubsetQ[ support, points ] &&
    ProtoMeasurement[ g, head, "Cardinality" ] == 1 ];

VerificationTest[ $upSetQ[ $twoSource ], True, TestID -> "ProtoCausalFuture-TwoSource-up-set-containing-v" ]

VerificationTest[ $upSetQ[ $diamond ], True, TestID -> "ProtoCausalFuture-Diamond-up-set-containing-v" ]

VerificationTest[ $upSetQ[ $cylinder ], True, TestID -> "ProtoCausalFuture-Cylinder-up-set-containing-v" ]

VerificationTest[ $downSetQ[ $twoSource ], True, TestID -> "ProtoCausalPast-TwoSource-down-set-containing-v" ]

VerificationTest[ $downSetQ[ $diamond ], True, TestID -> "ProtoCausalPast-Diamond-down-set-containing-v" ]

VerificationTest[ $downSetQ[ $cylinder ], True, TestID -> "ProtoCausalPast-Cylinder-down-set-containing-v" ]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ VertexList @ g, v |-> ProtoCausalFutureQ[ g, Keys @ ProtoMeasurement[ g, ProtoCausalFuture[ v ], "VertexDensity" ] ] ] ],
  True,
  TestID -> "ProtoCausalFutureQ-All-accepts-sampled-futures"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ VertexList @ g, v |-> ProtoCausalPastQ[ g, Keys @ ProtoMeasurement[ g, ProtoCausalPast[ v ], "VertexDensity" ] ] ] ],
  True,
  TestID -> "ProtoCausalPastQ-All-accepts-sampled-pasts"
]

VerificationTest[ ProtoCausalFutureQ[ $twoSource, { 1, 2 } ], False, TestID -> "ProtoCausalFutureQ-TwoSource-two-sources-rejected" ]

VerificationTest[ ProtoCausalPastQ[ $twoSource, { 1, 2 } ], False, TestID -> "ProtoCausalPastQ-TwoSource-two-sources-rejected" ]

VerificationTest[
  Keys @ ProtoMeasurement[ $twoSource, ProtoCausalFuture[ { 1, 2 } ], "VertexDensity" ] === Union[ VertexOutComponent[ $twoSource, { 1 } ], VertexOutComponent[ $twoSource, { 2 } ] ],
  True,
  TestID -> "ProtoCausalFuture-TwoSource-set-anchor-is-union"
]

VerificationTest[ $futureCutQ[ $twoSource ], True, TestID -> "ProtoCausalFuture-TwoSource-proper-time-cut" ]

VerificationTest[ $futureCutQ[ $diamond ], True, TestID -> "ProtoCausalFuture-Diamond-proper-time-cut" ]

VerificationTest[ $futureCutQ[ $cylinder ], True, TestID -> "ProtoCausalFuture-Cylinder-proper-time-cut" ]

VerificationTest[ $pastCutQ[ $diamond ], True, TestID -> "ProtoCausalPast-Diamond-proper-time-cut" ]

VerificationTest[
  AllTrue[ VertexList @ $diamond, v |->
    AllTrue[ Range[ 0, 6 ], t |->
      AllTrue[ Keys @ ProtoMeasurement[ $diamond, ProtoCausalFuture[ v, t ], "VertexDensity" ],
        e |-> CausalHeight[ ProtoMeasurement[ $diamond, ProtoCausalFuture[ v ], "Subgraph" ] ][ e ] <= t ] ] ],
  True,
  TestID -> "ProtoCausalFuture-Diamond-cut-causal-height-bounded"
]

VerificationTest[
  AllTrue[ Tuples[ { Range[ 0, 3 ], Range[ 0, 3 ] } ], v |-> Length @ Keys @ ProtoMeasurement[ $diamond, ProtoCausalFuture[ v ], "VertexDensity" ] == ( 4 - First @ v ) ( 4 - Last @ v ) ],
  True,
  TestID -> "ProtoCausalFuture-Diamond-volume-is-rectangle"
]

VerificationTest[ $subgraphQ[ $twoSource ], True, TestID -> "ProtoCausalFuture-TwoSource-subgraph-and-counting-measure" ]

VerificationTest[ $subgraphQ[ $diamond ], True, TestID -> "ProtoCausalFuture-Diamond-subgraph-and-counting-measure" ]

VerificationTest[ $subgraphQ[ $cylinder ], True, TestID -> "ProtoCausalFuture-Cylinder-subgraph-and-counting-measure" ]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ VertexList @ g, v |->
    ProtoMemberQ[ g, ProtoCausalFuture[ v ], Reverse @ Keys @ ProtoMeasurement[ g, ProtoCausalFuture[ v ], "VertexDensity" ] ] &&
      ! ProtoMemberQ[ g, ProtoCausalFuture[ v ], Most @ Keys @ ProtoMeasurement[ g, ProtoCausalFuture[ v ], "VertexDensity" ] ] ] ],
  True,
  TestID -> "ProtoCausalFuture-All-member-is-the-support"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ VertexList @ g, v |-> $randomPointsQ[ g, ProtoCausalFuture[ v ] ] ] ],
  True,
  TestID -> "ProtoCausalFuture-All-random-points-are-distinct-events-of-the-support"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ VertexList @ g, v |-> $randomPointsQ[ g, ProtoCausalPast[ v ] ] ] ],
  True,
  TestID -> "ProtoCausalPast-All-random-points-are-distinct-events-of-the-support"
]

VerificationTest[
  AllTrue[ VertexList @ $diamond, v |->
    With[ { reading = ProtoMeasurement[ $diamond, ProtoCausalFuture[ v ], All ] },
      reading[ "CountingMeasure" ] == Total @ reading[ "VertexDensity" ] &&
        Sort @ Keys @ reading[ "EdgeDensity" ] === Sort @ EdgeList @ reading[ "Subgraph" ] ] ],
  True,
  TestID -> "ProtoCausalFuture-Diamond-readings-agree"
]

EndTestSection[]
