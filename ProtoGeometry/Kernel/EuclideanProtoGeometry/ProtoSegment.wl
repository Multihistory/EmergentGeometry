Package[ "ProtoGeometry`" ]

PackageScope[ sampleProtoPathDAGs ]
PackageScope[ enumerateProtoPathDAGs ]

Options[ RandomProtoSegment ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomProtoSegment[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomProtoSegment[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomProtoSegment[ ___, RandomSeeding -> None ] ] ] ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoSegment *)

(* ProtoSegment[p1, ..., pk] is inert: the polyline of the segments [p_i, p_(i+1)], k >= 2, and for k == 2 the segment itself.  Its graph is the
   interval DAG I(p, q) = { v : d(p, v) + d(v, q) == d(p, q) } with the arrows v -> w of rising d(p, .), whose chains are exactly the geodesics from
   p to q (design Thm. segment), and for a polyline the List of the pieces' DAGs, a member concatenating one chain per piece *)

ProtoMeasurement[ graph_Graph,
    ProtoSegment[ p : Except[ _Rule | _RuleDelayed ], q : Except[ _Rule | _RuleDelayed ] ], "Graph" ] :=
  With[ { vertices = VertexList[ graph ],
      sources = Keys @ ProtoMeasurement[ graph, p, "VertexDensity" ], targets = Keys @ ProtoMeasurement[ graph, q, "VertexDensity" ] },
    { indices = AssociationThread[ vertices, Range[ Length[ vertices ] ] ],
      indexedGraph = VertexReplace[ graph, Thread[ vertices -> Range[ Length[ vertices ] ] ] ] },
    { dp = AssociationThread[ vertices, Min /@ Transpose[ GraphDistance[ indexedGraph, # ] & /@ Lookup[ indices, Key /@ sources ] ] ],
      dq = AssociationThread[ vertices, Min /@ Transpose[ GraphDistance[ indexedGraph, # ] & /@ Lookup[ indices, Key /@ targets ] ] ] },
    { d = Min @ Lookup[ dp, Key /@ targets ] },
    { interval = If[ d === Infinity, { },
        Select[ VertexList @ graph, Lookup[ dp, Key @ # ] + Lookup[ dq, Key @ # ] == d & ] ] },
    { inside = AssociationThread[ interval, True ] },
    Graph[ interval,
      Catenate @ Map[
        v |-> DirectedEdge[ v, # ] & /@ Select[ AdjacencyList[ graph, v ],
          TrueQ @ Lookup[ inside, Key @ # ] && Lookup[ dp, Key @ # ] == Lookup[ dp, Key @ v ] + 1 & ],
        interval ] ] ]

ProtoMeasurement[ graph_Graph,
    segment : ProtoSegment[ Except[ _Rule | _RuleDelayed ], Except[ _Rule | _RuleDelayed ] ], "Midpoint" ] :=
  With[ { dag = ProtoMeasurement[ graph, segment, "Graph" ] },
    { density = ProtoMeasurement[ graph, segment, "VertexDensity" ] },
    { vertices = VertexList[ dag ] },
    { indexedGraph = VertexReplace[ dag, Thread[ vertices -> Range[ Length[ vertices ] ] ] ],
      sources = Pick[ Range[ Length[ vertices ] ], VertexInDegree[ dag ], 0 ] },
    { layers = AssociationThread[ vertices, Min /@ Transpose[ GraphDistance[ indexedGraph, # ] & /@ sources ] ] },
    { offsets = Abs[ 2 layers - Max[ 0, Values @ layers ] ] },
    If[ VertexCount @ dag == 0, <| |>,
      KeySort @ KeyTake[ density, Keys @ Select[ offsets, # == Min @ offsets & ] ] ] ]

polylineKnotsQ[ graph_, anchors_List ] :=
  AllTrue[ anchors[[ 2 ;; -2 ]], VertexQ[ graph, # ] & ]

polylinePieceLength[ graph_, ProtoSegment[ a_, b_ ] ] :=
  If[ VertexQ[ graph, a ] && VertexQ[ graph, b ], GraphDistance[ graph, a, b ],
    ProtoMeasurement[ graph, ProtoSegment[ a, b ], "Length" ] ]

ProtoMeasurement[ graph_Graph,
    ProtoSegment[ pts : Repeated[ Except[ _Rule | _RuleDelayed ], { 3, Infinity } ] ], "Graph" ] :=
  If[ polylineKnotsQ[ graph, { pts } ],
    ProtoMeasurement[ graph, ProtoSegment @@ #, "Graph" ] & /@ Partition[ { pts }, 2, 1 ], { } ]

ProtoMeasurement[ graph_Graph,
    ProtoSegment[ pts : Repeated[ Except[ _Rule | _RuleDelayed ], { 3, Infinity } ] ], "Cardinality" ] :=
  If[ polylineKnotsQ[ graph, { pts } ],
    Times @@ ( ProtoMeasurement[ graph, ProtoSegment @@ #, "Cardinality" ] & /@ Partition[ { pts }, 2, 1 ] ), 0 ]

ProtoMeasurement[ graph_Graph,
    ProtoSegment[ pts : Repeated[ Except[ _Rule | _RuleDelayed ], { 3, Infinity } ] ], "Length" ] :=
  If[ polylineKnotsQ[ graph, { pts } ],
    With[ { lengths = polylinePieceLength[ graph, ProtoSegment @@ # ] & /@ Partition[ { pts }, 2, 1 ] },
      If[ AllTrue[ lengths, NumberQ ], Total @ lengths, { } ] ], { } ]

(* For one deterministic witness of a closed polyline, first seek a unit flow on each
   side with capacity one on the underlying undirected edges across all sides. *)
RandomProtoSegment[ graph_Graph,
    segment : ProtoSegment[ p : Except[ _Rule | _RuleDelayed ], mid : Repeated[ Except[ _Rule | _RuleDelayed ], { 1, Infinity } ], p_ ],
    Optional[ Automatic, Automatic ], opts : OptionsPattern[ RandomProtoSegment ] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ First /@ Options[ RandomProtoSegment ], First /@ { opts } ] &&
    OptionValue[ RandomProtoSegment, { opts }, "NextVertexFunction" ] === Identity &&
    AllTrue[ { p, mid }, VertexQ[ graph, # ] & ] ) :=
  Replace[ With[ { sides = Partition[ { p, mid, p }, 2, 1 ] },
    { dags = ProtoMeasurement[ graph, ProtoSegment @@ #, "Graph" ] & /@ sides },
    { arcs = Catenate @ MapIndexed[ { dag, i } |-> ( { First @ i, # } & /@ EdgeList @ dag ), dags ] },
    { x = Array[ \[FormalX], Length @ arcs ] },
    { outOf = GroupBy[ Transpose[ { arcs, x } ], ( { #[[ 1, 1 ]], #[[ 1, 2, 1 ]] } & ) -> Last, Total ],
      into = GroupBy[ Transpose[ { arcs, x } ], ( { #[[ 1, 1 ]], #[[ 1, 2, 2 ]] } & ) -> Last, Total ],
      load = GroupBy[ Transpose[ { arcs, x } ], ( Sort[ List @@ #[[ 1, 2 ]] ] & ) -> Last, Total ] },
    { solution = Which[ AnyTrue[ dags, VertexCount[ # ] == 0 & ], $Failed, arcs === { }, { }, True,
        Quiet @ LinearOptimization[ 0,
          Join[
            Catenate @ MapIndexed[ { dag, i } |-> Map[
                v |-> Lookup[ outOf, Key @ { First @ i, v }, 0 ] - Lookup[ into, Key @ { First @ i, v }, 0 ] ==
                  Which[ SameQ @@ sides[[ First @ i ]], 0, v === sides[[ First @ i, 1 ]], 1, v === sides[[ First @ i, 2 ]], -1, True, 0 ],
                VertexList @ dag ], dags ],
            Thread[ Values @ load <= 1 ], Thread[ 0 <= x <= 1 ] ],
          x \[Element] Vectors[ Length @ arcs, Integers ] ] ] },
    If[ ! MatchQ[ solution, { ___Rule } ] || ! FreeQ[ solution, Indeterminate ], { },
      With[ { chosen = Pick[ arcs, Round[ x /. solution ], 1 ] },
        Fold[ Join[ #1, Rest @ #2 ] &,
          MapIndexed[ { side, i } |-> If[ SameQ @@ side, { First @ side }, TopologicalSort @ Graph[ Cases[ chosen, { First @ i, arc_ } :> arc ] ] ],
            sides ] ] ] ] ],
    { } :> First[ RandomProtoSegment[ graph, segment, UpTo[ 1 ], "NextVertexFunction" -> Identity, RandomSeeding -> None ], { } ] ]

RandomProtoSegment[ graph_Graph,
    ProtoSegment[ pts : Repeated[ Except[ _Rule | _RuleDelayed ], { 3, Infinity } ] ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ First /@ Options[ RandomProtoSegment ], First /@ { opts } ] &&
    ( OptionValue[ RandomProtoSegment, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) ) :=
  If[ ! polylineKnotsQ[ graph, { pts } ], { },
    With[ { sides = ProtoSegment @@@ Partition[ { pts }, 2, 1 ],
            nextFn = OptionValue[ RandomProtoSegment, { opts }, "NextVertexFunction" ] },
      If[ count =!= All && MemberQ[ { Automatic, RandomChoice }, nextFn ],
        sampleProtoPathDAGs[ { ProtoMeasurement[ graph, #, "Graph" ] } & /@ sides, count, nextFn ],
        With[ { limit = Replace[ count, { Automatic -> UpTo[ 1 ], n_Integer :> UpTo[ n ] } ] },
          { pieces = RandomProtoSegment[ graph, #, limit, "NextVertexFunction" -> nextFn, RandomSeeding -> None ] & /@ sides },
          { members = Fold[ { as, bs } |-> Take[ Catenate @ Map[ a |-> ( Join[ a, Rest @ # ] & /@ bs ), as ], limit ],
              First @ pieces, Rest @ pieces ] },
          Which[ count === Automatic, First[ members, { } ], count === All, members,
            IntegerQ @ count && Length @ members < count, { }, True, Take[ members, count ] ] ] ] ] ]


ProtoMeasurement[ graph_Graph,
    ProtoSegment[ pts : Repeated[ Except[ _Rule | _RuleDelayed ], { 3, Infinity } ] ], "VertexDensity" ] :=
  If[ ! polylineKnotsQ[ graph, { pts } ], <| |>,
    With[ { pieces = ProtoSegment @@@ Partition[ { pts }, 2, 1 ] },
      { counts = ProtoMeasurement[ graph, #, "Cardinality" ] & /@ pieces },
      KeySort @ DeleteCases[ 0 ] @ Merge[
        Append[
          MapIndexed[ { piece, i } |-> ( Times @@ Delete[ counts, i ] ) ProtoMeasurement[ graph, piece, "VertexDensity" ], pieces ],
          - ( Times @@ counts ) Counts @ Take[ { pts }, { 2, -2 } ] ],
        Total ] ] ]

ProtoMeasurement[ graph_Graph,
    ProtoSegment[ pts : Repeated[ Except[ _Rule | _RuleDelayed ], { 3, Infinity } ] ], "EdgeDensity" ] :=
  If[ ! polylineKnotsQ[ graph, { pts } ], <| |>,
    With[ { pieces = ProtoSegment @@@ Partition[ { pts }, 2, 1 ] },
      { counts = ProtoMeasurement[ graph, #, "Cardinality" ] & /@ pieces },
      KeySort @ DeleteCases[ 0 ] @ Merge[
        MapIndexed[ { piece, i } |-> ( Times @@ Delete[ counts, i ] ) ProtoMeasurement[ graph, piece, "EdgeDensity" ], pieces ],
        Total ] ] ]


(* the knots cut the path at prescribed positions: every chain of the piece p_i -> p_(i+1) has length d(p_i, p_(i+1)) *)

ProtoMemberQ[ graph_Graph,
    ProtoSegment[ pts : Repeated[ Except[ _Rule | _RuleDelayed ], { 3, Infinity } ] ], path_List ] :=
  polylineKnotsQ[ graph, { pts } ] &&
    With[ { pieces = ProtoSegment @@@ Partition[ { pts }, 2, 1 ] },
      { lengths = polylinePieceLength[ graph, # ] & /@ pieces },
      AllTrue[ lengths, IntegerQ ] && With[ { cuts = Accumulate @ Prepend[ lengths, 1 ] },
        Last @ cuts == Length @ path && AllTrue[ Range @ Length @ pieces,
          i |-> ProtoMemberQ[ graph, pieces[[ i ]], Take[ path, { cuts[[ i ]], cuts[[ i + 1 ]] } ] ] ] ] ]

(* The endpoint form delegates to the same interval DAG as the symbolic segment. *)

RandomProtoSegment[ graph_Graph, p_, q_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[ RandomProtoSegment ] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( ( VertexQ[ graph, p ] || ! MatchQ[ p, _ProtoSegment ] ) &&
    SubsetQ[ First /@ Options[ RandomProtoSegment ], First /@ { opts } ] ) :=
  RandomProtoSegment[ graph, ProtoSegment[ p, q ], count, opts ]

ProtoWalkQ[ graph_Graph, ws : { __Graph } ] :=
  AllTrue[ ws, ProtoWalkQ[ graph, # ] & ]

ProtoWalkQ[ graph_Graph, w_Graph ] :=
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
      ProtoWalkQ[ graph, # ] & ] ]

ProtoWalkQ[ graph_Graph, path_List ] /; Length[ path ] >= 2 :=
  AllTrue[ Partition[ path, 2, 1 ], EdgeQ[ graph, UndirectedEdge @@ # ] & ]

ProtoWalkQ[ _Graph, path_List ] /; Length[ path ] < 2 :=
  False

(* consecutive vertices adjacent and the total edge count equal to d(v0, vk); a graph -- one path or a DAG -- passes iff every walk it stands for
   does *)

ProtoSegmentQ[ graph_Graph, ws : { __Graph } ] :=
  AllTrue[ ws, ProtoSegmentQ[ graph, # ] & ]

ProtoSegmentQ[ graph_Graph, ws : { { ___ } .. } ] :=
  AllTrue[ ws, ProtoSegmentQ[ graph, # ] & ]

ProtoSegmentQ[ graph_Graph, w_Graph ] :=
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
      ProtoSegmentQ[ graph, # ] & ] ]

ProtoSegmentQ[ graph_Graph, segment_List ] /; Length[ segment ] >= 2 :=
  GraphDistance[ graph, First[ segment ], Last[ segment ] ] == Length[ segment ] - 1 &&
  AllTrue[ Partition[ segment, 2, 1 ], EdgeQ[ graph, UndirectedEdge @@ # ] & ]

ProtoSegmentQ[ _Graph, segment_List ] /; Length[ segment ] < 2 :=
  False

UniqueProtoSegmentQ[ graph_Graph, u_, v_ ] :=
  ProtoMeasurement[ graph, ProtoSegment[ u, v ], "Cardinality" ] == 1

UniqueProtoSegmentQ[ graph_Graph ] :=
  AllTrue[ Subsets[ VertexList[ graph ], { 2 } ],
    pair |-> UniqueProtoSegmentQ[ graph, pair[[ 1 ]], pair[[ 2 ]] ] ]

RandomProtoSegment[ graph_Graph,
    obj : ProtoSegment[ Except[ _Rule | _RuleDelayed ], Except[ _Rule | _RuleDelayed ] ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ First /@ Options[ RandomProtoSegment ], First /@ { opts } ] &&
    ( OptionValue[ RandomProtoSegment, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) ) :=
  With[ { dags = Select[ Replace[ ProtoMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ], VertexCount[ # ] > 0 & ],
          nextFn = OptionValue[ RandomProtoSegment, { opts }, "NextVertexFunction" ] },
    If[ count =!= All && MemberQ[ { Automatic, RandomChoice }, nextFn ],
      sampleProtoPathDAGs[ { dags }, count, nextFn ], enumerateProtoPathDAGs[ dags, count, nextFn ] ] ]

(* A stage chooses one atom and one source-to-sink path. Consecutive stages share a concrete
   waypoint. Suffix counts give the number of full walks below each choice. After each draw
   we subtract the used choices along its prefix, so a bounded sample never retries a walk. *)

sampleProtoPathDAGs[ stages_List, count_, mode_ ] :=
  Module[ { engines, totals, suffix, cardinality, wanted, used = <| |>, prefix, choose, draw },
    engines = Map[ Function[ dag,
        With[ { out = GroupBy[ List @@@ EdgeList @ dag, First -> Last ],
                sources = Sort @ Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ] },
          { beta = Fold[ { counts, v } |-> Append[ counts, v -> Replace[ Lookup[ out, Key @ v, { } ],
                  { { } -> 1, following_ :> Total @ Lookup[ counts, Key /@ following ] } ] ],
              <| |>, Reverse @ TopologicalSort @ dag ] },
          { out, beta, sources, Total @ Lookup[ beta, Key /@ sources ] } ] ], stages, { 2 } ];
    totals = Total[ Last /@ # ] & /@ engines;
    suffix = Rest @ Reverse @ FoldList[ Times, 1, Reverse @ totals ];
    cardinality = Times @@ totals;
    wanted = Replace[ count, { Automatic -> 1, UpTo[ n_ ] :> Min[ n, cardinality ] } ];
    If[ wanted > cardinality, Return[ { } ] ];
    choose[ { weight_ } ] := 1;
    choose[ weights_List ] := With[ { keys = Append[ prefix, # ] & /@ Range @ Length @ weights },
      { remaining = weights - Lookup[ used, Key /@ keys, 0 ] },
      { index = RandomChoice[ If[ mode === Automatic, remaining, UnitStep[ remaining - 1 ] ] -> Range @ Length @ weights ] },
      prefix = keys[[ index ]];
      AssociateTo[ used, prefix -> ( 1 + Lookup[ used, Key @ prefix, 0 ] ) ];
      index ];
    draw[] := Module[ { pieces, pathsLeft, engine, vertex, following },
      prefix = { };
      pieces = Table[
        pathsLeft = suffix[[ stage ]];
        engine = engines[[ stage, choose[ pathsLeft ( Last /@ engines[[ stage ]] ) ] ]];
        vertex = engine[[ 3, choose[ pathsLeft Lookup[ engine[[ 2 ]], Key /@ engine[[ 3 ]] ] ] ]];
        First @ Last @ Reap[
          Sow[ vertex ];
          While[ ( following = Lookup[ engine[[ 1 ]], Key @ vertex, { } ] ) =!= { },
            vertex = following[[ choose[ pathsLeft Lookup[ engine[[ 2 ]], Key /@ following ] ] ]];
            Sow[ vertex ] ] ],
        { stage, Length @ engines } ];
      Join[ First @ pieces, Catenate[ Rest /@ Rest @ pieces ] ] ];
    If[ count === Automatic, draw[], Table[ draw[], { wanted } ] ] ]

(* Identity and user selectors retain their deterministic depth-first traversal order. *)
enumerateProtoPathDAGs[ dags_List, count_, nextFn_ ] :=
  With[ { cap = Replace[ count, { All -> Infinity, Automatic -> 1, UpTo[ n_ ] :> n } ] },
    { members = Catenate @ Last @ Reap @ Fold[
        { found, dag } |-> With[ { out = GroupBy[ List @@@ EdgeList @ dag, First -> Last ],
            sources = Sort @ Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ] },
          Last @ NestWhile[
            Apply[ { stack, got } |-> With[ { path = First @ stack },
              { nexts = Sort @ Lookup[ out, Key @ Last @ path, { } ] },
              { selected = If[ nexts === { } || nextFn === Automatic, nexts,
                  Replace[ nextFn @ nexts, candidate_ /; MemberQ[ nexts, Verbatim @ candidate ] :> { candidate } ] ] },
              If[ nexts === { }, ( Sow[ path ]; { Rest @ stack, got + 1 } ),
                { Join[ Append[ path, # ] & /@ selected, Rest @ stack ], got } ] ] ],
            { List /@ sources, found }, state |-> First @ state =!= { } && Last @ state < cap ] ],
        0, dags ] },
    Which[ count === Automatic, First[ members, { } ], IntegerQ @ count && Length @ members < count, { }, True, members ] ]
