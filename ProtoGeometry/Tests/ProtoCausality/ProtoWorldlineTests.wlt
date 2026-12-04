BeginTestSection["ProtoWorldline"]

Needs[ "ProtoGeometry`" ]

$twoSource = Graph[ { 1 -> 3, 2 -> 4, 3 -> 4, 4 -> 5 } ];

$diamond = Graph[ Flatten @ Table[
  Select[ { { i, j } -> { i + 1, j }, { i, j } -> { i, j + 1 } }, Max @ Last @ # <= 3 & ],
  { i, 0, 3 }, { j, 0, 3 } ] ];

$cylinder = Graph[ Flatten @ Table[
  { { k, t } -> { k, t + 1 }, { k, t } -> { Mod[ k + 1, 3 ], t + 1 } },
  { k, 0, 2 }, { t, 0, 2 } ] ];

$shortcut = Graph[ { 1 -> 2, 2 -> 3, 3 -> 4, 1 -> 5, 5 -> 4, 1 -> 3 } ];

$comparablePairs = g |-> Select[ Tuples[ VertexList @ g, 2 ], pair |-> MemberQ[ VertexOutComponent[ g, { First @ pair } ], Last @ pair ] ];

$paths = { g, p, q } |-> If[ p === q, { { p } }, FindPath[ g, p, q, Infinity, All ] ];

$saturatedQ = { g, path } |-> AllTrue[ Partition[ path, 2, 1 ], pair |-> FindPath[ g, First @ pair, Last @ pair, { 2, Infinity } ] === { } ];

$sourceSinkPaths = g |-> Catenate @ Catenate @ Outer[ $paths[ g, #1, #2 ] &,
  Pick[ VertexList @ g, VertexInDegree @ g, 0 ], Pick[ VertexList @ g, VertexOutDegree @ g, 0 ], 1 ];

$worldlineQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  Sort @ RandomProtoWorldline[ g, ProtoWorldline @@ pair, All ] === Sort @ Select[ $paths[ g, First @ pair, Last @ pair ], path |-> $saturatedQ[ g, path ] ] ];

$containsGeodesicsQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  With[ { worldlines = RandomProtoWorldline[ g, ProtoWorldline @@ pair, All ] },
    SubsetQ[ worldlines, RandomProtoTimelikeGeodesic[ g, ProtoTimelikeGeodesic @@ pair, All ] ] && ProtoWorldlineQ[ g, worldlines ] &&
      ProtoMeasurement[ g, ProtoWorldline @@ pair, "Cardinality" ] == Length @ worldlines ] ];

$lengthQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  ProtoMeasurement[ g, ProtoWorldline @@ pair, "Length" ] ===
    Replace[ Union[ Length /@ RandomProtoWorldline[ g, ProtoWorldline @@ pair, All ] - 1 ], { one_ } :> one ] ];

$inextendibleQ = g |-> Sort @ RandomProtoWorldline[ g, All ] === Sort @ Select[ $sourceSinkPaths @ g, path |-> $saturatedQ[ g, path ] ];

VerificationTest[ $worldlineQ[ $diamond ], True, TestID -> "ProtoWorldline-Diamond-members-are-saturated-paths" ]

VerificationTest[ $worldlineQ[ $shortcut ], True, TestID -> "ProtoWorldline-Shortcut-members-are-saturated-paths" ]

VerificationTest[ $containsGeodesicsQ[ $diamond ], True, TestID -> "ProtoWorldline-Diamond-contains-timelike-geodesics" ]

VerificationTest[ $containsGeodesicsQ[ $shortcut ], True, TestID -> "ProtoWorldline-Shortcut-contains-timelike-geodesics" ]

VerificationTest[ $lengthQ[ $shortcut ], True, TestID -> "ProtoWorldline-Shortcut-length-is-member-lengths" ]

VerificationTest[ ProtoMeasurement[ $shortcut, ProtoWorldline[ 1, 4 ], "Length" ], { 2, 3 }, TestID -> "ProtoWorldline-Shortcut-two-proper-times" ]

VerificationTest[ $inextendibleQ[ $twoSource ], True, TestID -> "ProtoWorldline-TwoSource-inextendible-saturated-chains" ]

VerificationTest[ $inextendibleQ[ $cylinder ], True, TestID -> "ProtoWorldline-Cylinder-inextendible-saturated-chains" ]

VerificationTest[
  { ProtoChainQ[ $shortcut, { 1, 3, 4 } ], ProtoWorldlineQ[ $shortcut, { 1, 3, 4 } ],
    ProtoChainQ[ $diamond, { { 0, 0 }, { 1, 1 } } ], ProtoWorldlineQ[ $diamond, { { 0, 0 }, { 1, 1 } } ] },
  { True, False, True, False },
  TestID -> "ProtoWorldlineQ-Shortcut-Diamond-rejects-unsaturated-chain"
]

VerificationTest[
  With[ { g = Graph[ { 1 -> 2, 1 -> 3, 2 -> 4, 3 -> 5, 3 -> 6, 4 -> 7, 5 -> 7, 6 -> 7 } ] },
    BlockRandom[ SeedRandom[ 3 ];
      Abs[ Count[ Table[ RandomProtoWorldline[ g, 1, 7, RandomSeeding -> None ], 1500 ], { 1, 2, 4, 7 } ] / 1500. - 1 / 3 ] < 0.04 ] ],
  True,
  TestID -> "RandomProtoWorldline-Branching-uniform-over-members"
]

EndTestSection[]
