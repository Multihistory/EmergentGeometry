Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: CausalProtoGeometry :: ProtoLightCone *)

Options[ RandomProtoFutureLightCone ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomProtoFutureLightCone[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomProtoFutureLightCone[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomProtoFutureLightCone[ ___, RandomSeeding -> None ] ] ] ]

Options[ RandomProtoPastLightCone ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomProtoPastLightCone[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomProtoPastLightCone[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomProtoPastLightCone[ ___, RandomSeeding -> None ] ] ] ]

ProtoFutureLightCone /: ProtoMeasurement[ graph_Graph, ProtoFutureLightCone[ v_ ], "Graph" ] :=
  With[ { future = Subgraph[ graph, VertexOutComponent[ graph, { v } ] ] },
    { tau = CausalHeight @ future },
    { null = Select[ VertexList @ future, e |-> Length @ VertexInComponent[ future, { e } ] == tau[ e ] + 1 ] },
    TransitiveReductionGraph @ Subgraph[ future, null ] ]

ProtoFutureLightCone /: ProtoMeasurement[ _Graph, _ProtoFutureLightCone, "Faithful" ] :=
  True

ProtoFutureLightCone /: ProtoMeasurement[ graph_Graph, cone_ProtoFutureLightCone, All ] :=
  ProtoMeasurement[ graph, cone,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ProtoPastLightCone /: ProtoMeasurement[ graph_Graph, ProtoPastLightCone[ v_ ], "Graph" ] :=
  ReverseGraph @ ProtoMeasurement[ ReverseGraph @ graph, ProtoFutureLightCone[ v ], "Graph" ]

ProtoPastLightCone /: ProtoMeasurement[ _Graph, _ProtoPastLightCone, "Faithful" ] :=
  True

ProtoPastLightCone /: ProtoMeasurement[ graph_Graph, cone_ProtoPastLightCone, All ] :=
  ProtoMeasurement[ graph, cone,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

RandomProtoFutureLightCone[ graph_Graph, cone_ProtoFutureLightCone,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomProtoFutureLightCone ], First /@ { opts } ] &&
    ( OptionValue[ RandomProtoFutureLightCone, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) :=
  chainSample[ ProtoMeasurement[ graph, cone, "Graph" ], count,
    OptionValue[ RandomProtoFutureLightCone, { opts }, "NextVertexFunction" ] ]

RandomProtoFutureLightCone[ graph_Graph, v_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    VertexQ[ graph, v ] && SubsetQ[ First /@ Options[ RandomProtoFutureLightCone ], First /@ { opts } ] :=
  RandomProtoFutureLightCone[ graph, ProtoFutureLightCone[ v ], count, opts ]

RandomProtoPastLightCone[ graph_Graph, cone_ProtoPastLightCone,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomProtoPastLightCone ], First /@ { opts } ] &&
    ( OptionValue[ RandomProtoPastLightCone, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) :=
  chainSample[ ProtoMeasurement[ graph, cone, "Graph" ], count,
    OptionValue[ RandomProtoPastLightCone, { opts }, "NextVertexFunction" ] ]

RandomProtoPastLightCone[ graph_Graph, v_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    VertexQ[ graph, v ] && SubsetQ[ First /@ Options[ RandomProtoPastLightCone ], First /@ { opts } ] :=
  RandomProtoPastLightCone[ graph, ProtoPastLightCone[ v ], count, opts ]

ProtoLightRayQ[ graph_Graph, chains : { __List } ] /; ! AllTrue[ chains, VertexQ[ graph, # ] & ] :=
  AllTrue[ chains, ProtoLightRayQ[ graph, # ] & ]

ProtoLightRayQ[ graph_Graph, chain_List ] :=
  ProtoWorldlineQ[ graph, chain ] &&
    Length @ chain == Length @ Intersection[ VertexOutComponent[ graph, { First @ chain } ], VertexInComponent[ graph, { Last @ chain } ] ]
