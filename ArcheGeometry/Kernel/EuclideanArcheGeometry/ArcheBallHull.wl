Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheBallHull *)

(* the intersection of the closed balls B_rho(c) containing S with rho in the band {r, t}: at a centre c the least ball containing S has the
   radius r_c = max_{s in S} d(c, s), so the least admissible one has the radius max(r_c, r) and exists iff r_c <= t; with no such c the family is
   empty and the hull is the whole graph.  A bare r is the band {0, r}, the balls of radius at most r, and {r} the band {r, r}, exactly r;
   ArcheBallHull[S] is {0, Infinity}, the Mazur hull.  The distances are clipped at the vertex count, where a centre that misses a seed's component
   constrains nothing, and r at n - 1, the radius past which a ball is its component *)

ArcheMeasurement[ graph_Graph, ArcheBallHull[ s_ ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheBallHull[ s, { 0, Infinity } ], "VertexDensity" ]

ArcheMeasurement[ graph_Graph, ArcheBallHull[ s_, r : Except[ _List ] ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheBallHull[ s, { 0, r } ], "VertexDensity" ]

ArcheMeasurement[ graph_Graph, ArcheBallHull[ s_, { r_ } ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheBallHull[ s, { r, r } ], "VertexDensity" ]

ArcheMeasurement[ graph_Graph, ArcheBallHull[ s_, { r_, t_ } ], "VertexDensity" ] :=
  With[ { n = VertexCount @ graph, vlist = VertexList @ graph },
    { dm = Clip[ GraphDistanceMatrix @ graph, { 0, n } ],
      seeds = Keys @ If[ VertexQ[ graph, s ] || MatchQ[ s, _List | _Association | _Graph ],
        ArcheMeasurement[ graph, s, "VertexDensity" ],
        ArcheMeasurement[ graph, s, "VertexDensity" ] ] },
    { radii = Max /@ dm[[ All, VertexIndex[ graph, # ] & /@ seeds ]] },
    AssociationThread[ Sort @ Pick[ vlist, Times @@ UnitStep[ ( If[ # <= t, Max[ #, Min[ r, n - 1 ] ], n ] & /@ radii ) - dm ], 1 ], 1 ] ]

ArcheMeasurement[ graph_Graph, hull : ArcheBallHull[ _, ___ ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, hull, "VertexDensity" ] ], 1 ]

ArcheMeasurement[ _Graph, ArcheBallHull[ _, ___ ], "Cardinality" ] :=
  1

ArcheMeasurement[ _Graph, ArcheBallHull[ _, ___ ], "Faithful" ] :=
  True

ArcheMeasurement[ graph_Graph, hull : ArcheBallHull[ _, ___ ], All ] :=
  ArcheMeasurement[ graph, hull,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]
