BeginTestSection["ArcheDifferential"]

(* ===== ArcheDifferential: the 1-form df(u -> v) = f(v) - f(u) on the links of a DAG, on every edge of an undirected substrate ===== *)

differentialDiamond = Graph[ { 1, 2, 3, 4 }, { 1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4 } ]

differentialImplied = Graph[ Range[ 6 ], { 1 -> 2, 2 -> 3, 1 -> 3, 1 -> 4, 4 -> 5, 3 -> 5, 2 -> 6, 5 -> 6, 1 -> 6, 1 -> 5 } ]

differentialF = <| 1 -> 5, 2 -> -2, 3 -> 7, 4 -> 1, 5 -> 3, 6 -> -4 |>

differentialH = <| 1 -> 2, 2 -> 3, 3 -> -1, 4 -> 4, 5 -> 0, 6 -> 6 |>

VerificationTest[
  ArcheMeasurement[ differentialDiamond, ArcheDifferential[ differentialF ], "Function" ],
  <| DirectedEdge[ 1, 2 ] -> -7, DirectedEdge[ 1, 3 ] -> 2, DirectedEdge[ 2, 4 ] -> 3, DirectedEdge[ 3, 4 ] -> -6 |>,
  TestID -> "ArcheDifferential-Diamond-links"
]

(* the differential reads the order, not its encoding: implied edges carry no value, and the transitive closure and reduction give the same 1-form *)
VerificationTest[
  With[ { df = ArcheMeasurement[ differentialImplied, ArcheDifferential[ differentialF ], "Function" ] },
    { Keys @ df === EdgeList @ TransitiveReductionGraph @ differentialImplied,
      df === ArcheMeasurement[ TransitiveClosureGraph @ differentialImplied, ArcheDifferential[ differentialF ], "Function" ],
      df === ArcheMeasurement[ TransitiveReductionGraph @ differentialImplied, ArcheDifferential[ differentialF ], "Function" ] } ],
  { True, True, True },
  TestID -> "ArcheDifferential-ImpliedEdgesDAG-order-invariance"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], f = AssociationThread[ Range[ 9 ], Prime /@ Range[ 9 ] ] },
    ArcheMeasurement[ g, ArcheDifferential[ f ], "Function" ] ===
      AssociationMap[ e |-> f[ Last @ e ] - f[ First @ e ], DirectedEdge @@@ EdgeList @ g ] ],
  True,
  TestID -> "ArcheDifferential-GridGraph-every-edge-in-EdgeList-orientation"
]

(* a function applied to each vertex is the same 0-form as its Association *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    ArcheMeasurement[ g, ArcheDifferential[ #^2 & ], "Function" ] ===
      ArcheMeasurement[ g, ArcheDifferential[ AssociationThread[ Range[ 9 ], Range[ 9 ]^2 ] ], "Function" ] ],
  True,
  TestID -> "ArcheDifferential-GridGraph-function-integrand"
]

(* Leibniz: d(f h) = f dh + h df + df dh on every link, f and h read at its start *)
VerificationTest[
  With[ { df = ArcheMeasurement[ differentialImplied, ArcheDifferential[ differentialF ], "Function" ],
          dh = ArcheMeasurement[ differentialImplied, ArcheDifferential[ differentialH ], "Function" ],
          dfh = ArcheMeasurement[ differentialImplied, ArcheDifferential[ differentialF differentialH ], "Function" ] },
    AllTrue[ Keys @ dfh, e |-> dfh[ e ] == differentialF[ First @ e ] dh[ e ] + differentialH[ First @ e ] df[ e ] + df[ e ] dh[ e ] ] ],
  True,
  TestID -> "ArcheDifferential-ImpliedEdgesDAG-Leibniz"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 3 } ], f = AssociationThread[ Range[ 12 ], Prime /@ Range[ 12 ] ], h = AssociationThread[ Range[ 12 ], Mod[ Range[ 12 ]^2, 7 ] ] },
    With[ { df = ArcheMeasurement[ g, ArcheDifferential[ f ], "Function" ], dh = ArcheMeasurement[ g, ArcheDifferential[ h ], "Function" ],
            dfh = ArcheMeasurement[ g, ArcheDifferential[ f h ], "Function" ] },
      AllTrue[ Keys @ dfh, e |-> dfh[ e ] == f[ First @ e ] dh[ e ] + h[ First @ e ] df[ e ] + df[ e ] dh[ e ] ] ] ],
  True,
  TestID -> "ArcheDifferential-GridGraph-Leibniz"
]

(* heads compose: the differential of an antiderivative is the differential of its "Function" *)
VerificationTest[
  ArcheMeasurement[ differentialDiamond, ArcheDifferential[ ArcheAntiderivative[ differentialF, Method -> "PathCount" ] ], "Function" ] ===
    ArcheMeasurement[ differentialDiamond, ArcheDifferential[ ArcheMeasurement[ differentialDiamond, ArcheAntiderivative[ differentialF, Method -> "PathCount" ], "Function" ] ], "Function" ],
  True,
  TestID -> "ArcheDifferential-Diamond-of-an-antiderivative-head"
]

