VerificationTest[
  With[ { token = ArcheHalfLine[ 1, 2 ] }, HoldComplete[ token ] ],
  HoldComplete[ ArcheHalfLine[ 1, 2 ] ],
  TestID -> "synthetic-halfline-inert"
]


VerificationTest[
  With[ { token = ArcheInfiniteLine[ { 1, 2 } ] }, HoldComplete[ token ] ],
  HoldComplete[ ArcheInfiniteLine[ { 1, 2 } ] ],
  TestID -> "synthetic-line-germ-stays-inert"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ { 1, 2 } ], ArcheSegment[ 1, 2 ], "Midpoint" ],
  { 1, 2 },
  TestID -> "synthetic-midpoint-retains-middle-layers"
]


VerificationTest[
  { NameQ[ "ArcheGeometry`RandomArcheRepresentative" ],
    Names[ "ArcheGeometry`RandomArcheRepresentative" ] },
  { False, {} },
  TestID -> "synthetic-removed-generic-name-absent-without-interning"
]


VerificationTest[
  RandomArchePoint[ PathGraph[ { 3, 1, 2 } ], ArchePoint[], All ],
  { 3, 1, 2 },
  TestID -> "synthetic-point-token-pool-retains-vertex-order"
]


VerificationTest[
  RandomArchePoint[ PathGraph[ { 1, 2 } ], ArchePoint[ 2 ], All ],
  { 2 },
  TestID -> "synthetic-fixed-integer-point-is-not-count"
]


VerificationTest[
  RandomArcheSegment[ PathGraph[ { 1, 2, 3 } ], ArcheSegment[ 1, 3, 1 ], All ],
  { { 1, 2, 3, 2, 1 } },
  TestID -> "synthetic-polyline-retains-repeated-traversal"
]


VerificationTest[
  RandomArcheInfiniteLine[ PathGraph[ Range[ 3 ] ],
    ArcheInfiniteLine[ PathGraph[ { 1, 2 }, DirectedEdges -> True ] ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-line-graph-germ-retains-middle-edges"
]


VerificationTest[
  With[ { graph = Graph[ Range[ 5 ], UndirectedEdge @@@
      { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ] },
    { cycles = RandomArcheCircle[ graph, 1, 1, All ] },
    { Length[ cycles ], Sort /@ cycles, Length /@ cycles } ],
  { 1, { { 2, 3, 4, 5 } }, { 4 } },
  TestID -> "synthetic-circle-shortest-separating-cycle-carrier"
]


VerificationTest[
  With[ { graph = Graph[ Range[ 5 ], UndirectedEdge @@@
      { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ] },
    Sort @ RandomArcheArc[ graph, 1, { 2, 4 }, All ] ],
  { { 2, 3, 4 }, { 2, 5, 4 } },
  TestID -> "synthetic-open-arc-two-ordered-geodesics"
]


VerificationTest[
  With[ { graph = Graph[ Range[ 5 ], UndirectedEdge @@@
      { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ] },
    Sort /@ RandomArcheArc[ graph, ArcheArc[ 1, { 2, 2 }, "RadiusDelta" -> 0 ], All ] ],
  { { 2, 3, 4, 5 } },
  TestID -> "synthetic-closed-arc-is-cycle-not-open-degenerate-pair"
]


VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    { bare = RandomArcheRegularPolygon[ graph, { 1, 2 }, 4, All ],
      tokens = RandomArcheRegularPolygon[ graph, ArcheRegularPolygon[ { 1, 2 }, 4 ], All ] },
    { Length[ bare ], AllTrue[ First[ bare ], GraphQ ], Sort /@ tokens,
      tokens === RandomArcheRegularPolygon[ graph, ArcheRegularPolygon[ { 1, 2 }, 4 ], All ] } ],
  { 1, True, { { 1, 2, 3, 4 } }, True },
  TestID -> "synthetic-regular-polygon-preserves-leg-versus-token-carriers"
]


VerificationTest[
  RandomArchePlane[ PathGraph[ { 1, 2, 3 } ], 1, 3, All ],
  { { 2 } },
  TestID -> "synthetic-plane-minimal-separating-set"
]


VerificationTest[
  RandomArchePlane[ CompleteGraph[ 3 ], ArchePlane[ 1, 2 ], All ],
  {},
  TestID -> "synthetic-plane-is-not-exact-bisector-locus"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheBall[ 3, 1 ], "VertexDensity" ],
  { 2, 3, 4 },
  TestID -> "synthetic-ball-support"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheShell[ 3, { 1, 2 } ], "VertexDensity" ],
  { 1, 2, 4, 5 },
  TestID -> "synthetic-shell-band-support"
]


VerificationTest[
  RandomArcheSphere[ PathGraph[ { 1, 2, 3 } ], ArcheSphere[ 2, 1 ], All, Properties -> {} ],
  { { 1, 3 } },
  TestID -> "synthetic-sphere-token-routes-properties-to-existing-engine"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheTube[ { 2, 3 }, 1, Method -> "Balls" ], "VertexDensity" ],
  { 1, 2, 3, 4 },
  TestID -> "synthetic-tube-balls-support"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheCylinder[ { 2, 3 }, 0, Method -> "Balls" ], "VertexDensity" ],
  { 2, 3 },
  TestID -> "synthetic-cylinder-forwards-explicit-method"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheCone[ { 2, 3 }, 1, Method -> "Balls" ], "VertexDensity" ],
  { 2, 3, 4 },
  TestID -> "synthetic-cone-preserves-apex-profile"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 5 ] ], ArcheSolidOfRevolution[ { 2, 3 }, i |-> 0, Method -> "Balls" ], "VertexDensity" ],
  { 2, 3 },
  TestID -> "synthetic-revolution-preserves-function-profile"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ { 1, 2, 3 } ], ArcheBallHull[ { 2 } ], "VertexDensity" ],
  { 2 },
  TestID -> "synthetic-ball-hull-omitted-band"
]


