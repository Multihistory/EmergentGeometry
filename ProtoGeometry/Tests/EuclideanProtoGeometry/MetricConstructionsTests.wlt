VerificationTest[
  With[ { token = ProtoHalfLine[ 1, 2 ] }, HoldComplete[ token ] ],
  HoldComplete[ ProtoHalfLine[ 1, 2 ] ],
  TestID -> "synthetic-halfline-inert"
]


VerificationTest[
  With[ { token = ProtoInfiniteLine[ { 1, 2 } ] }, HoldComplete[ token ] ],
  HoldComplete[ ProtoInfiniteLine[ { 1, 2 } ] ],
  TestID -> "synthetic-line-germ-stays-inert"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ { 1, 2 } ], ProtoSegment[ 1, 2 ], "Midpoint" ],
  { 1, 2 },
  TestID -> "synthetic-midpoint-retains-middle-layers"
]


VerificationTest[
  { NameQ[ "ProtoGeometry`RandomProtoRepresentative" ],
    Names[ "ProtoGeometry`RandomProtoRepresentative" ] },
  { False, {} },
  TestID -> "synthetic-removed-generic-name-absent-without-interning"
]


VerificationTest[
  RandomProtoPoint[ PathGraph[ { 3, 1, 2 } ], ProtoPoint[], All ],
  { 3, 1, 2 },
  TestID -> "synthetic-point-token-pool-retains-vertex-order"
]


VerificationTest[
  RandomProtoPoint[ PathGraph[ { 1, 2 } ], ProtoPoint[ 2 ], All ],
  { 2 },
  TestID -> "synthetic-fixed-integer-point-is-not-count"
]


VerificationTest[
  RandomProtoSegment[ PathGraph[ { 1, 2, 3 } ], ProtoSegment[ 1, 3, 1 ], All ],
  { { 1, 2, 3, 2, 1 } },
  TestID -> "synthetic-polyline-retains-repeated-traversal"
]


VerificationTest[
  RandomProtoInfiniteLine[ PathGraph[ Range[ 3 ] ],
    ProtoInfiniteLine[ PathGraph[ { 1, 2 }, DirectedEdges -> True ] ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-line-graph-germ-retains-middle-edges"
]


VerificationTest[
  With[ { graph = Graph[ Range[ 5 ], UndirectedEdge @@@
      { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ] },
    { cycles = RandomProtoCircle[ graph, 1, 1, All ] },
    { Length[ cycles ], Sort /@ cycles, Length /@ cycles } ],
  { 1, { { 2, 3, 4, 5 } }, { 4 } },
  TestID -> "synthetic-circle-shortest-separating-cycle-carrier"
]


VerificationTest[
  With[ { graph = Graph[ Range[ 5 ], UndirectedEdge @@@
      { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ] },
    Sort @ RandomProtoArc[ graph, 1, { 2, 4 }, All ] ],
  { { 2, 3, 4 }, { 2, 5, 4 } },
  TestID -> "synthetic-open-arc-two-ordered-geodesics"
]


VerificationTest[
  With[ { graph = Graph[ Range[ 5 ], UndirectedEdge @@@
      { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ] },
    Sort /@ RandomProtoArc[ graph, ProtoArc[ 1, { 2, 2 }, "RadiusDelta" -> 0 ], All ] ],
  { { 2, 3, 4, 5 } },
  TestID -> "synthetic-closed-arc-is-cycle-not-open-degenerate-pair"
]


VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    { bare = RandomProtoRegularPolygon[ graph, { 1, 2 }, 4, All ],
      tokens = RandomProtoRegularPolygon[ graph, ProtoRegularPolygon[ { 1, 2 }, 4 ], All ] },
    { Length[ bare ], AllTrue[ First[ bare ], GraphQ ], Sort /@ tokens,
      tokens === RandomProtoRegularPolygon[ graph, ProtoRegularPolygon[ { 1, 2 }, 4 ], All ] } ],
  { 1, True, { { 1, 2, 3, 4 } }, True },
  TestID -> "synthetic-regular-polygon-preserves-leg-versus-token-carriers"
]


VerificationTest[
  RandomProtoPlane[ PathGraph[ { 1, 2, 3 } ], 1, 3, All ],
  { { 2 } },
  TestID -> "synthetic-plane-minimal-separating-set"
]


VerificationTest[
  RandomProtoPlane[ CompleteGraph[ 3 ], ProtoPlane[ 1, 2 ], All ],
  {},
  TestID -> "synthetic-plane-is-not-exact-bisector-locus"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoBall[ 3, 1 ], "VertexDensity" ],
  { 2, 3, 4 },
  TestID -> "synthetic-ball-support"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoShell[ 3, { 1, 2 } ], "VertexDensity" ],
  { 1, 2, 4, 5 },
  TestID -> "synthetic-shell-band-support"
]


VerificationTest[
  RandomProtoSphere[ PathGraph[ { 1, 2, 3 } ], ProtoSphere[ 2, 1 ], All, Properties -> {} ],
  { { 1, 3 } },
  TestID -> "synthetic-sphere-token-routes-properties-to-existing-engine"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoTube[ { 2, 3 }, 1, Method -> "Balls" ], "VertexDensity" ],
  { 1, 2, 3, 4 },
  TestID -> "synthetic-tube-balls-support"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoCylinder[ { 2, 3 }, 0, Method -> "Balls" ], "VertexDensity" ],
  { 2, 3 },
  TestID -> "synthetic-cylinder-forwards-explicit-method"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoCone[ { 2, 3 }, 1, Method -> "Balls" ], "VertexDensity" ],
  { 2, 3, 4 },
  TestID -> "synthetic-cone-preserves-apex-profile"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoSolidOfRevolution[ { 2, 3 }, i |-> 0, Method -> "Balls" ], "VertexDensity" ],
  { 2, 3 },
  TestID -> "synthetic-revolution-preserves-function-profile"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ { 1, 2, 3 } ], ProtoBallHull[ { 2 } ], "VertexDensity" ],
  { 2 },
  TestID -> "synthetic-ball-hull-omitted-band"
]


