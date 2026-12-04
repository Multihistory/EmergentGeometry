Package[ "ProtoGeometry`" ]

IntervalGraph[ graph_Graph, points : Repeated[ Except[ _Rule | _RuleDelayed ], { 2, Infinity } ] ] :=
  ProtoMeasurement[ graph, ProtoSegment[ points ], "Graph" ]

RayGraph[ graph_Graph, p_, q_ ] :=
  ProtoMeasurement[ graph, ProtoHalfLine[ p, q ], "Graph" ]

BeamGraph[ graph_Graph, p_, q_ ] :=
  ProtoMeasurement[ graph, ProtoInfiniteLine[ p, q ], "Graph" ]

BeamGraph[ graph_Graph, germ_ ] :=
  ProtoMeasurement[ graph, ProtoInfiniteLine[ germ ], "Graph" ]

ArcGraph[ graph_Graph, center_, points_List, opts___Rule ] :=
  ProtoMeasurement[ graph, ProtoArc[ center, points, opts ], "Graph" ]
