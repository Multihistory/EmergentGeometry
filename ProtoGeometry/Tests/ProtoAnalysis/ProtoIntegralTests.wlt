BeginTestSection["ProtoIntegral"]

(* ===== ProtoIntegral: a sum over a region, or one sum per member of a family of walks, read as a value density ===== *)

integralGrid = GridGraph[ { 5, 5 } ]

integralF = AssociationThread[ Range[ 25 ], Prime /@ Range[ 25 ] ]

integralDiamond = Graph[ { 1, 2, 3, 4 }, { 1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4 } ]

integralLattice = Graph[ Flatten[ Table[ { i, j }, { i, 0, 6 }, { j, 0, 6 } ], 1 ],
  Flatten @ Table[ { If[ i < 6, DirectedEdge[ { i, j }, { i + 1, j } ], Nothing ], If[ j < 6, DirectedEdge[ { i, j }, { i, j + 1 } ], Nothing ] }, { i, 0, 6 }, { j, 0, 6 } ] ]

integralRandomDAGs = ( SeedRandom[ 11 ];
  Table[ With[ { n = RandomInteger[ { 5, 9 } ] },
      Graph[ Range[ n ], DirectedEdge @@@ ( Sort /@ RandomSample[ Subsets[ Range[ n ], { 2 } ], RandomInteger[ { 4, Min[ 16, n ( n - 1 ) / 2 ] } ] ] ) ] ],
    25 ] )

(* a stand-in for a worldline from another paclet: its one reading is a "Graph", the chains of the causal interval *)
integralChains /: ProtoMeasurement[ graph_Graph, integralChains[ p_, q_ ], "Graph" ] :=
  TransitiveReductionGraph @ Subgraph[ graph, Intersection[ VertexOutComponent[ graph, { p } ], VertexInComponent[ graph, { q } ] ] ]

(* ===== the fundamental theorem: the integral of df along every member from p to q is f(q) - f(p) ===== *)

VerificationTest[
  ProtoMeasurement[ integralGrid, ProtoIntegral[ ProtoDifferential[ integralF ], ProtoSegment[ 1, 19 ] ], "ValueDensity" ],
  <| 65 -> 20 |>,
  TestID -> "ProtoIntegral-GridGraph-differential-is-Dirac-on-a-segment"
]

VerificationTest[
  SeedRandom[ 13 ];
  With[ { g = ProtoSubstrate[ "SquareTilingGraph", "Small" ] },
    { p = First @ GraphCenter @ g, f = AssociationThread[ VertexList @ g, RandomInteger[ { -9, 9 }, VertexCount @ g ] ] },
    AllTrue[ Keys @ ProtoMeasurement[ g, ProtoShell[ p, 3 ], "VertexDensity" ], q |->
      ProtoMeasurement[ g, ProtoIntegral[ ProtoDifferential[ f ], ProtoSegment[ p, q ] ], "ValueDensity" ] ===
        <| f[ q ] - f[ p ] -> ProtoMeasurement[ g, ProtoSegment[ p, q ], "Cardinality" ] |> ] ],
  True,
  TestID -> "ProtoIntegral-SquareTiling-differential-is-Dirac-on-every-segment-to-the-shell"
]

VerificationTest[
  SeedRandom[ 14 ];
  With[ { g = ProtoSubstrate[ "HexagonalTilingGraph", "Small" ] },
    { p = First @ GraphCenter @ g, f = AssociationThread[ VertexList @ g, RandomInteger[ { -9, 9 }, VertexCount @ g ] ] },
    AllTrue[ VertexList @ g, q |->
      ProtoMeasurement[ g, ProtoIntegral[ ProtoDifferential[ f ], ProtoSegment[ p, q ] ], "ValueDensity" ] ===
        <| f[ q ] - f[ p ] -> ProtoMeasurement[ g, ProtoSegment[ p, q ], "Cardinality" ] |> ] ],
  True,
  TestID -> "ProtoIntegral-HexagonalTiling-differential-is-Dirac-on-every-segment"
]

