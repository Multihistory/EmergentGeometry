Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheAngle *)

Options[ ArcheAngle ] = { "RadiusDelta" -> 0 }

ArcheAngle[ graph_Graph, { q1_, p_, q2_ }, opts : OptionsPattern[] ] /;
    SubsetQ[ First /@ Options[ ArcheAngle ], First /@ { opts } ] :=
  ArcheMeasurement[ graph, ArcheArc[ p, { q1, q2 }, "RadiusDelta" -> OptionValue[ "RadiusDelta" ] ], "Length" ]
