Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: CausalArcheGeometry :: ArcheCausalFuture *)

ArcheCausalFuture /: ArcheMeasurement[ graph_Graph, ArcheCausalFuture[ anchor_ ], "VertexDensity" ] :=
  AssociationThread[ Sort @ VertexOutComponent[ graph, Keys @ ArcheMeasurement[ graph, anchor, "VertexDensity" ] ], 1 ]

ArcheCausalFuture /: ArcheMeasurement[ graph_Graph, ArcheCausalFuture[ anchor_, t_ ], "VertexDensity" ] :=
  With[ { future = Subgraph[ graph, VertexOutComponent[ graph, Keys @ ArcheMeasurement[ graph, anchor, "VertexDensity" ] ] ] },
    AssociationThread[ Sort @ Keys @ Select[ CausalHeight @ future, LessEqualThan[ t ] ], 1 ] ]

ArcheCausalFuture /: ArcheMeasurement[ graph_Graph, cone_ArcheCausalFuture, "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, cone, "VertexDensity" ] ], 1 ]

ArcheCausalFuture /: ArcheMeasurement[ _Graph, _ArcheCausalFuture, "Cardinality" ] :=
  1

ArcheCausalFuture /: ArcheMeasurement[ _Graph, _ArcheCausalFuture, "Faithful" ] :=
  True

ArcheCausalFuture /: ArcheMeasurement[ graph_Graph, cone_ArcheCausalFuture, All ] :=
  ArcheMeasurement[ graph, cone,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ArcheCausalFuture /: ArcheMemberQ[ graph_Graph, cone_ArcheCausalFuture, set_List ] :=
  Sort @ set === Keys @ ArcheMeasurement[ graph, cone, "VertexDensity" ]

ArcheCausalPast /: ArcheMeasurement[ graph_Graph, ArcheCausalPast[ anchor_ ], "VertexDensity" ] :=
  AssociationThread[ Sort @ VertexInComponent[ graph, Keys @ ArcheMeasurement[ graph, anchor, "VertexDensity" ] ], 1 ]

ArcheCausalPast /: ArcheMeasurement[ graph_Graph, ArcheCausalPast[ anchor_, t_ ], "VertexDensity" ] :=
  ArcheMeasurement[ ReverseGraph @ graph, ArcheCausalFuture[ anchor, t ], "VertexDensity" ]

ArcheCausalPast /: ArcheMeasurement[ graph_Graph, cone_ArcheCausalPast, "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, cone, "VertexDensity" ] ], 1 ]

ArcheCausalPast /: ArcheMeasurement[ _Graph, _ArcheCausalPast, "Cardinality" ] :=
  1

ArcheCausalPast /: ArcheMeasurement[ _Graph, _ArcheCausalPast, "Faithful" ] :=
  True

ArcheCausalPast /: ArcheMeasurement[ graph_Graph, cone_ArcheCausalPast, All ] :=
  ArcheMeasurement[ graph, cone,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ArcheCausalPast /: ArcheMemberQ[ graph_Graph, cone_ArcheCausalPast, set_List ] :=
  Sort @ set === Keys @ ArcheMeasurement[ graph, cone, "VertexDensity" ]

ArcheCausalFutureQ[ graph_Graph, family_Association ] :=
  ArcheCausalFutureQ[ graph, Keys @ family ]

ArcheCausalFutureQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ArcheCausalFutureQ[ graph, # ] & ]

ArcheCausalFutureQ[ graph_Graph, vs_List ] :=
  vs =!= { } && AllTrue[ vs, VertexQ[ graph, # ] & ] &&
    AnyTrue[ vs, v |-> Sort @ VertexOutComponent[ graph, { v } ] === Sort @ vs ]

ArcheCausalPastQ[ graph_Graph, family_Association ] :=
  ArcheCausalPastQ[ graph, Keys @ family ]

ArcheCausalPastQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ArcheCausalPastQ[ graph, # ] & ]

ArcheCausalPastQ[ graph_Graph, vs_List ] :=
  vs =!= { } && AllTrue[ vs, VertexQ[ graph, # ] & ] &&
    AnyTrue[ vs, v |-> Sort @ VertexInComponent[ graph, { v } ] === Sort @ vs ]