VerificationTest[
  With[ { graph = PathGraph[ { 1, 2, 3 } ] },
    Keys @ ArcheMeasurement[ graph, #, "VertexDensity" ] & /@
      { ArcheConvexHull[ { 1, 3 }, 0 ], ArcheConvexHull[ { 1, 3 } ] } ],
  { { 1, 3 }, { 1, 2, 3 } },
  TestID -> "synthetic-convex-hull-round-zero-and-closure"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ { 1, 2, 3 } ], ArcheQuadric[ { 1, 3 }, { 0, 0 }, { 1, -1 } ], "VertexDensity" ],
  { 2 },
  TestID -> "synthetic-quadric-retains-signed-weight-band"
]


VerificationTest[
  RandomArcheWalk[ PathGraph[ { 1, 2, 3 } ], ArcheWalk[ 1, 2, 1 ], All ],
  { { 1, 2, 1 } },
  TestID -> "synthetic-fixed-walk-token-does-not-grow"
]


VerificationTest[
  RandomArcheGeodesic[ PathGraph[ { 1, 2, 3 } ], ArcheGeodesic[ { 1, 2 }, Infinity ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-geodesic-token-keeps-sequence-carrier"
]


VerificationTest[
  With[ { pool = RandomArcheEllipse[ CycleGraph[ 4 ], ArcheEllipse[ { 1, 3 }, 2, Properties -> {} ], All ] },
    { Length[ pool ], AllTrue[ pool, GraphQ ], Sort /@ ( VertexList /@ pool ) } ],
  { 1, True, { { 1, 2, 3, 4 } } },
  TestID -> "synthetic-ellipse-token-preserves-cycle-graph"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ { 1, 2, 3 } ], ArcheIntersection[ ArcheBall[ 1, 1 ], ArcheBall[ 3, 1 ] ], "VertexDensity" ],
  { 2 },
  TestID -> "synthetic-intersection-support"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ { 1, 2, 3 } ], ArcheUnion[ ArcheBall[ 1, 0 ], ArcheBall[ 3, 0 ] ], "VertexDensity" ],
  { 1, 3 },
  TestID -> "synthetic-union-support"
]


VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ { 1, 2 } ], ArcheShell[ 1, 5 ], "VertexDensity" ],
  {},
  TestID -> "synthetic-empty-region-has-empty-support"
]


