VerificationTest[
  With[ { assertion = ProtoGeometricAssertion[ { p, q }, "Distinct" ] }, HoldComplete[ assertion ] ],
  HoldComplete[ ProtoGeometricAssertion[ { p, q }, "Distinct" ] ],
  TestID -> "synthetic-t6-assertion-inert"
]

VerificationTest[
  ProtoGeometricTest[ PathGraph[ { 1, 2 } ], ProtoGeometricAssertion[ { }, "Distinct" ] ],
  True,
  TestID -> "synthetic-t6-distinct-empty"
]

VerificationTest[
  ProtoGeometricTest[ PathGraph[ { 1, 2 } ], ProtoGeometricAssertion[ { 1 }, "Distinct" ] ],
  True,
  TestID -> "synthetic-t6-distinct-singleton"
]

VerificationTest[
  ProtoGeometricTest[ PathGraph[ { 1, 2 } ], ProtoGeometricAssertion[ { 1, 2 }, "Distinct" ] ],
  True,
  TestID -> "synthetic-t6-distinct-distinct"
]

VerificationTest[
  ProtoGeometricTest[ PathGraph[ { 1, 2 } ], ProtoGeometricAssertion[ { 1, 1 }, "Distinct" ] ],
  False,
  TestID -> "synthetic-t6-distinct-repeated"
]

VerificationTest[
  Head @ ProtoGeometricTest[ PathGraph[ { 1, 2 } ], ProtoGeometricAssertion[ { 1, p }, "Distinct" ] ],
  ProtoGeometricTest,
  TestID -> "synthetic-t6-unbound-assertion"
]

VerificationTest[
  ProtoGeometricTest[ PathGraph[ { 1, 2, 3 } ], ProtoGeometricAssertion[ { 1, ProtoBall[ 1, 1 ] }, "Member" ] ],
  True,
  TestID -> "synthetic-t6-member-1"
]

VerificationTest[
  ProtoGeometricTest[ PathGraph[ { 1, 2, 3 } ], ProtoGeometricAssertion[ { 3, ProtoBall[ 1, 1 ] }, "Member" ] ],
  False,
  TestID -> "synthetic-t6-member-3"
]

VerificationTest[
  ProtoGeometricTest[ CycleGraph[ 4 ], ProtoGeometricAssertion[ { 2, ProtoMidpoint[ 1, 3 ] }, "Member" ] ],
  True,
  TestID -> "synthetic-t6-member-midpoint"
]

VerificationTest[
  ProtoGeometricTest[ Graph[ { 1, 2 }, { } ], ProtoGeometricAssertion[ { 1, ProtoMidpoint[ 1, 2 ] }, "Member" ] ],
  False,
  TestID -> "synthetic-t6-member-empty"
]

VerificationTest[
  ProtoGeometricTest[ PathGraph[ { 1, 2 } ], ProtoGeometricAssertion[ { 1, <| 1 -> 0, 2 -> 1 |> }, "Member" ] ],
  False,
  TestID -> "synthetic-t6-member-zero-density"
]

VerificationTest[
  Head @ ProtoGeometricTest[ PathGraph[ { 1, 2 } ], ProtoGeometricAssertion[ { 1, unknown[ 1 ] }, "Member" ] ],
  ProtoGeometricTest,
  TestID -> "synthetic-t6-member-unsupported"
]

VerificationTest[
  ProtoGeometricTest[ CycleGraph[ 4 ], ProtoGeometricAssertion[ { { 1, 2 }, { 3, 4 } }, "EqualDistance" ] ],
  True,
  TestID -> "synthetic-t6-equal"
]

VerificationTest[
  ProtoGeometricTest[ CycleGraph[ 4 ], ProtoGeometricAssertion[ { { 1, 2 }, { 1, 3 } }, "EqualDistance" ] ],
  False,
  TestID -> "synthetic-t6-unequal"
]

VerificationTest[
  ProtoGeometricTest[ Graph[ { 1, 2, 3, 4 }, { } ], ProtoGeometricAssertion[ { { 1, 2 }, { 3, 4 } }, "EqualDistance" ] ],
  False,
  TestID -> "synthetic-t6-disconnected"
]

