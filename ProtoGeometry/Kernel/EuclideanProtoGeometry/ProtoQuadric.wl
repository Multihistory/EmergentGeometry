Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoQuadric *)

(* the band { v : lo <= Sum_i w_i d(a_i, v) <= hi } with d(a_i, v) the distance to the anchor's vertices, as ProtoBall reads its centre; a bare
   c is the solid { v : Sum_i w_i d(a_i, v) <= c }, the weights all 1 when omitted.  One focus is the ball, two the ellipse, {c, c} the elliptic
   shell, the weights {1, -1} a hyperbola branch *)

ProtoMeasurement[ graph_Graph, ProtoQuadric[ foci_List, c_ ], "VertexDensity" ] :=
  ProtoMeasurement[ graph, ProtoQuadric[ foci, c, ConstantArray[ 1, Length @ foci ] ], "VertexDensity" ]

ProtoMeasurement[ graph_Graph, ProtoQuadric[ foci_List, c : Except[ _List ], weights_List ], "VertexDensity" ] :=
  ProtoMeasurement[ graph, ProtoQuadric[ foci, { -Infinity, c }, weights ], "VertexDensity" ]

ProtoMeasurement[ graph_Graph, ProtoQuadric[ foci_List, { lo_, hi_ }, weights_List ], "VertexDensity" ] /; Length @ weights == Length @ foci :=
  With[ { dm = GraphDistanceMatrix @ graph },
    { sums = weights . Map[ focus |-> Min /@ Transpose @ dm[[ VertexIndex[ graph, # ] & /@ Keys @ ProtoMeasurement[ graph, focus, "VertexDensity" ] ]], foci ] },
    AssociationThread[ Sort @ Pick[ VertexList @ graph, Thread[ lo <= sums <= hi ] ], 1 ] ]

ProtoMeasurement[ graph_Graph, quadric : ProtoQuadric[ _List, _, ___ ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ProtoMeasurement[ graph, quadric, "VertexDensity" ] ], 1 ]

ProtoMeasurement[ _Graph, ProtoQuadric[ _List, _, ___ ], "Cardinality" ] :=
  1

ProtoMeasurement[ _Graph, ProtoQuadric[ _List, _, ___ ], "Faithful" ] :=
  True

ProtoMeasurement[ graph_Graph, quadric : ProtoQuadric[ _List, _, ___ ], All ] :=
  ProtoMeasurement[ graph, quadric,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]

ProtoMemberQ[ graph_Graph, quadric : ProtoQuadric[ _List, _, ___ ], vs_List ] :=
  Union @ vs === Keys @ ProtoMeasurement[ graph, quadric, "VertexDensity" ]
