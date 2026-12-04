Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: CausalProtoGeometry :: ProtoCausalFuture *)

ProtoCausalFuture /: ProtoMeasurement[ graph_Graph, ProtoCausalFuture[ anchor_ ], "VertexDensity" ] :=
  AssociationThread[ Sort @ VertexOutComponent[ graph, Keys @ ProtoMeasurement[ graph, anchor, "VertexDensity" ] ], 1 ]

ProtoCausalFuture /: ProtoMeasurement[ graph_Graph, ProtoCausalFuture[ anchor_, t_ ], "VertexDensity" ] :=
  With[ { future = Subgraph[ graph, VertexOutComponent[ graph, Keys @ ProtoMeasurement[ graph, anchor, "VertexDensity" ] ] ] },
    AssociationThread[ Sort @ Keys @ Select[ CausalHeight @ future, LessEqualThan[ t ] ], 1 ] ]

ProtoCausalFuture /: ProtoMeasurement[ graph_Graph, cone_ProtoCausalFuture, "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ProtoMeasurement[ graph, cone, "VertexDensity" ] ], 1 ]

ProtoCausalFuture /: ProtoMeasurement[ _Graph, _ProtoCausalFuture, "Cardinality" ] :=
  1

ProtoCausalFuture /: ProtoMeasurement[ _Graph, _ProtoCausalFuture, "Faithful" ] :=
  True

ProtoCausalFuture /: ProtoMeasurement[ graph_Graph, cone_ProtoCausalFuture, All ] :=
  ProtoMeasurement[ graph, cone,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ProtoCausalFuture /: ProtoMemberQ[ graph_Graph, cone_ProtoCausalFuture, set_List ] :=
  Sort @ set === Keys @ ProtoMeasurement[ graph, cone, "VertexDensity" ]

ProtoCausalPast /: ProtoMeasurement[ graph_Graph, ProtoCausalPast[ anchor_ ], "VertexDensity" ] :=
  AssociationThread[ Sort @ VertexInComponent[ graph, Keys @ ProtoMeasurement[ graph, anchor, "VertexDensity" ] ], 1 ]

ProtoCausalPast /: ProtoMeasurement[ graph_Graph, ProtoCausalPast[ anchor_, t_ ], "VertexDensity" ] :=
  ProtoMeasurement[ ReverseGraph @ graph, ProtoCausalFuture[ anchor, t ], "VertexDensity" ]

ProtoCausalPast /: ProtoMeasurement[ graph_Graph, cone_ProtoCausalPast, "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ProtoMeasurement[ graph, cone, "VertexDensity" ] ], 1 ]

ProtoCausalPast /: ProtoMeasurement[ _Graph, _ProtoCausalPast, "Cardinality" ] :=
  1

ProtoCausalPast /: ProtoMeasurement[ _Graph, _ProtoCausalPast, "Faithful" ] :=
  True

ProtoCausalPast /: ProtoMeasurement[ graph_Graph, cone_ProtoCausalPast, All ] :=
  ProtoMeasurement[ graph, cone,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ProtoCausalPast /: ProtoMemberQ[ graph_Graph, cone_ProtoCausalPast, set_List ] :=
  Sort @ set === Keys @ ProtoMeasurement[ graph, cone, "VertexDensity" ]

ProtoCausalFutureQ[ graph_Graph, family_Association ] :=
  ProtoCausalFutureQ[ graph, Keys @ family ]

ProtoCausalFutureQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ProtoCausalFutureQ[ graph, # ] & ]

ProtoCausalFutureQ[ graph_Graph, vs_List ] :=
  vs =!= { } && AllTrue[ vs, VertexQ[ graph, # ] & ] &&
    AnyTrue[ vs, v |-> Sort @ VertexOutComponent[ graph, { v } ] === Sort @ vs ]

ProtoCausalPastQ[ graph_Graph, family_Association ] :=
  ProtoCausalPastQ[ graph, Keys @ family ]

ProtoCausalPastQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ProtoCausalPastQ[ graph, # ] & ]

ProtoCausalPastQ[ graph_Graph, vs_List ] :=
  vs =!= { } && AllTrue[ vs, VertexQ[ graph, # ] & ] &&
    AnyTrue[ vs, v |-> Sort @ VertexInComponent[ graph, { v } ] === Sort @ vs ]
