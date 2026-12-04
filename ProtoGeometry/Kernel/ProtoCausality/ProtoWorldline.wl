Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: CausalProtoGeometry :: ProtoWorldline *)

Options[ RandomProtoWorldline ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomProtoWorldline[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomProtoWorldline[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomProtoWorldline[ ___, RandomSeeding -> None ] ] ] ]

PackageScope[ chainLengths ]

chainLengths[ dag_Graph ] :=
  With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ] },
    { lengths = Fold[
        { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
          { { } -> { 0 }, ps_ :> Union @@ ( Lookup[ a, Key /@ ps ] + 1 ) } ] ],
        <| |>, TopologicalSort @ dag ] },
    Replace[ Union @@ Lookup[ lengths, Key /@ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] ], { one_ } :> one ] ]

ProtoWorldline /: ProtoMeasurement[ graph_Graph, ProtoWorldline[ p_, q_ ], "Graph" ] :=
  TransitiveReductionGraph @ Subgraph[ graph, Intersection[ VertexOutComponent[ graph, { p } ], VertexInComponent[ graph, { q } ] ] ]

ProtoWorldline /: ProtoMeasurement[ graph_Graph, ProtoWorldline[ ], "Graph" ] :=
  TransitiveReductionGraph @ graph

ProtoWorldline /: ProtoMeasurement[ graph_Graph, worldline_ProtoWorldline, "Length" ] :=
  chainLengths @ ProtoMeasurement[ graph, worldline, "Graph" ]

ProtoWorldline /: ProtoMeasurement[ _Graph, _ProtoWorldline, "Faithful" ] :=
  True

ProtoWorldline /: ProtoMeasurement[ graph_Graph, worldline_ProtoWorldline, All ] :=
  ProtoMeasurement[ graph, worldline,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

RandomProtoWorldline[ graph_Graph, worldline_ProtoWorldline,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomProtoWorldline ], First /@ { opts } ] &&
    ( OptionValue[ RandomProtoWorldline, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) :=
  chainSample[ ProtoMeasurement[ graph, worldline, "Graph" ], count,
    OptionValue[ RandomProtoWorldline, { opts }, "NextVertexFunction" ] ]

RandomProtoWorldline[ graph_Graph,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomProtoWorldline ], First /@ { opts } ] :=
  RandomProtoWorldline[ graph, ProtoWorldline[ ], count, opts ]

RandomProtoWorldline[ graph_Graph, p_, q_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    VertexQ[ graph, p ] && VertexQ[ graph, q ] && SubsetQ[ First /@ Options[ RandomProtoWorldline ], First /@ { opts } ] :=
  RandomProtoWorldline[ graph, ProtoWorldline[ p, q ], count, opts ]

ProtoWorldlineQ[ graph_Graph, chains : { __List } ] /; ! AllTrue[ chains, VertexQ[ graph, # ] & ] :=
  AllTrue[ chains, ProtoWorldlineQ[ graph, # ] & ]

ProtoWorldlineQ[ graph_Graph, chain_List ] :=
  chain =!= { } && AllTrue[ chain, VertexQ[ graph, # ] & ] &&
    AllTrue[ Partition[ chain, 2, 1 ],
      Apply[ { u, v } |-> Length @ Intersection[ VertexOutComponent[ graph, { u } ], VertexInComponent[ graph, { v } ] ] == 2 ] ]
