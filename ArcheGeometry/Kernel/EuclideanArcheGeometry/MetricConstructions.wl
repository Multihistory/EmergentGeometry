Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: MetricConstructions *)

Options[ RandomArcheMidpoint ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomArcheMidpoint[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArcheMidpoint[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArcheMidpoint[ ___, RandomSeeding -> None ] ] ] ]

RandomArcheMidpoint[ graph_Graph, p_, q_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
    VertexQ[ graph, p ] && VertexQ[ graph, q ] &&
    SubsetQ[ { "NextVertexFunction", RandomSeeding }, First /@ { opts } ] &&
    MemberQ[ { Automatic, Identity }, OptionValue[ RandomArcheMidpoint, { opts }, "NextVertexFunction" ] ] ) :=
  With[ { density = ArcheMeasurement[ graph, ArcheSegment[ p, q ], "Midpoint" ] },
    { members = Select[ VertexList[ graph ], vertex |-> KeyExistsQ[ density, vertex ] ] },
    Which[
      count === Automatic, If[ members === { }, { },
        If[ OptionValue[ "NextVertexFunction" ] === Identity, First @ members, RandomChoice @ members ] ],
      count === All, members,
      IntegerQ[ count ] && Length[ members ] < count, { },
      OptionValue[ "NextVertexFunction" ] === Identity, Take[ members, count ],
      True, RandomSample[ members, count ] ] ]

RandomArcheMidpoint[ graph_Graph, ArcheMidpoint[ p_, q_ ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ { "NextVertexFunction", RandomSeeding }, First /@ { opts } ] &&
    MemberQ[ { Automatic, Identity }, OptionValue[ RandomArcheMidpoint, { opts }, "NextVertexFunction" ] ] ) :=
  With[ { result = RandomArcheMidpoint[ graph, p, q, count, opts ] }, result /; HoldComplete[ result ] =!= HoldComplete[ RandomArcheMidpoint[ graph, p, q, count, opts ] ] ]

Options[ RandomArcheRegionNearest ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomArcheRegionNearest[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArcheRegionNearest[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArcheRegionNearest[ ___, RandomSeeding -> None ] ] ] ]

RandomArcheRegionNearest[ graph_Graph, object_, p_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
    VertexQ[ graph, p ] &&
    SubsetQ[ { "NextVertexFunction", RandomSeeding }, First /@ { opts } ] &&
    MemberQ[ { Automatic, Identity }, OptionValue[ RandomArcheRegionNearest, { opts }, "NextVertexFunction" ] ] ) :=
  With[ { density = Which[
      VertexQ[ graph, object ], <| object -> 1 |>,
      ListQ[ object ] && AllTrue[ object, vertex |-> VertexQ[ graph, vertex ] ], Counts[ object ],
      AssociationQ[ object ], object,
      GraphQ[ object ], With[ { vertices = VertexList[ object ] }, Which[
        AllTrue[ vertices, vertex |-> VertexQ[ graph, vertex ] ], Counts[ vertices ],
        AllTrue[ vertices, vertex |-> MatchQ[ vertex, { _Integer, _ } ] ] &&
          Sort[ First /@ vertices ] === Range[ Length[ vertices ] ] &&
          AllTrue[ Last /@ vertices, vertex |-> VertexQ[ graph, vertex ] ], Counts[ Last /@ vertices ],
        True, object ] ],
      True, Quiet[ ArcheMeasurement[ graph, object, "VertexDensity" ] ] ] },
    With[ { vertices = VertexList[ graph ] },
      { indices = AssociationThread[ vertices, Range @ Length[ vertices ] ],
      indexedGraph = VertexReplace[ graph, Thread[ vertices -> Range @ Length[ vertices ] ] ],
        support = Select[ density, value |-> value != 0 ] },
      { fromP = GraphDistance[ indexedGraph, Lookup[ indices, Key[ p ] ] ] },
      { reachable = Select[ Range @ Length[ vertices ],
          index |-> KeyExistsQ[ support, vertices[[ index ]] ] && fromP[[ index ]] < Infinity ] },
      { members = vertices[[ If[ reachable === { }, { }, MinimalBy[ reachable, index |-> fromP[[ index ]] ] ] ]] },
    Which[
      count === Automatic, If[ members === { }, { },
        If[ OptionValue[ "NextVertexFunction" ] === Identity, First @ members, RandomChoice @ members ] ],
      count === All, members,
      IntegerQ[ count ] && Length[ members ] < count, { },
      OptionValue[ "NextVertexFunction" ] === Identity, Take[ members, count ],
      True, RandomSample[ members, count ] ] ] /; AssociationQ[ density ] && AllTrue[ Keys[ density ], vertex |-> VertexQ[ graph, vertex ] ] &&
      AllTrue[ Values[ density ], NumericQ ] ]

