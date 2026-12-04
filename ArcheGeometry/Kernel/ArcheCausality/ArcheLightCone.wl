Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: CausalArcheGeometry :: ArcheLightCone *)

Options[ RandomArcheFutureLightCone ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomArcheFutureLightCone[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArcheFutureLightCone[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArcheFutureLightCone[ ___, RandomSeeding -> None ] ] ] ]

Options[ RandomArchePastLightCone ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomArchePastLightCone[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArchePastLightCone[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArchePastLightCone[ ___, RandomSeeding -> None ] ] ] ]

ArcheFutureLightCone /: ArcheMeasurement[ graph_Graph, ArcheFutureLightCone[ v_ ], "Graph" ] :=
  With[ { future = Subgraph[ graph, VertexOutComponent[ graph, { v } ] ] },
    { tau = CausalHeight @ future },
    { null = Select[ VertexList @ future, e |-> Length @ VertexInComponent[ future, { e } ] == tau[ e ] + 1 ] },
    TransitiveReductionGraph @ Subgraph[ future, null ] ]

ArcheFutureLightCone /: ArcheMeasurement[ _Graph, _ArcheFutureLightCone, "Faithful" ] :=
  True

ArcheFutureLightCone /: ArcheMeasurement[ graph_Graph, cone_ArcheFutureLightCone, All ] :=
  ArcheMeasurement[ graph, cone,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ArchePastLightCone /: ArcheMeasurement[ graph_Graph, ArchePastLightCone[ v_ ], "Graph" ] :=
  ReverseGraph @ ArcheMeasurement[ ReverseGraph @ graph, ArcheFutureLightCone[ v ], "Graph" ]

ArchePastLightCone /: ArcheMeasurement[ _Graph, _ArchePastLightCone, "Faithful" ] :=
  True

ArchePastLightCone /: ArcheMeasurement[ graph_Graph, cone_ArchePastLightCone, All ] :=
  ArcheMeasurement[ graph, cone,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

RandomArcheFutureLightCone[ graph_Graph, cone_ArcheFutureLightCone,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomArcheFutureLightCone ], First /@ { opts } ] &&
    ( OptionValue[ RandomArcheFutureLightCone, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) :=
  chainSample[ ArcheMeasurement[ graph, cone, "Graph" ], count,
    OptionValue[ RandomArcheFutureLightCone, { opts }, "NextVertexFunction" ] ]

RandomArcheFutureLightCone[ graph_Graph, v_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    VertexQ[ graph, v ] && SubsetQ[ First /@ Options[ RandomArcheFutureLightCone ], First /@ { opts } ] :=
  RandomArcheFutureLightCone[ graph, ArcheFutureLightCone[ v ], count, opts ]

RandomArchePastLightCone[ graph_Graph, cone_ArchePastLightCone,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomArchePastLightCone ], First /@ { opts } ] &&
    ( OptionValue[ RandomArchePastLightCone, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) :=
  chainSample[ ArcheMeasurement[ graph, cone, "Graph" ], count,
    OptionValue[ RandomArchePastLightCone, { opts }, "NextVertexFunction" ] ]

RandomArchePastLightCone[ graph_Graph, v_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    VertexQ[ graph, v ] && SubsetQ[ First /@ Options[ RandomArchePastLightCone ], First /@ { opts } ] :=
  RandomArchePastLightCone[ graph, ArchePastLightCone[ v ], count, opts ]

ArcheLightRayQ[ graph_Graph, chains : { __List } ] /; ! AllTrue[ chains, VertexQ[ graph, # ] & ] :=
  AllTrue[ chains, ArcheLightRayQ[ graph, # ] & ]

ArcheLightRayQ[ graph_Graph, chain_List ] :=
  ArcheWorldlineQ[ graph, chain ] &&
    Length @ chain == Length @ Intersection[ VertexOutComponent[ graph, { First @ chain } ], VertexInComponent[ graph, { Last @ chain } ] ]