VerificationTest[
  With[ { graph = PathGraph[ { 1, 2, 3 } ] },
    Keys @ ProtoMeasurement[ graph, #, "VertexDensity" ] & /@
      { ProtoConvexHull[ { 1, 3 }, 0 ], ProtoConvexHull[ { 1, 3 } ] } ],
  { { 1, 3 }, { 1, 2, 3 } },
  TestID -> "synthetic-convex-hull-round-zero-and-closure"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ { 1, 2, 3 } ], ProtoQuadric[ { 1, 3 }, { 0, 0 }, { 1, -1 } ], "VertexDensity" ],
  { 2 },
  TestID -> "synthetic-quadric-retains-signed-weight-band"
]


VerificationTest[
  RandomProtoWalk[ PathGraph[ { 1, 2, 3 } ], ProtoWalk[ 1, 2, 1 ], All ],
  { { 1, 2, 1 } },
  TestID -> "synthetic-fixed-walk-token-does-not-grow"
]


VerificationTest[
  RandomProtoGeodesic[ PathGraph[ { 1, 2, 3 } ], ProtoGeodesic[ { 1, 2 }, Infinity ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-geodesic-token-keeps-sequence-carrier"
]


VerificationTest[
  With[ { pool = RandomProtoEllipse[ CycleGraph[ 4 ], ProtoEllipse[ { 1, 3 }, 2, Properties -> {} ], All ] },
    { Length[ pool ], AllTrue[ pool, GraphQ ], Sort /@ ( VertexList /@ pool ) } ],
  { 1, True, { { 1, 2, 3, 4 } } },
  TestID -> "synthetic-ellipse-token-preserves-cycle-graph"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ { 1, 2, 3 } ], ProtoIntersection[ ProtoBall[ 1, 1 ], ProtoBall[ 3, 1 ] ], "VertexDensity" ],
  { 2 },
  TestID -> "synthetic-intersection-support"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ { 1, 2, 3 } ], ProtoUnion[ ProtoBall[ 1, 0 ], ProtoBall[ 3, 0 ] ], "VertexDensity" ],
  { 1, 3 },
  TestID -> "synthetic-union-support"
]


VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ { 1, 2 } ], ProtoShell[ 1, 5 ], "VertexDensity" ],
  {},
  TestID -> "synthetic-empty-region-has-empty-support"
]