VerificationTest[
  Head @ ProtoGeometricTest[ CycleGraph[ 4 ], ProtoGeometricAssertion[ { 1 }, "Unknown" ] ],
  ProtoGeometricTest,
  TestID -> "synthetic-t6-unknown-property"
]

VerificationTest[
  Head @ ProtoGeometricTest[ Graph[ { 1, 2 }, { DirectedEdge[ 1, 2 ] } ], ProtoGeometricAssertion[ { 1, 2 }, "Distinct" ] ],
  ProtoGeometricTest,
  TestID -> "synthetic-t6-unsupported-domain"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoMidpoint[ 1, 3 ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomProtoSceneInstance[ scene, CycleGraph[ 4 ], All ] ],
  { 2, 4 },
  TestID -> "synthetic-t6-scene-midpoint"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPerpendicularBisector[ 1, 2 ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomProtoSceneInstance[ scene, CycleGraph[ 4 ], All ] ],
  { { } },
  TestID -> "synthetic-t6-scene-bisector-empty"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoRegionNearest[ { 1, 3 }, 2 ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomProtoSceneInstance[ scene, CycleGraph[ 4 ], All ] ],
  { 1, 3 },
  TestID -> "synthetic-t6-scene-nearest"
]

VerificationTest[
  RandomProtoSceneInstance[ ProtoScene[ { p }, { p == ProtoMidpoint[ 1, 2 ] } ], Graph[ { 1, 2 }, { } ], All ],
  { },
  TestID -> "synthetic-t6-scene-empty-point-pool"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoShell[ 1, 5 ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ] ],
  { { } },
  TestID -> "synthetic-t6-scene-empty-region-singleton"
]

VerificationTest[
  Length @ RandomProtoSceneInstance[ ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[], ProtoGeometricAssertion[ { p, q }, "Distinct" ] } ], PathGraph[ { 1, 2 } ], All ],
  2,
  TestID -> "synthetic-t6-scene-distinct"
]

VerificationTest[
  Length @ RandomProtoSceneInstance[ ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[], ProtoDistance[ p, q ] == 1 } ], PathGraph[ { 1, 2 } ], All ],
  2,
  TestID -> "synthetic-t6-scene-scalar-equality"
]

VerificationTest[
  Length @ RandomProtoSceneInstance[ ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[], ProtoMeasurement[ ProtoMidpoint[ p, q ], "Cardinality" ] == 2 } ], PathGraph[ { 1, 2 } ], All ],
  2,
  TestID -> "synthetic-t6-scene-measurement-equality"
]

VerificationTest[
  Length @ RandomProtoSceneInstance[ ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[], ProtoGeometricAssertion[ { p, ProtoBall[ q, 0 ] }, "Member" ] } ], PathGraph[ { 1, 2 } ], All ],
  2,
  TestID -> "synthetic-t6-scene-member"
]

VerificationTest[
  Head @ RandomProtoSceneInstance[ ProtoScene[ { p }, { p == ProtoPoint[ 1 ], ProtoGeometricAssertion[ { p }, "Unknown" ] } ], PathGraph[ { 1, 2 } ], All ],
  RandomProtoSceneInstance,
  TestID -> "synthetic-t6-scene-unknown-is-not-empty"
]

VerificationTest[
  Head @ RandomProtoSceneInstance[ ProtoScene[ { p }, { p == ProtoPoint[ 1 ], ProtoMeasurement[ ProtoMidpoint[ 1, 1 ], "Area" ] == 0 } ], PathGraph[ { 1, 2 } ], All ],
  RandomProtoSceneInstance,
  TestID -> "synthetic-t6-scene-unresolved-query-is-not-false"
]

VerificationTest[
  Head @ RandomProtoSceneInstance[ ProtoScene[ { p }, { p == unknown[ 1 ] } ], PathGraph[ { 1, 2 } ], All ],
  RandomProtoSceneInstance,
  TestID -> "synthetic-t6-unsupported-binding"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { ProtoSceneStep[ { p == ProtoPoint[] } ], ProtoSceneStep[ { q == ProtoPoint[] } ], ProtoGeometricAssertion[ { p, q }, "Distinct" ] } ] }, { Length @ RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2 } ], All, "Steps" -> 1 ], Length @ RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ], Length @ RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2 } ], 1, "Steps" -> 1 ] } ],
  { 2, 2, 1 },
  TestID -> "synthetic-t6-partial-and-count-independent"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { ProtoSceneStep[ { p == ProtoPoint[] } ], ProtoSceneStep[ { q == ProtoPoint[] } ], ProtoGeometricAssertion[ { q }, "Unknown" ] } ] }, { Length @ RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2 } ], All, "Steps" -> 1 ], Head @ RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ] } ],
  { 2, RandomProtoSceneInstance },
  TestID -> "synthetic-t6-pending-unknown-at-frontier"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] , ProtoGeometricAssertion[ { p, p }, "Distinct" ], ProtoGeometricAssertion[ { p }, "Unknown" ] } ] }, RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ] ],
  { },
  TestID -> "synthetic-t6-false-dominates-unsupported"
]