VerificationTest[
  Head @ RandomArcheCircle[ CycleGraph[ 4 ], 1, 1, All, "NextVertexFunction" -> RandomChoice ],
  RandomArcheCircle,
  TestID -> "synthetic-randomchoice-all-remains-unsupported"
]


VerificationTest[
  With[ { graph = Graph[ { {}, { 1, 2 } }, { UndirectedEdge[ {}, { 1, 2 } ] } ] },
    { RandomArchePoint[ graph, ArchePoint[ {} ], All ],
      RandomArcheSceneInstance[ ArcheScene[ { p }, { p == ArchePoint[ {} ] } ], graph, All ] } ],
  { { {} }, { ArcheSceneInstance[ <| p -> {} |> ] } },
  TestID -> "synthetic-empty-list-point-scene"
]

VerificationTest[
  With[ { graph = PathGraph[ { 1, 2 } ] },
    RandomArcheSceneInstance[ ArcheScene[ { region }, { region == ArcheShell[ 1, 5 ] } ], graph, All ] ],
  { ArcheSceneInstance[ <| region -> {} |> ] },
  TestID -> "synthetic-empty-region-scene"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 5 ] ] },
    BlockRandom[
      RandomArchePoint[ graph, All, RandomSeeding -> None ];
      RandomArcheSegment[ graph, ArcheSegment[ 1, 5 ], All, RandomSeeding -> None ];
      RandomArcheHalfLine[ graph, ArcheHalfLine[ 2, 3 ], All, RandomSeeding -> None ];
      RandomArcheInfiniteLine[ graph, ArcheInfiniteLine[ 2, 3 ], All, RandomSeeding -> None ];
      Keys @ ArcheMeasurement[ graph, ArcheBall[ 3, 1 ], "VertexDensity" ];
      Keys @ ArcheMeasurement[ graph, ArcheUnion[ ArcheBall[ 1, 0 ], ArcheBall[ 5, 0 ] ], "VertexDensity" ];
      ArcheMeasurement[ graph, ArcheHalfLine[ 2, 3 ], "VertexDensity" ];
      RandomInteger[ 1000000 ], RandomSeeding -> 71 ] ===
      BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 71 ] ],
  True,
  TestID -> "synthetic-t3-all-identity-readers-rng-neutral"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Head /@ { RandomArchePoint[ graph, -1 ],
      RandomArcheSegment[ graph, ArcheSegment[ 1, 3 ], -1 ],
      RandomArcheCircle[ graph, 2, 1, "Typo" -> 1 ],
      RandomArcheWalk[ graph, ArcheWalk[ 1, 2 ], Properties -> { "Simple" } ] } ],
  { RandomArchePoint, RandomArcheSegment, RandomArcheCircle, RandomArcheWalk },
  TestID -> "synthetic-unsupported-counts-options-and-token-growth-rules"
]

VerificationTest[
  With[ { graph = PathGraph[ { ArcheInfiniteLine[ 1 ], ArcheHalfLine[ 2 ] } ] },
    { RandomArchePoint[ graph, ArchePoint[ ArcheInfiniteLine[ 1 ] ], All ],
      ArcheMeasurement[ graph, ArcheHalfLine[ ArcheInfiniteLine[ 1 ], ArcheHalfLine[ 2 ] ], "VertexDensity" ] } ],
  { { ArcheInfiniteLine[ 1 ] }, <| ArcheHalfLine[ 2 ] -> 1, ArcheInfiniteLine[ 1 ] -> 1 |> },
  TestID -> "synthetic-heads-inside-vertex-labels-stay-literal"
]

