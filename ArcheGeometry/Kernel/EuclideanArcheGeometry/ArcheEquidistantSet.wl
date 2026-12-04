Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheEquidistantSet *)

ArcheMeasurement[ graph_Graph, object : ArcheEquidistantSet[ points_List ], "VertexDensity" ] /;
    VertexQ[ graph, object ] || ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
      AllTrue[ points, point |-> VertexQ[ graph, point ] ] ) :=
  If[ VertexQ[ graph, object ], <| object -> 1 |>,
    With[ { vertices = VertexList[ graph ] },
      { indices = AssociationThread[ vertices, Range @ Length[ vertices ] ],
        indexedGraph = VertexReplace[ graph, Thread[ vertices -> Range @ Length[ vertices ] ] ] },
      { rows = GraphDistance[ indexedGraph, Lookup[ indices, Key[ # ] ] ] & /@ points },
      AssociationThread[ If[ points === { }, vertices,
        Pick[ vertices, Map[ distances |-> First[ distances ] < Infinity && SameQ @@ distances, Transpose[ rows ] ], True ] ], 1 ] ] ]

ArcheMeasurement[ graph_Graph, object_ArcheEquidistantSet,
    property : ( "Cardinality" | "CountingMeasure" | "Subgraph" | "RiemannianMeasure" ) ] :=
  With[ { density = ArcheMeasurement[ graph, object, "VertexDensity" ] },
    Switch[ property,
      "Cardinality", 1,
      "CountingMeasure", Length[ density ],
      "Subgraph", Subgraph[ graph, Keys[ density ] ],
      "RiemannianMeasure", Count[ Keys[ density ], vertex_ /;
        AllTrue[ AdjacencyList[ graph, vertex ], neighbor |-> KeyExistsQ[ density, neighbor ] ] ] ] /; AssociationQ[ density ] ]

ArcheMeasurement[ graph_Graph, object_ArcheEquidistantSet,
    properties : { ( "VertexDensity" | "Cardinality" | "CountingMeasure" | "Subgraph" | "RiemannianMeasure" ) .. } ] :=
  With[ { density = ArcheMeasurement[ graph, object, "VertexDensity" ] },
    AssociationMap[ property |-> ArcheMeasurement[ graph, object, property ], properties ] /; AssociationQ[ density ] ]

ArcheMeasurement[ graph_Graph, object_ArcheEquidistantSet, All ] :=
  With[ { density = ArcheMeasurement[ graph, object, "VertexDensity" ] },
    AssociationMap[ property |-> ArcheMeasurement[ graph, object, property ],
      { "VertexDensity", "Cardinality", "CountingMeasure", "Subgraph", "RiemannianMeasure" } ] /; AssociationQ[ density ] ]

ArcheMemberQ[ graph_Graph, object_ArcheEquidistantSet, vertices_List ] :=
  With[ { density = ArcheMeasurement[ graph, object, "VertexDensity" ] },
    Union[ vertices ] === Sort[ Keys[ density ] ] /; AssociationQ[ density ] ]

(* { v : d(p1, v) == ... == d(pn, v) }, the intersection of the n-1 consecutive bisectors Bis(p_i, p_{i+1}); the window thickens each to lo <= d(p_i,
   v) - d(p_{i+1}, v) <= hi *)

FindArcheEquidistantSet[ graph_Graph, pts_List ] :=
  FindArcheEquidistantSet[ graph, pts, { 0, 0 } ]

FindArcheEquidistantSet[ graph_Graph, pts_List, { lo_Integer, hi_Integer } ] /; Length[ pts ] >= 2 :=
  With[
    { rows  = GraphDistance[ graph, # ] & /@ pts },
    { diffs = Transpose @ MapThread[ Subtract, { Most[ rows ], Rest[ rows ] } ] },
    Union @ Pick[ VertexList[ graph ], AllTrue[ #, lo <= # <= hi & ] & /@ diffs ]
  ]

FindArcheEquidistantSet[ graph_Graph, pts_List /; Length[ pts ] <= 1, { _Integer, _Integer } ] :=
  Union @ VertexList[ graph ]
