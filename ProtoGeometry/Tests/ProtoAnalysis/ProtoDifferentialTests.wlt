BeginTestSection["ProtoDifferential"]

(* ===== ProtoDifferential: the 1-form df(u -> v) = f(v) - f(u) on the links of a DAG, on every edge of an undirected substrate ===== *)

differentialDiamond = Graph[ { 1, 2, 3, 4 }, { 1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4 } ]

differentialImplied = Graph[ Range[ 6 ], { 1 -> 2, 2 -> 3, 1 -> 3, 1 -> 4, 4 -> 5, 3 -> 5, 2 -> 6, 5 -> 6, 1 -> 6, 1 -> 5 } ]

differentialF = <| 1 -> 5, 2 -> -2, 3 -> 7, 4 -> 1, 5 -> 3, 6 -> -4 |>

differentialH = <| 1 -> 2, 2 -> 3, 3 -> -1, 4 -> 4, 5 -> 0, 6 -> 6 |>

VerificationTest[
  ProtoMeasurement[ differentialDiamond, ProtoDifferential[ differentialF ], "Function" ],
  <| DirectedEdge[ 1, 2 ] -> -7, DirectedEdge[ 1, 3 ] -> 2, DirectedEdge[ 2, 4 ] -> 3, DirectedEdge[ 3, 4 ] -> -6 |>,
  TestID -> "ProtoDifferential-Diamond-links"
]

(* the differential reads the order, not its encoding: implied edges carry no value, and the transitive closure and reduction give the same 1-form *)
VerificationTest[
  With[ { df = ProtoMeasurement[ differentialImplied, ProtoDifferential[ differentialF ], "Function" ] },
    { Keys @ df === EdgeList @ TransitiveReductionGraph @ differentialImplied,
      df === ProtoMeasurement[ TransitiveClosureGraph @ differentialImplied, ProtoDifferential[ differentialF ], "Function" ],
      df === ProtoMeasurement[ TransitiveReductionGraph @ differentialImplied, ProtoDifferential[ differentialF ], "Function" ] } ],
  { True, True, True },
  TestID -> "ProtoDifferential-ImpliedEdgesDAG-order-invariance"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], f = AssociationThread[ Range[ 9 ], Prime /@ Range[ 9 ] ] },
    ProtoMeasurement[ g, ProtoDifferential[ f ], "Function" ] ===
      AssociationMap[ e |-> f[ Last @ e ] - f[ First @ e ], DirectedEdge @@@ EdgeList @ g ] ],
  True,
  TestID -> "ProtoDifferential-GridGraph-every-edge-in-EdgeList-orientation"
]

(* a function applied to each vertex is the same 0-form as its Association *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    ProtoMeasurement[ g, ProtoDifferential[ #^2 & ], "Function" ] ===
      ProtoMeasurement[ g, ProtoDifferential[ AssociationThread[ Range[ 9 ], Range[ 9 ]^2 ] ], "Function" ] ],
  True,
  TestID -> "ProtoDifferential-GridGraph-function-integrand"
]

(* Leibniz: d(f h) = f dh + h df + df dh on every link, f and h read at its start *)
VerificationTest[
  With[ { df = ProtoMeasurement[ differentialImplied, ProtoDifferential[ differentialF ], "Function" ],
          dh = ProtoMeasurement[ differentialImplied, ProtoDifferential[ differentialH ], "Function" ],
          dfh = ProtoMeasurement[ differentialImplied, ProtoDifferential[ differentialF differentialH ], "Function" ] },
    AllTrue[ Keys @ dfh, e |-> dfh[ e ] == differentialF[ First @ e ] dh[ e ] + differentialH[ First @ e ] df[ e ] + df[ e ] dh[ e ] ] ],
  True,
  TestID -> "ProtoDifferential-ImpliedEdgesDAG-Leibniz"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 3 } ], f = AssociationThread[ Range[ 12 ], Prime /@ Range[ 12 ] ], h = AssociationThread[ Range[ 12 ], Mod[ Range[ 12 ]^2, 7 ] ] },
    With[ { df = ProtoMeasurement[ g, ProtoDifferential[ f ], "Function" ], dh = ProtoMeasurement[ g, ProtoDifferential[ h ], "Function" ],
            dfh = ProtoMeasurement[ g, ProtoDifferential[ f h ], "Function" ] },
      AllTrue[ Keys @ dfh, e |-> dfh[ e ] == f[ First @ e ] dh[ e ] + h[ First @ e ] df[ e ] + df[ e ] dh[ e ] ] ] ],
  True,
  TestID -> "ProtoDifferential-GridGraph-Leibniz"
]

(* heads compose: the differential of an antiderivative is the differential of its "Function" *)
VerificationTest[
  ProtoMeasurement[ differentialDiamond, ProtoDifferential[ ProtoAntiderivative[ differentialF, Method -> "PathCount" ] ], "Function" ] ===
    ProtoMeasurement[ differentialDiamond, ProtoDifferential[ ProtoMeasurement[ differentialDiamond, ProtoAntiderivative[ differentialF, Method -> "PathCount" ], "Function" ] ], "Function" ],
  True,
  TestID -> "ProtoDifferential-Diamond-of-an-antiderivative-head"
]