VerificationTest[
  Head @ RandomArcheSceneInstance[ ArcheScene[ { p }, { p == UnknownConstruction[ 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  RandomArcheSceneInstance,
  TestID -> "synthetic-unsupported-scene-pool"
]

VerificationTest[
  With[ { graph = PathGraph[ { 1, 2, 3 } ] },
    { RandomArcheInfiniteLine[ graph, ArcheInfiniteLine[ 2 ], All ],
      RandomArcheInfiniteLine[ graph, ArcheInfiniteLine[ PathGraph[ { { 1, 1 }, { 2, 2 } }, DirectedEdges -> True ] ], All ] } ],
  { { { 1, 2, 3 }, { 3, 2, 1 } }, { { 1, 2, 3 } } },
  TestID -> "synthetic-vertex-and-position-spelled-graph-line-germs"
]

VerificationTest[
  With[ { graph = PetersenGraph[] },
    { RandomArchePoint[ graph, ArcheIntersection[ ArcheCircle[ 1, 2 ], ArcheCircle[ 7, 2 ] ], All ],
      RandomArchePoint[ graph, ArcheUnion[ ArcheCircle[ 1, 2 ], ArcheCircle[ 7, 2 ] ], All ] ===
        Union @@ Join[ RandomArcheCircle[ graph, ArcheCircle[ 1, 2 ], All ],
          RandomArcheCircle[ graph, ArcheCircle[ 7, 2 ], All ] ] } ],
  { { 5, 9, 10 }, True },
  TestID -> "synthetic-set-operations-use-complete-circle-pools"
]

VerificationTest[
  With[ { token = ArcheMidpoint[ p, q ] /. { p -> 1, q -> 2 } }, HoldComplete[ token ] ],
  HoldComplete[ ArcheMidpoint[ 1, 2 ] ],
  TestID -> "synthetic-t4-inert"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, RandomArcheMidpoint[ graph, 1, 3, All ] === RandomArcheMidpoint[ graph, ArcheMidpoint[ 1, 3 ], All ] ],
  True,
  TestID -> "synthetic-t4-midpoint-bare-token"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, RandomArcheRegionNearest[ graph, ArcheBall[ 2, 1 ], 1, All ] === RandomArcheRegionNearest[ graph, ArcheRegionNearest[ ArcheBall[ 2, 1 ], 1 ], All ] ],
  True,
  TestID -> "synthetic-t4-regionnearest-bare-token"
]

VerificationTest[
  RandomArcheMidpoint[ PathGraph[ { 1, 2 } ], 1, 2, All ],
  { 1, 2 },
  TestID -> "synthetic-t4-k2-midpoint-central-pair"
]

VerificationTest[
  RandomArcheMidpoint[ CycleGraph[ 4 ], 1, 3, All ],
  { 2, 4 },
  TestID -> "synthetic-t4-c4-midpoint-ties"
]

VerificationTest[
  RandomArcheMidpoint[ PathGraph[ Range[ 4 ] ], 1, 4, All ],
  { 2, 3 },
  TestID -> "synthetic-t4-odd-distance"
]

VerificationTest[
  RandomArcheMidpoint[ Graph[ { 1, 2 }, { } ], 1, 2, All ],
  { },
  TestID -> "synthetic-t4-disconnected-midpoint"
]

VerificationTest[
  RandomArcheMidpoint[ PathGraph[ Range[ 3 ] ], 2, 2, All ],
  { 2 },
  TestID -> "synthetic-t4-same-midpoint"
]

VerificationTest[
  Keys @ ArcheMeasurement[ CompleteGraph[ 3 ], ArchePerpendicularBisector[ 1, 2 ], "VertexDensity" ],
  { 3 },
  TestID -> "synthetic-t4-k3-bisector"
]

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ { 1, 2 } ], ArchePerpendicularBisector[ 1, 2 ], "VertexDensity" ],
  { },
  TestID -> "synthetic-t4-k2-bisector-empty"
]

VerificationTest[
  Keys @ ArcheMeasurement[ Graph[ { 1, 2, 3 }, { UndirectedEdge[ 1, 2 ] } ], ArchePerpendicularBisector[ 1, 3 ], "VertexDensity" ],
  { },
  TestID -> "synthetic-t4-disconnected-bisector"
]

VerificationTest[
  Keys @ ArcheMeasurement[ Graph[ { 1, 2, 3 }, { UndirectedEdge[ 1, 2 ] } ], ArchePerpendicularBisector[ 1, 1 ], "VertexDensity" ],
  { 1, 2 },
  TestID -> "synthetic-t4-same-bisector-component"
]

