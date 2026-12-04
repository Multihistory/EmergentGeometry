Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: CausalTime :: ArcheSlice *)

ArcheSlice /: ArcheMeasurement[ graph_Graph, ArcheSlice[ k_Integer ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheSlice[ { k, k } ], "VertexDensity" ]

ArcheSlice /: ArcheMeasurement[ graph_Graph, ArcheSlice[ { k1_Integer, k2_Integer } ], "VertexDensity" ] :=
  AssociationThread[ Sort @ Keys @ Select[ CausalHeight @ graph, t |-> k1 <= t <= k2 ], 1 ]

ArcheSlice /: ArcheMeasurement[ graph_Graph, slice_ArcheSlice, "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, slice, "VertexDensity" ] ], 1 ]

ArcheSlice /: ArcheMeasurement[ _Graph, _ArcheSlice, "Cardinality" ] :=
  1

ArcheSlice /: ArcheMeasurement[ _Graph, _ArcheSlice, "Faithful" ] :=
  True

ArcheSlice /: ArcheMeasurement[ graph_Graph, slice_ArcheSlice, All ] :=
  ArcheMeasurement[ graph, slice,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ArcheSlice /: ArcheMemberQ[ graph_Graph, slice_ArcheSlice, set_List ] :=
  Sort @ set === Keys @ ArcheMeasurement[ graph, slice, "VertexDensity" ]

ArcheSliceQ[ graph_Graph, family_Association ] :=
  ArcheSliceQ[ graph, Keys @ family ]

ArcheSliceQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ArcheSliceQ[ graph, # ] & ]

ArcheSliceQ[ graph_Graph, vs_List ] :=
  vs =!= { } && AllTrue[ vs, VertexQ[ graph, # ] & ] &&
    With[ { time = CausalHeight @ graph },
      Sort @ vs === Sort @ Keys @ Select[ time, EqualTo[ time[ First @ vs ] ] ] ]