VerificationTest[
  ArcheMeasurement[ differentialDiamond, ArcheDifferential[ differentialF ], All ],
  <| "Function" -> ArcheMeasurement[ differentialDiamond, ArcheDifferential[ differentialF ], "Function" ] |>,
  TestID -> "ArcheDifferential-Diamond-All"
]

(* a directed graph with a cycle has no order, and a 1-form is not differentiated: both stay unevaluated with no message *)
VerificationTest[
  { Head @ ArcheMeasurement[ Graph[ { 1 -> 2, 2 -> 3, 3 -> 1 } ], ArcheDifferential[ differentialF ], "Function" ],
    Head @ ArcheMeasurement[ Graph[ { 1 -> 2, 2 -> 3, 3 -> 1 } ], ArcheDifferential[ differentialF ], All ],
    Head @ ArcheMeasurement[ differentialDiamond, ArcheDifferential[ <| DirectedEdge[ 1, 2 ] -> 1 |> ], "Function" ] },
  { ArcheMeasurement, ArcheMeasurement, ArcheMeasurement },
  TestID -> "ArcheDifferential-cyclic-digraph-and-1-form-unevaluated"
]

(* the generic readings of ArcheMeasurement need a "Graph" and stay unevaluated on a differential *)
VerificationTest[
  Head @ ArcheMeasurement[ differentialDiamond, ArcheDifferential[ differentialF ], # ] & /@
    { "Graph", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure", "Faithful" },
  ConstantArray[ ArcheMeasurement, 9 ],
  TestID -> "ArcheDifferential-generic-readings-unevaluated"
]

(* ===== ArcheCodifferential: the 0-form, incoming minus outgoing link values; on an undirected substrate the sum of w(u -> v) over u ~ v ===== *)

VerificationTest[
  ArcheMeasurement[ differentialDiamond,
    ArcheCodifferential[ <| DirectedEdge[ 1, 2 ] -> 3, DirectedEdge[ 1, 3 ] -> 5, DirectedEdge[ 2, 4 ] -> -1, DirectedEdge[ 3, 4 ] -> 2 |> ], "Function" ],
  <| 1 -> -8, 2 -> 4, 3 -> 3, 4 -> 1 |>,
  TestID -> "ArcheCodifferential-Diamond-in-minus-out"
]

(* a 1-form is read antisymmetrically: w(v -> u) = -w(u -> v), whichever orientation the Association names *)
VerificationTest[
  ArcheMeasurement[ PathGraph[ Range[ 4 ] ], ArcheCodifferential[ <| DirectedEdge[ 1, 2 ] -> 3, DirectedEdge[ 3, 2 ] -> 5, DirectedEdge[ 3, 4 ] -> 1 |> ], "Function" ],
  <| 1 -> -3, 2 -> 8, 3 -> -6, 4 -> 1 |>,
  TestID -> "ArcheCodifferential-PathGraph-antisymmetric"
]

(* delta d is the Laplacian: of the undirected Hasse diagram on a DAG, of the graph on an undirected substrate *)
VerificationTest[
  Values @ ArcheMeasurement[ differentialImplied, ArcheCodifferential[ ArcheDifferential[ differentialF ] ], "Function" ] ===
    KirchhoffMatrix[ UndirectedGraph @ TransitiveReductionGraph @ differentialImplied ] . Values[ differentialF ],
  True,
  TestID -> "ArcheCodifferential-ImpliedEdgesDAG-delta-d-is-Laplacian"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], f = AssociationThread[ Range[ 16 ], Prime /@ Range[ 16 ] ] },
    Values @ ArcheMeasurement[ g, ArcheCodifferential[ ArcheDifferential[ f ] ], "Function" ] === Normal[ KirchhoffMatrix[ g ] ] . Values[ f ] ],
  True,
  TestID -> "ArcheCodifferential-GridGraph-delta-d-is-Laplacian"
]

VerificationTest[
  With[ { w = AssociationThread[ EdgeList @ TransitiveReductionGraph @ differentialImplied, { 2, -1, 4, 3, -5, 1 } ] },
    ArcheMeasurement[ differentialImplied, ArcheCodifferential[ w ], "Function" ] ===
      ArcheMeasurement[ TransitiveClosureGraph @ differentialImplied, ArcheCodifferential[ w ], "Function" ] ],
  True,
  TestID -> "ArcheCodifferential-ImpliedEdgesDAG-order-invariance"
]

(* the region of every vertex has no boundary, so the codifferential sums to zero *)
VerificationTest[
  SeedRandom[ 3 ];
  With[ { g = GridGraph[ { 4, 5 } ] },
    { w = AssociationThread[ RandomChoice[ { DirectedEdge @@ #, DirectedEdge @@ Reverse @ # } ] & /@ ( List @@@ EdgeList @ g ), RandomInteger[ { -5, 5 }, EdgeCount @ g ] ] },
    Total @ ArcheMeasurement[ g, ArcheCodifferential[ w ], "Function" ] ],
  0,
  TestID -> "ArcheCodifferential-GridGraph-sums-to-zero"
]

VerificationTest[
  Head @ ArcheMeasurement[ differentialDiamond, ArcheCodifferential[ differentialF ], "Function" ],
  ArcheMeasurement,
  TestID -> "ArcheCodifferential-0-form-unevaluated"
]

EndTestSection[]