(* rays and lines have many ends: the density of df has one atom per end pair, at f(end) - f(start) *)
VerificationTest[
  With[ { df = ProtoMeasurement[ integralGrid, ProtoDifferential[ integralF ], "Function" ] },
    AllTrue[ { ProtoHalfLine[ 13, 14 ], ProtoInfiniteLine[ 12, 13 ] }, obj |->
      Keys @ ProtoMeasurement[ integralGrid, ProtoIntegral[ df, obj ], "ValueDensity" ] ===
        Union[ ( path |-> integralF[ Last @ path ] - integralF[ First @ path ] ) /@
          Replace[ obj, { h_ProtoHalfLine :> RandomProtoHalfLine[ integralGrid, h, All ], l_ProtoInfiniteLine :> RandomProtoInfiniteLine[ integralGrid, l, All ] } ] ] ] ],
  True,
  TestID -> "ProtoIntegral-GridGraph-differential-on-rays-and-lines-reads-the-ends"
]

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ], f = AssociationThread[ Range[ 49 ], Range[ 49 ]^2 ] },
    ProtoMeasurement[ g, ProtoIntegral[ ProtoDifferential[ f ], ProtoArc[ 25, { 18, 32 }, "RadiusDelta" -> 1 ] ], "ValueDensity" ] ],
  <| 32^2 - 18^2 -> 2 |>,
  TestID -> "ProtoIntegral-GridGraph-differential-is-Dirac-on-an-open-arc"
]

VerificationTest[
  ProtoMeasurement[ integralLattice, ProtoIntegral[ ProtoDifferential[ Apply[ Times ] ], integralChains[ { 0, 0 }, { 6, 6 } ] ], "ValueDensity" ],
  <| 36 -> 924 |>,
  TestID -> "ProtoIntegral-Lattice-differential-of-ij-is-Dirac-on-the-924-chains"
]

VerificationTest[
  ProtoMeasurement[ integralDiamond, ProtoIntegral[ ProtoDifferential[ <| 1 -> 1, 2 -> 50, 3 -> -7, 4 -> 10000 |> ], integralChains[ 1, 4 ] ], All ],
  <| "Value" -> 9999, "ValueDensity" -> <| 9999 -> 2 |>, "Mean" -> 9999, "Cardinality" -> 2 |>,
  TestID -> "ProtoIntegral-Diamond-foreign-head-differential-is-Dirac"
]

(* ===== the value density is one forward sweep, equal to the enumeration of the members ===== *)

VerificationTest[
  SeedRandom[ 5 ];
  AllTrue[ integralRandomDAGs, g |-> With[ { hasse = TransitiveReductionGraph @ g, p = First @ TopologicalSort @ g },
    { w = AssociationThread[ EdgeList @ hasse, RandomInteger[ { -3, 3 }, EdgeCount @ hasse ] ] },
    AllTrue[ DeleteCases[ VertexOutComponent[ g, { p } ], p ], q |->
      ProtoMeasurement[ g, ProtoIntegral[ w, integralChains[ p, q ] ], "ValueDensity" ] ===
        KeySort @ Counts[ ( path |-> Total[ w /@ DirectedEdge @@@ Partition[ path, 2, 1 ] ] ) /@ FindPath[ hasse, p, q, Infinity, All ] ] ] ] ],
  True,
  TestID -> "ProtoIntegral-RandomDAGs-1-form-value-density-is-the-enumeration"
]