VerificationTest[
  RandomArcheRegionNearest[ CycleGraph[ 4 ], { 1, 3 }, 2, All ],
  { 1, 3 },
  TestID -> "synthetic-t4-nearest-ties"
]

VerificationTest[
  RandomArcheRegionNearest[ CycleGraph[ 4 ], { 1, 3 }, 1, All ],
  { 1 },
  TestID -> "synthetic-t4-nearest-in-support"
]

VerificationTest[
  RandomArcheRegionNearest[ PathGraph[ Range[ 3 ] ], <| 1 -> 0, 3 -> -2 |>, 1, All ],
  { 3 },
  TestID -> "synthetic-t4-nonzero-density"
]

VerificationTest[
  RandomArcheRegionNearest[ Graph[ { 1, 2 }, { } ], { 2 }, 1, All ],
  { },
  TestID -> "synthetic-t4-nearest-unreachable"
]

VerificationTest[
  RandomArcheRegionNearest[ PathGraph[ { 1, 2 } ], { }, 1, All ],
  { },
  TestID -> "synthetic-t4-nearest-empty-list"
]

VerificationTest[
  RandomArcheRegionNearest[ PathGraph[ { 1, 2 } ], <| |>, 1, All ],
  { },
  TestID -> "synthetic-t4-nearest-empty-density"
]

VerificationTest[
  RandomArcheRegionNearest[ PathGraph[ { 1, 2 } ], ArcheShell[ 1, 5 ], 1, All ],
  { },
  TestID -> "synthetic-t4-nearest-empty-construction"
]

VerificationTest[
  Head @ RandomArcheRegionNearest[ PathGraph[ { 1, 2 } ], UnknownConstruction[ 1 ], 1, All ],
  RandomArcheRegionNearest,
  TestID -> "synthetic-t4-unsupported-support"
]

VerificationTest[
  With[ { graph = Graph[ { { 0, 0 }, { 1, 0 }, { 2, 0 } }, { UndirectedEdge[ { 0, 0 }, { 1, 0 } ], UndirectedEdge[ { 1, 0 }, { 2, 0 } ] } ] }, { RandomArcheMidpoint[ graph, { 0, 0 }, { 2, 0 }, All ], RandomArcheRegionNearest[ graph, { 1, 0 }, { 0, 0 }, All ] } ],
  { { { 1, 0 } }, { { 1, 0 } } },
  TestID -> "synthetic-t4-list-labels"
]

VerificationTest[
  With[ { graph = PathGraph[ { ArcheMidpoint[ 1, 2 ], ArchePlane[ 3, 4 ], ArcheSegment[ 5, 6 ] } ] }, RandomArcheMidpoint[ graph, ArcheMidpoint[ 1, 2 ], ArcheSegment[ 5, 6 ], All ] ],
  { ArchePlane[ 3, 4 ] },
  TestID -> "synthetic-t4-infra-headed-labels"
]

