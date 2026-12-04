VerificationTest[
  With[ { assertion = ArcheGeometricAssertion[ { p, q }, "Distinct" ] }, HoldComplete[ assertion ] ],
  HoldComplete[ ArcheGeometricAssertion[ { p, q }, "Distinct" ] ],
  TestID -> "synthetic-t6-assertion-inert"
]

VerificationTest[
  ArcheGeometricTest[ PathGraph[ { 1, 2 } ], ArcheGeometricAssertion[ { }, "Distinct" ] ],
  True,
  TestID -> "synthetic-t6-distinct-empty"
]

VerificationTest[
  ArcheGeometricTest[ PathGraph[ { 1, 2 } ], ArcheGeometricAssertion[ { 1 }, "Distinct" ] ],
  True,
  TestID -> "synthetic-t6-distinct-singleton"
]

VerificationTest[
  ArcheGeometricTest[ PathGraph[ { 1, 2 } ], ArcheGeometricAssertion[ { 1, 2 }, "Distinct" ] ],
  True,
  TestID -> "synthetic-t6-distinct-distinct"
]

VerificationTest[
  ArcheGeometricTest[ PathGraph[ { 1, 2 } ], ArcheGeometricAssertion[ { 1, 1 }, "Distinct" ] ],
  False,
  TestID -> "synthetic-t6-distinct-repeated"
]

VerificationTest[
  Head @ ArcheGeometricTest[ PathGraph[ { 1, 2 } ], ArcheGeometricAssertion[ { 1, p }, "Distinct" ] ],
  ArcheGeometricTest,
  TestID -> "synthetic-t6-unbound-assertion"
]

VerificationTest[
  ArcheGeometricTest[ PathGraph[ { 1, 2, 3 } ], ArcheGeometricAssertion[ { 1, ArcheBall[ 1, 1 ] }, "Member" ] ],
  True,
  TestID -> "synthetic-t6-member-1"
]

VerificationTest[
  ArcheGeometricTest[ PathGraph[ { 1, 2, 3 } ], ArcheGeometricAssertion[ { 3, ArcheBall[ 1, 1 ] }, "Member" ] ],
  False,
  TestID -> "synthetic-t6-member-3"
]

VerificationTest[
  ArcheGeometricTest[ CycleGraph[ 4 ], ArcheGeometricAssertion[ { 2, ArcheMidpoint[ 1, 3 ] }, "Member" ] ],
  True,
  TestID -> "synthetic-t6-member-midpoint"
]

VerificationTest[
  ArcheGeometricTest[ Graph[ { 1, 2 }, { } ], ArcheGeometricAssertion[ { 1, ArcheMidpoint[ 1, 2 ] }, "Member" ] ],
  False,
  TestID -> "synthetic-t6-member-empty"
]

VerificationTest[
  ArcheGeometricTest[ PathGraph[ { 1, 2 } ], ArcheGeometricAssertion[ { 1, <| 1 -> 0, 2 -> 1 |> }, "Member" ] ],
  False,
  TestID -> "synthetic-t6-member-zero-density"
]

VerificationTest[
  Head @ ArcheGeometricTest[ PathGraph[ { 1, 2 } ], ArcheGeometricAssertion[ { 1, unknown[ 1 ] }, "Member" ] ],
  ArcheGeometricTest,
  TestID -> "synthetic-t6-member-unsupported"
]

VerificationTest[
  ArcheGeometricTest[ CycleGraph[ 4 ], ArcheGeometricAssertion[ { { 1, 2 }, { 3, 4 } }, "EqualDistance" ] ],
  True,
  TestID -> "synthetic-t6-equal"
]

VerificationTest[
  ArcheGeometricTest[ CycleGraph[ 4 ], ArcheGeometricAssertion[ { { 1, 2 }, { 1, 3 } }, "EqualDistance" ] ],
  False,
  TestID -> "synthetic-t6-unequal"
]

VerificationTest[
  ArcheGeometricTest[ Graph[ { 1, 2, 3, 4 }, { } ], ArcheGeometricAssertion[ { { 1, 2 }, { 3, 4 } }, "EqualDistance" ] ],
  False,
  TestID -> "synthetic-t6-disconnected"
]

