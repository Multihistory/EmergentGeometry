Package[ "WolframInstitute`InfraGeometry`" ]

Options[ RandomInfraCircle ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomInfraCircle[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomInfraCircle[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomInfraCircle[ ___, RandomSeeding -> None ] ] ] ]

(* WolframInstitute`InfraGeometry` :: EuclideanInfrageometry :: InfraCircle *)

(* Open a cycle at its source. Keep the traditional sink label where it is available;
   substrate vertices may themselves be pairs of this form. *)
circleClosingVertex[ graph_, source_ ] :=
  NestWhile[ { #, 3/2 } &, { source, 3/2 }, VertexQ[ graph, # ] & ]

InfraMeasurement[ graph_Graph, obj : InfraCircle[ _, _ ],
    property : "Graph" | "Cardinality" | "Length" | "VertexDensity" | "EdgeDensity" ] :=
  With[ { members = RandomInfraCircle[ graph, obj, All, RandomSeeding -> None ] },
    Switch[ property,
      "Graph", Map[ cycle |-> PathGraph[ Append[ cycle, circleClosingVertex[ graph, First[ cycle ] ] ],
        DirectedEdges -> True ], members ],
      "Cardinality", Length[ members ],
      "Length", If[ members === { }, { }, Length[ First[ members ] ] ],
      "VertexDensity", KeySort @ Counts @ Catenate[ members ],
      "EdgeDensity", KeySort @ Counts @ Catenate[
        ( DirectedEdge @@@ Partition[ #, 2, 1, 1 ] ) & /@ members ] ] /; ListQ[ members ] ]

InfraMeasurement[ graph_Graph, InfraCircle[ center_, rs : ( _?NumericQ | { _?NumericQ, _?NumericQ } ) ], "Faithful" ] /;
    VertexQ[ graph, center ] := True

InfraMemberQ[ graph_Graph, obj : InfraCircle[ _, _ ], path_List ] :=
  With[ { members = RandomInfraCircle[ graph, obj, All, RandomSeeding -> None ] },
    Length[ path ] >= 3 &&
      With[ { rotations = Join[ NestList[ RotateLeft, path, Length[ path ] - 1 ],
          NestList[ RotateLeft, Reverse[ path ], Length[ path ] - 1 ] ] },
        AnyTrue[ members, member |-> MemberQ[ rotations, Verbatim[ member ] ] ] ] /; ListQ[ members ] ]

(* a metric circle iff consecutive vertices and the wrap-around are adjacent and the vertex set is a metric shell; a cycle graph is read as its
   closed walk *)

InfraCircleQ[ graph_Graph, ws : { __Graph } ] :=
  AllTrue[ ws, InfraCircleQ[ graph, # ] & ]

InfraCircleQ[ graph_Graph, w_Graph ] :=
  With[ { vs = VertexList @ w },
    { spelled = AllTrue[ vs, MatchQ[ { _Integer, _ } ] ] && Sort[ First /@ vs ] === Range @ Length @ vs,
      scan = v |-> Reap[ DepthFirstScan[ w, v, { "PrevisitVertex" -> ( Sow[ #1 ] & ) } ] ][[ 2, 1 ]] },
    AllTrue[
      Which[
        ! LoopFreeGraphQ @ w || ! AcyclicGraphQ @ w,
          { If[ First @ # === Last @ #, #, Append[ #, First @ # ] ] & @
              If[ spelled, Last /@ SortBy[ vs, First ], scan @ First @ vs ] },
        EdgeCount @ w == 0, List /@ If[ spelled, Last /@ vs, vs ],
        spelled,            { Last /@ SortBy[ vs, First ] },
        DirectedGraphQ @ w,
          Catenate @ Catenate @ Table[ FindPath[ w, s, t, Infinity, All ],
            { s, Select[ vs, VertexInDegree[ w, # ] == 0 & ] }, { t, Select[ vs, VertexOutDegree[ w, # ] == 0 & ] } ],
        True, { scan @ SelectFirst[ vs, VertexDegree[ w, # ] == 1 &, First @ vs ] } ],
      InfraCircleQ[ graph, # ] & ] ]

InfraCircleQ[ graph_Graph, cycle_List ] /; Length[ cycle ] >= 3 :=
  With[ {
      closed = If[ First @ cycle === Last @ cycle, cycle, Append[ cycle, First @ cycle ] ] },
    { verts = Most @ closed,
      pairs = Partition[ closed, 2, 1 ] },
    DuplicateFreeQ[ verts ] &&
    AllTrue[ pairs, EdgeQ[ graph, UndirectedEdge @@ # ] & ] &&
    InfraShellQ[ graph, verts ]
  ]

InfraCircleQ[ _Graph, cycle_List ] /; Length[ cycle ] < 3 :=
  False

RandomInfraCircle[ graph_Graph, InfraCircle[ center_, rs : ( _?NumericQ | { _?NumericQ, _?NumericQ } ) ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( VertexQ[ graph, center ] && SubsetQ[ First /@ Options[ RandomInfraCircle ], First /@ { opts } ] &&
    ( OptionValue[ RandomInfraCircle, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) ) :=
  With[ { labels = VertexList[ graph ], indexed = IndexGraph[ graph ], centerIndex = VertexIndex[ graph, center ],
          rmin = Max[ 1, First @ Flatten @ { rs } ], rmax = Last @ Flatten @ { rs } },
    { distances = GraphDistance[ indexed, centerIndex ], vertices = Range[ Length[ labels ] ] },
    { inside = Pick[ vertices, distances, _?( # <= rmax & ) ],
      bandGraph = Subgraph[ indexed, Pick[ vertices, distances, _?( rmin <= # <= rmax & ) ] ] },
    (* A path to the exterior reaches a neighbour of the ball at its first exit. *)
    { exterior = Complement[ Union @ Catenate[ AdjacencyList[ indexed, # ] & /@ inside ], inside ] },
    { local = Subgraph[ indexed, Join[ inside, exterior ] ] },
    { circles = If[ AcyclicGraphQ[ bandGraph ], { },
        Replace[
          Catch @ Scan[
            length |-> With[ { found = Select[ First /@ # & /@ FindCycle[ bandGraph, { length }, All ],
                  cycle |-> ContainsNone[ VertexComponent[ VertexDelete[ local, cycle ], centerIndex ], exterior ] ] },
              If[ found =!= { }, Throw[ labels[[ # ]] & /@ found ] ] ],
            Range[ 3, VertexCount[ bandGraph ] ] ],
          Null -> { } ] ] },
    With[ { members = circles,
            nextFn = OptionValue[ RandomInfraCircle, { opts }, "NextVertexFunction" ] },
      { ordered = Sort @ members },
      Which[
        count === Automatic, If[ ordered === { }, { }, If[ nextFn === Identity, First @ ordered, RandomChoice @ ordered ] ],
        count === All,       members,
        nextFn === Identity, If[ IntegerQ @ count && Length @ ordered < count, { }, Take[ ordered, count ] ],
        IntegerQ @ count && Length @ ordered < count, { },
        True, RandomSample[ ordered, count ] ] ] ]

RandomInfraCircle[ graph_Graph, center_, radius_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic,
    opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( ! MatchQ[ First @ { center, radius }, _InfraCircle ] &&
    SubsetQ[ First /@ Options[ RandomInfraCircle ], First /@ { opts } ] ) :=
  RandomInfraCircle[ graph, InfraCircle[ center, radius ], count,
    "NextVertexFunction" -> OptionValue[ "NextVertexFunction" ], RandomSeeding -> None ]
