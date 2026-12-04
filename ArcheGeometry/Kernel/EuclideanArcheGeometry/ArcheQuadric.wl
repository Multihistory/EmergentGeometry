Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheQuadric *)

(* the band { v : lo <= Sum_i w_i d(a_i, v) <= hi } with d(a_i, v) the distance to the anchor's vertices, as ArcheBall reads its centre; a bare
   c is the solid { v : Sum_i w_i d(a_i, v) <= c }, the weights all 1 when omitted.  One focus is the ball, two the ellipse, {c, c} the elliptic
   shell, the weights {1, -1} a hyperbola branch *)

ArcheMeasurement[ graph_Graph, ArcheQuadric[ foci_List, c_ ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheQuadric[ foci, c, ConstantArray[ 1, Length @ foci ] ], "VertexDensity" ]

ArcheMeasurement[ graph_Graph, ArcheQuadric[ foci_List, c : Except[ _List ], weights_List ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheQuadric[ foci, { -Infinity, c }, weights ], "VertexDensity" ]

ArcheMeasurement[ graph_Graph, ArcheQuadric[ foci_List, { lo_, hi_ }, weights_List ], "VertexDensity" ] /; Length @ weights == Length @ foci :=
  With[ { dm = GraphDistanceMatrix @ graph },
    { sums = weights . Map[ focus |-> Min /@ Transpose @ dm[[ VertexIndex[ graph, # ] & /@ Keys @ ArcheMeasurement[ graph, focus, "VertexDensity" ] ]], foci ] },
    AssociationThread[ Sort @ Pick[ VertexList @ graph, Thread[ lo <= sums <= hi ] ], 1 ] ]

ArcheMeasurement[ graph_Graph, quadric : ArcheQuadric[ _List, _, ___ ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, quadric, "VertexDensity" ] ], 1 ]

ArcheMeasurement[ _Graph, ArcheQuadric[ _List, _, ___ ], "Cardinality" ] :=
  1

ArcheMeasurement[ _Graph, ArcheQuadric[ _List, _, ___ ], "Faithful" ] :=
  True

ArcheMeasurement[ graph_Graph, quadric : ArcheQuadric[ _List, _, ___ ], All ] :=
  ArcheMeasurement[ graph, quadric,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]

ArcheMemberQ[ graph_Graph, quadric : ArcheQuadric[ _List, _, ___ ], vs_List ] :=
  Union @ vs === Keys @ ArcheMeasurement[ graph, quadric, "VertexDensity" ]
