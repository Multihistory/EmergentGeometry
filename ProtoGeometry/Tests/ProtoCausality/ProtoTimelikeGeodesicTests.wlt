BeginTestSection["ProtoTimelikeGeodesic"]

Needs[ "ProtoGeometry`" ]

$twoSource = Graph[ { 1 -> 3, 2 -> 4, 3 -> 4, 4 -> 5 } ];

$diamond = Graph[ Flatten @ Table[
  Select[ { { i, j } -> { i + 1, j }, { i, j } -> { i, j + 1 } }, Max @ Last @ # <= 3 & ],
  { i, 0, 3 }, { j, 0, 3 } ] ];

$cylinder = Graph[ Flatten @ Table[
  { { k, t } -> { k, t + 1 }, { k, t } -> { Mod[ k + 1, 3 ], t + 1 } },
  { k, 0, 2 }, { t, 0, 2 } ] ];

$shortcut = Graph[ { 1 -> 2, 2 -> 3, 3 -> 4, 1 -> 5, 5 -> 4, 1 -> 3 } ];

$lattice = Graph[ Flatten @ Table[
  Select[ { { i, j } -> { i + 1, j }, { i, j } -> { i, j + 1 } }, Max @ Last @ # <= 4 & ],
  { i, 0, 4 }, { j, 0, 4 } ] ];

$knots = { { 0, 0 }, { 2, 1 }, { 4, 4 } };

$cuts = { g, knots } |-> Accumulate @ Prepend[ ProtoMeasurement[ g, ProtoTimelikeGeodesic @@ #, "Length" ] & /@ Partition[ knots, 2, 1 ], 1 ];

$polylineQ = { g, knots } |-> With[ { members = RandomProtoTimelikeGeodesic[ g, ProtoTimelikeGeodesic @@ knots, All ], cuts = $cuts[ g, knots ] },
  ProtoMeasurement[ g, ProtoTimelikeGeodesic @@ knots, "Cardinality" ] == Length @ members ==
      Times @@ ( ProtoMeasurement[ g, ProtoTimelikeGeodesic @@ #, "Cardinality" ] & /@ Partition[ knots, 2, 1 ] ) &&
    ProtoMeasurement[ g, ProtoTimelikeGeodesic @@ knots, "Length" ] == Total[ ProtoMeasurement[ g, ProtoTimelikeGeodesic @@ #, "Length" ] & /@ Partition[ knots, 2, 1 ] ] &&
    AllTrue[ members, m |-> m[[ cuts ]] === knots && ProtoChainQ[ g, m ] && ProtoWorldlineQ[ g, m ] &&
      AllTrue[ Range[ Length @ knots - 1 ], i |-> ProtoTimelikeGeodesicQ[ g, Take[ m, { cuts[[ i ]], cuts[[ i + 1 ]] } ] ] ] ] ];

$fromQ = { g, p } |-> With[ { members = RandomProtoTimelikeGeodesic[ g, ProtoTimelikeGeodesic[ p ], All ], future = VertexOutComponent[ g, { p } ] },
  { height = Max[ ProtoMeasurement[ g, ProtoTimelikeGeodesic[ p, # ], "Length" ] & /@ future ] },
  ProtoMeasurement[ g, ProtoTimelikeGeodesic[ p ], "Length" ] == height &&
    ProtoMeasurement[ g, ProtoTimelikeGeodesic[ p ], "Cardinality" ] == Length @ members &&
    Sort @ members === Sort @ Catenate[ Select[ $longestPaths[ g, p, # ], Length @ # == height + 1 & ] & /@ future ] &&
    ProtoTimelikeGeodesicQ[ g, members ] ];

$comparablePairs = g |-> Select[ Tuples[ VertexList @ g, 2 ], pair |-> MemberQ[ VertexOutComponent[ g, { First @ pair } ], Last @ pair ] ];

$paths = { g, p, q } |-> If[ p === q, { { p } }, FindPath[ g, p, q, Infinity, All ] ];

$longestPaths = { g, p, q } |-> With[ { paths = $paths[ g, p, q ] }, Select[ paths, Length @ # == Max[ Length /@ paths ] & ] ];

$sourceSinkPaths = g |-> Catenate @ Catenate @ Outer[ $paths[ g, #1, #2 ] &,
  Pick[ VertexList @ g, VertexInDegree @ g, 0 ], Pick[ VertexList @ g, VertexOutDegree @ g, 0 ], 1 ];

$negatedDistance = { g, p, q } |-> - GraphDistance[ Graph[ g, EdgeWeight -> ConstantArray[ -1, EdgeCount @ g ] ], p, q ];

$cardinalityQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  ProtoMeasurement[ g, ProtoTimelikeGeodesic @@ pair, "Cardinality" ] == Length @ RandomProtoTimelikeGeodesic[ g, ProtoTimelikeGeodesic @@ pair, All ] ];

$longestQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  Sort @ RandomProtoTimelikeGeodesic[ g, ProtoTimelikeGeodesic @@ pair, All ] === Sort @ $longestPaths[ g, First @ pair, Last @ pair ] ];

$membersQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  With[ { members = RandomProtoTimelikeGeodesic[ g, ProtoTimelikeGeodesic @@ pair, All ], length = ProtoMeasurement[ g, ProtoTimelikeGeodesic @@ pair, "Length" ] },
    AllTrue[ members, m |-> ProtoChainQ[ g, m ] && Length @ m - 1 == length ] && ProtoTimelikeGeodesicQ[ g, members ] ] ];

$lengthQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  ProtoMeasurement[ g, ProtoTimelikeGeodesic @@ pair, "Length" ] == $negatedDistance[ g, First @ pair, Last @ pair ] ];

$globalQ = g |-> With[ { height = Max @ CausalHeight @ g },
  ProtoMeasurement[ g, ProtoTimelikeGeodesic[ ], "Length" ] == height &&
    Sort @ RandomProtoTimelikeGeodesic[ g, All ] === Sort @ Select[ $sourceSinkPaths @ g, Length @ # - 1 == height & ] ];

$memberQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  With[ { geodesics = RandomProtoTimelikeGeodesic[ g, ProtoTimelikeGeodesic @@ pair, All ] },
    AllTrue[ RandomProtoWorldline[ g, ProtoWorldline @@ pair, All ],
      path |-> ProtoMemberQ[ g, ProtoTimelikeGeodesic @@ pair, path ] === MemberQ[ geodesics, path ] ] ] ];

VerificationTest[ $cardinalityQ[ $twoSource ], True, TestID -> "ProtoTimelikeGeodesic-TwoSource-cardinality-counts-members" ]

VerificationTest[ $cardinalityQ[ $diamond ], True, TestID -> "ProtoTimelikeGeodesic-Diamond-cardinality-counts-members" ]

VerificationTest[ $cardinalityQ[ $cylinder ], True, TestID -> "ProtoTimelikeGeodesic-Cylinder-cardinality-counts-members" ]

VerificationTest[ $longestQ[ $diamond ], True, TestID -> "ProtoTimelikeGeodesic-Diamond-members-are-longest-paths" ]

VerificationTest[ $longestQ[ $cylinder ], True, TestID -> "ProtoTimelikeGeodesic-Cylinder-members-are-longest-paths" ]

VerificationTest[ $longestQ[ $shortcut ], True, TestID -> "ProtoTimelikeGeodesic-Shortcut-members-are-longest-paths" ]

VerificationTest[ $membersQ[ $twoSource ], True, TestID -> "ProtoTimelikeGeodesic-TwoSource-members-are-chains-of-length" ]

VerificationTest[ $membersQ[ $diamond ], True, TestID -> "ProtoTimelikeGeodesic-Diamond-members-are-chains-of-length" ]

VerificationTest[ $membersQ[ $cylinder ], True, TestID -> "ProtoTimelikeGeodesic-Cylinder-members-are-chains-of-length" ]

VerificationTest[ $lengthQ[ $diamond ], True, TestID -> "ProtoTimelikeGeodesic-Diamond-length-is-negated-weighted-distance" ]

VerificationTest[ $lengthQ[ $cylinder ], True, TestID -> "ProtoTimelikeGeodesic-Cylinder-length-is-negated-weighted-distance" ]

VerificationTest[ $lengthQ[ $shortcut ], True, TestID -> "ProtoTimelikeGeodesic-Shortcut-length-is-negated-weighted-distance" ]

VerificationTest[
  ProtoMeasurement[ $diamond, ProtoTimelikeGeodesic[ { 0, 0 }, { 3, 3 } ], "Cardinality" ],
  Binomial[ 2 3, 3 ],
  TestID -> "ProtoTimelikeGeodesic-Diamond-corner-to-corner-central-binomial"
]

VerificationTest[
  AllTrue[ $comparablePairs @ $diamond, pair |->
    ProtoMeasurement[ $diamond, ProtoTimelikeGeodesic @@ pair, "Cardinality" ] == Binomial[ Total[ Last @ pair - First @ pair ], First[ Last @ pair - First @ pair ] ] ],
  True,
  TestID -> "ProtoTimelikeGeodesic-Diamond-cardinality-binomial"
]

VerificationTest[ $globalQ[ $twoSource ], True, TestID -> "ProtoTimelikeGeodesic-TwoSource-global-longest-chains" ]

VerificationTest[ $globalQ[ $cylinder ], True, TestID -> "ProtoTimelikeGeodesic-Cylinder-global-longest-chains" ]

VerificationTest[ $globalQ[ $shortcut ], True, TestID -> "ProtoTimelikeGeodesic-Shortcut-global-longest-chains" ]

VerificationTest[
  { ProtoWorldlineQ[ $shortcut, { 1, 5, 4 } ], ProtoTimelikeGeodesicQ[ $shortcut, { 1, 5, 4 } ], ProtoChainQ[ $twoSource, { 1, 2 } ], ProtoChainQ[ $twoSource, { 3, 1 } ] },
  { True, False, False, False },
  TestID -> "ProtoTimelikeGeodesicQ-Shortcut-rejects-short-observer"
]

VerificationTest[ $memberQ[ $diamond ], True, TestID -> "ProtoTimelikeGeodesic-Diamond-ProtoMemberQ-agrees-with-sampler" ]

VerificationTest[ $memberQ[ $shortcut ], True, TestID -> "ProtoTimelikeGeodesic-Shortcut-ProtoMemberQ-agrees-with-sampler" ]

VerificationTest[
  With[ { all = RandomProtoTimelikeGeodesic[ $diamond, ProtoTimelikeGeodesic[ { 0, 0 }, { 3, 3 } ], All ] },
    { Length @ ( SeedRandom[ 2 ]; RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 7 ] ),
      Length @ DeleteDuplicates @ ( SeedRandom[ 2 ]; RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 7 ] ),
      SubsetQ[ all, ( SeedRandom[ 2 ]; RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 7 ] ) ],
      RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 21 ],
      Length @ RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, UpTo[ 30 ] ],
      MemberQ[ all, ( SeedRandom[ 2 ]; RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 } ] ) ],
      RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 3, "NextVertexFunction" -> Identity ] === Take[ Sort @ all, 3 ] } ],
  { 7, 7, True, { }, 20, True, True },
  TestID -> "RandomProtoTimelikeGeodesic-Diamond-count-contract"
]

VerificationTest[
  RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 3, RandomSeeding -> 1 ] === RandomProtoTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 3, RandomSeeding -> 1 ],
  True,
  TestID -> "RandomProtoTimelikeGeodesic-Diamond-reproducible"
]

VerificationTest[
  Values @ ProtoMeasurement[ $lattice, ProtoTimelikeGeodesic @@ $knots, { "Cardinality", "Length" } ],
  { Binomial[ 3, 1 ] Binomial[ 5, 2 ], 3 + 5 },
  TestID -> "ProtoTimelikeGeodesic-Lattice-polyline-product-cardinality-and-summed-length"
]

VerificationTest[ $polylineQ[ $lattice, $knots ], True, TestID -> "ProtoTimelikeGeodesic-Lattice-polyline-members-concatenate-leg-geodesics" ]

VerificationTest[
  $polylineQ[ $lattice, { { 0, 0 }, { 1, 1 }, { 2, 1 }, { 4, 4 } } ] && $polylineQ[ $cylinder, { { 0, 0 }, { 1, 1 }, { 1, 3 } } ] && $polylineQ[ $shortcut, { 1, 3, 4 } ],
  True,
  TestID -> "ProtoTimelikeGeodesic-Lattice-Cylinder-Shortcut-polyline-members-concatenate-leg-geodesics"
]

VerificationTest[
  With[ { members = RandomProtoTimelikeGeodesic[ $lattice, ProtoTimelikeGeodesic @@ $knots, All ] },
    AllTrue[ RandomProtoWorldline[ $lattice, ProtoWorldline[ { 0, 0 }, { 4, 4 } ], All ],
      path |-> ProtoMemberQ[ $lattice, ProtoTimelikeGeodesic @@ $knots, path ] === MemberQ[ members, path ] ] ],
  True,
  TestID -> "ProtoTimelikeGeodesic-Lattice-polyline-ProtoMemberQ-agrees-with-sampler"
]

VerificationTest[
  With[ { bad = ProtoTimelikeGeodesic[ { 0, 0 }, { 4, 4 }, { 2, 1 } ] },
    { RandomProtoTimelikeGeodesic[ $lattice, bad, All ], RandomProtoTimelikeGeodesic[ $lattice, bad ], ProtoMeasurement[ $lattice, bad, "Cardinality" ] } ],
  { { }, { }, 0 },
  TestID -> "ProtoTimelikeGeodesic-Lattice-non-monotone-knots-empty-family"
]

VerificationTest[
  With[ { members = RandomProtoTimelikeGeodesic[ $lattice, ProtoTimelikeGeodesic[ { 1, 1 } ], All ] },
    { Length @ members, Union[ Last /@ members ], Union[ Length /@ members ] - 1, ProtoMeasurement[ $lattice, ProtoTimelikeGeodesic[ { 1, 1 } ], "Length" ] } ],
  { 20, { { 4, 4 } }, { 6 }, 6 },
  TestID -> "ProtoTimelikeGeodesic-Lattice-from-event-twenty-longest-chains-to-the-top"
]

VerificationTest[
  $fromQ[ $lattice, { 1, 1 } ] && $fromQ[ $cylinder, { 0, 0 } ] && $fromQ[ $shortcut, 1 ] && $fromQ[ $twoSource, 1 ] &&
    $fromQ[ Graph[ { 1 -> 2, 2 -> 3, 1 -> 4, 4 -> 5, 1 -> 6 } ], 1 ],
  True,
  TestID -> "ProtoTimelikeGeodesic-Lattice-Cylinder-Shortcut-TwoSource-Branching-from-event-longest-chains"
]

VerificationTest[
  { RandomProtoTimelikeGeodesic[ $twoSource, ProtoTimelikeGeodesic[ 2 ], All ], RandomProtoTimelikeGeodesic[ $twoSource, ProtoTimelikeGeodesic[ 5 ], All ] },
  { { { 2, 4, 5 } }, { { 5 } } },
  TestID -> "ProtoTimelikeGeodesic-TwoSource-from-event-literal"
]

VerificationTest[
  With[ { members = RandomProtoTimelikeGeodesic[ $lattice, ProtoTimelikeGeodesic[ { 1, 1 } ], All ] },
    AllTrue[ members, ProtoMemberQ[ $lattice, ProtoTimelikeGeodesic[ { 1, 1 } ], # ] & ] &&
      ! ProtoMemberQ[ $lattice, ProtoTimelikeGeodesic[ { 1, 1 } ], { { 1, 1 }, { 2, 1 }, { 3, 1 } } ] ],
  True,
  TestID -> "ProtoTimelikeGeodesic-Lattice-from-event-ProtoMemberQ-agrees-with-sampler"
]

EndTestSection[]