VerificationTest[
  Head @ ArcheGeometricTest[ CycleGraph[ 4 ], ArcheGeometricAssertion[ { 1 }, "Unknown" ] ],
  ArcheGeometricTest,
  TestID -> "synthetic-t6-unknown-property"
]

VerificationTest[
  Head @ ArcheGeometricTest[ Graph[ { 1, 2 }, { DirectedEdge[ 1, 2 ] } ], ArcheGeometricAssertion[ { 1, 2 }, "Distinct" ] ],
  ArcheGeometricTest,
  TestID -> "synthetic-t6-unsupported-domain"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArcheMidpoint[ 1, 3 ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomArcheSceneInstance[ scene, CycleGraph[ 4 ], All ] ],
  { 2, 4 },
  TestID -> "synthetic-t6-scene-midpoint"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePerpendicularBisector[ 1, 2 ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomArcheSceneInstance[ scene, CycleGraph[ 4 ], All ] ],
  { { } },
  TestID -> "synthetic-t6-scene-bisector-empty"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArcheRegionNearest[ { 1, 3 }, 2 ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomArcheSceneInstance[ scene, CycleGraph[ 4 ], All ] ],
  { 1, 3 },
  TestID -> "synthetic-t6-scene-nearest"
]

VerificationTest[
  RandomArcheSceneInstance[ ArcheScene[ { p }, { p == ArcheMidpoint[ 1, 2 ] } ], Graph[ { 1, 2 }, { } ], All ],
  { },
  TestID -> "synthetic-t6-scene-empty-point-pool"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArcheShell[ 1, 5 ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ] ],
  { { } },
  TestID -> "synthetic-t6-scene-empty-region-singleton"
]

VerificationTest[
  Length @ RandomArcheSceneInstance[ ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[], ArcheGeometricAssertion[ { p, q }, "Distinct" ] } ], PathGraph[ { 1, 2 } ], All ],
  2,
  TestID -> "synthetic-t6-scene-distinct"
]

VerificationTest[
  Length @ RandomArcheSceneInstance[ ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[], ArcheDistance[ p, q ] == 1 } ], PathGraph[ { 1, 2 } ], All ],
  2,
  TestID -> "synthetic-t6-scene-scalar-equality"
]

VerificationTest[
  Length @ RandomArcheSceneInstance[ ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[], ArcheMeasurement[ ArcheMidpoint[ p, q ], "Cardinality" ] == 2 } ], PathGraph[ { 1, 2 } ], All ],
  2,
  TestID -> "synthetic-t6-scene-measurement-equality"
]

VerificationTest[
  Length @ RandomArcheSceneInstance[ ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[], ArcheGeometricAssertion[ { p, ArcheBall[ q, 0 ] }, "Member" ] } ], PathGraph[ { 1, 2 } ], All ],
  2,
  TestID -> "synthetic-t6-scene-member"
]

VerificationTest[
  Head @ RandomArcheSceneInstance[ ArcheScene[ { p }, { p == ArchePoint[ 1 ], ArcheGeometricAssertion[ { p }, "Unknown" ] } ], PathGraph[ { 1, 2 } ], All ],
  RandomArcheSceneInstance,
  TestID -> "synthetic-t6-scene-unknown-is-not-empty"
]

VerificationTest[
  Head @ RandomArcheSceneInstance[ ArcheScene[ { p }, { p == ArchePoint[ 1 ], ArcheMeasurement[ ArcheMidpoint[ 1, 1 ], "Area" ] == 0 } ], PathGraph[ { 1, 2 } ], All ],
  RandomArcheSceneInstance,
  TestID -> "synthetic-t6-scene-unresolved-query-is-not-false"
]