VerificationTest[
  With[ { graph = Graph[ { { }, { 1, 2 }, { 3, 4 } }, { UndirectedEdge[ { }, { 1, 2 } ], UndirectedEdge[ { 1, 2 }, { 3, 4 } ] } ], scene = ProtoScene[ { p }, { p == ProtoMidpoint[ { }, { } ] } ] }, ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomProtoSceneInstance[ scene, graph, All ] ],
  { { } },
  TestID -> "synthetic-t6-empty-list-vertex"
]

VerificationTest[
  With[ { graph = Graph[ { { p, ProtoHalfLine[ 1, 2 ] }, { 3, 4 } }, { UndirectedEdge[ { p, ProtoHalfLine[ 1, 2 ] }, { 3, 4 } ] } ], scene = ProtoScene[ { p, q }, { q == ProtoPoint[ { p, ProtoHalfLine[ 1, 2 ] } ] } ] }, ( instance |-> instance[[ 1 ]][ q ] ) /@ RandomProtoSceneInstance[ scene, graph, All, <| p -> 9 |> ] ],
  { { p, ProtoHalfLine[ 1, 2 ] } },
  TestID -> "synthetic-t6-label-interior-not-rewritten"
]

VerificationTest[
  With[ { literal = { p, ProtoHalfLine[ 1, 2 ] }, other = { 3, 4 } },
    With[ { graph = Graph[ { literal, other }, { UndirectedEdge[ literal, other ] } ],
        scene = ProtoScene[ { p, q }, {
          ProtoSceneStep[ { q == ProtoPoint[] } ],
          ProtoSceneStep[ { p == ProtoPoint[ other ] } ],
          ProtoGeometricAssertion[ { q, literal }, "Distinct" ] } ] },
      { ProtoSceneInstance[ #, q ] & /@ RandomProtoSceneInstance[ scene, graph, All, "Steps" -> 1 ],
        ProtoSceneInstance[ #, { p, q } ] & /@ RandomProtoSceneInstance[ scene, graph, All ] } ] ],
  { { { 3, 4 } }, { { { 3, 4 }, { 3, 4 } } } },
  TestID -> "synthetic-t6-assertion-label-interior-not-dependency"
]

VerificationTest[
  With[ { graph = Graph[ { { }, { 1, 2 } }, { UndirectedEdge[ { }, { 1, 2 } ] } ] }, { ProtoGeometricTest[ graph, ProtoGeometricAssertion[ { { }, { 1, 2 } }, "Distinct" ] ], ProtoGeometricTest[ graph, ProtoGeometricAssertion[ { { }, { { } } }, "Member" ] ], ProtoGeometricTest[ graph, ProtoGeometricAssertion[ { { { }, { 1, 2 } }, { { 1, 2 }, { } } }, "EqualDistance" ] ] } ],
  { True, True, True },
  TestID -> "synthetic-t6-list-label-assertions"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { { p, q } == ProtoSegment[ { 1, 2 }, { 3, 4 } ] } ],
      graph = CompleteGraph[ 4 ] },
    { ProtoSceneInstance[ #, { p, q } ] & /@ RandomProtoSceneInstance[ scene, graph, All, <| p -> 1 |> ],
      RandomProtoSceneInstance[ scene, graph, <| p -> 4, q -> 4 |> ] } ],
  { { { 1, 3 }, { 1, 4 } }, {} },
  TestID -> "synthetic-t6-fixed-partial-tuple"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[], ProtoDistance[ p, 1 ] == 0 } ] }, { scene[ "Constructions" ], Length @ RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2 } ], All ] } ],
  { <| p -> ProtoPoint[] |>, 1 },
  TestID -> "synthetic-t6-equality-not-binding"
]

