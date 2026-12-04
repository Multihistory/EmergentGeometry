Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: MetricConstructions *)

Options[ RandomProtoMidpoint ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomProtoMidpoint[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomProtoMidpoint[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomProtoMidpoint[ ___, RandomSeeding -> None ] ] ] ]

RandomProtoMidpoint[ graph_Graph, p_, q_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
    VertexQ[ graph, p ] && VertexQ[ graph, q ] &&
    SubsetQ[ { "NextVertexFunction", RandomSeeding }, First /@ { opts } ] &&
    MemberQ[ { Automatic, Identity }, OptionValue[ RandomProtoMidpoint, { opts }, "NextVertexFunction" ] ] ) :=
  With[ { density = ProtoMeasurement[ graph, ProtoSegment[ p, q ], "Midpoint" ] },
    { members = Select[ VertexList[ graph ], vertex |-> KeyExistsQ[ density, vertex ] ] },
    Which[
      count === Automatic, If[ members === { }, { },
        If[ OptionValue[ "NextVertexFunction" ] === Identity, First @ members, RandomChoice @ members ] ],
      count === All, members,
      IntegerQ[ count ] && Length[ members ] < count, { },
      OptionValue[ "NextVertexFunction" ] === Identity, Take[ members, count ],
      True, RandomSample[ members, count ] ] ]

RandomProtoMidpoint[ graph_Graph, ProtoMidpoint[ p_, q_ ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ { "NextVertexFunction", RandomSeeding }, First /@ { opts } ] &&
    MemberQ[ { Automatic, Identity }, OptionValue[ RandomProtoMidpoint, { opts }, "NextVertexFunction" ] ] ) :=
  With[ { result = RandomProtoMidpoint[ graph, p, q, count, opts ] }, result /; HoldComplete[ result ] =!= HoldComplete[ RandomProtoMidpoint[ graph, p, q, count, opts ] ] ]

Options[ RandomProtoRegionNearest ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomProtoRegionNearest[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomProtoRegionNearest[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomProtoRegionNearest[ ___, RandomSeeding -> None ] ] ] ]

RandomProtoRegionNearest[ graph_Graph, object_, p_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
    VertexQ[ graph, p ] &&
    SubsetQ[ { "NextVertexFunction", RandomSeeding }, First /@ { opts } ] &&
    MemberQ[ { Automatic, Identity }, OptionValue[ RandomProtoRegionNearest, { opts }, "NextVertexFunction" ] ] ) :=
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
      True, Quiet[ ProtoMeasurement[ graph, object, "VertexDensity" ] ] ] },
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

RandomProtoRegionNearest[ graph_Graph, ProtoRegionNearest[ object_, p_ ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ { "NextVertexFunction", RandomSeeding }, First /@ { opts } ] &&
    MemberQ[ { Automatic, Identity }, OptionValue[ RandomProtoRegionNearest, { opts }, "NextVertexFunction" ] ] ) :=
  With[ { result = RandomProtoRegionNearest[ graph, object, p, count, opts ] }, result /; HoldComplete[ result ] =!= HoldComplete[ RandomProtoRegionNearest[ graph, object, p, count, opts ] ] ]

ProtoMeasurement[ graph_Graph, object : ProtoMidpoint[ p_, q_ ], "VertexDensity" ] /;
    VertexQ[ graph, object ] || ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
      VertexQ[ graph, p ] && VertexQ[ graph, q ] ) :=
  If[ VertexQ[ graph, object ], <| object -> 1 |>,
    ProtoMeasurement[ graph, ProtoSegment[ p, q ], "Midpoint" ] ]

ProtoMeasurement[ graph_Graph, object : ProtoPerpendicularBisector[ p_, q_ ], "VertexDensity" ] /;
    VertexQ[ graph, object ] || ( UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! WeightedGraphQ[ graph ] &&
      VertexQ[ graph, p ] && VertexQ[ graph, q ] ) :=
  If[ VertexQ[ graph, object ], <| object -> 1 |>,
    With[ { vertices = VertexList[ graph ] },
      { indices = AssociationThread[ vertices, Range @ Length[ vertices ] ],
        indexedGraph = VertexReplace[ graph, Thread[ vertices -> Range @ Length[ vertices ] ] ] },
      { fromP = GraphDistance[ indexedGraph, Lookup[ indices, Key[ p ] ] ],
        fromQ = GraphDistance[ indexedGraph, Lookup[ indices, Key[ q ] ] ] },
      AssociationThread[ Pick[ vertices, MapThread[ { a, b } |-> a < Infinity && a == b, { fromP, fromQ } ], True ], 1 ] ] ]

ProtoMeasurement[ graph_Graph, object_ProtoRegionNearest, "VertexDensity" ] :=
  With[ { members = If[ VertexQ[ graph, object ], { object }, RandomProtoRegionNearest[ graph, object, All, RandomSeeding -> None ] ] },
    AssociationThread[ members, 1 ] /; ListQ[ members ] ]

ProtoMeasurement[ graph_Graph, object : _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoRegionNearest,
    property : ( "Cardinality" | "CountingMeasure" | "Subgraph" | "RiemannianMeasure" ) ] :=
  With[ { density = ProtoMeasurement[ graph, object, "VertexDensity" ] },
    Switch[ property,
      "Cardinality", If[ MatchQ[ object, _ProtoPerpendicularBisector ], 1, Length[ density ] ],
      "CountingMeasure", Length[ density ],
      "Subgraph", Subgraph[ graph, Keys[ density ] ],
      "RiemannianMeasure", With[ { support = Keys[ density ] },
        Count[ support, vertex_ /; AllTrue[ AdjacencyList[ graph, vertex ],
          neighbor |-> KeyExistsQ[ density, neighbor ] ] ] ] ] /; AssociationQ[ density ] ]

ProtoMeasurement[ graph_Graph, object : _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoRegionNearest, All ] :=
  With[ { density = ProtoMeasurement[ graph, object, "VertexDensity" ] },
    AssociationMap[ property |-> ProtoMeasurement[ graph, object, property ],
      { "VertexDensity", "Cardinality", "CountingMeasure", "Subgraph", "RiemannianMeasure" } ] /; AssociationQ[ density ] ]

ProtoMemberQ[ graph_Graph, object : _ProtoMidpoint | _ProtoRegionNearest, vertex_ ] /;
    VertexQ[ graph, vertex ] :=
  With[ { density = ProtoMeasurement[ graph, object, "VertexDensity" ] },
    KeyExistsQ[ density, vertex ] /; AssociationQ[ density ] ]


ProtoMemberQ[ graph_Graph, object_ProtoPerpendicularBisector, vertices_List ] :=
  With[ { density = ProtoMeasurement[ graph, object, "VertexDensity" ] },
    Union[ vertices ] === Sort[ Keys[ density ] ] /; AssociationQ[ density ] ]
