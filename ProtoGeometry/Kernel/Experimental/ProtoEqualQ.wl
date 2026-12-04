Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: Experimental :: ProtoEqualQ *)

Options[ ProtoEqualQ ] = { Method -> "Diffuse" }

ProtoEqualQ[ graph_Graph, a_, b_, opts : OptionsPattern[] ] /;
    MatchQ[ OptionValue[ ProtoEqualQ, { opts }, Method ], "Overlap" | "Diffuse" | "Set" | "Multiset" ] :=
  With[ { ma = ProtoMeasurement[ graph, a, "VertexDensity" ], mb = ProtoMeasurement[ graph, b, "VertexDensity" ] },
    With[ { capMass = Total @ Merge[ KeyIntersection @ { ma, mb }, Min ] },
      Switch[ OptionValue @ Method,
        "Overlap",  capMass > 0,
        "Diffuse",  3 capMass > Total @ ma + Total @ mb,
        "Set",      Sort @ Keys @ ma === Sort @ Keys @ mb,
        "Multiset", KeySort @ ma === KeySort @ mb ] ] /;
      AssociationQ @ ma && AssociationQ @ mb ]
