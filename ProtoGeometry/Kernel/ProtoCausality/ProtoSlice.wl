Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: CausalTime :: ProtoSlice *)

ProtoSlice /: ProtoMeasurement[ graph_Graph, ProtoSlice[ k_Integer ], "VertexDensity" ] :=
  ProtoMeasurement[ graph, ProtoSlice[ { k, k } ], "VertexDensity" ]

ProtoSlice /: ProtoMeasurement[ graph_Graph, ProtoSlice[ { k1_Integer, k2_Integer } ], "VertexDensity" ] :=
  AssociationThread[ Sort @ Keys @ Select[ CausalHeight @ graph, t |-> k1 <= t <= k2 ], 1 ]

ProtoSlice /: ProtoMeasurement[ graph_Graph, slice_ProtoSlice, "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ProtoMeasurement[ graph, slice, "VertexDensity" ] ], 1 ]

ProtoSlice /: ProtoMeasurement[ _Graph, _ProtoSlice, "Cardinality" ] :=
  1

ProtoSlice /: ProtoMeasurement[ _Graph, _ProtoSlice, "Faithful" ] :=
  True

ProtoSlice /: ProtoMeasurement[ graph_Graph, slice_ProtoSlice, All ] :=
  ProtoMeasurement[ graph, slice,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ProtoSlice /: ProtoMemberQ[ graph_Graph, slice_ProtoSlice, set_List ] :=
  Sort @ set === Keys @ ProtoMeasurement[ graph, slice, "VertexDensity" ]

ProtoSliceQ[ graph_Graph, family_Association ] :=
  ProtoSliceQ[ graph, Keys @ family ]

ProtoSliceQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ProtoSliceQ[ graph, # ] & ]

ProtoSliceQ[ graph_Graph, vs_List ] :=
  vs =!= { } && AllTrue[ vs, VertexQ[ graph, # ] & ] &&
    With[ { time = CausalHeight @ graph },
      Sort @ vs === Sort @ Keys @ Select[ time, EqualTo[ time[ First @ vs ] ] ] ]
