Package[ "ArcheGeometry`" ]

IntervalGraph[ graph_Graph, points : Repeated[ Except[ _Rule | _RuleDelayed ], { 2, Infinity } ] ] :=
  ArcheMeasurement[ graph, ArcheSegment[ points ], "Graph" ]

RayGraph[ graph_Graph, p_, q_ ] :=
  ArcheMeasurement[ graph, ArcheHalfLine[ p, q ], "Graph" ]

BeamGraph[ graph_Graph, p_, q_ ] :=
  ArcheMeasurement[ graph, ArcheInfiniteLine[ p, q ], "Graph" ]

BeamGraph[ graph_Graph, germ_ ] :=
  ArcheMeasurement[ graph, ArcheInfiniteLine[ germ ], "Graph" ]

ArcGraph[ graph_Graph, center_, points_List, opts___Rule ] :=
  ArcheMeasurement[ graph, ArcheArc[ center, points, opts ], "Graph" ]