VerificationTest[
  ProtoMeasurement[ differentialDiamond, ProtoDifferential[ differentialF ], All ],
  <| "Function" -> ProtoMeasurement[ differentialDiamond, ProtoDifferential[ differentialF ], "Function" ] |>,
  TestID -> "ProtoDifferential-Diamond-All"
]

(* a directed graph with a cycle has no order, and a 1-form is not differentiated: both stay unevaluated with no message *)
VerificationTest[
  { Head @ ProtoMeasurement[ Graph[ { 1 -> 2, 2 -> 3, 3 -> 1 } ], ProtoDifferential[ differentialF ], "Function" ],
    Head @ ProtoMeasurement[ Graph[ { 1 -> 2, 2 -> 3, 3 -> 1 } ], ProtoDifferential[ differentialF ], All ],
    Head @ ProtoMeasurement[ differentialDiamond, ProtoDifferential[ <| DirectedEdge[ 1, 2 ] -> 1 |> ], "Function" ] },
  { ProtoMeasurement, ProtoMeasurement, ProtoMeasurement },
  TestID -> "ProtoDifferential-cyclic-digraph-and-1-form-unevaluated"
]

(* the generic readings of ProtoMeasurement need a "Graph" and stay unevaluated on a differential *)
VerificationTest[
  Head @ ProtoMeasurement[ differentialDiamond, ProtoDifferential[ differentialF ], # ] & /@
    { "Graph", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure", "Faithful" },
  ConstantArray[ ProtoMeasurement, 9 ],
  TestID -> "ProtoDifferential-generic-readings-unevaluated"
]

(* ===== ProtoCodifferential: the 0-form, incoming minus outgoing link values; on an undirected substrate the sum of w(u -> v) over u ~ v ===== *)

VerificationTest[
  ProtoMeasurement[ differentialDiamond,
    ProtoCodifferential[ <| DirectedEdge[ 1, 2 ] -> 3, DirectedEdge[ 1, 3 ] -> 5, DirectedEdge[ 2, 4 ] -> -1, DirectedEdge[ 3, 4 ] -> 2 |> ], "Function" ],
  <| 1 -> -8, 2 -> 4, 3 -> 3, 4 -> 1 |>,
  TestID -> "ProtoCodifferential-Diamond-in-minus-out"
]

(* a 1-form is read antisymmetrically: w(v -> u) = -w(u -> v), whichever orientation the Association names *)
VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 4 ] ], ProtoCodifferential[ <| DirectedEdge[ 1, 2 ] -> 3, DirectedEdge[ 3, 2 ] -> 5, DirectedEdge[ 3, 4 ] -> 1 |> ], "Function" ],
  <| 1 -> -3, 2 -> 8, 3 -> -6, 4 -> 1 |>,
  TestID -> "ProtoCodifferential-PathGraph-antisymmetric"
]

(* delta d is the Laplacian: of the undirected Hasse diagram on a DAG, of the graph on an undirected substrate *)
VerificationTest[
  Values @ ProtoMeasurement[ differentialImplied, ProtoCodifferential[ ProtoDifferential[ differentialF ] ], "Function" ] ===
    KirchhoffMatrix[ UndirectedGraph @ TransitiveReductionGraph @ differentialImplied ] . Values[ differentialF ],
  True,
  TestID -> "ProtoCodifferential-ImpliedEdgesDAG-delta-d-is-Laplacian"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], f = AssociationThread[ Range[ 16 ], Prime /@ Range[ 16 ] ] },
    Values @ ProtoMeasurement[ g, ProtoCodifferential[ ProtoDifferential[ f ] ], "Function" ] === Normal[ KirchhoffMatrix[ g ] ] . Values[ f ] ],
  True,
  TestID -> "ProtoCodifferential-GridGraph-delta-d-is-Laplacian"
]

VerificationTest[
  With[ { w = AssociationThread[ EdgeList @ TransitiveReductionGraph @ differentialImplied, { 2, -1, 4, 3, -5, 1 } ] },
    ProtoMeasurement[ differentialImplied, ProtoCodifferential[ w ], "Function" ] ===
      ProtoMeasurement[ TransitiveClosureGraph @ differentialImplied, ProtoCodifferential[ w ], "Function" ] ],
  True,
  TestID -> "ProtoCodifferential-ImpliedEdgesDAG-order-invariance"
]

(* the region of every vertex has no boundary, so the codifferential sums to zero *)
VerificationTest[
  SeedRandom[ 3 ];
  With[ { g = GridGraph[ { 4, 5 } ] },
    { w = AssociationThread[ RandomChoice[ { DirectedEdge @@ #, DirectedEdge @@ Reverse @ # } ] & /@ ( List @@@ EdgeList @ g ), RandomInteger[ { -5, 5 }, EdgeCount @ g ] ] },
    Total @ ProtoMeasurement[ g, ProtoCodifferential[ w ], "Function" ] ],
  0,
  TestID -> "ProtoCodifferential-GridGraph-sums-to-zero"
]

VerificationTest[
  Head @ ProtoMeasurement[ differentialDiamond, ProtoCodifferential[ differentialF ], "Function" ],
  ProtoMeasurement,
  TestID -> "ProtoCodifferential-0-form-unevaluated"
]

EndTestSection[]