RandomArcheRegionNearest[ graph_Graph, ArcheRegionNearest[ object_, p_ ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ { "NextVertexFunction", RandomSeeding }, First /@ { opts } ] &&
    MemberQ[ { Automatic, Identity }, OptionValue[ RandomArcheRegionNearest, { opts }, "NextVertexFunction" ] ] ) :=
  With[ { result = RandomArcheRegionNearest[ graph, object, p, count, opts ] }, result /; HoldComplete[ result ] =!= HoldComplete[ RandomArcheRegionNearest[ graph, object, p, count, opts ] ] ]

ArcheMeasurement[ graph_Graph, object : ArcheMidpoint[ p_, q_ ], "VertexDensity" ] /;
    VertexQ[ graph, object ] || ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
      VertexQ[ graph, p ] && VertexQ[ graph, q ] ) :=
  If[ VertexQ[ graph, object ], <| object -> 1 |>,
    ArcheMeasurement[ graph, ArcheSegment[ p, q ], "Midpoint" ] ]

ArcheMeasurement[ graph_Graph, object : ArchePerpendicularBisector[ p_, q_ ], "VertexDensity" ] /;
    VertexQ[ graph, object ] || ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
      VertexQ[ graph, p ] && VertexQ[ graph, q ] ) :=
  If[ VertexQ[ graph, object ], <| object -> 1 |>,
    With[ { vertices = VertexList[ graph ] },
      { indices = AssociationThread[ vertices, Range @ Length[ vertices ] ],
        indexedGraph = VertexReplace[ graph, Thread[ vertices -> Range @ Length[ vertices ] ] ] },
      { fromP = GraphDistance[ indexedGraph, Lookup[ indices, Key[ p ] ] ],
        fromQ = GraphDistance[ indexedGraph, Lookup[ indices, Key[ q ] ] ] },
      AssociationThread[ Pick[ vertices, MapThread[ { a, b } |-> a < Infinity && a == b, { fromP, fromQ } ], True ], 1 ] ] ]

ArcheMeasurement[ graph_Graph, object_ArcheRegionNearest, "VertexDensity" ] :=
  With[ { members = If[ VertexQ[ graph, object ], { object }, RandomArcheRegionNearest[ graph, object, All, RandomSeeding -> None ] ] },
    AssociationThread[ members, 1 ] /; ListQ[ members ] ]

ArcheMeasurement[ graph_Graph, object : _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheRegionNearest,
    property : ( "Cardinality" | "CountingMeasure" | "Subgraph" | "RiemannianMeasure" ) ] :=
  With[ { density = ArcheMeasurement[ graph, object, "VertexDensity" ] },
    Switch[ property,
      "Cardinality", If[ MatchQ[ object, _ArchePerpendicularBisector ], 1, Length[ density ] ],
      "CountingMeasure", Length[ density ],
      "Subgraph", Subgraph[ graph, Keys[ density ] ],
      "RiemannianMeasure", With[ { support = Keys[ density ] },
        Count[ support, vertex_ /; AllTrue[ AdjacencyList[ graph, vertex ],
          neighbor |-> KeyExistsQ[ density, neighbor ] ] ] ] ] /; AssociationQ[ density ] ]

ArcheMeasurement[ graph_Graph, object : _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheRegionNearest, All ] :=
  With[ { density = ArcheMeasurement[ graph, object, "VertexDensity" ] },
    AssociationMap[ property |-> ArcheMeasurement[ graph, object, property ],
      { "VertexDensity", "Cardinality", "CountingMeasure", "Subgraph", "RiemannianMeasure" } ] /; AssociationQ[ density ] ]

ArcheMemberQ[ graph_Graph, object : _ArcheMidpoint | _ArcheRegionNearest, vertex_ ] /;
    VertexQ[ graph, vertex ] :=
  With[ { density = ArcheMeasurement[ graph, object, "VertexDensity" ] },
    KeyExistsQ[ density, vertex ] /; AssociationQ[ density ] ]


ArcheMemberQ[ graph_Graph, object_ArchePerpendicularBisector, vertices_List ] :=
  With[ { density = ArcheMeasurement[ graph, object, "VertexDensity" ] },
    Union[ vertices ] === Sort[ Keys[ density ] ] /; AssociationQ[ density ] ]