VerificationTest[
  Keys @ ProtoMeasurement[ CycleGraph[ 4 ], ProtoIntersection[ ProtoMidpoint[ 1, 3 ], ProtoBall[ 2, 0 ] ], "VertexDensity" ],
  { 2 },
  TestID -> "synthetic-t6-exact-family-set-operation"
]

VerificationTest[
  BlockRandom[ ProtoGeometricTest[ CycleGraph[ 4 ], ProtoGeometricAssertion[ { 2, ProtoMidpoint[ 1, 3 ] }, "Member" ] ]; RandomProtoSceneInstance[ ProtoScene[ { p }, { p == ProtoMidpoint[ 1, 3 ], ProtoDistance[ p, 1 ] == 1 } ], CycleGraph[ 4 ], All ]; RandomInteger[ 1000000 ], RandomSeeding -> 71 ] === BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 71 ],
  True,
  TestID -> "synthetic-t6-readers-no-rng"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoPoint[] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { 1, 2, 3 },
  TestID -> "synthetic-t6-dispatch-Point"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoSegment[ 1, 3 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-Segment"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoHalfLine[ 1, 2 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-HalfLine"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoInfiniteLine[ 1, 2 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-InfiniteLine"
]

VerificationTest[
  Sort /@ ( ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoCircle[ 1, 1 ] } ], Graph[ Range[ 5 ], UndirectedEdge @@@ { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ], All ] ),
  { { 2, 3, 4, 5 } },
  TestID -> "synthetic-t6-dispatch-Circle"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoArc[ 1, { 2, 4 } ] } ], Graph[ Range[ 5 ], UndirectedEdge @@@ { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 } } ], All ],
  { { 2, 3, 4 }, { 2, 5, 4 } },
  TestID -> "synthetic-t6-dispatch-Arc"
]

VerificationTest[
  Sort /@ ( ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoRegularPolygon[ { 1, 2 }, 4 ] } ], CycleGraph[ 4 ], All ] ),
  { { 1, 2, 3, 4 } },
  TestID -> "synthetic-t6-dispatch-RegularPolygon"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoPlane[ 1, 3 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 2 } },
  TestID -> "synthetic-t6-dispatch-Plane"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoBall[ 2, 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-Ball"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoShell[ 2, 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 3 } },
  TestID -> "synthetic-t6-dispatch-Shell"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoSphere[ 1, 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 2 } },
  TestID -> "synthetic-t6-dispatch-Sphere"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoTube[ { 1, 2 }, 0, Method -> "Balls" ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2 } },
  TestID -> "synthetic-t6-dispatch-Tube"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoCylinder[ { 1, 2 }, 0, Method -> "Balls" ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2 } },
  TestID -> "synthetic-t6-dispatch-Cylinder"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoCone[ { 1, 2 }, 0, Method -> "Balls" ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2 } },
  TestID -> "synthetic-t6-dispatch-Cone"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoSolidOfRevolution[ { 1, 2 }, i |-> 0, Method -> "Balls" ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2 } },
  TestID -> "synthetic-t6-dispatch-SolidOfRevolution"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoBallHull[ { 2 } ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 2 } },
  TestID -> "synthetic-t6-dispatch-BallHull"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoConvexHull[ { 1, 3 } ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-ConvexHull"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoQuadric[ { 1, 3 }, 2 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-Quadric"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoWalk[ 1, 2, 1 ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 1 } },
  TestID -> "synthetic-t6-dispatch-Walk"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoGeodesic[ { 1, 2 }, Infinity ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 2, 3 } },
  TestID -> "synthetic-t6-dispatch-Geodesic"
]

VerificationTest[
  Sort /@ ( VertexList /@ ( ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoEllipse[ { 1, 3 }, 2, Properties -> {} ] } ], CycleGraph[ 4 ], All ] ) ),
  { { 1, 2, 3, 4 } },
  TestID -> "synthetic-t6-dispatch-Ellipse"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoIntersection[ ProtoBall[ 1, 1 ], ProtoBall[ 3, 1 ] ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 2 } },
  TestID -> "synthetic-t6-dispatch-Intersection"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoUnion[ ProtoBall[ 1, 0 ], ProtoBall[ 3, 0 ] ] } ], PathGraph[ { 1, 2, 3 } ], All ],
  { { 1, 3 } },
  TestID -> "synthetic-t6-dispatch-Union"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoMidpoint[ 1, 3 ] } ], CycleGraph[ 4 ], All ],
  { 2, 4 },
  TestID -> "synthetic-t6-dispatch-Midpoint"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoPerpendicularBisector[ 1, 2 ] } ], CompleteGraph[ 3 ], All ],
  { { 3 } },
  TestID -> "synthetic-t6-dispatch-PerpendicularBisector"
]