VerificationTest[
  Head @ RandomArcheSceneInstance[ ArcheScene[ { p }, { p == unknown[ 1 ] } ], PathGraph[ { 1, 2 } ], All ],
  RandomArcheSceneInstance,
  TestID -> "synthetic-t6-unsupported-binding"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { ArcheSceneStep[ { p == ArchePoint[] } ], ArcheSceneStep[ { q == ArchePoint[] } ], ArcheGeometricAssertion[ { p, q }, "Distinct" ] } ] }, { Length @ RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2 } ], All, "Steps" -> 1 ], Length @ RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ], Length @ RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2 } ], 1, "Steps" -> 1 ] } ],
  { 2, 2, 1 },
  TestID -> "synthetic-t6-partial-and-count-independent"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { ArcheSceneStep[ { p == ArchePoint[] } ], ArcheSceneStep[ { q == ArchePoint[] } ], ArcheGeometricAssertion[ { q }, "Unknown" ] } ] }, { Length @ RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2 } ], All, "Steps" -> 1 ], Head @ RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ] } ],
  { 2, RandomArcheSceneInstance },
  TestID -> "synthetic-t6-pending-unknown-at-frontier"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePoint[] , ArcheGeometricAssertion[ { p, p }, "Distinct" ], ArcheGeometricAssertion[ { p }, "Unknown" ] } ] }, RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ] ],
  { },
  TestID -> "synthetic-t6-false-dominates-unsupported"
]

VerificationTest[
  With[ { graph = Graph[ { { }, { 1, 2 }, { 3, 4 } }, { UndirectedEdge[ { }, { 1, 2 } ], UndirectedEdge[ { 1, 2 }, { 3, 4 } ] } ], scene = ArcheScene[ { p }, { p == ArcheMidpoint[ { }, { } ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomArcheSceneInstance[ scene, graph, All ] ],
  { { } },
  TestID -> "synthetic-t6-empty-list-vertex"
]

VerificationTest[
  With[ { graph = Graph[ { { p, ArcheHalfLine[ 1, 2 ] }, { 3, 4 } }, { UndirectedEdge[ { p, ArcheHalfLine[ 1, 2 ] }, { 3, 4 } ] } ], scene = ArcheScene[ { p, q }, { q == ArchePoint[ { p, ArcheHalfLine[ 1, 2 ] } ] } ] }, ( instance |-> instance[[ 1 ]][ q ] ) /@ RandomArcheSceneInstance[ scene, graph, All, <| p -> 9 |> ] ],
  { { p, ArcheHalfLine[ 1, 2 ] } },
  TestID -> "synthetic-t6-label-interior-not-rewritten"
]

VerificationTest[
  With[ { literal = { p, ArcheHalfLine[ 1, 2 ] }, other = { 3, 4 } },
    With[ { graph = Graph[ { literal, other }, { UndirectedEdge[ literal, other ] } ],
        scene = ArcheScene[ { p, q }, {
          ArcheSceneStep[ { q == ArchePoint[] } ],
          ArcheSceneStep[ { p == ArchePoint[ other ] } ],
          ArcheGeometricAssertion[ { q, literal }, "Distinct" ] } ] },
      { ArcheSceneInstance[ #, q ] & /@ RandomArcheSceneInstance[ scene, graph, All, "Steps" -> 1 ],
        ArcheSceneInstance[ #, { p, q } ] & /@ RandomArcheSceneInstance[ scene, graph, All ] } ] ],
  { { { 3, 4 } }, { { { 3, 4 }, { 3, 4 } } } },
  TestID -> "synthetic-t6-assertion-label-interior-not-dependency"
]

VerificationTest[
  With[ { graph = Graph[ { { }, { 1, 2 } }, { UndirectedEdge[ { }, { 1, 2 } ] } ] }, { ArcheGeometricTest[ graph, ArcheGeometricAssertion[ { { }, { 1, 2 } }, "Distinct" ] ], ArcheGeometricTest[ graph, ArcheGeometricAssertion[ { { }, { { } } }, "Member" ] ], ArcheGeometricTest[ graph, ArcheGeometricAssertion[ { { { }, { 1, 2 } }, { { 1, 2 }, { } } }, "EqualDistance" ] ] } ],
  { True, True, True },
  TestID -> "synthetic-t6-list-label-assertions"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { { p, q } == ArcheSegment[ { 1, 2 }, { 3, 4 } ] } ],
      graph = CompleteGraph[ 4 ] },
    { ArcheSceneInstance[ #, { p, q } ] & /@ RandomArcheSceneInstance[ scene, graph, All, <| p -> 1 |> ],
      RandomArcheSceneInstance[ scene, graph, <| p -> 4, q -> 4 |> ] } ],
  { { { 1, 3 }, { 1, 4 } }, {} },
  TestID -> "synthetic-t6-fixed-partial-tuple"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePoint[], ArcheDistance[ p, 1 ] == 0 } ] }, { scene[ "Constructions" ], Length @ RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ] } ],
  { <| p -> ArchePoint[] |>, 1 },
  TestID -> "synthetic-t6-equality-not-binding"
]

VerificationTest[
  Keys @ ArcheMeasurement[ CycleGraph[ 4 ], ArcheIntersection[ ArcheMidpoint[ 1, 3 ], ArcheBall[ 2, 0 ] ], "VertexDensity" ],
  { 2 },
  TestID -> "synthetic-t6-exact-family-set-operation"
]

VerificationTest[
  BlockRandom[ ArcheGeometricTest[ CycleGraph[ 4 ], ArcheGeometricAssertion[ { 2, ArcheMidpoint[ 1, 3 ] }, "Member" ] ]; RandomArcheSceneInstance[ ArcheScene[ { p }, { p == ArcheMidpoint[ 1, 3 ], ArcheDistance[ p, 1 ] == 1 } ], CycleGraph[ 4 ], All ]; RandomInteger[ 1000000 ], RandomSeeding -> 71 ] === BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 71 ],
  True,
  TestID -> "synthetic-t6-readers-no-rng"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArchePoint[] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { 1, 2, 3 },
  TestID -> "synthetic-t6-dispatch-Point"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheSegment[ 1, 3 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-Segment"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheHalfLine[ 1, 2 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-HalfLine"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheInfiniteLine[ 1, 2 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-InfiniteLine"
]

VerificationTest[
  Sort /@ ( ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheCircle[ 1, 1 ] } ], Graph[ Range[ 5 ], UndirectedEdge @@@ { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ], All ] ),
  { { 2, 3, 4, 5 } },
  TestID -> "synthetic-t6-dispatch-Circle"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheArc[ 1, { 2, 4 } ] } ], Graph[ Range[ 5 ], UndirectedEdge @@@ { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ], All ],
  { { 2, 3, 4 }, { 2, 5, 4 } },
  TestID -> "synthetic-t6-dispatch-Arc"
]

