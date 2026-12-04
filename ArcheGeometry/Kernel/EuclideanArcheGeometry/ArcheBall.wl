Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheBall *)

(* the closed ball { v : d(v, C) <= r } with d(v, C) = min_{c in C} d(v, c) over the anchor's vertices C; a band {r, s} is the shell *)

ArcheMeasurement[ graph_Graph, ArcheBall[ center_, r : Except[ _List ] ], "VertexDensity" ] :=
  AssociationThread[
    Union @ VertexList @ NeighborhoodGraph[ graph, Keys @ ArcheMeasurement[ graph, center, "VertexDensity" ], Floor @ Min[ r, VertexCount @ graph ] ], 1 ]

ArcheMeasurement[ graph_Graph, ArcheBall[ center_, { r_, s_ } ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheShell[ center, { r, s } ], "VertexDensity" ]

ArcheMeasurement[ graph_Graph, ball : ArcheBall[ _, _ ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, ball, "VertexDensity" ] ], 1 ]

ArcheMeasurement[ _Graph, ArcheBall[ _, _ ], "Cardinality" ] :=
  1

ArcheMeasurement[ _Graph, ArcheBall[ _, _ ], "Faithful" ] :=
  True

ArcheMeasurement[ graph_Graph, ball : ArcheBall[ _, _ ], All ] :=
  ArcheMeasurement[ graph, ball,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]

ArcheMemberQ[ graph_Graph, ball : ArcheBall[ _, _ ], vertices_List ] :=
  With[ { density = ArcheMeasurement[ graph, ball, "VertexDensity" ] },
    Union @ vertices === Keys @ density /; AssociationQ @ density ]

(* vs is a closed ball iff some c in vs has { v : d(c, v) <= max_{w in vs} d(c, w) } == vs; a family of sets passes iff each does *)

ArcheBallQ[ graph_Graph, fam_Association ] :=
  ArcheBallQ[ graph, Keys @ fam ]

ArcheBallQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ArcheBallQ[ graph, # ] & ]

ArcheBallQ[ graph_Graph, vs_List ] :=
  vs =!= { } &&
  AnyTrue[ vs, c |->
    With[ { r = Max @ ( GraphDistance[ graph, c, # ] & /@ vs ) },
      Sort @ Select[ VertexList[ graph ], GraphDistance[ graph, c, # ] <= r & ] === Sort @ vs
    ]
  ]
