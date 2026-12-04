Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: Experimental :: ArcheEqualQ *)

Options[ ArcheEqualQ ] = { Method -> "Diffuse" }

ArcheEqualQ[ graph_Graph, a_, b_, opts : OptionsPattern[] ] /;
    MatchQ[ OptionValue[ ArcheEqualQ, { opts }, Method ], "Overlap" | "Diffuse" | "Set" | "Multiset" ] :=
  With[ { ma = ArcheMeasurement[ graph, a, "VertexDensity" ], mb = ArcheMeasurement[ graph, b, "VertexDensity" ] },
    With[ { capMass = Total @ Merge[ KeyIntersection @ { ma, mb }, Min ] },
      Switch[ OptionValue @ Method,
        "Overlap",  capMass > 0,
        "Diffuse",  3 capMass > Total @ ma + Total @ mb,
        "Set",      Sort @ Keys @ ma === Sort @ Keys @ mb,
        "Multiset", KeySort @ ma === KeySort @ mb ] ] /;
      AssociationQ @ ma && AssociationQ @ mb ]