VerificationTest[
  Sort /@ ( ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheRegularPolygon[ { 1, 2 }, 4 ] } ], CycleGraph[ 4 ], All ] ),
  { { 1, 2, 3, 4 } },
  TestID -> "synthetic-t6-dispatch-RegularPolygon"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArchePlane[ 1, 3 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 2 } },
  TestID -> "synthetic-t6-dispatch-Plane"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheBall[ 2, 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-Ball"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheShell[ 2, 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 3 } },
  TestID -> "synthetic-t6-dispatch-Shell"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheSphere[ 1, 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 2 } },
  TestID -> "synthetic-t6-dispatch-Sphere"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheTube[ { 1, 2 }, 0, Method -> "Balls" ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2 } },
  TestID -> "synthetic-t6-dispatch-Tube"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheCylinder[ { 1, 2 }, 0, Method -> "Balls" ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2 } },
  TestID -> "synthetic-t6-dispatch-Cylinder"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheCone[ { 1, 2 }, 0, Method -> "Balls" ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2 } },
  TestID -> "synthetic-t6-dispatch-Cone"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheSolidOfRevolution[ { 1, 2 }, i |-> 0, Method -> "Balls" ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2 } },
  TestID -> "synthetic-t6-dispatch-SolidOfRevolution"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheBallHull[ { 2 } ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 2 } },
  TestID -> "synthetic-t6-dispatch-BallHull"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheConvexHull[ { 1, 3 } ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-ConvexHull"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheQuadric[ { 1, 3 }, 2 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-Quadric"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheWalk[ 1, 2, 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 1 } },
  TestID -> "synthetic-t6-dispatch-Walk"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheGeodesic[ { 1, 2 }, Infinity ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-Geodesic"
]

