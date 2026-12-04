BeginTestSection["ProtoSlice"]

Needs[ "ProtoGeometry`" ]

$twoSource = Graph[ { 1 -> 3, 2 -> 4, 3 -> 4, 4 -> 5 } ];

$diamond = Graph[ Flatten @ Table[
  Select[ { { i, j } -> { i + 1, j }, { i, j } -> { i, j + 1 } }, Max @ Last @ # <= 3 & ],
  { i, 0, 3 }, { j, 0, 3 } ] ];

$cylinder = Graph[ Flatten @ Table[
  { { k, t } -> { k, t + 1 }, { k, t } -> { Mod[ k + 1, 3 ], t + 1 } },
  { k, 0, 2 }, { t, 0, 2 } ] ];

$fixtures = <| "TwoSource" -> $twoSource, "Diamond" -> $diamond, "Cylinder" -> $cylinder |>;

$heights = g |-> Range[ 0, Max @ CausalHeight @ g ];

$bandIsPastQ = { g, k } |-> Keys @ ProtoMeasurement[ g, ProtoSlice[ { 0, k } ], "VertexDensity" ] === Keys @ ProtoMeasurement[ g, ProtoCausalPast[ Keys @ ProtoMeasurement[ g, ProtoSlice[ k ], "VertexDensity" ] ], "VertexDensity" ];

$everyEventBelowSliceQ = { g, k } |-> With[ { slice = Keys @ ProtoMeasurement[ g, ProtoSlice[ k ], "VertexDensity" ] },
  AllTrue[ Keys @ ProtoMeasurement[ g, ProtoSlice[ { 0, k } ], "VertexDensity" ], e |-> IntersectingQ[ VertexOutComponent[ g, { e } ], slice ] ] ];

VerificationTest[
  AllTrue[ $fixtures, g |-> CausalHeightFoliation @ g === ( Keys @ ProtoMeasurement[ g, ProtoSlice[ # ], "VertexDensity" ] & /@ $heights @ g ) ],
  True,
  TestID -> "ProtoSlice-All-slices-are-the-foliation"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> With[ { slice = Keys @ ProtoMeasurement[ g, ProtoSlice[ k ], "VertexDensity" ] }, ProtoAntichainQ[ g, slice ] && ProtoSliceQ[ g, slice ] ] ] ],
  True,
  TestID -> "ProtoSlice-All-slices-are-antichains-and-level-sets"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> ProtoSliceQ[ g, Keys @ ProtoMeasurement[ g, ProtoSlice[ # ], "VertexDensity" ] & /@ $heights @ g ] ],
  True,
  TestID -> "ProtoSliceQ-All-accepts-the-list-of-slices"
]

VerificationTest[
  { ProtoSliceQ[ $twoSource, { 1 } ], ProtoSliceQ[ $twoSource, { 1, 3 } ], ProtoSliceQ[ $twoSource, { } ] },
  { False, False, False },
  TestID -> "ProtoSliceQ-TwoSource-rejects-part-of-a-slice-a-chain-and-empty"
]

VerificationTest[
  ProtoSliceQ[ $diamond, { { 0, 3 }, { 1, 2 }, { 2, 1 }, { 3, 0 } } ],
  True,
  TestID -> "ProtoSliceQ-Diamond-antidiagonal-is-slice-3"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> Keys @ ProtoMeasurement[ g, ProtoSlice[ { 0, k } ], "VertexDensity" ] === Sort @ Catenate[ Keys @ ProtoMeasurement[ g, ProtoSlice[ # ], "VertexDensity" ] & /@ Range[ 0, k ] ] ] ],
  True,
  TestID -> "ProtoSlice-All-band-is-union-of-slices"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> $bandIsPastQ[ g, k ] === $everyEventBelowSliceQ[ g, k ] ] ],
  True,
  TestID -> "ProtoSlice-All-band-is-past-iff-every-event-below-slice"
]

VerificationTest[
  { $bandIsPastQ[ $twoSource, 1 ], $bandIsPastQ[ $twoSource, 2 ] },
  { False, True },
  TestID -> "ProtoSlice-TwoSource-band-is-past-only-from-height-2"
]

VerificationTest[
  AllTrue[ { $diamond, $cylinder }, g |-> AllTrue[ $heights @ g, k |-> $bandIsPastQ[ g, k ] ] ],
  True,
  TestID -> "ProtoSlice-Lattices-band-is-past-of-slice"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> SubsetQ[ Keys @ ProtoMeasurement[ g, ProtoSlice[ { 0, k } ], "VertexDensity" ], Keys @ ProtoMeasurement[ g, ProtoCausalPast[ Keys @ ProtoMeasurement[ g, ProtoSlice[ k ], "VertexDensity" ] ], "VertexDensity" ] ] ] ],
  True,
  TestID -> "ProtoSlice-All-past-of-slice-lies-in-band"
]

VerificationTest[
  Length @ Keys @ ProtoMeasurement[ $diamond, ProtoSlice[ # ], "VertexDensity" ] & /@ Range[ 0, 6 ],
  { 1, 2, 3, 4, 3, 2, 1 },
  TestID -> "ProtoSlice-Diamond-antidiagonal-sizes"
]

VerificationTest[
  AllTrue[ $heights @ $cylinder, k |-> Keys @ ProtoMeasurement[ $cylinder, ProtoSlice[ k ], "VertexDensity" ] === Sort @ Table[ { i, k }, { i, 0, 2 } ] ],
  True,
  TestID -> "ProtoSlice-Cylinder-slices-are-rows"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> ProtoMeasurement[ g, ProtoSlice[ k ], "EdgeDensity" ] === <| |> ] ],
  True,
  TestID -> "ProtoSlice-All-slice-spans-no-edge"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> With[ { band = ProtoSlice[ { 0, Max @ CausalHeight @ g } ] },
    ProtoMeasurement[ g, band, "CountingMeasure" ] == VertexCount @ g && Length @ ProtoMeasurement[ g, band, "EdgeDensity" ] == EdgeCount @ g ] ],
  True,
  TestID -> "ProtoSlice-All-full-band-is-the-graph"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> IsomorphicGraphQ[ ProtoMeasurement[ g, ProtoSlice[ { 0, k } ], "Subgraph" ], Subgraph[ g, Keys @ ProtoMeasurement[ g, ProtoSlice[ { 0, k } ], "VertexDensity" ] ] ] ] ],
  True,
  TestID -> "ProtoSlice-All-subgraph-is-induced-band"
]

VerificationTest[
  Sort @ Keys @ ProtoMeasurement[ $twoSource, ProtoSlice[ 1 ], All ],
  Sort @ { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" },
  TestID -> "ProtoSlice-TwoSource-all-readings"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> With[ { slice = ProtoSlice[ k ] },
    ProtoMemberQ[ g, slice, Reverse @ Keys @ ProtoMeasurement[ g, slice, "VertexDensity" ] ] &&
      ProtoMeasurement[ g, slice, "Cardinality" ] == 1 ] ] ],
  True,
  TestID -> "ProtoSlice-All-single-member-is-the-support"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> With[ { support = Keys @ ProtoMeasurement[ g, ProtoSlice[ k ], "VertexDensity" ] },
    { points = RandomProtoPoint[ g, ProtoSlice[ k ], Min[ 2, Length @ support ] ] },
    Length @ points == Min[ 2, Length @ support ] && DuplicateFreeQ @ points && SubsetQ[ support, points ] ] ] ],
  True,
  TestID -> "ProtoSlice-All-random-points-are-distinct-events-of-the-support"
]

VerificationTest[
  Keys @ ProtoMeasurement[ $twoSource, ProtoSlice[ 7 ], "VertexDensity" ],
  { },
  TestID -> "ProtoSlice-TwoSource-slice-above-the-height-is-empty"
]

EndTestSection[]
