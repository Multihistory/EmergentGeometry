BeginTestSection["ArcheTimelikeGeodesic"]

Needs[ "ArcheGeometry`" ]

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

$cuts = { g, knots } |-> Accumulate @ Prepend[ ArcheMeasurement[ g, ArcheTimelikeGeodesic @@ #, "Length" ] & /@ Partition[ knots, 2, 1 ], 1 ];

$polylineQ = { g, knots } |-> With[ { members = RandomArcheTimelikeGeodesic[ g, ArcheTimelikeGeodesic @@ knots, All ], cuts = $cuts[ g, knots ] },
  ArcheMeasurement[ g, ArcheTimelikeGeodesic @@ knots, "Cardinality" ] == Length @ members ==
      Times @@ ( ArcheMeasurement[ g, ArcheTimelikeGeodesic @@ #, "Cardinality" ] & /@ Partition[ knots, 2, 1 ] ) &&
    ArcheMeasurement[ g, ArcheTimelikeGeodesic @@ knots, "Length" ] == Total[ ArcheMeasurement[ g, ArcheTimelikeGeodesic @@ #, "Length" ] & /@ Partition[ knots, 2, 1 ] ] &&
    AllTrue[ members, m |-> m[[ cuts ]] === knots && ArcheChainQ[ g, m ] && ArcheWorldlineQ[ g, m ] &&
      AllTrue[ Range[ Length @ knots - 1 ], i |-> ArcheTimelikeGeodesicQ[ g, Take[ m, { cuts[[ i ]], cuts[[ i + 1 ]] } ] ] ] ] ];

$fromQ = { g, p } |-> With[ { members = RandomArcheTimelikeGeodesic[ g, ArcheTimelikeGeodesic[ p ], All ], future = VertexOutComponent[ g, { p } ] },
  { height = Max[ ArcheMeasurement[ g, ArcheTimelikeGeodesic[ p, # ], "Length" ] & /@ future ] },
  ArcheMeasurement[ g, ArcheTimelikeGeodesic[ p ], "Length" ] == height &&
    ArcheMeasurement[ g, ArcheTimelikeGeodesic[ p ], "Cardinality" ] == Length @ members &&
    Sort @ members === Sort @ Catenate[ Select[ $longestPaths[ g, p, # ], Length @ # == height + 1 & ] & /@ future ] &&
    ArcheTimelikeGeodesicQ[ g, members ] ];

$comparablePairs = g |-> Select[ Tuples[ VertexList @ g, 2 ], pair |-> MemberQ[ VertexOutComponent[ g, { First @ pair } ], Last @ pair ] ];

$paths = { g, p, q } |-> If[ p === q, { { p } }, FindPath[ g, p, q, Infinity, All ] ];

$longestPaths = { g, p, q } |-> With[ { paths = $paths[ g, p, q ] }, Select[ paths, Length @ # == Max[ Length /@ paths ] & ] ];

$sourceSinkPaths = g |-> Catenate @ Catenate @ Outer[ $paths[ g, #1, #2 ] &,
  Pick[ VertexList @ g, VertexInDegree @ g, 0 ], Pick[ VertexList @ g, VertexOutDegree @ g, 0 ], 1 ];

$negatedDistance = { g, p, q } |-> - GraphDistance[ Graph[ g, EdgeWeight -> ConstantArray[ -1, EdgeCount @ g ] ], p, q ];

$cardinalityQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  ArcheMeasurement[ g, ArcheTimelikeGeodesic @@ pair, "Cardinality" ] == Length @ RandomArcheTimelikeGeodesic[ g, ArcheTimelikeGeodesic @@ pair, All ] ];

$longestQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  Sort @ RandomArcheTimelikeGeodesic[ g, ArcheTimelikeGeodesic @@ pair, All ] === Sort @ $longestPaths[ g, First @ pair, Last @ pair ] ];

$membersQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  With[ { members = RandomArcheTimelikeGeodesic[ g, ArcheTimelikeGeodesic @@ pair, All ], length = ArcheMeasurement[ g, ArcheTimelikeGeodesic @@ pair, "Length" ] },
    AllTrue[ members, m |-> ArcheChainQ[ g, m ] && Length @ m - 1 == length ] && ArcheTimelikeGeodesicQ[ g, members ] ] ];

$lengthQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  ArcheMeasurement[ g, ArcheTimelikeGeodesic @@ pair, "Length" ] == $negatedDistance[ g, First @ pair, Last @ pair ] ];

$globalQ = g |-> With[ { height = Max @ CausalHeight @ g },
  ArcheMeasurement[ g, ArcheTimelikeGeodesic[ ], "Length" ] == height &&
    Sort @ RandomArcheTimelikeGeodesic[ g, All ] === Sort @ Select[ $sourceSinkPaths @ g, Length @ # - 1 == height & ] ];

$memberQ = g |-> AllTrue[ $comparablePairs @ g, pair |->
  With[ { geodesics = RandomArcheTimelikeGeodesic[ g, ArcheTimelikeGeodesic @@ pair, All ] },
    AllTrue[ RandomArcheWorldline[ g, ArcheWorldline @@ pair, All ],
      path |-> ArcheMemberQ[ g, ArcheTimelikeGeodesic @@ pair, path ] === MemberQ[ geodesics, path ] ] ] ];

VerificationTest[ $cardinalityQ[ $twoSource ], True, TestID -> "ArcheTimelikeGeodesic-TwoSource-cardinality-counts-members" ]

VerificationTest[ $cardinalityQ[ $diamond ], True, TestID -> "ArcheTimelikeGeodesic-Diamond-cardinality-counts-members" ]

VerificationTest[ $cardinalityQ[ $cylinder ], True, TestID -> "ArcheTimelikeGeodesic-Cylinder-cardinality-counts-members" ]

VerificationTest[ $longestQ[ $diamond ], True, TestID -> "ArcheTimelikeGeodesic-Diamond-members-are-longest-paths" ]

VerificationTest[ $longestQ[ $cylinder ], True, TestID -> "ArcheTimelikeGeodesic-Cylinder-members-are-longest-paths" ]

VerificationTest[ $longestQ[ $shortcut ], True, TestID -> "ArcheTimelikeGeodesic-Shortcut-members-are-longest-paths" ]

VerificationTest[ $membersQ[ $twoSource ], True, TestID -> "ArcheTimelikeGeodesic-TwoSource-members-are-chains-of-length" ]

VerificationTest[ $membersQ[ $diamond ], True, TestID -> "ArcheTimelikeGeodesic-Diamond-members-are-chains-of-length" ]

VerificationTest[ $membersQ[ $cylinder ], True, TestID -> "ArcheTimelikeGeodesic-Cylinder-members-are-chains-of-length" ]

VerificationTest[ $lengthQ[ $diamond ], True, TestID -> "ArcheTimelikeGeodesic-Diamond-length-is-negated-weighted-distance" ]

VerificationTest[ $lengthQ[ $cylinder ], True, TestID -> "ArcheTimelikeGeodesic-Cylinder-length-is-negated-weighted-distance" ]

VerificationTest[ $lengthQ[ $shortcut ], True, TestID -> "ArcheTimelikeGeodesic-Shortcut-length-is-negated-weighted-distance" ]

VerificationTest[
  ArcheMeasurement[ $diamond, ArcheTimelikeGeodesic[ { 0, 0 }, { 3, 3 } ], "Cardinality" ],
  Binomial[ 2 3, 3 ],
  TestID -> "ArcheTimelikeGeodesic-Diamond-corner-to-corner-central-binomial"
]

VerificationTest[
  AllTrue[ $comparablePairs @ $diamond, pair |->
    ArcheMeasurement[ $diamond, ArcheTimelikeGeodesic @@ pair, "Cardinality" ] == Binomial[ Total[ Last @ pair - First @ pair ], First[ Last @ pair - First @ pair ] ] ],
  True,
  TestID -> "ArcheTimelikeGeodesic-Diamond-cardinality-binomial"
]

VerificationTest[ $globalQ[ $twoSource ], True, TestID -> "ArcheTimelikeGeodesic-TwoSource-global-longest-chains" ]

VerificationTest[ $globalQ[ $cylinder ], True, TestID -> "ArcheTimelikeGeodesic-Cylinder-global-longest-chains" ]

VerificationTest[ $globalQ[ $shortcut ], True, TestID -> "ArcheTimelikeGeodesic-Shortcut-global-longest-chains" ]

VerificationTest[
  { ArcheWorldlineQ[ $shortcut, { 1, 5, 4 } ], ArcheTimelikeGeodesicQ[ $shortcut, { 1, 5, 4 } ], ArcheChainQ[ $twoSource, { 1, 2 } ], ArcheChainQ[ $twoSource, { 3, 1 } ] },
  { True, False, False, False },
  TestID -> "ArcheTimelikeGeodesicQ-Shortcut-rejects-short-observer"
]

VerificationTest[ $memberQ[ $diamond ], True, TestID -> "ArcheTimelikeGeodesic-Diamond-ArcheMemberQ-agrees-with-sampler" ]

VerificationTest[ $memberQ[ $shortcut ], True, TestID -> "ArcheTimelikeGeodesic-Shortcut-ArcheMemberQ-agrees-with-sampler" ]

VerificationTest[
  With[ { all = RandomArcheTimelikeGeodesic[ $diamond, ArcheTimelikeGeodesic[ { 0, 0 }, { 3, 3 } ], All ] },
    { Length @ ( SeedRandom[ 2 ]; RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 7 ] ),
      Length @ DeleteDuplicates @ ( SeedRandom[ 2 ]; RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 7 ] ),
      SubsetQ[ all, ( SeedRandom[ 2 ]; RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 7 ] ) ],
      RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 21 ],
      Length @ RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, UpTo[ 30 ] ],
      MemberQ[ all, ( SeedRandom[ 2 ]; RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 } ] ) ],
      RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 3, "NextVertexFunction" -> Identity ] === Take[ Sort @ all, 3 ] } ],
  { 7, 7, True, { }, 20, True, True },
  TestID -> "RandomArcheTimelikeGeodesic-Diamond-count-contract"
]

VerificationTest[
  RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 3, RandomSeeding -> 1 ] === RandomArcheTimelikeGeodesic[ $diamond, { 0, 0 }, { 3, 3 }, 3, RandomSeeding -> 1 ],
  True,
  TestID -> "RandomArcheTimelikeGeodesic-Diamond-reproducible"
]

VerificationTest[
  Values @ ArcheMeasurement[ $lattice, ArcheTimelikeGeodesic @@ $knots, { "Cardinality", "Length" } ],
  { Binomial[ 3, 1 ] Binomial[ 5, 2 ], 3 + 5 },
  TestID -> "ArcheTimelikeGeodesic-Lattice-polyline-product-cardinality-and-summed-length"
]

VerificationTest[ $polylineQ[ $lattice, $knots ], True, TestID -> "ArcheTimelikeGeodesic-Lattice-polyline-members-concatenate-leg-geodesics" ]

VerificationTest[
  $polylineQ[ $lattice, { { 0, 0 }, { 1, 1 }, { 2, 1 }, { 4, 4 } } ] && $polylineQ[ $cylinder, { { 0, 0 }, { 1, 1 }, { 1, 3 } } ] && $polylineQ[ $shortcut, { 1, 3, 4 } ],
  True,
  TestID -> "ArcheTimelikeGeodesic-Lattice-Cylinder-Shortcut-polyline-members-concatenate-leg-geodesics"
]

VerificationTest[
  With[ { members = RandomArcheTimelikeGeodesic[ $lattice, ArcheTimelikeGeodesic @@ $knots, All ] },
    AllTrue[ RandomArcheWorldline[ $lattice, ArcheWorldline[ { 0, 0 }, { 4, 4 } ], All ],
      path |-> ArcheMemberQ[ $lattice, ArcheTimelikeGeodesic @@ $knots, path ] === MemberQ[ members, path ] ] ],
  True,
  TestID -> "ArcheTimelikeGeodesic-Lattice-polyline-ArcheMemberQ-agrees-with-sampler"
]

VerificationTest[
  With[ { bad = ArcheTimelikeGeodesic[ { 0, 0 }, { 4, 4 }, { 2, 1 } ] },
    { RandomArcheTimelikeGeodesic[ $lattice, bad, All ], RandomArcheTimelikeGeodesic[ $lattice, bad ], ArcheMeasurement[ $lattice, bad, "Cardinality" ] } ],
  { { }, { }, 0 },
  TestID -> "ArcheTimelikeGeodesic-Lattice-non-monotone-knots-empty-family"
]

VerificationTest[
  With[ { members = RandomArcheTimelikeGeodesic[ $lattice, ArcheTimelikeGeodesic[ { 1, 1 } ], All ] },
    { Length @ members, Union[ Last /@ members ], Union[ Length /@ members ] - 1, ArcheMeasurement[ $lattice, ArcheTimelikeGeodesic[ { 1, 1 } ], "Length" ] } ],
  { 20, { { 4, 4 } }, { 6 }, 6 },
  TestID -> "ArcheTimelikeGeodesic-Lattice-from-event-twenty-longest-chains-to-the-top"
]

VerificationTest[
  $fromQ[ $lattice, { 1, 1 } ] && $fromQ[ $cylinder, { 0, 0 } ] && $fromQ[ $shortcut, 1 ] && $fromQ[ $twoSource, 1 ] &&
    $fromQ[ Graph[ { 1 -> 2, 2 -> 3, 1 -> 4, 4 -> 5, 1 -> 6 } ], 1 ],
  True,
  TestID -> "ArcheTimelikeGeodesic-Lattice-Cylinder-Shortcut-TwoSource-Branching-from-event-longest-chains"
]

VerificationTest[
  { RandomArcheTimelikeGeodesic[ $twoSource, ArcheTimelikeGeodesic[ 2 ], All ], RandomArcheTimelikeGeodesic[ $twoSource, ArcheTimelikeGeodesic[ 5 ], All ] },
  { { { 2, 4, 5 } }, { { 5 } } },
  TestID -> "ArcheTimelikeGeodesic-TwoSource-from-event-literal"
]

VerificationTest[
  With[ { members = RandomArcheTimelikeGeodesic[ $lattice, ArcheTimelikeGeodesic[ { 1, 1 } ], All ] },
    AllTrue[ members, ArcheMemberQ[ $lattice, ArcheTimelikeGeodesic[ { 1, 1 } ], # ] & ] &&
      ! ArcheMemberQ[ $lattice, ArcheTimelikeGeodesic[ { 1, 1 } ], { { 1, 1 }, { 2, 1 }, { 3, 1 } } ] ],
  True,
  TestID -> "ArcheTimelikeGeodesic-Lattice-from-event-ArcheMemberQ-agrees-with-sampler"
]

EndTestSection[]