VerificationTest[
  Sort /@ ( VertexList /@ ( ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheEllipse[ { 1, 3 }, 2, Properties -> {} ] } ], CycleGraph[ 4 ], All ] ) ),
  { { 1, 2, 3, 4 } },
  TestID -> "synthetic-t6-dispatch-Ellipse"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheIntersection[ ArcheBall[ 1, 1 ], ArcheBall[ 3, 1 ] ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 2 } },
  TestID -> "synthetic-t6-dispatch-Intersection"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheUnion[ ArcheBall[ 1, 0 ], ArcheBall[ 3, 0 ] ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 3 } },
  TestID -> "synthetic-t6-dispatch-Union"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheMidpoint[ 1, 3 ] } ], CycleGraph[ 4 ], All ],
  { 2, 4 },
  TestID -> "synthetic-t6-dispatch-Midpoint"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArchePerpendicularBisector[ 1, 2 ] } ], CompleteGraph[ 3 ], All ],
  { { 3 } },
  TestID -> "synthetic-t6-dispatch-PerpendicularBisector"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { sceneTarget }, { sceneTarget == ArcheRegionNearest[ { 1, 3 }, 2 ] } ], CycleGraph[ 4 ], All ],
  { 1, 3 },
  TestID -> "synthetic-t6-dispatch-RegionNearest"
]

VerificationTest[
  With[ { graph = Graph[ { { p }, { 1, 2 } }, { UndirectedEdge[ { p }, { 1, 2 } ] } ],
      scene = ArcheScene[ { p }, { p == ArchePoint[ { p } ] } ] },
    ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomArcheSceneInstance[ scene, graph, All ] ],
  { { p } },
  TestID -> "synthetic-t6-self-containing-literal-label"
]

VerificationTest[
  With[ { label = { p, ArcheDistance[ 1, 2 ], ArcheMeasurement[ ArcheMidpoint[ 1, 1 ], "Cardinality" ] } },
    { graph = Graph[ { label, { 3, 4 } }, { UndirectedEdge[ label, { 3, 4 } ] } ],
      scene = ArcheScene[ { p, q }, { q == ArchePoint[ label ], ArcheGeometricAssertion[ { q, { 3, 4 } }, "Distinct" ] } ] },
    ( instance |-> instance[[ 1 ]][ q ] ) /@ RandomArcheSceneInstance[ scene, graph, All, <| p -> 9 |> ] ],
  { { p, ArcheDistance[ 1, 2 ], ArcheMeasurement[ ArcheMidpoint[ 1, 1 ], "Cardinality" ] } },
  TestID -> "synthetic-t6-query-inside-literal-label-stays-inert"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePoint[], p == ArcheDistance[ 1, 3 ] } ] },
    ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomArcheSceneInstance[ scene, PathGraph[ { 1, 2, 3 } ], All ] ],
  { 2 },
  TestID -> "synthetic-t6-declared-lhs-scalar-equality-is-assertion"
]

VerificationTest[
  With[ { graph = Graph[ { { 0, 0 }, { 1, 0 }, { 2, 0 } },
      { UndirectedEdge[ { 0, 0 }, { 1, 0 } ], UndirectedEdge[ { 1, 0 }, { 2, 0 } ] } ],
      scene = ArcheScene[ { p }, { p == ArcheMidpoint[ { 0, 0 }, { 2, 0 } ] } ] },
    ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomArcheSceneInstance[ scene, graph, All ] ],
  { { 1, 0 } },
  TestID -> "synthetic-t6-list-valued-point-has-one-target"
]

VerificationTest[
  Head @ RandomArcheSceneInstance[ ArcheScene[ { p, q }, { { p, q } == ArcheMidpoint[ 1, 3 ] } ], CycleGraph[ 4 ], All ],
  RandomArcheSceneInstance,
  TestID -> "synthetic-t6-point-family-tuple-is-unsupported"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { ArcheSceneStep[ { p == ArchePoint[] } ], ArcheSceneStep[ { q == ArchePoint[] } ],
        ArcheGeometricAssertion[ { p, q }, "Distinct" ] } ], graph = PathGraph[ { 1, 2 } ] },
    { instances = RandomArcheSceneInstance[ scene, graph, All, "Steps" -> 1 ] },
    AllTrue[ instances, instance |-> ! KeyExistsQ[ instance[[ 1 ]], q ] &&
      Head[ ArcheGeometricTest[ graph, ArcheGeometricAssertion[ { instance[[ 1 ]][ p ], q }, "Distinct" ] ] ] === ArcheGeometricTest ] ],
  True,
  TestID -> "synthetic-t6-partial-assertion-explicitly-remains-unresolved"
]
