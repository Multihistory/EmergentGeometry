BeginTestSection["ProtoCausalDiamond"]

Needs[ "ProtoGeometry`" ]

$twoSource = Graph[ { 1 -> 3, 2 -> 4, 3 -> 4, 4 -> 5 } ];

$diamond = Graph[ Flatten @ Table[
  Select[ { { i, j } -> { i + 1, j }, { i, j } -> { i, j + 1 } }, Max @ Last @ # <= 3 & ],
  { i, 0, 3 }, { j, 0, 3 } ] ];

$cylinder = Graph[ Flatten @ Table[
  { { k, t } -> { k, t + 1 }, { k, t } -> { Mod[ k + 1, 3 ], t + 1 } },
  { k, 0, 2 }, { t, 0, 2 } ] ];

$fixtures = <| "TwoSource" -> $twoSource, "Diamond" -> $diamond, "Cylinder" -> $cylinder |>;

$comparablePairs = g |-> Select[ Tuples[ VertexList @ g, 2 ], pair |-> MemberQ[ VertexOutComponent[ g, { First @ pair } ], Last @ pair ] ];

$between = { g, u, w } |-> Intersection[ VertexOutComponent[ g, { u } ], VertexInComponent[ g, { w } ] ];

$convexQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  With[ { diamond = Keys @ ProtoMeasurement[ g, ProtoCausalDiamond[ First @ pair, Last @ pair ], "VertexDensity" ] },
    AllTrue[ Tuples[ diamond, 2 ], uw |-> SubsetQ[ diamond, $between[ g, First @ uw, Last @ uw ] ] ] ] ];

$intersectionQ = g |-> AllTrue[ Tuples[ VertexList @ g, 2 ], pair |->
  Keys @ ProtoMeasurement[ g, ProtoCausalDiamond[ First @ pair, Last @ pair ], "VertexDensity" ] ===
    Intersection[ Keys @ ProtoMeasurement[ g, ProtoCausalFuture[ First @ pair ], "VertexDensity" ], Keys @ ProtoMeasurement[ g, ProtoCausalPast[ Last @ pair ], "VertexDensity" ] ] ];

$diamondQAcceptsQ = g |-> AllTrue[ $comparablePairs @ g, pair |-> ProtoCausalDiamondQ[ g, Keys @ ProtoMeasurement[ g, ProtoCausalDiamond[ First @ pair, Last @ pair ], "VertexDensity" ] ] ];

$chainHullQ = { g, p, q } |-> AllTrue[ FindPath[ g, p, q, Infinity, All ], chain |->
  ProtoMeasurement[ g, ProtoCausalDiamond[ chain ], "VertexDensity" ] === ProtoMeasurement[ g, ProtoCausalDiamond[ p, q ], "VertexDensity" ] ];

VerificationTest[ $convexQ[ $twoSource ], True, TestID -> "ProtoCausalDiamond-TwoSource-convex" ]

VerificationTest[ $convexQ[ $diamond ], True, TestID -> "ProtoCausalDiamond-Diamond-convex" ]

VerificationTest[ $convexQ[ $cylinder ], True, TestID -> "ProtoCausalDiamond-Cylinder-convex" ]

VerificationTest[ $intersectionQ[ $twoSource ], True, TestID -> "ProtoCausalDiamond-TwoSource-intersection-of-cones" ]

VerificationTest[ $intersectionQ[ $diamond ], True, TestID -> "ProtoCausalDiamond-Diamond-intersection-of-cones" ]

VerificationTest[ $intersectionQ[ $cylinder ], True, TestID -> "ProtoCausalDiamond-Cylinder-intersection-of-cones" ]

VerificationTest[
  AllTrue[ Tuples[ Tuples[ { Range[ 0, 3 ], Range[ 0, 3 ] } ], 2 ], pair |->
    With[ { span = Last @ pair - First @ pair },
      ProtoMeasurement[ $diamond, ProtoCausalDiamond @@ pair, "CountingMeasure" ] ==
        If[ AllTrue[ span, NonNegative ], Times @@ ( span + 1 ), 0 ] ] ],
  True,
  TestID -> "ProtoCausalDiamond-Diamond-volume-is-rectangle"
]

VerificationTest[ AllTrue[ $fixtures, $diamondQAcceptsQ ], True, TestID -> "ProtoCausalDiamondQ-All-accepts-sampled-diamonds" ]

VerificationTest[ ProtoCausalDiamondQ[ $diamond, { { 0, 0 }, { 3, 3 } } ], False, TestID -> "ProtoCausalDiamondQ-Diamond-hollow-pair-rejected" ]

VerificationTest[ ProtoCausalDiamondQ[ $twoSource, { 1, 2, 4 } ], False, TestID -> "ProtoCausalDiamondQ-TwoSource-two-minima-rejected" ]

VerificationTest[ $chainHullQ[ $diamond, { 0, 0 }, { 3, 3 } ], True, TestID -> "ProtoCausalDiamond-Diamond-worldline-hull-is-endpoint-diamond" ]

VerificationTest[ $chainHullQ[ $cylinder, { 0, 0 }, { 0, 3 } ], True, TestID -> "ProtoCausalDiamond-Cylinder-worldline-hull-is-endpoint-diamond" ]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $comparablePairs @ g, pair |->
    With[ { diamond = ProtoCausalDiamond @@ pair },
      ProtoMemberQ[ g, diamond, Reverse @ Keys @ ProtoMeasurement[ g, diamond, "VertexDensity" ] ] &&
        ProtoMeasurement[ g, diamond, "Cardinality" ] == 1 ] ] ],
  True,
  TestID -> "ProtoCausalDiamond-All-single-member-is-the-support"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $comparablePairs @ g, pair |->
    With[ { support = Keys @ ProtoMeasurement[ g, ProtoCausalDiamond @@ pair, "VertexDensity" ] },
      { points = RandomProtoPoint[ g, ProtoCausalDiamond @@ pair, Min[ 3, Length @ support ] ] },
      Length @ points == Min[ 3, Length @ support ] && DuplicateFreeQ @ points && SubsetQ[ support, points ] ] ] ],
  True,
  TestID -> "ProtoCausalDiamond-All-random-points-are-distinct-events-of-the-support"
]

EndTestSection[]
