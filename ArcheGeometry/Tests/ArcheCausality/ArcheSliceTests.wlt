BeginTestSection["ArcheSlice"]

Needs[ "ArcheGeometry`" ]

$twoSource = Graph[ { 1 -> 3, 2 -> 4, 3 -> 4, 4 -> 5 } ];

$diamond = Graph[ Flatten @ Table[
  Select[ { { i, j } -> { i + 1, j }, { i, j } -> { i, j + 1 } }, Max @ Last @ # <= 3 & ],
  { i, 0, 3 }, { j, 0, 3 } ] ];

$cylinder = Graph[ Flatten @ Table[
  { { k, t } -> { k, t + 1 }, { k, t } -> { Mod[ k + 1, 3 ], t + 1 } },
  { k, 0, 2 }, { t, 0, 2 } ] ];

$fixtures = <| "TwoSource" -> $twoSource, "Diamond" -> $diamond, "Cylinder" -> $cylinder |>;

$heights = g |-> Range[ 0, Max @ CausalHeight @ g ];

$bandIsPastQ = { g, k } |-> Keys @ ArcheMeasurement[ g, ArcheSlice[ { 0, k } ], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheCausalPast[ Keys @ ArcheMeasurement[ g, ArcheSlice[ k ], "VertexDensity" ] ], "VertexDensity" ];

$everyEventBelowSliceQ = { g, k } |-> With[ { slice = Keys @ ArcheMeasurement[ g, ArcheSlice[ k ], "VertexDensity" ] },
  AllTrue[ Keys @ ArcheMeasurement[ g, ArcheSlice[ { 0, k } ], "VertexDensity" ], e |-> IntersectingQ[ VertexOutComponent[ g, { e } ], slice ] ] ];

VerificationTest[
  AllTrue[ $fixtures, g |-> CausalHeightFoliation @ g === ( Keys @ ArcheMeasurement[ g, ArcheSlice[ # ], "VertexDensity" ] & /@ $heights @ g ) ],
  True,
  TestID -> "InfraSlice-All-slices-are-the-foliation"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> With[ { slice = Keys @ ArcheMeasurement[ g, ArcheSlice[ k ], "VertexDensity" ] }, ArcheAntichainQ[ g, slice ] && ArcheSliceQ[ g, slice ] ] ] ],
  True,
  TestID -> "InfraSlice-All-slices-are-antichains-and-level-sets"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> ArcheSliceQ[ g, Keys @ ArcheMeasurement[ g, ArcheSlice[ # ], "VertexDensity" ] & /@ $heights @ g ] ],
  True,
  TestID -> "InfraSliceQ-All-accepts-the-list-of-slices"
]

VerificationTest[
  { ArcheSliceQ[ $twoSource, { 1 } ], ArcheSliceQ[ $twoSource, { 1, 3 } ], ArcheSliceQ[ $twoSource, { } ] },
  { False, False, False },
  TestID -> "InfraSliceQ-TwoSource-rejects-part-of-a-slice-a-chain-and-empty"
]

VerificationTest[
  ArcheSliceQ[ $diamond, { { 0, 3 }, { 1, 2 }, { 2, 1 }, { 3, 0 } } ],
  True,
  TestID -> "InfraSliceQ-Diamond-antidiagonal-is-slice-3"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> Keys @ ArcheMeasurement[ g, ArcheSlice[ { 0, k } ], "VertexDensity" ] === Sort @ Catenate[ Keys @ ArcheMeasurement[ g, ArcheSlice[ # ], "VertexDensity" ] & /@ Range[ 0, k ] ] ] ],
  True,
  TestID -> "InfraSlice-All-band-is-union-of-slices"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> $bandIsPastQ[ g, k ] === $everyEventBelowSliceQ[ g, k ] ] ],
  True,
  TestID -> "InfraSlice-All-band-is-past-iff-every-event-below-slice"
]

VerificationTest[
  { $bandIsPastQ[ $twoSource, 1 ], $bandIsPastQ[ $twoSource, 2 ] },
  { False, True },
  TestID -> "InfraSlice-TwoSource-band-is-past-only-from-height-2"
]

VerificationTest[
  AllTrue[ { $diamond, $cylinder }, g |-> AllTrue[ $heights @ g, k |-> $bandIsPastQ[ g, k ] ] ],
  True,
  TestID -> "InfraSlice-Lattices-band-is-past-of-slice"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> SubsetQ[ Keys @ ArcheMeasurement[ g, ArcheSlice[ { 0, k } ], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheCausalPast[ Keys @ ArcheMeasurement[ g, ArcheSlice[ k ], "VertexDensity" ] ], "VertexDensity" ] ] ] ],
  True,
  TestID -> "InfraSlice-All-past-of-slice-lies-in-band"
]

VerificationTest[
  Length @ Keys @ ArcheMeasurement[ $diamond, ArcheSlice[ # ], "VertexDensity" ] & /@ Range[ 0, 6 ],
  { 1, 2, 3, 4, 3, 2, 1 },
  TestID -> "InfraSlice-Diamond-antidiagonal-sizes"
]

VerificationTest[
  AllTrue[ $heights @ $cylinder, k |-> Keys @ ArcheMeasurement[ $cylinder, ArcheSlice[ k ], "VertexDensity" ] === Sort @ Table[ { i, k }, { i, 0, 2 } ] ],
  True,
  TestID -> "InfraSlice-Cylinder-slices-are-rows"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> ArcheMeasurement[ g, ArcheSlice[ k ], "EdgeDensity" ] === <| |> ] ],
  True,
  TestID -> "InfraSlice-All-slice-spans-no-edge"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> With[ { band = ArcheSlice[ { 0, Max @ CausalHeight @ g } ] },
    ArcheMeasurement[ g, band, "CountingMeasure" ] == VertexCount @ g && Length @ ArcheMeasurement[ g, band, "EdgeDensity" ] == EdgeCount @ g ] ],
  True,
  TestID -> "InfraSlice-All-full-band-is-the-graph"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> IsomorphicGraphQ[ ArcheMeasurement[ g, ArcheSlice[ { 0, k } ], "Subgraph" ], Subgraph[ g, Keys @ ArcheMeasurement[ g, ArcheSlice[ { 0, k } ], "VertexDensity" ] ] ] ] ],
  True,
  TestID -> "InfraSlice-All-subgraph-is-induced-band"
]

VerificationTest[
  Sort @ Keys @ ArcheMeasurement[ $twoSource, ArcheSlice[ 1 ], All ],
  Sort @ { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" },
  TestID -> "InfraSlice-TwoSource-all-readings"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> With[ { slice = ArcheSlice[ k ] },
    ArcheMemberQ[ g, slice, Reverse @ Keys @ ArcheMeasurement[ g, slice, "VertexDensity" ] ] &&
      ArcheMeasurement[ g, slice, "Cardinality" ] == 1 ] ] ],
  True,
  TestID -> "InfraSlice-All-single-member-is-the-support"
]

VerificationTest[
  AllTrue[ $fixtures, g |-> AllTrue[ $heights @ g, k |-> With[ { support = Keys @ ArcheMeasurement[ g, ArcheSlice[ k ], "VertexDensity" ] },
    { points = RandomArchePoint[ g, ArcheSlice[ k ], Min[ 2, Length @ support ] ] },
    Length @ points == Min[ 2, Length @ support ] && DuplicateFreeQ @ points && SubsetQ[ support, points ] ] ] ],
  True,
  TestID -> "InfraSlice-All-random-points-are-distinct-events-of-the-support"
]

VerificationTest[
  Keys @ ArcheMeasurement[ $twoSource, ArcheSlice[ 7 ], "VertexDensity" ],
  { },
  TestID -> "InfraSlice-TwoSource-slice-above-the-height-is-empty"
]

EndTestSection[]