VerificationTest[
  With[ { graph = Graph[ { 1, { }, 2 }, { UndirectedEdge[ 1, { } ], UndirectedEdge[ { }, 2 ] } ] }, { RandomArcheMidpoint[ graph, 1, 2, All ], RandomArcheMidpoint[ graph, 1, 2, 1 ], RandomArcheMidpoint[ graph, 1, 2 ], RandomArcheRegionNearest[ graph, { }, 1, All ] } ],
  { { { } }, { { } }, { }, { { } } },
  TestID -> "synthetic-t4-empty-list-label"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, { RandomArcheMidpoint[ graph, 1, 3, 0 ], RandomArcheMidpoint[ graph, 1, 3, 1, "NextVertexFunction" -> Identity ], RandomArcheMidpoint[ graph, 1, 3, 2, "NextVertexFunction" -> Identity ], RandomArcheMidpoint[ graph, 1, 3, 3 ], RandomArcheMidpoint[ graph, 1, 3, UpTo[ 3 ], "NextVertexFunction" -> Identity ], RandomArcheMidpoint[ graph, 1, 3, Automatic, "NextVertexFunction" -> Identity ] } ],
  { { }, { 2 }, { 2, 4 }, { }, { 2, 4 }, 2 },
  TestID -> "synthetic-t4-counts"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, BlockRandom[ RandomArcheMidpoint[ graph, 1, 3, All, RandomSeeding -> None ]; RandomArcheMidpoint[ graph, 1, 3, 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ]; RandomInteger[ 1000000 ], RandomSeeding -> 71 ] === BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 71 ] ],
  True,
  TestID -> "synthetic-t4-midpoint-rng-neutral"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, BlockRandom[ Table[ RandomArcheMidpoint[ graph, 1, 3, RandomSeeding -> None ], { 10 } ], RandomSeeding -> 41 ] === BlockRandom[ Table[ RandomArcheMidpoint[ graph, 1, 3, RandomSeeding -> None ], { 10 } ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "synthetic-t4-midpoint-seed"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, Head /@ { RandomArcheMidpoint[ graph, 1, 3, -1 ], RandomArcheMidpoint[ graph, 1, 3, All, "NextVertexFunction" -> RandomChoice ], RandomArcheMidpoint[ graph, 1, 3, "Typo" -> 1 ] } ],
  { RandomArcheMidpoint, RandomArcheMidpoint, RandomArcheMidpoint },
  TestID -> "synthetic-t4-midpoint-unsupported"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, BlockRandom[ RandomArcheRegionNearest[ graph, { 1, 3 }, 2, All, RandomSeeding -> None ]; RandomArcheRegionNearest[ graph, { 1, 3 }, 2, 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ]; RandomInteger[ 1000000 ], RandomSeeding -> 71 ] === BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 71 ] ],
  True,
  TestID -> "synthetic-t4-regionnearest-rng-neutral"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, BlockRandom[ Table[ RandomArcheRegionNearest[ graph, { 1, 3 }, 2, RandomSeeding -> None ], { 10 } ], RandomSeeding -> 41 ] === BlockRandom[ Table[ RandomArcheRegionNearest[ graph, { 1, 3 }, 2, RandomSeeding -> None ], { 10 } ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "synthetic-t4-regionnearest-seed"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, Head /@ { RandomArcheRegionNearest[ graph, { 1, 3 }, 2, -1 ], RandomArcheRegionNearest[ graph, { 1, 3 }, 2, All, "NextVertexFunction" -> RandomChoice ], RandomArcheRegionNearest[ graph, { 1, 3 }, 2, "Typo" -> 1 ] } ],
  { RandomArcheRegionNearest, RandomArcheRegionNearest, RandomArcheRegionNearest },
  TestID -> "synthetic-t4-regionnearest-unsupported"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ], DirectedEdges -> True ] }, Head /@ { RandomArcheMidpoint[ graph, 1, 2, All ], ArcheMeasurement[ graph, ArchePerpendicularBisector[ 1, 2 ], "VertexDensity" ], RandomArcheRegionNearest[ graph, { 1 }, 2, All ] } ],
  { RandomArcheMidpoint, ArcheMeasurement, RandomArcheRegionNearest },
  TestID -> "synthetic-t4-unsupported-directed"
]

VerificationTest[
  With[ { graph = Graph[ Range[ 3 ], { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ] }, EdgeWeight -> { 1, 1 } ] }, Head /@ { RandomArcheMidpoint[ graph, 1, 2, All ], ArcheMeasurement[ graph, ArchePerpendicularBisector[ 1, 2 ], "VertexDensity" ], RandomArcheRegionNearest[ graph, { 1 }, 2, All ] } ],
  { RandomArcheMidpoint, ArcheMeasurement, RandomArcheRegionNearest },
  TestID -> "synthetic-t4-unsupported-weighted"
]

VerificationTest[
  With[ { graph = Graph[ Range[ 3 ], { UndirectedEdge[ 1, 1 ], UndirectedEdge[ 1, 2 ] } ] }, Head /@ { RandomArcheMidpoint[ graph, 1, 2, All ], ArcheMeasurement[ graph, ArchePerpendicularBisector[ 1, 2 ], "VertexDensity" ], RandomArcheRegionNearest[ graph, { 1 }, 2, All ] } ],
  { RandomArcheMidpoint, ArcheMeasurement, RandomArcheRegionNearest },
  TestID -> "synthetic-t4-unsupported-loop"
]