VerificationTest[
  SeedRandom[ 6 ];
  AllTrue[ integralRandomDAGs, g |-> With[ { hasse = TransitiveReductionGraph @ g, p = First @ TopologicalSort @ g },
    { f = AssociationThread[ VertexList @ g, RandomInteger[ { -5, 5 }, VertexCount @ g ] ] },
    AllTrue[ DeleteCases[ VertexOutComponent[ g, { p } ], p ], q |->
      ProtoMeasurement[ g, ProtoIntegral[ f, integralChains[ p, q ] ], "ValueDensity" ] ===
        KeySort @ Counts[ Total @ Lookup[ f, # ] & /@ FindPath[ hasse, p, q, Infinity, All ] ] ] ] ],
  True,
  TestID -> "ProtoIntegral-RandomDAGs-0-form-value-density-counts-both-ends"
]

VerificationTest[
  ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, ProtoSegment[ 2, 24 ] ], "ValueDensity" ] ===
    KeySort @ Counts[ Total @ Lookup[ integralF, # ] & /@ RandomProtoSegment[ integralGrid, ProtoSegment[ 2, 24 ], All ] ],
  True,
  TestID -> "ProtoIntegral-GridGraph-segment-value-density-is-the-enumeration"
]

(* "Mean" reads the occupation densities, "Cardinality" the members: both agree with the value density *)
VerificationTest[
  SeedRandom[ 8 ];
  With[ { w = AssociationThread[ RandomChoice[ { DirectedEdge @@ #, DirectedEdge @@ Reverse @ # } ] & /@ ( List @@@ EdgeList @ integralGrid ), RandomInteger[ { -5, 5 }, EdgeCount @ integralGrid ] ] },
    AllTrue[ { ProtoSegment[ 1, 19 ], ProtoHalfLine[ 13, 14 ], ProtoInfiniteLine[ 12, 13 ], ProtoSegment[ 7, 7 ] }, obj |->
      AllTrue[ { integralF, w, 1 & }, form |->
        With[ { readings = ProtoMeasurement[ integralGrid, ProtoIntegral[ form, obj ], All ] },
          readings[ "Mean" ] == Total[ KeyValueMap[ Times, readings[ "ValueDensity" ] ] ] / readings[ "Cardinality" ] &&
          readings[ "Cardinality" ] == Total @ readings[ "ValueDensity" ] == ProtoMeasurement[ integralGrid, obj, "Cardinality" ] ] ] ] ],
  True,
  TestID -> "ProtoIntegral-GridGraph-Mean-and-Cardinality-agree-with-the-value-density"
]

VerificationTest[
  ProtoMeasurement[ integralDiamond, ProtoIntegral[ <| 1 -> 2, 2 -> 3, 3 -> 5, 4 -> 7 |>, integralChains[ 1, 4 ] ], All ],
  <| "Value" -> { 12, 14 }, "ValueDensity" -> <| 12 -> 1, 14 -> 1 |>, "Mean" -> 13, "Cardinality" -> 2 |>,
  TestID -> "ProtoIntegral-Diamond-foreign-head-readings"
]

(* ===== exactness: with one minimal element a 1-form is exact iff its chain integrals depend only on the end; with two it fails ===== *)

VerificationTest[
  SeedRandom[ 19 ];
  With[ { h = AssociationThread[ VertexList @ integralLattice, RandomInteger[ { -9, 9 }, VertexCount @ integralLattice ] ] },
    { w = ProtoMeasurement[ integralLattice, ProtoDifferential[ h ], "Function" ] },
    { potential = AssociationMap[ q |-> ProtoMeasurement[ integralLattice, ProtoIntegral[ w, integralChains[ { 0, 0 }, q ] ], "Value" ], VertexList @ integralLattice ] },
    { AllTrue[ potential, NumericQ ], ProtoMeasurement[ integralLattice, ProtoDifferential[ potential ], "Function" ] === w } ],
  { True, True },
  TestID -> "ProtoIntegral-Lattice-path-independent-1-form-is-the-differential-of-its-integral"
]

VerificationTest[
  ProtoMeasurement[ integralLattice, ProtoIntegral[ <| DirectedEdge[ { 2, 2 }, { 3, 2 } ] -> 1 |>, integralChains[ { 2, 2 }, { 3, 3 } ] ], "ValueDensity" ],
  <| 0 -> 1, 1 -> 1 |>,
  TestID -> "ProtoIntegral-Lattice-non-exact-1-form-is-path-dependent"
]

VerificationTest[
  With[ { crown = Graph[ { 1, 2, 3, 4 }, { 1 -> 3, 2 -> 3, 2 -> 4, 1 -> 4 } ] },
    { circulation = form |-> Total[ { 1, -1, 1, -1 } ( ProtoMeasurement[ crown, ProtoIntegral[ form, integralChains[ #1, #2 ] ], "Value" ] & @@@ { { 1, 3 }, { 2, 3 }, { 2, 4 }, { 1, 4 } } ) ] },
    { ProtoMeasurement[ crown, ProtoIntegral[ 0 &, integralChains[ #1, #2 ] ], "Cardinality" ] & @@@ { { 1, 3 }, { 2, 3 }, { 2, 4 }, { 1, 4 } },
      circulation @ <| DirectedEdge[ 1, 3 ] -> 1, DirectedEdge[ 2, 3 ] -> 0, DirectedEdge[ 2, 4 ] -> 0, DirectedEdge[ 1, 4 ] -> 0 |>,
      circulation @ ProtoMeasurement[ crown, ProtoDifferential[ <| 1 -> 4, 2 -> -1, 3 -> 6, 4 -> 2 |> ], "Function" ] } ],
  { { 1, 1, 1, 1 }, 1, 0 },
  TestID -> "ProtoIntegral-Crown-path-independent-yet-not-exact"
]

(* ===== regions: the sum over the support; Gauss, the integral of the codifferential is the flux through the boundary ===== *)

VerificationTest[
  ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, ProtoBall[ 13, 1 ] ], All ],
  <| "Value" -> 201, "ValueDensity" -> <| 201 -> 1 |>, "Mean" -> 201, "Cardinality" -> 1 |>,
  TestID -> "ProtoIntegral-GridGraph-ball-readings"
]

VerificationTest[
  { ProtoMeasurement[ integralGrid, ProtoIntegral[ 1 &, ProtoBall[ 13, 1 ] ], "Value" ],
    ProtoMeasurement[ integralGrid, ProtoIntegral[ 1 &, ProtoShell[ 13, 2 ] ], "Value" ],
    ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, { 1, 2, 3 } ], "Value" ],
    ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, 25 ], "Value" ] },
  { 5, 8, 10, 97 },
  TestID -> "ProtoIntegral-GridGraph-region-volumes-and-sums"
]

VerificationTest[
  SeedRandom[ 21 ];
  With[ { w = AssociationThread[ RandomChoice[ { DirectedEdge @@ #, DirectedEdge @@ Reverse @ # } ] & /@ ( List @@@ EdgeList @ integralGrid ), RandomInteger[ { -5, 5 }, EdgeCount @ integralGrid ] ] },
    AllTrue[ { ProtoBall[ 13, 1 ], ProtoShell[ 13, 2 ], ProtoBall[ 1, 2 ], { 1, 2, 3, 9, 25 }, 7, ProtoIntersection[ ProtoBall[ 1, 3 ], ProtoBall[ 25, 4 ] ] }, region |->
      ProtoMeasurement[ integralGrid, ProtoIntegral[ ProtoCodifferential[ w ], region ], "Value" ] == ProtoMeasurement[ integralGrid, ProtoIntegral[ w, region ], "Flux" ] ] ],
  True,
  TestID -> "ProtoIntegral-GridGraph-Gauss-on-regions"
]

VerificationTest[
  SeedRandom[ 23 ];
  AllTrue[ integralRandomDAGs, g |-> With[ { hasse = TransitiveReductionGraph @ g },
    { w = AssociationThread[ EdgeList @ hasse, RandomInteger[ { -3, 3 }, EdgeCount @ hasse ] ], region = RandomSample[ VertexList @ g, RandomInteger[ { 1, VertexCount @ g } ] ] },
    ProtoMeasurement[ g, ProtoIntegral[ ProtoCodifferential[ w ], region ], "Value" ] == ProtoMeasurement[ g, ProtoIntegral[ w, region ], "Flux" ] ] ],
  True,
  TestID -> "ProtoIntegral-RandomDAGs-Gauss-on-random-regions"
]

VerificationTest[
  ProtoMeasurement[ integralGrid, ProtoIntegral[ ProtoDifferential[ integralF ], ProtoBall[ 13, 1 ] ], All ],
  <| "Cardinality" -> 1, "Flux" -> -18 |>,
  TestID -> "ProtoIntegral-GridGraph-1-form-over-a-region-has-a-flux-and-no-value"
]

(* an integrand head is read through its "Function" *)
VerificationTest[
  ProtoMeasurement[ integralDiamond, ProtoIntegral[ ProtoAntiderivative[ <| 1 -> 2, 2 -> 3, 3 -> 5, 4 -> 7 |>, Method -> "PathCount" ], integralChains[ 1, 4 ] ], All ] ===
    ProtoMeasurement[ integralDiamond, ProtoIntegral[ ProtoMeasurement[ integralDiamond, ProtoAntiderivative[ <| 1 -> 2, 2 -> 3, 3 -> 5, 4 -> 7 |>, Method -> "PathCount" ], "Function" ], integralChains[ 1, 4 ] ], All ],
  True,
  TestID -> "ProtoIntegral-Diamond-integrand-head"
]

(* ===== no member, no domain ===== *)

VerificationTest[
  With[ { g = Graph[ { 1, 2 }, { } ] },
    { ProtoMeasurement[ g, ProtoIntegral[ <| 1 -> 1 |>, ProtoSegment[ 1, 2 ] ], All ], Head @ ProtoMeasurement[ g, ProtoIntegral[ <| 1 -> 1 |>, ProtoSegment[ 1, 2 ] ], "Mean" ] } ],
  { <| "Value" -> { }, "ValueDensity" -> <| |>, "Cardinality" -> 0 |>, ProtoMeasurement },
  TestID -> "ProtoIntegral-disconnected-segment-has-no-member"
]

(* polylines, open polyline arcs, closed arcs and circles are not families of alternative walks on the substrate: they stay unevaluated *)
VerificationTest[
  Head @ ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, # ], All ] & /@
    { ProtoSegment[ 1, 13, 25 ], ProtoArc[ 13, { 8, 14, 18 }, "RadiusDelta" -> 1 ], ProtoArc[ 13, { 8, 8 }, "RadiusDelta" -> 1 ], ProtoCircle[ 13, { 1, 2 } ] },
  ConstantArray[ ProtoMeasurement, 4 ],
  TestID -> "ProtoIntegral-GridGraph-polylines-closed-arcs-and-circles-unevaluated"
]

VerificationTest[
  { Head @ ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, ProtoSegment[ 1, 13 ] ], "Foo" ],
    Head @ ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, ProtoSegment[ 1, 13 ] ], "Flux" ],
    Head @ ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, unknownHead[ 1 ] ], All ],
    Head @ ProtoMeasurement[ integralGrid, ProtoIntegral[ ProtoAntiderivative[ integralF ], ProtoBall[ 13, 1 ] ], "Value" ] },
  ConstantArray[ ProtoMeasurement, 4 ],
  TestID -> "ProtoIntegral-unknown-readings-domains-and-integrands-unevaluated"
]

(* the generic readings of ProtoMeasurement need a "Graph" and stay unevaluated on an integral *)
VerificationTest[
  Join[
    Head @ ProtoMeasurement[ integralGrid, ProtoIntegral[ integralF, ProtoSegment[ 1, 13 ] ], # ] & /@
      { "Graph", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "Faithful", "CountingMeasure", "RiemannianMeasure" },
    { Head @ ProtoMemberQ[ integralGrid, ProtoIntegral[ integralF, ProtoSegment[ 1, 13 ] ], { 1, 2, 3, 8, 13 } ] } ],
  Append[ ConstantArray[ ProtoMeasurement, 8 ], ProtoMemberQ ],
  TestID -> "ProtoIntegral-generic-readings-unevaluated"
]

EndTestSection[]
