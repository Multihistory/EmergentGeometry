Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: CausalArcheGeometry :: ArcheCausalDiamond *)

ArcheCausalDiamond /: ArcheMeasurement[ graph_Graph, ArcheCausalDiamond[ p_, q_ ], "VertexDensity" ] :=
  AssociationThread[
    Intersection[
      VertexOutComponent[ graph, Keys @ ArcheMeasurement[ graph, p, "VertexDensity" ] ],
      VertexInComponent[ graph, Keys @ ArcheMeasurement[ graph, q, "VertexDensity" ] ] ],
    1 ]

ArcheCausalDiamond /: ArcheMeasurement[ graph_Graph, ArcheCausalDiamond[ anchor_ ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheCausalDiamond[ anchor, anchor ], "VertexDensity" ]

ArcheCausalDiamond /: ArcheMeasurement[ graph_Graph, diamond_ArcheCausalDiamond, "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, diamond, "VertexDensity" ] ], 1 ]

ArcheCausalDiamond /: ArcheMeasurement[ _Graph, _ArcheCausalDiamond, "Cardinality" ] :=
  1

ArcheCausalDiamond /: ArcheMeasurement[ _Graph, _ArcheCausalDiamond, "Faithful" ] :=
  True

ArcheCausalDiamond /: ArcheMeasurement[ graph_Graph, diamond_ArcheCausalDiamond, All ] :=
  ArcheMeasurement[ graph, diamond,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ArcheCausalDiamond /: ArcheMemberQ[ graph_Graph, diamond_ArcheCausalDiamond, set_List ] :=
  Sort @ set === Keys @ ArcheMeasurement[ graph, diamond, "VertexDensity" ]

ArcheCausalDiamondQ[ graph_Graph, family_Association ] :=
  ArcheCausalDiamondQ[ graph, Keys @ family ]

ArcheCausalDiamondQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ArcheCausalDiamondQ[ graph, # ] & ]

ArcheCausalDiamondQ[ graph_Graph, vs_List ] :=
  vs =!= { } && AllTrue[ vs, VertexQ[ graph, # ] & ] &&
    With[ { set = Sort @ vs },
      { bottom = SelectFirst[ set, v |-> SubsetQ[ VertexOutComponent[ graph, { v } ], set ] ],
        top = SelectFirst[ set, v |-> SubsetQ[ VertexInComponent[ graph, { v } ], set ] ] },
      ! MissingQ[ bottom ] && ! MissingQ[ top ] &&
        Intersection[ VertexOutComponent[ graph, { bottom } ], VertexInComponent[ graph, { top } ] ] === set ]