VerificationTest[
  Head @ RandomProtoCircle[ CycleGraph[ 4 ], 1, 1, All, "NextVertexFunction" -> RandomChoice ],
  RandomProtoCircle,
  TestID -> "synthetic-randomchoice-all-remains-unsupported"
]


VerificationTest[
  With[ { graph = Graph[ { {}, { 1, 2 } }, { UndirectedEdge[ {}, { 1, 2 } ] } ] },
    { RandomProtoPoint[ graph, ProtoPoint[ {} ], All ],
      RandomProtoSceneInstance[ ProtoScene[ { p }, { p == ProtoPoint[ {} ] } ], graph, All ] } ],
  { { {} }, { ProtoSceneInstance[ <| p -> {} |> ] } },
  TestID -> "synthetic-empty-list-point-scene"
]

VerificationTest[
  With[ { graph = PathGraph[ { 1, 2 } ] },
    RandomProtoSceneInstance[ ProtoScene[ { region }, { region == ProtoShell[ 1, 5 ] } ], graph, All ] ],
  { ProtoSceneInstance[ <| region -> {} |> ] },
  TestID -> "synthetic-empty-region-scene"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 5 ] ] },
    BlockRandom[
      RandomProtoPoint[ graph, All, RandomSeeding -> None ];
      RandomProtoSegment[ graph, ProtoSegment[ 1, 5 ], All, RandomSeeding -> None ];
      RandomProtoHalfLine[ graph, ProtoHalfLine[ 2, 3 ], All, RandomSeeding -> None ];
      RandomProtoInfiniteLine[ graph, ProtoInfiniteLine[ 2, 3 ], All, RandomSeeding -> None ];
      Keys @ ProtoMeasurement[ graph, ProtoBall[ 3, 1 ], "VertexDensity" ];
      Keys @ ProtoMeasurement[ graph, ProtoUnion[ ProtoBall[ 1, 0 ], ProtoBall[ 5, 0 ] ], "VertexDensity" ];
      ProtoMeasurement[ graph, ProtoHalfLine[ 2, 3 ], "VertexDensity" ];
      RandomInteger[ 1000000 ], RandomSeeding -> 71 ] ===
      BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 71 ] ],
  True,
  TestID -> "synthetic-t3-all-identity-readers-rng-neutral"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ] ] },
    Head /@ { RandomProtoPoint[ graph, -1 ],
      RandomProtoSegment[ graph, ProtoSegment[ 1, 3 ], -1 ],
      RandomProtoCircle[ graph, 2, 1, "Typo" -> 1 ],
      RandomProtoWalk[ graph, ProtoWalk[ 1, 2 ], Properties -> { "Simple" } ] } ],
  { RandomProtoPoint, RandomProtoSegment, RandomProtoCircle, RandomProtoWalk },
  TestID -> "synthetic-unsupported-counts-options-and-token-growth-rules"
]

VerificationTest[
  With[ { graph = PathGraph[ { ProtoInfiniteLine[ 1 ], ProtoHalfLine[ 2 ] } ] },
    { RandomProtoPoint[ graph, ProtoPoint[ ProtoInfiniteLine[ 1 ] ], All ],
      ProtoMeasurement[ graph, ProtoHalfLine[ ProtoInfiniteLine[ 1 ], ProtoHalfLine[ 2 ] ], "VertexDensity" ] } ],
  { { ProtoInfiniteLine[ 1 ] }, <| ProtoHalfLine[ 2 ] -> 1, ProtoInfiniteLine[ 1 ] -> 1 |> },
  TestID -> "synthetic-heads-inside-vertex-labels-stay-literal"
]

