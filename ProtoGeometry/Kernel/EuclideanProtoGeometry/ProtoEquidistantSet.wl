Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoEquidistantSet *)

ProtoMeasurement[ graph_Graph, object : ProtoEquidistantSet[ points_List ], "VertexDensity" ] /;
    VertexQ[ graph, object ] || ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
      AllTrue[ points, point |-> VertexQ[ graph, point ] ] ) :=
  If[ VertexQ[ graph, object ], <| object -> 1 |>,
    With[ { vertices = VertexList[ graph ] },
      { indices = AssociationThread[ vertices, Range @ Length[ vertices ] ],
        indexedGraph = VertexReplace[ graph, Thread[ vertices -> Range @ Length[ vertices ] ] ] },
      { rows = GraphDistance[ indexedGraph, Lookup[ indices, Key[ # ] ] ] & /@ points },
      AssociationThread[ If[ points === { }, vertices,
        Pick[ vertices, Map[ distances |-> First[ distances ] < Infinity && SameQ @@ distances, Transpose[ rows ] ], True ] ], 1 ] ] ]

ProtoMeasurement[ graph_Graph, object_ProtoEquidistantSet,
    property : ( "Cardinality" | "CountingMeasure" | "Subgraph" | "RiemannianMeasure" ) ] :=
  With[ { density = ProtoMeasurement[ graph, object, "VertexDensity" ] },
    Switch[ property,
      "Cardinality", 1,
      "CountingMeasure", Length[ density ],
      "Subgraph", Subgraph[ graph, Keys[ density ] ],
      "RiemannianMeasure", Count[ Keys[ density ], vertex_ /;
        AllTrue[ AdjacencyList[ graph, vertex ], neighbor |-> KeyExistsQ[ density, neighbor ] ] ] ] /; AssociationQ[ density ] ]

ProtoMeasurement[ graph_Graph, object_ProtoEquidistantSet,
    properties : { ( "VertexDensity" | "Cardinality" | "CountingMeasure" | "Subgraph" | "RiemannianMeasure" ) .. } ] :=
  With[ { density = ProtoMeasurement[ graph, object, "VertexDensity" ] },
    AssociationMap[ property |-> ProtoMeasurement[ graph, object, property ], properties ] /; AssociationQ[ density ] ]

ProtoMeasurement[ graph_Graph, object_ProtoEquidistantSet, All ] :=
  With[ { density = ProtoMeasurement[ graph, object, "VertexDensity" ] },
    AssociationMap[ property |-> ProtoMeasurement[ graph, object, property ],
      { "VertexDensity", "Cardinality", "CountingMeasure", "Subgraph", "RiemannianMeasure" } ] /; AssociationQ[ density ] ]

ProtoMemberQ[ graph_Graph, object_ProtoEquidistantSet, vertices_List ] :=
  With[ { density = ProtoMeasurement[ graph, object, "VertexDensity" ] },
    Union[ vertices ] === Sort[ Keys[ density ] ] /; AssociationQ[ density ] ]

(* { v : d(p1, v) == ... == d(pn, v) }, the intersection of the n-1 consecutive bisectors Bis(p_i, p_{i+1}); the window thickens each to lo <= d(p_i,
   v) - d(p_{i+1}, v) <= hi *)

FindProtoEquidistantSet[ graph_Graph, pts_List ] :=
  FindProtoEquidistantSet[ graph, pts, { 0, 0 } ]

FindProtoEquidistantSet[ graph_Graph, pts_List, { lo_Integer, hi_Integer } ] /; Length[ pts ] >= 2 :=
  With[
    { rows  = GraphDistance[ graph, # ] & /@ pts },
    { diffs = Transpose @ MapThread[ Subtract, { Most[ rows ], Rest[ rows ] } ] },
    Union @ Pick[ VertexList[ graph ], AllTrue[ #, lo <= # <= hi & ] & /@ diffs ]
  ]

FindProtoEquidistantSet[ graph_Graph, pts_List /; Length[ pts ] <= 1, { _Integer, _Integer } ] :=
  Union @ VertexList[ graph ]
