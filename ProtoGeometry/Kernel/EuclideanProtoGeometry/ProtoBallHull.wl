Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoBallHull *)

(* the intersection of the closed balls B_rho(c) containing S with rho in the band {r, t}: at a centre c the least ball containing S has the
   radius r_c = max_{s in S} d(c, s), so the least admissible one has the radius max(r_c, r) and exists iff r_c <= t; with no such c the family is
   empty and the hull is the whole graph.  A bare r is the band {0, r}, the balls of radius at most r, and {r} the band {r, r}, exactly r;
   ProtoBallHull[S] is {0, Infinity}, the Mazur hull.  The distances are clipped at the vertex count, where a centre that misses a seed's component
   constrains nothing, and r at n - 1, the radius past which a ball is its component *)

ProtoMeasurement[ graph_Graph, ProtoBallHull[ s_ ], "VertexDensity" ] :=
  ProtoMeasurement[ graph, ProtoBallHull[ s, { 0, Infinity } ], "VertexDensity" ]

ProtoMeasurement[ graph_Graph, ProtoBallHull[ s_, r : Except[ _List ] ], "VertexDensity" ] :=
  ProtoMeasurement[ graph, ProtoBallHull[ s, { 0, r } ], "VertexDensity" ]

ProtoMeasurement[ graph_Graph, ProtoBallHull[ s_, { r_ } ], "VertexDensity" ] :=
  ProtoMeasurement[ graph, ProtoBallHull[ s, { r, r } ], "VertexDensity" ]

ProtoMeasurement[ graph_Graph, ProtoBallHull[ s_, { r_, t_ } ], "VertexDensity" ] :=
  With[ { n = VertexCount @ graph, vlist = VertexList @ graph },
    { dm = Clip[ GraphDistanceMatrix @ graph, { 0, n } ],
      seeds = Keys @ If[ VertexQ[ graph, s ] || MatchQ[ s, _List | _Association | _Graph ],
        ProtoMeasurement[ graph, s, "VertexDensity" ],
        ProtoMeasurement[ graph, s, "VertexDensity" ] ] },
    { radii = Max /@ dm[[ All, VertexIndex[ graph, # ] & /@ seeds ]] },
    AssociationThread[ Sort @ Pick[ vlist, Times @@ UnitStep[ ( If[ # <= t, Max[ #, Min[ r, n - 1 ] ], n ] & /@ radii ) - dm ], 1 ], 1 ] ]

ProtoMeasurement[ graph_Graph, hull : ProtoBallHull[ _, ___ ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ProtoMeasurement[ graph, hull, "VertexDensity" ] ], 1 ]

ProtoMeasurement[ _Graph, ProtoBallHull[ _, ___ ], "Cardinality" ] :=
  1

ProtoMeasurement[ _Graph, ProtoBallHull[ _, ___ ], "Faithful" ] :=
  True

ProtoMeasurement[ graph_Graph, hull : ProtoBallHull[ _, ___ ], All ] :=
  ProtoMeasurement[ graph, hull,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]
