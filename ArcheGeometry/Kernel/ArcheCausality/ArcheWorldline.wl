Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: CausalArcheGeometry :: ArcheWorldline *)

Options[ RandomArcheWorldline ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomArcheWorldline[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArcheWorldline[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArcheWorldline[ ___, RandomSeeding -> None ] ] ] ]

PackageScope[ chainLengths ]

chainLengths[ dag_Graph ] :=
  With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ] },
    { lengths = Fold[
        { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
          { { } -> { 0 }, ps_ :> Union @@ ( Lookup[ a, Key /@ ps ] + 1 ) } ] ],
        <| |>, TopologicalSort @ dag ] },
    Replace[ Union @@ Lookup[ lengths, Key /@ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] ], { one_ } :> one ] ]

ArcheWorldline /: ArcheMeasurement[ graph_Graph, ArcheWorldline[ p_, q_ ], "Graph" ] :=
  TransitiveReductionGraph @ Subgraph[ graph, Intersection[ VertexOutComponent[ graph, { p } ], VertexInComponent[ graph, { q } ] ] ]

ArcheWorldline /: ArcheMeasurement[ graph_Graph, ArcheWorldline[ ], "Graph" ] :=
  TransitiveReductionGraph @ graph

ArcheWorldline /: ArcheMeasurement[ graph_Graph, worldline_ArcheWorldline, "Length" ] :=
  chainLengths @ ArcheMeasurement[ graph, worldline, "Graph" ]

ArcheWorldline /: ArcheMeasurement[ _Graph, _ArcheWorldline, "Faithful" ] :=
  True

ArcheWorldline /: ArcheMeasurement[ graph_Graph, worldline_ArcheWorldline, All ] :=
  ArcheMeasurement[ graph, worldline,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

RandomArcheWorldline[ graph_Graph, worldline_ArcheWorldline,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomArcheWorldline ], First /@ { opts } ] &&
    ( OptionValue[ RandomArcheWorldline, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) :=
  chainSample[ ArcheMeasurement[ graph, worldline, "Graph" ], count,
    OptionValue[ RandomArcheWorldline, { opts }, "NextVertexFunction" ] ]

RandomArcheWorldline[ graph_Graph,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomArcheWorldline ], First /@ { opts } ] :=
  RandomArcheWorldline[ graph, ArcheWorldline[ ], count, opts ]

RandomArcheWorldline[ graph_Graph, p_, q_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    VertexQ[ graph, p ] && VertexQ[ graph, q ] && SubsetQ[ First /@ Options[ RandomArcheWorldline ], First /@ { opts } ] :=
  RandomArcheWorldline[ graph, ArcheWorldline[ p, q ], count, opts ]

ArcheWorldlineQ[ graph_Graph, chains : { __List } ] /; ! AllTrue[ chains, VertexQ[ graph, # ] & ] :=
  AllTrue[ chains, ArcheWorldlineQ[ graph, # ] & ]

ArcheWorldlineQ[ graph_Graph, chain_List ] :=
  chain =!= { } && AllTrue[ chain, VertexQ[ graph, # ] & ] &&
    AllTrue[ Partition[ chain, 2, 1 ],
      Apply[ { u, v } |-> Length @ Intersection[ VertexOutComponent[ graph, { u } ], VertexInComponent[ graph, { v } ] ] == 2 ] ]