VerificationTest[
  ( instance |-> instance[[ 1 ]][ sceneTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { sceneTarget }, { sceneTarget == ProtoRegionNearest[ { 1, 3 }, 2 ] } ], CycleGraph[ 4 ], All ],
  { 1, 3 },
  TestID -> "synthetic-t6-dispatch-RegionNearest"
]

VerificationTest[
  With[ { graph = Graph[ { { p }, { 1, 2 } }, { UndirectedEdge[ { p }, { 1, 2 } ] } ],
      scene = ProtoScene[ { p }, { p == ProtoPoint[ { p } ] } ] },
    ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomProtoSceneInstance[ scene, graph, All ] ],
  { { p } },
  TestID -> "synthetic-t6-self-containing-literal-label"
]

VerificationTest[
  With[ { label = { p, ProtoDistance[ 1, 2 ], ProtoMeasurement[ ProtoMidpoint[ 1, 1 ], "Cardinality" ] } },
    { graph = Graph[ { label, { 3, 4 } }, { UndirectedEdge[ label, { 3, 4 } ] } ],
      scene = ProtoScene[ { p, q }, { q == ProtoPoint[ label ], ProtoGeometricAssertion[ { q, { 3, 4 } }, "Distinct" ] } ] },
    ( instance |-> instance[[ 1 ]][ q ] ) /@ RandomProtoSceneInstance[ scene, graph, All, <| p -> 9 |> ] ],
  { { p, ProtoDistance[ 1, 2 ], ProtoMeasurement[ ProtoMidpoint[ 1, 1 ], "Cardinality" ] } },
  TestID -> "synthetic-t6-query-inside-literal-label-stays-inert"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[], p == ProtoDistance[ 1, 3 ] } ] },
    ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomProtoSceneInstance[ scene, PathGraph[ { 1, 2, 3 } ], All ] ],
  { 2 },
  TestID -> "synthetic-t6-declared-lhs-scalar-equality-is-assertion"
]

VerificationTest[
  With[ { graph = Graph[ { { 0, 0 }, { 1, 0 }, { 2, 0 } },
      { UndirectedEdge[ { 0, 0 }, { 1, 0 } ], UndirectedEdge[ { 1, 0 }, { 2, 0 } ] } ],
      scene = ProtoScene[ { p }, { p == ProtoMidpoint[ { 0, 0 }, { 2, 0 } ] } ] },
    ( instance |-> instance[[ 1 ]][ p ] ) /@ RandomProtoSceneInstance[ scene, graph, All ] ],
  { { 1, 0 } },
  TestID -> "synthetic-t6-list-valued-point-has-one-target"
]

VerificationTest[
  Head @ RandomProtoSceneInstance[ ProtoScene[ { p, q }, { { p, q } == ProtoMidpoint[ 1, 3 ] } ], CycleGraph[ 4 ], All ],
  RandomProtoSceneInstance,
  TestID -> "synthetic-t6-point-family-tuple-is-unsupported"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { ProtoSceneStep[ { p == ProtoPoint[] } ], ProtoSceneStep[ { q == ProtoPoint[] } ],
        ProtoGeometricAssertion[ { p, q }, "Distinct" ] } ], graph = PathGraph[ { 1, 2 } ] },
    { instances = RandomProtoSceneInstance[ scene, graph, All, "Steps" -> 1 ] },
    AllTrue[ instances, instance |-> ! KeyExistsQ[ instance[[ 1 ]], q ] &&
      Head[ ProtoGeometricTest[ graph, ProtoGeometricAssertion[ { instance[[ 1 ]][ p ], q }, "Distinct" ] ] ] === ProtoGeometricTest ] ],
  True,
  TestID -> "synthetic-t6-partial-assertion-explicitly-remains-unresolved"
]