VerificationTest[
  Head @ RandomProtoSceneInstance[ ProtoScene[ { p }, { p == UnknownConstruction[ 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  RandomProtoSceneInstance,
  TestID -> "synthetic-unsupported-scene-pool"
]

VerificationTest[
  With[ { graph = PathGraph[ { 1, 2, 3 } ] },
    { RandomProtoInfiniteLine[ graph, ProtoInfiniteLine[ 2 ], All ],
      RandomProtoInfiniteLine[ graph, ProtoInfiniteLine[ PathGraph[ { { 1, 1 }, { 2, 2 } }, DirectedEdges -> True ] ], All ] } ],
  { { { 1, 2, 3 }, { 3, 2, 1 } }, { { 1, 2, 3 } } },
  TestID -> "synthetic-vertex-and-position-spelled-graph-line-germs"
]

VerificationTest[
  With[ { graph = PetersenGraph[] },
    { RandomProtoPoint[ graph, ProtoIntersection[ ProtoCircle[ 1, 2 ], ProtoCircle[ 7, 2 ] ], All ],
      RandomProtoPoint[ graph, ProtoUnion[ ProtoCircle[ 1, 2 ], ProtoCircle[ 7, 2 ] ], All ] ===
        Union @@ Join[ RandomProtoCircle[ graph, ProtoCircle[ 1, 2 ], All ],
          RandomProtoCircle[ graph, ProtoCircle[ 7, 2 ], All ] ] } ],
  { { 5, 9, 10 }, True },
  TestID -> "synthetic-set-operations-use-complete-circle-pools"
]

VerificationTest[
  With[ { token = ProtoMidpoint[ p, q ] /. { p -> 1, q -> 2 } }, HoldComplete[ token ] ],
  HoldComplete[ ProtoMidpoint[ 1, 2 ] ],
  TestID -> "synthetic-t4-inert"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, RandomProtoMidpoint[ graph, 1, 3, All ] === RandomProtoMidpoint[ graph, ProtoMidpoint[ 1, 3 ], All ] ],
  True,
  TestID -> "synthetic-t4-midpoint-bare-token"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, RandomProtoRegionNearest[ graph, ProtoBall[ 2, 1 ], 1, All ] === RandomProtoRegionNearest[ graph, ProtoRegionNearest[ ProtoBall[ 2, 1 ], 1 ], All ] ],
  True,
  TestID -> "synthetic-t4-regionnearest-bare-token"
]

VerificationTest[
  RandomProtoMidpoint[ PathGraph[ { 1, 2 } ], 1, 2, All ],
  { 1, 2 },
  TestID -> "synthetic-t4-k2-midpoint-central-pair"
]

VerificationTest[
  RandomProtoMidpoint[ CycleGraph[ 4 ], 1, 3, All ],
  { 2, 4 },
  TestID -> "synthetic-t4-c4-midpoint-ties"
]

VerificationTest[
  RandomProtoMidpoint[ PathGraph[ Range[ 4 ] ], 1, 4, All ],
  { 2, 3 },
  TestID -> "synthetic-t4-odd-distance"
]

VerificationTest[
  RandomProtoMidpoint[ Graph[ { 1, 2 }, { } ], 1, 2, All ],
  { },
  TestID -> "synthetic-t4-disconnected-midpoint"
]

VerificationTest[
  RandomProtoMidpoint[ PathGraph[ Range[ 3 ] ], 2, 2, All ],
  { 2 },
  TestID -> "synthetic-t4-same-midpoint"
]

VerificationTest[
  Keys @ ProtoMeasurement[ CompleteGraph[ 3 ], ProtoPerpendicularBisector[ 1, 2 ], "VertexDensity" ],
  { 3 },
  TestID -> "synthetic-t4-k3-bisector"
]

VerificationTest[
  Keys @ ProtoMeasurement[ PathGraph[ { 1, 2 } ], ProtoPerpendicularBisector[ 1, 2 ], "VertexDensity" ],
  { },
  TestID -> "synthetic-t4-k2-bisector-empty"
]

VerificationTest[
  Keys @ ProtoMeasurement[ Graph[ { 1, 2, 3 }, { UndirectedEdge[ 1, 2 ] } ], ProtoPerpendicularBisector[ 1, 3 ], "VertexDensity" ],
  { },
  TestID -> "synthetic-t4-disconnected-bisector"
]

VerificationTest[
  Keys @ ProtoMeasurement[ Graph[ { 1, 2, 3 }, { UndirectedEdge[ 1, 2 ] } ], ProtoPerpendicularBisector[ 1, 1 ], "VertexDensity" ],
  { 1, 2 },
  TestID -> "synthetic-t4-same-bisector-component"
]

VerificationTest[
  RandomProtoRegionNearest[ CycleGraph[ 4 ], { 1, 3 }, 2, All ],
  { 1, 3 },
  TestID -> "synthetic-t4-nearest-ties"
]

VerificationTest[
  RandomProtoRegionNearest[ CycleGraph[ 4 ], { 1, 3 }, 1, All ],
  { 1 },
  TestID -> "synthetic-t4-nearest-in-support"
]

VerificationTest[
  RandomProtoRegionNearest[ PathGraph[ Range[ 3 ] ], <| 1 -> 0, 3 -> -2 |>, 1, All ],
  { 3 },
  TestID -> "synthetic-t4-nonzero-density"
]

VerificationTest[
  RandomProtoRegionNearest[ Graph[ { 1, 2 }, { } ], { 2 }, 1, All ],
  { },
  TestID -> "synthetic-t4-nearest-unreachable"
]

VerificationTest[
  RandomProtoRegionNearest[ PathGraph[ { 1, 2 } ], { }, 1, All ],
  { },
  TestID -> "synthetic-t4-nearest-empty-list"
]

VerificationTest[
  RandomProtoRegionNearest[ PathGraph[ { 1, 2 } ], <| |>, 1, All ],
  { },
  TestID -> "synthetic-t4-nearest-empty-density"
]

VerificationTest[
  RandomProtoRegionNearest[ PathGraph[ { 1, 2 } ], ProtoShell[ 1, 5 ], 1, All ],
  { },
  TestID -> "synthetic-t4-nearest-empty-construction"
]

VerificationTest[
  Head @ RandomProtoRegionNearest[ PathGraph[ { 1, 2 } ], UnknownConstruction[ 1 ], 1, All ],
  RandomProtoRegionNearest,
  TestID -> "synthetic-t4-unsupported-support"
]

VerificationTest[
  With[ { graph = Graph[ { { 0, 0 }, { 1, 0 }, { 2, 0 } }, { UndirectedEdge[ { 0, 0 }, { 1, 0 } ], UndirectedEdge[ { 1, 0 }, { 2, 0 } ] } ] }, { RandomProtoMidpoint[ graph, { 0, 0 }, { 2, 0 }, All ], RandomProtoRegionNearest[ graph, { 1, 0 }, { 0, 0 }, All ] } ],
  { { { 1, 0 } }, { { 1, 0 } } },
  TestID -> "synthetic-t4-list-labels"
]

VerificationTest[
  With[ { graph = PathGraph[ { ProtoMidpoint[ 1, 2 ], ProtoPlane[ 3, 4 ], ProtoSegment[ 5, 6 ] } ] }, RandomProtoMidpoint[ graph, ProtoMidpoint[ 1, 2 ], ProtoSegment[ 5, 6 ], All ] ],
  { ProtoPlane[ 3, 4 ] },
  TestID -> "synthetic-t4-proto-headed-labels"
]

VerificationTest[
  With[ { graph = Graph[ { 1, { }, 2 }, { UndirectedEdge[ 1, { } ], UndirectedEdge[ { }, 2 ] } ] }, { RandomProtoMidpoint[ graph, 1, 2, All ], RandomProtoMidpoint[ graph, 1, 2, 1 ], RandomProtoMidpoint[ graph, 1, 2 ], RandomProtoRegionNearest[ graph, { }, 1, All ] } ],
  { { { } }, { { } }, { }, { { } } },
  TestID -> "synthetic-t4-empty-list-label"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, { RandomProtoMidpoint[ graph, 1, 3, 0 ], RandomProtoMidpoint[ graph, 1, 3, 1, "NextVertexFunction" -> Identity ], RandomProtoMidpoint[ graph, 1, 3, 2, "NextVertexFunction" -> Identity ], RandomProtoMidpoint[ graph, 1, 3, 3 ], RandomProtoMidpoint[ graph, 1, 3, UpTo[ 3 ], "NextVertexFunction" -> Identity ], RandomProtoMidpoint[ graph, 1, 3, Automatic, "NextVertexFunction" -> Identity ] } ],
  { { }, { 2 }, { 2, 4 }, { }, { 2, 4 }, 2 },
  TestID -> "synthetic-t4-counts"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, BlockRandom[ RandomProtoMidpoint[ graph, 1, 3, All, RandomSeeding -> None ]; RandomProtoMidpoint[ graph, 1, 3, 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ]; RandomInteger[ 1000000 ], RandomSeeding -> 71 ] === BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 71 ] ],
  True,
  TestID -> "synthetic-t4-midpoint-rng-neutral"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, BlockRandom[ Table[ RandomProtoMidpoint[ graph, 1, 3, RandomSeeding -> None ], { 10 } ], RandomSeeding -> 41 ] === BlockRandom[ Table[ RandomProtoMidpoint[ graph, 1, 3, RandomSeeding -> None ], { 10 } ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "synthetic-t4-midpoint-seed"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, Head /@ { RandomProtoMidpoint[ graph, 1, 3, -1 ], RandomProtoMidpoint[ graph, 1, 3, All, "NextVertexFunction" -> RandomChoice ], RandomProtoMidpoint[ graph, 1, 3, "Typo" -> 1 ] } ],
  { RandomProtoMidpoint, RandomProtoMidpoint, RandomProtoMidpoint },
  TestID -> "synthetic-t4-midpoint-unsupported"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, BlockRandom[ RandomProtoRegionNearest[ graph, { 1, 3 }, 2, All, RandomSeeding -> None ]; RandomProtoRegionNearest[ graph, { 1, 3 }, 2, 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ]; RandomInteger[ 1000000 ], RandomSeeding -> 71 ] === BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 71 ] ],
  True,
  TestID -> "synthetic-t4-regionnearest-rng-neutral"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, BlockRandom[ Table[ RandomProtoRegionNearest[ graph, { 1, 3 }, 2, RandomSeeding -> None ], { 10 } ], RandomSeeding -> 41 ] === BlockRandom[ Table[ RandomProtoRegionNearest[ graph, { 1, 3 }, 2, RandomSeeding -> None ], { 10 } ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "synthetic-t4-regionnearest-seed"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, Head /@ { RandomProtoRegionNearest[ graph, { 1, 3 }, 2, -1 ], RandomProtoRegionNearest[ graph, { 1, 3 }, 2, All, "NextVertexFunction" -> RandomChoice ], RandomProtoRegionNearest[ graph, { 1, 3 }, 2, "Typo" -> 1 ] } ],
  { RandomProtoRegionNearest, RandomProtoRegionNearest, RandomProtoRegionNearest },
  TestID -> "synthetic-t4-regionnearest-unsupported"
]

