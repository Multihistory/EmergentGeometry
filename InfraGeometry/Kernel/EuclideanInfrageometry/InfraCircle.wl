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

(* Recognize the full square-lattice ball of radius m (= outer band radius + 1).
   Recover integer coordinates from distances to the four leaves, then certify a bijection
   onto the diamond and every lattice edge. The certificate uses no drawing or vertex names.
   Return $Failed when this particular fast path does not apply. *)
circleGridCarrier[ graph_, local_, center_, inner_, outer_, labels_ ] :=
  Module[ { m = outer + 1, vertices = VertexList[ local ], tips, rows, opposite, sides,
      coordinates, atVertex, atCoordinate, baseEdges, quadrants, source, sink, edges },
    If[ VertexCount[ local ] != 1 + 2 m ( m + 1 ) || EdgeCount[ local ] != 4 m^2, Return[ $Failed ] ];
    tips = Pick[ vertices, VertexDegree[ local ], 1 ];
    If[ Length[ tips ] != 4, Return[ $Failed ] ];
    rows = GraphDistance[ local, # ] & /@ tips;
    opposite = Select[ Range[ 2, 4 ], Count[ First[ rows ] + rows[[ # ]], 2 m ] == 2 m + 1 & ];
    If[ Length[ opposite ] != 1, Return[ $Failed ] ];
    sides = Complement[ Range[ 2, 4 ], opposite ];
    coordinates = Transpose[ { First[ rows ] - rows[[ First[ opposite ] ]],
        rows[[ First[ sides ] ]] - rows[[ Last[ sides ] ]] } ] / 2;
    atVertex = AssociationThread[ vertices, coordinates ];
    If[ atVertex[ center ] =!= { 0, 0 } || ! MatrixQ[ coordinates, IntegerQ ] ||
        ! DuplicateFreeQ[ coordinates ] || ! AllTrue[ coordinates, Total[ Abs[ # ] ] <= m & ] ||
        ! AllTrue[ EdgeList[ local ], Total[ Abs[ atVertex[ First[ # ] ] - atVertex[ Last[ # ] ] ] ] == 1 & ],
      Return[ $Failed ] ];
    If[ outer == inner, Return[ { } ] ];
    (* Each separating cycle must meet all four axial rays at distance at least inner.
       Its x- and y-variation therefore total at least 8 inner. Equality forces the four
       axial contacts at exactly inner and a monotone staircase in each intervening quadrant.
       Conversely any four such staircases in the band separate the origin and attain equality. *)
    atCoordinate = AssociationThread[ coordinates, labels[[ vertices ]] ];
    baseEdges = Flatten[ Table[
      Table[ DirectedEdge[ { x, y }, next ],
        { next, Select[ { { x - 1, y }, { x, y + 1 } },
            Min[ # ] >= 0 && Max[ # ] <= inner && inner <= Total[ # ] <= outer & ] } ],
      { x, 0, inner }, { y, inner - x, Min[ inner, outer - x ] } ], 2 ];
    quadrants = NestList[ Map[ { -Last[ # ], First[ # ] } &, #, { 2 } ] &, baseEdges, 3 ];
    source = atCoordinate[ { inner, 0 } ];
    sink = circleClosingVertex[ graph, source ];
    edges = Map[ edge |-> With[ { a = atCoordinate[ First[ edge ] ], b = atCoordinate[ Last[ edge ] ] },
        DirectedEdge[ a, If[ b === source, sink, b ] ] ], Catenate[ quadrants ] ];
    { Graph[ edges ] }
  ]

InfraMeasurement[ graph_Graph, InfraCircle[ center_, rs : ( _?NumericQ | { _?NumericQ, _?NumericQ } ) ], "Graph" ] /;
    VertexQ[ graph, center ] :=
  Module[ { inner = Max[ 1, Ceiling[ First @ Flatten @ { rs } ] ], outer = Floor[ Last @ Flatten @ { rs } ],
      labels = VertexList[ graph ], indexed = IndexGraph[ graph ], centerIndex = VertexIndex[ graph, center ],
      local, compact, members },
    If[ SimpleGraphQ[ graph ] && UndirectedGraphQ[ graph ] && ! WeightedGraphQ[ graph ],
      If[ inner > outer, Return[ { } ] ];
      local = NeighborhoodGraph[ indexed, centerIndex, Min[ outer + 1, VertexCount[ graph ] ] ];
      compact = circleGridCarrier[ graph, local, centerIndex, inner, outer, labels ];
      If[ compact =!= $Failed, Return[ compact ] ] ];
    members = RandomInfraCircle[ indexed, InfraCircle[ centerIndex, rs ], All, RandomSeeding -> None ];
    Map[ member |-> With[ { cycle = labels[[ member ]] },
      PathGraph[ Append[ cycle, circleClosingVertex[ graph, First[ cycle ] ] ], DirectedEdges -> True ] ], members ]
  ]

InfraMeasurement[ graph_Graph, InfraCircle[ center_, rs : ( _?NumericQ | { _?NumericQ, _?NumericQ } ) ], "Faithful" ] /;
    VertexQ[ graph, center ] := True

InfraMeasurement[ graph_Graph, obj : InfraCircle[ _, _ ], "VertexDensity" ] :=
  KeySort @ Merge[
    Map[
      dag |-> With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ],
                      outNbr = GroupBy[ EdgeList @ dag, First -> Last ],
                      order = TopologicalSort @ dag,
                      sink = First @ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] },
        { alpha = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
                { { } -> 1, ps_ :> Total @ Lookup[ a, Key /@ ps ] } ] ], <| |>, order ],
          beta = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ outNbr, Key @ w, { } ],
                { { } -> 1, qs_ :> Total @ Lookup[ a, Key /@ qs ] } ] ], <| |>, Reverse @ order ] },
        AssociationMap[ Lookup[ alpha, Key @ # ] Lookup[ beta, Key @ # ] &, DeleteCases[ VertexList @ dag, Verbatim[ sink ] ] ] ],
      InfraMeasurement[ graph, obj, "Graph" ] ],
    Total ]

InfraMeasurement[ graph_Graph, obj : InfraCircle[ _, _ ], "EdgeDensity" ] :=
  KeySort @ Merge[
    Map[
      dag |-> With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ],
                      outNbr = GroupBy[ EdgeList @ dag, First -> Last ],
                      order = TopologicalSort @ dag,
                      source = First @ Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ],
                      sink = First @ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] },
        { alpha = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
                { { } -> 1, ps_ :> Total @ Lookup[ a, Key /@ ps ] } ] ], <| |>, order ],
          beta = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ outNbr, Key @ w, { } ],
                { { } -> 1, qs_ :> Total @ Lookup[ a, Key /@ qs ] } ] ], <| |>, Reverse @ order ] },
        Association[ If[ Last @ # === sink, DirectedEdge[ First @ #, source ], # ] ->
          Lookup[ alpha, Key @ First @ # ] Lookup[ beta, Key @ Last @ # ] & /@ EdgeList @ dag ] ],
      InfraMeasurement[ graph, obj, "Graph" ] ],
    Total ]

InfraMemberQ[ graph_Graph, obj : InfraCircle[ _, _ ], path_List ] :=
  path =!= { } &&
  AnyTrue[ InfraMeasurement[ graph, obj, "Graph" ],
    dag |-> With[ { source = First @ Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ],
                    sink = First @ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] },
      AnyTrue[
        Join[ NestList[ RotateLeft, path, Length @ path - 1 ],
              NestList[ RotateLeft, Reverse @ path, Length @ path - 1 ] ],
        rot |-> First @ rot === source && AllTrue[ Partition[ Append[ rot, sink ], 2, 1 ], EdgeQ[ dag, DirectedEdge @@ # ] & ] ] ] ]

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
    ( SubsetQ[ First /@ Options[ RandomInfraCircle ], First /@ { opts } ] &&
    ( OptionValue[ RandomInfraCircle, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) ) :=
  With[ { dist = AssociationThread[ VertexList @ graph, GraphDistance[ graph, center ] ] },
    { rmin = Max[ 1, First @ Flatten @ { rs } ], rmax = Last @ Flatten @ { rs } },
    { local = Subgraph[ graph, Select[ VertexList @ graph, Lookup[ dist, Key @ # ] <= rmax + 1 & ] ] },
    { bandGraph = Subgraph[ local, Select[ VertexList @ local, rmin <= Lookup[ dist, Key @ # ] <= rmax & ] ] },
    { circles = Replace[
        Catch @ Scan[
          k |-> With[ { found = Select[ First /@ # & /@ FindCycle[ bandGraph, { k }, All ],
                cycle |-> AllTrue[ VertexComponent[ VertexDelete[ local, cycle ], center ], Lookup[ dist, Key @ # ] <= rmax & ] ] },
            If[ found =!= { }, Throw @ found ] ],
          Range[ 3, VertexCount @ bandGraph ] ],
        Null -> { } ] },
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