VerificationTest[
  Head /@ { RandomArcheMidpoint[ Graph[ { }, { } ], 1, 1, All ], RandomArcheRegionNearest[ Graph[ { }, { } ], { }, 1, All ] },
  { RandomArcheMidpoint, RandomArcheRegionNearest },
  TestID -> "synthetic-t4-empty-graph-anchors-unsupported"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, { RandomArcheRegionNearest[ graph, { 2, 4 }, 1, 0, "NextVertexFunction" -> Identity ], RandomArcheRegionNearest[ graph, { 2, 4 }, 1, 1, "NextVertexFunction" -> Identity ], RandomArcheRegionNearest[ graph, { 2, 4 }, 1, 2, "NextVertexFunction" -> Identity ], RandomArcheRegionNearest[ graph, { 2, 4 }, 1, 3, "NextVertexFunction" -> Identity ], RandomArcheRegionNearest[ graph, { 2, 4 }, 1, UpTo[ 3 ], "NextVertexFunction" -> Identity ], RandomArcheRegionNearest[ graph, { 2, 4 }, 1, Automatic, "NextVertexFunction" -> Identity ] } ],
  { { }, { 2 }, { 2, 4 }, { }, { 2, 4 }, 2 },
  TestID -> "synthetic-t4-regionnearest-counts"
]

VerificationTest[
  RandomArcheRegionNearest[ PathGraph[ { 1, 2, 3 } ], PathGraph[ { 2, 3 } ], 1, All ],
  { 2 },
  TestID -> "synthetic-t4-raw-graph-support"
]

VerificationTest[
  RandomArcheRegionNearest[ PathGraph[ { 1, 2, 3 } ], Graph[ { }, { } ], 1, All ],
  { },
  TestID -> "synthetic-t4-raw-empty-graph"
]

VerificationTest[
  Head /@ { RandomArcheRegionNearest[ PathGraph[ { 1, 2 } ], <| 3 -> 1 |>, 1, All ], RandomArcheRegionNearest[ PathGraph[ { 1, 2 } ], <| 1 -> symbolic |>, 1, All ], RandomArcheRegionNearest[ PathGraph[ { 1, 2 } ], { 99 }, 1, All ] },
  { RandomArcheRegionNearest, RandomArcheRegionNearest, RandomArcheRegionNearest },
  TestID -> "synthetic-t4-unsupported-density-and-region"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, Head /@ { RandomArcheMidpoint[ graph, ArcheMidpoint[ 1, 3 ], "Typo" -> 1 ], ArcheMeasurement[ graph, ArchePerpendicularBisector[ 1 ], "VertexDensity" ], RandomArcheRegionNearest[ graph, ArcheRegionNearest[ UnknownConstruction[ 1 ], 2 ], All ] } ],
  { RandomArcheMidpoint, ArcheMeasurement, RandomArcheRegionNearest },
  TestID -> "synthetic-t4-unsupported-token-forms"
]

VerificationTest[
  With[ { graph = PathGraph[ { 1, RandomArcheMidpoint[ "label" ], 2 } ] },
    RandomArcheMidpoint[ graph, ArcheMidpoint[ 1, 2 ], Automatic, "NextVertexFunction" -> Identity ] ],
  RandomArcheMidpoint[ "label" ],
  TestID -> "synthetic-t4-sampler-headed-label-is-literal"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    BlockRandom[ { RandomArcheMidpoint[ graph, 1, 3, RandomSeeding -> None ], RandomArcheMidpoint[ graph, 1, 3, 2, RandomSeeding -> None ], RandomInteger[ 1000000 ] }, RandomSeeding -> 41 ] ===
      BlockRandom[ { RandomChoice[ { 2, 4 } ], RandomSample[ { 2, 4 }, 2 ], RandomInteger[ 1000000 ] }, RandomSeeding -> 41 ] ],
  True,
  TestID -> "synthetic-t4-midpoint-ambient-uniform-law"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    BlockRandom[ { RandomArcheRegionNearest[ graph, { 2, 4 }, 1, RandomSeeding -> None ], RandomArcheRegionNearest[ graph, { 2, 4 }, 1, 2, RandomSeeding -> None ], RandomInteger[ 1000000 ] }, RandomSeeding -> 41 ] ===
      BlockRandom[ { RandomChoice[ { 2, 4 } ], RandomSample[ { 2, 4 }, 2 ], RandomInteger[ 1000000 ] }, RandomSeeding -> 41 ] ],
  True,
  TestID -> "synthetic-t4-regionnearest-ambient-uniform-law"
]