VerificationTest[
  With[ { graph = PathGraph[ Range[ 3 ], DirectedEdges -> True ] }, Head /@ { RandomProtoMidpoint[ graph, 1, 2, All ], ProtoMeasurement[ graph, ProtoPerpendicularBisector[ 1, 2 ], "VertexDensity" ], RandomProtoRegionNearest[ graph, { 1 }, 2, All ] } ],
  { RandomProtoMidpoint, ProtoMeasurement, RandomProtoRegionNearest },
  TestID -> "synthetic-t4-unsupported-directed"
]

VerificationTest[
  With[ { graph = Graph[ Range[ 3 ], { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ] }, EdgeWeight -> { 1, 1 } ] }, Head /@ { RandomProtoMidpoint[ graph, 1, 2, All ], ProtoMeasurement[ graph, ProtoPerpendicularBisector[ 1, 2 ], "VertexDensity" ], RandomProtoRegionNearest[ graph, { 1 }, 2, All ] } ],
  { RandomProtoMidpoint, ProtoMeasurement, RandomProtoRegionNearest },
  TestID -> "synthetic-t4-unsupported-weighted"
]

VerificationTest[
  With[ { graph = Graph[ Range[ 3 ], { UndirectedEdge[ 1, 1 ], UndirectedEdge[ 1, 2 ] } ] }, Head /@ { RandomProtoMidpoint[ graph, 1, 2, All ], ProtoMeasurement[ graph, ProtoPerpendicularBisector[ 1, 2 ], "VertexDensity" ], RandomProtoRegionNearest[ graph, { 1 }, 2, All ] } ],
  { RandomProtoMidpoint, ProtoMeasurement, RandomProtoRegionNearest },
  TestID -> "synthetic-t4-unsupported-loop"
]

