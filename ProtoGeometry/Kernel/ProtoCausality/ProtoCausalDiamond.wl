Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: CausalProtoGeometry :: ProtoCausalDiamond *)

ProtoCausalDiamond /: ProtoMeasurement[ graph_Graph, ProtoCausalDiamond[ p_, q_ ], "VertexDensity" ] :=
  AssociationThread[
    Intersection[
      VertexOutComponent[ graph, Keys @ ProtoMeasurement[ graph, p, "VertexDensity" ] ],
      VertexInComponent[ graph, Keys @ ProtoMeasurement[ graph, q, "VertexDensity" ] ] ],
    1 ]

ProtoCausalDiamond /: ProtoMeasurement[ graph_Graph, ProtoCausalDiamond[ anchor_ ], "VertexDensity" ] :=
  ProtoMeasurement[ graph, ProtoCausalDiamond[ anchor, anchor ], "VertexDensity" ]

ProtoCausalDiamond /: ProtoMeasurement[ graph_Graph, diamond_ProtoCausalDiamond, "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ProtoMeasurement[ graph, diamond, "VertexDensity" ] ], 1 ]

ProtoCausalDiamond /: ProtoMeasurement[ _Graph, _ProtoCausalDiamond, "Cardinality" ] :=
  1

ProtoCausalDiamond /: ProtoMeasurement[ _Graph, _ProtoCausalDiamond, "Faithful" ] :=
  True

ProtoCausalDiamond /: ProtoMeasurement[ graph_Graph, diamond_ProtoCausalDiamond, All ] :=
  ProtoMeasurement[ graph, diamond,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ProtoCausalDiamond /: ProtoMemberQ[ graph_Graph, diamond_ProtoCausalDiamond, set_List ] :=
  Sort @ set === Keys @ ProtoMeasurement[ graph, diamond, "VertexDensity" ]

ProtoCausalDiamondQ[ graph_Graph, family_Association ] :=
  ProtoCausalDiamondQ[ graph, Keys @ family ]

ProtoCausalDiamondQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ProtoCausalDiamondQ[ graph, # ] & ]

ProtoCausalDiamondQ[ graph_Graph, vs_List ] :=
  vs =!= { } && AllTrue[ vs, VertexQ[ graph, # ] & ] &&
    With[ { set = Sort @ vs },
      { bottom = SelectFirst[ set, v |-> SubsetQ[ VertexOutComponent[ graph, { v } ], set ] ],
        top = SelectFirst[ set, v |-> SubsetQ[ VertexInComponent[ graph, { v } ], set ] ] },
      ! MissingQ[ bottom ] && ! MissingQ[ top ] &&
        Intersection[ VertexOutComponent[ graph, { bottom } ], VertexInComponent[ graph, { top } ] ] === set ]
