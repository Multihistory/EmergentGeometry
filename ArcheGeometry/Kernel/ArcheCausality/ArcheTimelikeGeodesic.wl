Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: CausalArcheGeometry :: ArcheTimelikeGeodesic *)

Options[ RandomArcheTimelikeGeodesic ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomArcheTimelikeGeodesic[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArcheTimelikeGeodesic[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArcheTimelikeGeodesic[ ___, RandomSeeding -> None ] ] ] ]

PackageScope[ chainSample ]

chainSample[ dag_Graph, count_, nextFn_ ] :=
  With[ { out = GroupBy[ List @@@ EdgeList @ dag, First -> Last ],
          sources = Sort @ Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ],
          sinks = Sort @ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ],
          cap = Replace[ count, { All -> Infinity, Automatic -> 1, UpTo[ n_ ] :> n } ] },
    { beta = Fold[
        { a, w } |-> Append[ a, w -> Replace[ Lookup[ out, Key @ w, { } ],
          { { } -> 1, qs_ :> Total @ Lookup[ a, Key /@ qs ] } ] ],
        <| |>, Reverse @ TopologicalSort @ dag ] },
    { cardinality = Total @ Lookup[ beta, Key /@ sources ],
      draw = ignored |-> NestWhile[
        path |-> With[ { nexts = Lookup[ out, Key @ Last @ path, { } ] },
          Append[ path, RandomChoice[ Lookup[ beta, Key /@ nexts ] -> nexts ] ] ],
        { RandomChoice[ Lookup[ beta, Key /@ sources ] -> sources ] },
        path |-> Lookup[ out, Key @ Last @ path, { } ] =!= { } ],
      paths = ignored |-> Catenate @ Catenate @ Outer[
        If[ #1 === #2, { { #1 } }, FindPath[ dag, #1, #2, Infinity, All ] ] &, sources, sinks, 1 ],
      enumerate = { starts, limit } |-> Catenate @ Last @ Reap @ NestWhile[
        Apply[ { stack, got } |-> With[ { path = First @ stack },
          { nexts = Sort @ Lookup[ out, Key @ Last @ path, { } ] },
          { selected = If[ nexts === { } || nextFn === Automatic, nexts,
              Replace[ nextFn @ nexts, candidate_ /; MemberQ[ nexts, Verbatim @ candidate ] :> { candidate } ] ] },
          If[ nexts === { },
            ( Sow[ path ]; { Rest @ stack, got + 1 } ),
            { Join[ Append[ path, # ] & /@ selected, Rest @ stack ], got } ] ] ],
        { starts, 0 },
        state |-> First @ state =!= { } && Last @ state < limit ] },
    { distinct = generate |-> First @ NestWhile[
        state |-> With[ { member = generate[ Null ] },
          If[ MemberQ[ First @ state, member ], state, { Append[ First @ state, member ], Last @ state + 1 } ] ],
        { { }, 0 },
        Last @ # < If[ MatchQ[ count, _UpTo ], Min[ cap, cardinality ], cap ] & ] },
    { members = Which[
        cardinality == 0, { },
        count === Automatic && nextFn === Automatic, { draw[ Null ] },
        nextFn === RandomChoice,
          If[ cap > cardinality && ! MatchQ[ count, _UpTo ], { },
            distinct[ ignored |-> First[ enumerate[ { { RandomChoice @ sources } }, 1 ], { } ] ] ],
        nextFn =!= Automatic, enumerate[ List /@ sources, cap ],
        count === All, paths[ Null ],
        cap > cardinality && ! MatchQ[ count, _UpTo ], { },
        2 cap >= cardinality, RandomSample[ paths[ Null ], count ],
        True, distinct[ draw ] ] },
    Switch[ count,
      Automatic, First[ members, { } ],
      All,       members,
      _UpTo,     If[ nextFn === Automatic, members, Take[ members, count ] ],
      _,         If[ Length @ members < count, { }, Take[ members, count ] ] ] ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, ArcheTimelikeGeodesic[ p_, q_ ], "Graph" ] :=
  With[ { interval = Subgraph[ graph, Intersection[ VertexOutComponent[ graph, { p } ], VertexInComponent[ graph, { q } ] ] ] },
    { up = CausalHeight @ interval, down = CausalHeight @ ReverseGraph @ interval },
    { carriers = Select[ VertexList @ interval, up[ # ] + down[ # ] == Lookup[ up, Key @ q ] & ] },
    Graph[ carriers, Select[ EdgeList @ Subgraph[ interval, carriers ], up[ Last @ # ] == up[ First @ # ] + 1 & ] ] ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, ArcheTimelikeGeodesic[ ], "Graph" ] :=
  With[ { up = CausalHeight @ graph, down = CausalHeight @ ReverseGraph @ graph },
    { carriers = Select[ VertexList @ graph, up[ # ] + down[ # ] == Max[ 0, Values @ up ] & ] },
    Graph[ carriers, Select[ EdgeList @ Subgraph[ graph, carriers ], up[ Last @ # ] == up[ First @ # ] + 1 & ] ] ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, ArcheTimelikeGeodesic[ p_, q_ ], "Length" ] :=
  Lookup[ CausalHeight @ Subgraph[ graph, Intersection[ VertexOutComponent[ graph, { p } ], VertexInComponent[ graph, { q } ] ] ],
    Key @ q, - Infinity ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, ArcheTimelikeGeodesic[ ], "Length" ] :=
  Max[ 0, Values @ CausalHeight @ graph ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, ArcheTimelikeGeodesic[ p_ ], "Graph" ] :=
  With[ { future = Subgraph[ graph, VertexOutComponent[ graph, { p } ] ] },
    { up = CausalHeight @ future, down = CausalHeight @ ReverseGraph @ future },
    { carriers = Select[ VertexList @ future, up[ # ] + down[ # ] == Max @ Values @ up & ] },
    Graph[ carriers, Select[ EdgeList @ Subgraph[ future, carriers ], up[ Last @ # ] == up[ First @ # ] + 1 & ] ] ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, ArcheTimelikeGeodesic[ p_ ], "Length" ] :=
  Max @ Values @ CausalHeight @ Subgraph[ graph, VertexOutComponent[ graph, { p } ] ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, ArcheTimelikeGeodesic[ knots : Repeated[ _, { 3, Infinity } ] ], "Graph" ] :=
  With[ { legs = ArcheMeasurement[ graph, ArcheTimelikeGeodesic @@ #, "Graph" ] & /@ Partition[ { knots }, 2, 1 ] },
    If[ AnyTrue[ legs, VertexCount @ # == 0 & ], Graph[ { }, { } ],
      Graph[ DeleteDuplicates @ Catenate[ VertexList /@ legs ], Catenate[ EdgeList /@ legs ] ] ] ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, ArcheTimelikeGeodesic[ knots : Repeated[ _, { 3, Infinity } ] ], "Length" ] :=
  Total[ ArcheMeasurement[ graph, ArcheTimelikeGeodesic @@ #, "Length" ] & /@ Partition[ { knots }, 2, 1 ] ]

ArcheTimelikeGeodesic /: ArcheMeasurement[ _Graph, _ArcheTimelikeGeodesic, "Faithful" ] :=
  True

ArcheTimelikeGeodesic /: ArcheMeasurement[ graph_Graph, geodesic_ArcheTimelikeGeodesic, All ] :=
  ArcheMeasurement[ graph, geodesic,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

RandomArcheTimelikeGeodesic[ graph_Graph, geodesic_ArcheTimelikeGeodesic,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomArcheTimelikeGeodesic ], First /@ { opts } ] &&
    ( OptionValue[ RandomArcheTimelikeGeodesic, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) :=
  chainSample[ ArcheMeasurement[ graph, geodesic, "Graph" ], count,
    OptionValue[ RandomArcheTimelikeGeodesic, { opts }, "NextVertexFunction" ] ]

RandomArcheTimelikeGeodesic[ graph_Graph,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    SubsetQ[ First /@ Options[ RandomArcheTimelikeGeodesic ], First /@ { opts } ] :=
  RandomArcheTimelikeGeodesic[ graph, ArcheTimelikeGeodesic[ ], count, opts ]

RandomArcheTimelikeGeodesic[ graph_Graph, p_, q_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /;
    MemberQ[ { opts }, RandomSeeding -> None ] &&
    VertexQ[ graph, p ] && VertexQ[ graph, q ] && SubsetQ[ First /@ Options[ RandomArcheTimelikeGeodesic ], First /@ { opts } ] :=
  RandomArcheTimelikeGeodesic[ graph, ArcheTimelikeGeodesic[ p, q ], count, opts ]

ArcheChainQ[ graph_Graph, chains : { __List } ] /; ! AllTrue[ chains, VertexQ[ graph, # ] & ] :=
  AllTrue[ chains, ArcheChainQ[ graph, # ] & ]

ArcheChainQ[ graph_Graph, chain_List ] :=
  chain =!= { } && AllTrue[ chain, VertexQ[ graph, # ] & ] && DuplicateFreeQ @ chain &&
    AllTrue[ Partition[ chain, 2, 1 ], Apply[ { u, v } |-> MemberQ[ VertexOutComponent[ graph, { u } ], v ] ] ]

ArcheTimelikeGeodesicQ[ graph_Graph, chains : { __List } ] /; ! AllTrue[ chains, VertexQ[ graph, # ] & ] :=
  AllTrue[ chains, ArcheTimelikeGeodesicQ[ graph, # ] & ]

ArcheTimelikeGeodesicQ[ graph_Graph, chain_List ] :=
  ArcheWorldlineQ[ graph, chain ] &&
    Length @ chain - 1 == ArcheMeasurement[ graph, ArcheTimelikeGeodesic[ First @ chain, Last @ chain ], "Length" ]