VerificationTest[
  Head /@ { RandomProtoMidpoint[ Graph[ { }, { } ], 1, 1, All ], RandomProtoRegionNearest[ Graph[ { }, { } ], { }, 1, All ] },
  { RandomProtoMidpoint, RandomProtoRegionNearest },
  TestID -> "synthetic-t4-empty-graph-anchors-unsupported"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, { RandomProtoRegionNearest[ graph, { 2, 4 }, 1, 0, "NextVertexFunction" -> Identity ], RandomProtoRegionNearest[ graph, { 2, 4 }, 1, 1, "NextVertexFunction" -> Identity ], RandomProtoRegionNearest[ graph, { 2, 4 }, 1, 2, "NextVertexFunction" -> Identity ], RandomProtoRegionNearest[ graph, { 2, 4 }, 1, 3, "NextVertexFunction" -> Identity ], RandomProtoRegionNearest[ graph, { 2, 4 }, 1, UpTo[ 3 ], "NextVertexFunction" -> Identity ], RandomProtoRegionNearest[ graph, { 2, 4 }, 1, Automatic, "NextVertexFunction" -> Identity ] } ],
  { { }, { 2 }, { 2, 4 }, { }, { 2, 4 }, 2 },
  TestID -> "synthetic-t4-regionnearest-counts"
]

