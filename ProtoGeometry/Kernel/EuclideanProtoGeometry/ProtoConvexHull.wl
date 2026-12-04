Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoConvexHull *)

(* the k-th round of the interval closure: round 0 is S, round i + 1 the union of the intervals I(u, v) = { w : d(u, w) + d(w, v) == d(u, v) }
   over the pairs u, v of round i, which contains round i as I(u, u) = { u }; the fixed point, k = Infinity, is the geodesic convex hull
   (Farber-Jamison).  A round reads I(u, v) for every v at once off the rows of one distance matrix; clipped at the vertex count, the distances
   give I(u, v) = { u, v } across two components *)

ProtoMeasurement[ graph_Graph, ProtoConvexHull[ s_, k_ : Infinity ], "VertexDensity" ] :=
  With[ { n = VertexCount @ graph, vlist = VertexList @ graph },
    { dm = Clip[ GraphDistanceMatrix @ graph, { 0, n } ],
      seeds = Keys @ If[ VertexQ[ graph, s ] || MatchQ[ s, _List | _Association | _Graph ],
        ProtoMeasurement[ graph, s, "VertexDensity" ],
        ProtoMeasurement[ graph, s, "VertexDensity" ] ] },
    AssociationThread[
      Sort @ vlist[[ FixedPoint[
        ids |-> Union @@ Map[
          u |-> Pick[ Range @ n, Times @@ Unitize[ ( # + dm[[ u ]] & ) /@ ( dm[[ ids ]] - dm[[ ids, u ]] ) ], 0 ],
          ids ],
        Union[ VertexIndex[ graph, # ] & /@ seeds ],
        k ] ]],
      1 ] ]

ProtoMeasurement[ graph_Graph, hull : ProtoConvexHull[ _, ___ ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ProtoMeasurement[ graph, hull, "VertexDensity" ] ], 1 ]

ProtoMeasurement[ _Graph, ProtoConvexHull[ _, ___ ], "Cardinality" ] :=
  1

ProtoMeasurement[ _Graph, ProtoConvexHull[ _, ___ ], "Faithful" ] :=
  True

ProtoMeasurement[ graph_Graph, hull : ProtoConvexHull[ _, ___ ], All ] :=
  ProtoMeasurement[ graph, hull,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]
