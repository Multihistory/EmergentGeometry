Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheConvexHull *)

(* the k-th round of the interval closure: round 0 is S, round i + 1 the union of the intervals I(u, v) = { w : d(u, w) + d(w, v) == d(u, v) }
   over the pairs u, v of round i, which contains round i as I(u, u) = { u }; the fixed point, k = Infinity, is the geodesic convex hull
   (Farber-Jamison).  A round reads I(u, v) for every v at once off the rows of one distance matrix; clipped at the vertex count, the distances
   give I(u, v) = { u, v } across two components *)

ArcheMeasurement[ graph_Graph, ArcheConvexHull[ s_, k_ : Infinity ], "VertexDensity" ] :=
  With[ { n = VertexCount @ graph, vlist = VertexList @ graph },
    { dm = Clip[ GraphDistanceMatrix @ graph, { 0, n } ],
      seeds = Keys @ If[ VertexQ[ graph, s ] || MatchQ[ s, _List | _Association | _Graph ],
        ArcheMeasurement[ graph, s, "VertexDensity" ],
        ArcheMeasurement[ graph, s, "VertexDensity" ] ] },
    AssociationThread[
      Sort @ vlist[[ FixedPoint[
        ids |-> Union @@ Map[
          u |-> Pick[ Range @ n, Times @@ Unitize[ ( # + dm[[ u ]] & ) /@ ( dm[[ ids ]] - dm[[ ids, u ]] ) ], 0 ],
          ids ],
        Union[ VertexIndex[ graph, # ] & /@ seeds ],
        k ] ]],
      1 ] ]

ArcheMeasurement[ graph_Graph, hull : ArcheConvexHull[ _, ___ ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, hull, "VertexDensity" ] ], 1 ]

ArcheMeasurement[ _Graph, ArcheConvexHull[ _, ___ ], "Cardinality" ] :=
  1

ArcheMeasurement[ _Graph, ArcheConvexHull[ _, ___ ], "Faithful" ] :=
  True

ArcheMeasurement[ graph_Graph, hull : ArcheConvexHull[ _, ___ ], All ] :=
  ArcheMeasurement[ graph, hull,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]