VerificationTest[
  RandomProtoRegionNearest[ PathGraph[ { 1, 2, 3 } ], PathGraph[ { 2, 3 } ], 1, All ],
  { 2 },
  TestID -> "synthetic-t4-raw-graph-support"
]

VerificationTest[
  RandomProtoRegionNearest[ PathGraph[ { 1, 2, 3 } ], Graph[ { }, { } ], 1, All ],
  { },
  TestID -> "synthetic-t4-raw-empty-graph"
]

VerificationTest[
  Head /@ { RandomProtoRegionNearest[ PathGraph[ { 1, 2 } ], <| 3 -> 1 |>, 1, All ], RandomProtoRegionNearest[ PathGraph[ { 1, 2 } ], <| 1 -> symbolic |>, 1, All ], RandomProtoRegionNearest[ PathGraph[ { 1, 2 } ], { 99 }, 1, All ] },
  { RandomProtoRegionNearest, RandomProtoRegionNearest, RandomProtoRegionNearest },
  TestID -> "synthetic-t4-unsupported-density-and-region"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] }, Head /@ { RandomProtoMidpoint[ graph, ProtoMidpoint[ 1, 3 ], "Typo" -> 1 ], ProtoMeasurement[ graph, ProtoPerpendicularBisector[ 1 ], "VertexDensity" ], RandomProtoRegionNearest[ graph, ProtoRegionNearest[ UnknownConstruction[ 1 ], 2 ], All ] } ],
  { RandomProtoMidpoint, ProtoMeasurement, RandomProtoRegionNearest },
  TestID -> "synthetic-t4-unsupported-token-forms"
]

VerificationTest[
  With[ { graph = PathGraph[ { 1, RandomProtoMidpoint[ "label" ], 2 } ] },
    RandomProtoMidpoint[ graph, ProtoMidpoint[ 1, 2 ], Automatic, "NextVertexFunction" -> Identity ] ],
  RandomProtoMidpoint[ "label" ],
  TestID -> "synthetic-t4-sampler-headed-label-is-literal"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    BlockRandom[ { RandomProtoMidpoint[ graph, 1, 3, RandomSeeding -> None ], RandomProtoMidpoint[ graph, 1, 3, 2, RandomSeeding -> None ], RandomInteger[ 1000000 ] }, RandomSeeding -> 41 ] ===
      BlockRandom[ { RandomChoice[ { 2, 4 } ], RandomSample[ { 2, 4 }, 2 ], RandomInteger[ 1000000 ] }, RandomSeeding -> 41 ] ],
  True,
  TestID -> "synthetic-t4-midpoint-ambient-uniform-law"
]