VerificationTest[
  With[ { graph = GridGraph[ { 3, 3 } ] },
    ArcheMeasurement[ graph, ArcheMidpoint[ 1, 9 ], "VertexDensity" ] ],
  <| 3 -> 1, 5 -> 4, 7 -> 1 |>,
  TestID -> "synthetic-midpoint-retains-central-shortest-path-occupation"
]

VerificationTest[
  ArcheMeasurement[ PathGraph[ Range[ 4 ] ], ArcheMidpoint[ 1, 4 ], "VertexDensity" ],
  <| 2 -> 1, 3 -> 1 |>,
  TestID -> "synthetic-midpoint-odd-distance-has-two-central-layers"
]

VerificationTest[
  With[ { graph = GridGraph[ { 3, 3 } ] },
    { dag = ArcheMeasurement[ graph, ArcheSegment[ 1, 9 ], "Graph" ] },
    Sort @ RandomArcheMidpoint[ graph, 1, 9, All ] ===
      Sort @ MinimalBy[ VertexList[ dag ], vertex |->
        Max[ GraphDistance[ dag, 1, vertex ], GraphDistance[ dag, vertex, 9 ] ] ] ],
  True,
  TestID -> "synthetic-midpoint-is-oriented-source-sink-center"
]

VerificationTest[
  With[ { graph = GridGraph[ { 3, 3 } ] },
    ArcheMeasurement[ graph, ArcheMidpoint[ 1, 9 ], "VertexDensity" ] ===
      ArcheMeasurement[ graph, ArcheMidpoint[ 9, 1 ], "VertexDensity" ] ],
  True,
  TestID -> "synthetic-midpoint-reversing-segment-preserves-center-density"
]

VerificationTest[
  RandomArcheMidpoint[ PathGraph[ { 4, 3, 2, 1 } ], 1, 4, All ],
  { 3, 2 },
  TestID -> "synthetic-midpoint-center-pool-retains-graph-vertex-order"
]


VerificationTest[
  With[ { graph = PathGraph[ { 1, 2, ArcheMidpoint[ 1, 2 ] } ] },
    { RandomArcheMidpoint[ graph, 1, 2, All ],
      ArcheMeasurement[ graph, ArcheMidpoint[ 1, 2 ], "VertexDensity" ] } ],
  { { 1, 2 }, <| ArcheMidpoint[ 1, 2 ] -> 1 |> },
  TestID -> "synthetic-midpoint-sampling-keeps-token-headed-vertex-label-literal"
]


VerificationTest[
  RandomArchePoint[ PathGraph[ Range[ 3 ] ], ArchePoint[ <| 1 -> 0, 3 -> -2 |> ], All ],
  { 3 },
  TestID -> "synthetic-explicit-point-excludes-zero-density"
]

VerificationTest[
  RandomArchePoint[ PathGraph[ Range[ 3 ] ],
    ArchePoint[ ArcheIntersection[ <| 1 -> 0, 2 -> 1 |>, { 1, 2 } ] ], All ],
  { 2 },
  TestID -> "synthetic-composite-point-excludes-zero-density"
]

(* a list of properties gives an Association for the three synthetic heads too; on the 4-cycle all three are { 2, 4 } *)
VerificationTest[
  ArcheMeasurement[ CycleGraph[ 4 ], #, { "VertexDensity", "CountingMeasure" } ] & /@
    { ArcheMidpoint[ 1, 3 ], ArchePerpendicularBisector[ 1, 3 ], ArcheRegionNearest[ ArcheBall[ 3, 1 ], 1 ] },
  ConstantArray[ <| "VertexDensity" -> <| 2 -> 1, 4 -> 1 |>, "CountingMeasure" -> 2 |>, 3 ],
  TestID -> "synthetic-heads-take-a-property-list"
]
