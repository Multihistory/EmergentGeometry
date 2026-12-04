Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoAngle *)

Options[ ProtoAngle ] = { "RadiusDelta" -> 0 }

ProtoAngle[ graph_Graph, { q1_, p_, q2_ }, opts : OptionsPattern[] ] /;
    SubsetQ[ First /@ Options[ ProtoAngle ], First /@ { opts } ] :=
  ProtoMeasurement[ graph, ProtoArc[ p, { q1, q2 }, "RadiusDelta" -> OptionValue[ "RadiusDelta" ] ], "Length" ]