VerificationTest[
  With[ { graph = CycleGraph[ 4 ] },
    BlockRandom[ { RandomProtoRegionNearest[ graph, { 2, 4 }, 1, RandomSeeding -> None ], RandomProtoRegionNearest[ graph, { 2, 4 }, 1, 2, RandomSeeding -> None ], RandomInteger[ 1000000 ] }, RandomSeeding -> 41 ] ===
      BlockRandom[ { RandomChoice[ { 2, 4 } ], RandomSample[ { 2, 4 }, 2 ], RandomInteger[ 1000000 ] }, RandomSeeding -> 41 ] ],
  True,
  TestID -> "synthetic-t4-regionnearest-ambient-uniform-law"
]


VerificationTest[
  With[ { graph = GridGraph[ { 3, 3 } ] },
    ProtoMeasurement[ graph, ProtoMidpoint[ 1, 9 ], "VertexDensity" ] ],
  <| 3 -> 1, 5 -> 4, 7 -> 1 |>,
  TestID -> "synthetic-midpoint-retains-central-shortest-path-occupation"
]

VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 4 ] ], ProtoMidpoint[ 1, 4 ], "VertexDensity" ],
  <| 2 -> 1, 3 -> 1 |>,
  TestID -> "synthetic-midpoint-odd-distance-has-two-central-layers"
]

VerificationTest[
  With[ { graph = GridGraph[ { 3, 3 } ] },
    { dag = ProtoMeasurement[ graph, ProtoSegment[ 1, 9 ], "Graph" ] },
    Sort @ RandomProtoMidpoint[ graph, 1, 9, All ] ===
      Sort @ MinimalBy[ VertexList[ dag ], vertex |->
        Max[ GraphDistance[ dag, 1, vertex ], GraphDistance[ dag, vertex, 9 ] ] ] ],
  True,
  TestID -> "synthetic-midpoint-is-oriented-source-sink-center"
]

VerificationTest[
  With[ { graph = GridGraph[ { 3, 3 } ] },
    ProtoMeasurement[ graph, ProtoMidpoint[ 1, 9 ], "VertexDensity" ] ===
      ProtoMeasurement[ graph, ProtoMidpoint[ 9, 1 ], "VertexDensity" ] ],
  True,
  TestID -> "synthetic-midpoint-reversing-segment-preserves-center-density"
]

VerificationTest[
  RandomProtoMidpoint[ PathGraph[ { 4, 3, 2, 1 } ], 1, 4, All ],
  { 3, 2 },
  TestID -> "synthetic-midpoint-center-pool-retains-graph-vertex-order"
]


VerificationTest[
  With[ { graph = PathGraph[ { 1, 2, ProtoMidpoint[ 1, 2 ] } ] },
    { RandomProtoMidpoint[ graph, 1, 2, All ],
      ProtoMeasurement[ graph, ProtoMidpoint[ 1, 2 ], "VertexDensity" ] } ],
  { { 1, 2 }, <| ProtoMidpoint[ 1, 2 ] -> 1 |> },
  TestID -> "synthetic-midpoint-sampling-keeps-token-headed-vertex-label-literal"
]


VerificationTest[
  RandomProtoPoint[ PathGraph[ Range[ 3 ] ], ProtoPoint[ <| 1 -> 0, 3 -> -2 |> ], All ],
  { 3 },
  TestID -> "synthetic-explicit-point-excludes-zero-density"
]

VerificationTest[
  RandomProtoPoint[ PathGraph[ Range[ 3 ] ],
    ProtoPoint[ ProtoIntersection[ <| 1 -> 0, 2 -> 1 |>, { 1, 2 } ] ], All ],
  { 2 },
  TestID -> "synthetic-composite-point-excludes-zero-density"
]

(* a list of properties gives an Association for the three synthetic heads too; on the 4-cycle all three are { 2, 4 } *)
VerificationTest[
  ProtoMeasurement[ CycleGraph[ 4 ], #, { "VertexDensity", "CountingMeasure" } ] & /@
    { ProtoMidpoint[ 1, 3 ], ProtoPerpendicularBisector[ 1, 3 ], ProtoRegionNearest[ ProtoBall[ 3, 1 ], 1 ] },
  ConstantArray[ <| "VertexDensity" -> <| 2 -> 1, 4 -> 1 |>, "CountingMeasure" -> 2 |>, 3 ],
  TestID -> "synthetic-heads-take-a-property-list"
]
