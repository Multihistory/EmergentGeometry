Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoBall *)

(* the closed ball { v : d(v, C) <= r } with d(v, C) = min_{c in C} d(v, c) over the anchor's vertices C; a band {r, s} is the shell *)

ProtoMeasurement[ graph_Graph, ProtoBall[ center_, r : Except[ _List ] ], "VertexDensity" ] :=
  AssociationThread[
    Union @ VertexList @ NeighborhoodGraph[ graph, protoDensitySupport @ ProtoMeasurement[ graph, center, "VertexDensity" ], Floor @ Min[ r, VertexCount @ graph ] ], 1 ]

ProtoMeasurement[ graph_Graph, ProtoBall[ center_, { r_, s_ } ], "VertexDensity" ] :=
  ProtoMeasurement[ graph, ProtoShell[ center, { r, s } ], "VertexDensity" ]

ProtoMeasurement[ graph_Graph, ball : ProtoBall[ _, _ ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ProtoMeasurement[ graph, ball, "VertexDensity" ] ], 1 ]

ProtoMeasurement[ _Graph, ProtoBall[ _, _ ], "Cardinality" ] :=
  1

ProtoMeasurement[ _Graph, ProtoBall[ _, _ ], "Faithful" ] :=
  True

ProtoMeasurement[ graph_Graph, ball : ProtoBall[ _, _ ], All ] :=
  ProtoMeasurement[ graph, ball,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]

ProtoMemberQ[ graph_Graph, ball : ProtoBall[ _, _ ], vertices_List ] :=
  With[ { density = ProtoMeasurement[ graph, ball, "VertexDensity" ] },
    Union @ vertices === Keys @ density /; AssociationQ @ density ]

(* vs is a closed ball iff some c in vs has { v : d(c, v) <= max_{w in vs} d(c, w) } == vs; a family of sets passes iff each does *)

ProtoBallQ[ graph_Graph, fam_Association ] :=
  ProtoBallQ[ graph, protoDensitySupport @ fam ]

ProtoBallQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ProtoBallQ[ graph, # ] & ]

ProtoBallQ[ graph_Graph, vs_List ] :=
  vs =!= { } &&
  AnyTrue[ vs, c |->
    With[ { r = Max @ ( GraphDistance[ graph, c, # ] & /@ vs ) },
      Sort @ Select[ VertexList[ graph ], GraphDistance[ graph, c, # ] <= r & ] === Sort @ vs
    ]
  ]
