Package[ "ProtoGeometry`" ]

Options[ RandomProtoCircle ] = { "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomProtoCircle[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomProtoCircle[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomProtoCircle[ ___, RandomSeeding -> None ] ] ] ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoCircle *)

(* Open a cycle at its source. Keep the traditional sink label where it is available;
   substrate vertices may themselves be pairs of this form. *)
circleClosingVertex[ graph_, source_ ] :=
  NestWhile[ { #, 3/2 } &, { source, 3/2 }, VertexQ[ graph, # ] & ]

circleDomainQ[ graph_, center_, rs_ ] :=
  UndirectedGraphQ[ graph ] && SimpleGraphQ[ graph ] && ! EdgeWeightedGraphQ[ graph ] &&
    VertexQ[ graph, center ] && MatchQ[ rs, _?NumericQ | { _?NumericQ, _?NumericQ } ] &&
    TrueQ[ 0 <= First @ Flatten @ { rs } <= Last @ Flatten @ { rs } ]

(* Every shortest separating cycle is retained once up to rotation and reversal.
   Work with integer indices so structured vertex labels remain atomic. *)
circleMembers[ graph_, center_, rs_ ] :=
  With[ { labels = VertexList[ graph ], indexed = IndexGraph[ graph ], centerIndex = VertexIndex[ graph, center ],
          rmin = Max[ 1, First @ Flatten @ { rs } ], rmax = Last @ Flatten @ { rs } },
    { distances = GraphDistance[ indexed, centerIndex ], vertices = Range[ Length[ labels ] ] },
    { inside = Pick[ vertices, distances, _?( # <= rmax & ) ],
      bandGraph = Subgraph[ indexed, Pick[ vertices, distances, _?( rmin <= # <= rmax & ) ] ] },
    (* A path to the exterior reaches a neighbour of the ball at its first exit. *)
    { exterior = Complement[ Union @ Catenate[ AdjacencyList[ indexed, # ] & /@ inside ], inside ] },
    { local = Subgraph[ indexed, Join[ inside, exterior ] ] },
    If[ AcyclicGraphQ[ bandGraph ], { },
        Replace[
          Catch @ Scan[
            length |-> With[ { found = Select[ First /@ # & /@ FindCycle[ bandGraph, { length }, All ],
                  cycle |-> ContainsNone[ VertexComponent[ VertexDelete[ local, cycle ], centerIndex ], exterior ] ] },
              If[ found =!= { }, Throw[ labels[[ # ]] & /@ found ] ] ],
            Range[ 3, VertexCount[ bandGraph ] ] ],
          Null -> { } ] ] ]

(* Share the search within a property list. A fidelity query only needs the domain check. *)
ProtoMeasurement[ graph_Graph, obj : ProtoCircle[ center_, rs_ ],
    property : ( "Graph" | "Faithful" | "Cardinality" | "Length" | "VertexDensity" | "EdgeDensity" |
      "CountingMeasure" | "RiemannianMeasure" | "Subgraph" | { __String } | All ) ] /;
    circleDomainQ[ graph, center, rs ] :=
  Module[ { members, density, reading },
    members := members = circleMembers[ graph, center, rs ];
    density := density = KeySort @ Counts @ Catenate[ members ];
    reading[ name_ ] := Switch[ name,
      "Faithful", True,
      "Graph", Map[ cycle |-> PathGraph[ Append[ cycle, circleClosingVertex[ graph, First[ cycle ] ] ],
        DirectedEdges -> True ], members ],
      "Cardinality", Length[ members ],
      "Length", If[ members === { }, { }, Length[ First[ members ] ] ],
      "VertexDensity", density,
      "EdgeDensity", KeySort @ Counts @ Catenate[
        ( DirectedEdge @@@ Partition[ #, 2, 1, 1 ] ) & /@ members ],
      "Subgraph" | "CountingMeasure" | "RiemannianMeasure", ProtoMeasurement[ graph, density, name ],
      _, ProtoMeasurement[ graph, obj, name ] ];
    Switch[ property,
      All, AssociationMap[ reading, { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity",
        "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ],
      _List, AssociationMap[ reading, property ],
      _, reading[ property ] ]
  ]

ProtoMemberQ[ graph_Graph, ProtoCircle[ center_, rs_ ], path_List ] /; circleDomainQ[ graph, center, rs ] :=
  Length[ path ] >= 3 && DuplicateFreeQ[ path ] &&
    With[ { rotations = Join[ NestList[ RotateLeft, path, Length[ path ] - 1 ],
        NestList[ RotateLeft, Reverse[ path ], Length[ path ] - 1 ] ] },
      AnyTrue[ circleMembers[ graph, center, rs ], member |-> MemberQ[ rotations, Verbatim[ member ] ] ] ]

(* The optional radial-seam construction measures candidate paths. It is not a
   certificate for vertex separation. For a two-sided cut, lift an attachment to
   the sheet prescribed by its inferred bank. Keep shortest paths from the first
   permitted seam vertex to its next copy, then minimize over seam vertices.
   Otherwise join a seam run to a shortest return through the cut band.
   The fallback checks a single representative of each return class. *)

ProtoMeasurement[ graph_Graph, ProtoCircle[ center_, rs_, Method -> "RadialSeam" ], "Faithful" ] /;
    circleDomainQ[ graph, center, rs ] :=
  Missing[ "NotCertified" ]

ProtoMeasurement[ graph_Graph, obj : ProtoCircle[ center_, rs_, Method -> "RadialSeam" ],
    property : ( "Graph" | "Cardinality" | "Length" | "VertexDensity" | "EdgeDensity" |
      "CountingMeasure" | "RiemannianMeasure" | "Subgraph" | { __String } | All ) ] /;
    circleDomainQ[ graph, center, rs ] :=
  With[ { dags = radialSeamGraphs[ graph, center, rs ] },
    radialSeamReadings[ graph, obj, dags, property ] /; AllTrue[ dags, AcyclicGraphQ ] ]

radialSeamGraphs[ graph_, center_, rs_ ] :=
  With[ { dist = AssociationThread[ VertexList @ graph, GraphDistance[ graph, center ] ] },
    { rmin = Max[ 1, First @ Flatten @ { rs } ], rmax = Last @ Flatten @ { rs } },
    { local = Subgraph[ graph, Select[ VertexList @ graph, Lookup[ dist, Key @ # ] <= rmax + 1 & ] ] },
    { ends = SortBy[ Select[ VertexList @ local, Lookup[ dist, Key @ # ] > rmax & ], Lookup[ dist, Key @ # ] & ] },
    { radial = If[ ends === { }, { }, FindShortestPath[ local, center, First @ ends ] ] },
    { seam = Select[ radial, rmin <= Lookup[ dist, Key @ # ] <= rmax & ],
      bandGraph = Subgraph[ local, Select[ VertexList @ local, rmin <= Lookup[ dist, Key @ # ] <= rmax & ] ] },
    { cut = VertexDelete[ bandGraph, seam ],
      index = First /@ PositionIndex @ seam,
      attached = AssociationMap[ Complement[ AdjacencyList[ bandGraph, # ], seam ] &, seam ],
      separatesQ = cycle |-> AllTrue[ VertexComponent[ VertexDelete[ local, cycle ], center ], Lookup[ dist, Key @ # ] <= rmax & ] },
    { active = Select[ seam, attached[ # ] =!= { } & ] },
    { reference = AssociationMap[ First @ attached[ # ] &, active ] },
    { bank = If[ active === { } || ! ConnectedGraphQ @ cut, <| |>,
        With[ { flips = FoldList[
              { f, pair } |-> f If[ separatesQ @ Join[ Take[ seam, index /@ pair ],
                  FindShortestPath[ cut, reference @ Last @ pair, reference @ First @ pair ] ], -1, 1 ],
              1, Partition[ active, 2, 1 ] ] },
          Association @ MapThread[
            { x, f } |-> ( { x, # } -> f If[ # =!= reference @ x && separatesQ @ Prepend[ FindShortestPath[ cut, #, reference @ x ], x ], 1, -1 ] & /@
              attached @ x ),
            { active, flips } ] ] ] },
    If[ Length @ Union @ Values @ bank == 2,
      With[ { onSeam = AssociationThread[ seam, True ] },
        { lift = { e, n } |-> Switch[ { TrueQ @ Lookup[ onSeam, Key @ First @ e ], TrueQ @ Lookup[ onSeam, Key @ Last @ e ] },
            { False, False }, UndirectedEdge[ { First @ e, n }, { Last @ e, n } ],
            { True, True },   UndirectedEdge[ { First @ e, n + 1/2 }, { Last @ e, n + 1/2 } ],
            { True, False },  UndirectedEdge[ { Last @ e, n + ( 1 + bank[ { First @ e, Last @ e } ] ) / 2 }, { First @ e, n + 1/2 } ],
            { False, True },  UndirectedEdge[ { First @ e, n + ( 1 + bank[ { Last @ e, First @ e } ] ) / 2 }, { Last @ e, n + 1/2 } ] ] },
        { cover = sheets |-> Graph @ Flatten @ Table[ lift[ e, n ], { e, EdgeList @ bandGraph }, { n, sheets } ] },
        { bound = Min[ With[ { small = cover @ { 0, 1 } }, GraphDistance[ small, { #, 1/2 }, { #, 3/2 } ] & /@ seam ] ] },
        (* a path of length bound from (x, 1/2) to (x, 3/2) needs two edges, a seam copy and a sheet, per sheet it climbs and again per sheet it
           descends, so it stays within the sheets 1 - bound / 4 .. 1 + bound / 4 *)
        { full = cover @ Range[ Floor[ 1/2 - bound / 4 ], Ceiling[ 1 + bound / 4 ] ] },
        { atoms = MapIndexed[
            { x, i } |-> With[
              { reduced = VertexDelete[ full, Select[ VertexList @ full, MemberQ[ Take[ seam, First @ i - 1 ], First @ # ] & ] ],
                source = { x, 1/2 }, sink = { x, 3/2 } },
              (* BreadthFirstScan: one single-source GraphDistance costs 0.2 s on the 3084-vertex cover of the 25 x 25 grid band {5, 9},
                 a scan 2 ms *)
              { ds = Association @@ Last @ Reap @ BreadthFirstScan[ reduced, source, { "DiscoverVertex" -> ( Sow[ #1 -> #3 ] & ) } ],
                dt = Association @@ Last @ Reap @ BreadthFirstScan[ reduced, sink, { "DiscoverVertex" -> ( Sow[ #1 -> #3 ] & ) } ] },
              { d = Lookup[ ds, Key @ sink, Infinity ] },
              { interval = Select[ Keys @ ds, ds[ # ] + Lookup[ dt, Key @ #, Infinity ] == d & ],
                closing = circleClosingVertex[ graph, x ] },
              { project = v |-> If[ v === sink, closing, First @ v ] },
              { inside = AssociationThread[ interval, True ] },
              If[ d === Infinity, Nothing,
                <| "Length" -> d,
                   "Graph"  -> Graph[ DeleteDuplicates[ project /@ interval ], DeleteDuplicates @ Catenate @ Map[
                     v |-> DirectedEdge[ project @ v, project @ # ] & /@
                       Select[ AdjacencyList[ reduced, v ], TrueQ @ Lookup[ inside, Key @ # ] && ds[ # ] == ds[ v ] + 1 & ],
                     interval ] ] |> ] ],
            seam ] },
        #[ "Graph" ] & /@ Select[ atoms, #[ "Length" ] == Min[ #[ "Length" ] & /@ atoms ] & ] ],
      With[ { cutVs = VertexList @ cut },
        { cdm = If[ cutVs === { }, { }, GraphDistanceMatrix @ cut ],
          cidx = AssociationThread[ cutVs, Range @ Length @ cutVs ] },
        { cd = cdm[[ cidx @ #1, cidx @ #2 ]] & },
        { necklaces = Catenate @ Map[
            run |-> Map[
              pair |-> With[ { u = First @ pair, v = Last @ pair },
                { duv = cd[ Last @ pair, First @ pair ], closing = circleClosingVertex[ graph, First @ run ] },
                { support = If[ duv === Infinity, { }, Select[ cutVs, cd[ v, # ] + cd[ #, u ] == duv & ] ] },
                { inside = AssociationThread[ support, True ] },
                If[ duv === Infinity, Nothing,
                  <| "Length" -> Length @ run + duv + 1,
                     "Cycle"  -> Join[ run, FindShortestPath[ cut, v, u ] ],
                     "Graph"  -> Graph[ Join[ run, support, { closing } ],
                       Join[ DirectedEdge @@@ Partition[ Append[ run, v ], 2, 1 ],
                         Catenate @ Map[
                           w |-> DirectedEdge[ w, # ] & /@ Select[ AdjacencyList[ cut, w ],
                             TrueQ @ Lookup[ inside, Key @ # ] && cd[ v, # ] == cd[ v, w ] + 1 & ],
                           support ],
                         { DirectedEdge[ u, closing ] } ] ] |> ] ],
              If[ Length @ run == 1,
                Subsets[ Intersection[ AdjacencyList[ bandGraph, First @ run ], cutVs ], { 2 } ],
                Tuples[ Intersection[ AdjacencyList[ bandGraph, # ], cutVs ] & /@ { First @ run, Last @ run } ] ] ],
            Catenate @ Table[ Take[ seam, { i, j } ], { i, Length @ seam }, { j, i, Length @ seam } ] ] },
        Replace[
          Catch @ Scan[
            class |-> With[ { admissible = Select[ class, separatesQ @ #[ "Cycle" ] & ] },
              If[ admissible =!= { }, Throw[ #[ "Graph" ] & /@ admissible ] ] ],
            Values @ KeySort @ GroupBy[ necklaces, #[ "Length" ] & ] ],
          Null -> { } ] ] ] ]

(* The product of prefix and suffix counts is the number of paths passing
   through a vertex. Shift the suffix by one edge to obtain edge counts. *)
radialSeamCounts[ dag_ ] :=
  With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ],
          outNbr = GroupBy[ EdgeList @ dag, First -> Last ],
          order = TopologicalSort @ dag },
    { source = First @ order, sink = Last @ order,
      alpha = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
          { { } -> 1, ps_ :> Total @ Lookup[ a, Key /@ ps ] } ] ], <| |>, order ],
      beta = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ outNbr, Key @ w, { } ],
          { { } -> 1, qs_ :> Total @ Lookup[ a, Key /@ qs ] } ] ], <| |>, Reverse @ order ] },
    <| "Cardinality" -> alpha[ sink ],
       "VertexDensity" -> AssociationMap[ alpha[ # ] beta[ # ] &, Most @ order ],
       "EdgeDensity" -> Association[ If[ Last @ # === sink, DirectedEdge[ First @ #, source ], # ] ->
         alpha[ First @ # ] beta[ Last @ # ] & /@ EdgeList @ dag ] |> ]

radialSeamReadings[ graph_, obj_, dags_, property_ ] :=
  Module[ { counts, reading },
    counts := counts = radialSeamCounts /@ dags;
    reading[ name_ ] := Switch[ name,
      "Faithful", Missing[ "NotCertified" ],
      "Graph", dags,
      "Cardinality", Total[ #[ "Cardinality" ] & /@ counts ],
      "Length", If[ dags === { }, { }, With[ { dag = First @ dags }, { order = TopologicalSort @ dag },
        GraphDistance[ dag, First @ order, Last @ order ] ] ],
      "VertexDensity" | "EdgeDensity", KeySort @ Merge[ #[ name ] & /@ counts, Total ],
      "Subgraph" | "CountingMeasure" | "RiemannianMeasure", ProtoMeasurement[ graph, reading[ "VertexDensity" ], name ],
      _, ProtoMeasurement[ graph, obj, name ] ];
    Switch[ property,
      All, AssociationMap[ reading, { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity",
        "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ],
      _List, AssociationMap[ reading, property ],
      _, reading[ property ] ]
  ]

ProtoMemberQ[ graph_Graph, obj : ProtoCircle[ center_, rs_, Method -> "RadialSeam" ], path_List ] /;
    circleDomainQ[ graph, center, rs ] :=
  With[ { dags = ProtoMeasurement[ graph, obj, "Graph" ] },
    Length[ path ] >= 3 && DuplicateFreeQ[ path ] && AnyTrue[ dags,
      dag |-> With[ { order = TopologicalSort[ dag ] },
        { source = First @ order, sink = Last @ order },
        AnyTrue[
          Join[ NestList[ RotateLeft, path, Length @ path - 1 ],
                NestList[ RotateLeft, Reverse @ path, Length @ path - 1 ] ],
          rot |-> First @ rot === source && AllTrue[ Partition[ Append[ rot, sink ], 2, 1 ], EdgeQ[ dag, DirectedEdge @@ # ] & ] ] ] ] /;
      ListQ[ dags ] ]

(* a metric circle iff consecutive vertices and the wrap-around are adjacent and the vertex set is a metric shell; a cycle graph is read as its
   closed walk *)

ProtoCircleQ[ graph_Graph, ws : { __Graph } ] :=
  AllTrue[ ws, ProtoCircleQ[ graph, # ] & ]

ProtoCircleQ[ graph_Graph, w_Graph ] :=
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
      ProtoCircleQ[ graph, # ] & ] ]

ProtoCircleQ[ graph_Graph, cycle_List ] /; Length[ cycle ] >= 3 :=
  With[ {
      closed = If[ First @ cycle === Last @ cycle, cycle, Append[ cycle, First @ cycle ] ] },
    { verts = Most @ closed,
      pairs = Partition[ closed, 2, 1 ] },
    DuplicateFreeQ[ verts ] &&
    AllTrue[ pairs, EdgeQ[ graph, UndirectedEdge @@ # ] & ] &&
    ProtoShellQ[ graph, verts ]
  ]

ProtoCircleQ[ _Graph, cycle_List ] /; Length[ cycle ] < 3 :=
  False

(* Join the disjoint DAGs by a common source and sink. The existing ranked-path
   sampler draws distinct ranks uniformly and decodes each using suffix counts.
   Remove the extra source from each returned path. *)
radialSeamDraw[ { }, _, _ ] := { }

radialSeamDraw[ dags : { __Graph }, count_, next_ ] :=
  With[ { root = { 0, None }, end = { -1, None } },
    { carrier = Graph @ Catenate @ MapIndexed[
        { dag, i } |-> With[ { source = First @ Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ],
                                sink = First @ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] },
          { tag = v |-> If[ v === sink, end, { First @ i, v } ] },
          Prepend[ Map[ tag, EdgeList[ dag ], { 2 } ], DirectedEdge[ root, tag @ source ] ] ],
        dags ] },
    { paths = RandomProtoCircleThrough[ carrier, Replace[ count, Automatic -> 1 ],
        "NextVertexFunction" -> If[ next === Identity, Identity, Automatic ], RandomSeeding -> None ] },
    If[ count === Automatic, First[ Rest /@ paths, { } ], Rest /@ paths ] ]

RandomProtoCircle[ graph_Graph, obj : ProtoCircle[ center_, rs_, Method -> "RadialSeam" ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( circleDomainQ[ graph, center, rs ] && SubsetQ[ First /@ Options[ RandomProtoCircle ], First /@ { opts } ] &&
    ( OptionValue[ RandomProtoCircle, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) ) :=
  With[ { dags = ProtoMeasurement[ graph, obj, "Graph" ] },
    radialSeamDraw[ dags, count, OptionValue[ "NextVertexFunction" ] ] /; ListQ[ dags ] ]

RandomProtoCircle[ graph_Graph, ProtoCircle[ center_, rs : ( _?NumericQ | { _?NumericQ, _?NumericQ } ) ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( circleDomainQ[ graph, center, rs ] && SubsetQ[ First /@ Options[ RandomProtoCircle ], First /@ { opts } ] &&
    ( OptionValue[ RandomProtoCircle, { opts }, "NextVertexFunction" ] =!= RandomChoice || count =!= All ) ) :=
  With[ { members = circleMembers[ graph, center, rs ],
          nextFn = OptionValue[ RandomProtoCircle, { opts }, "NextVertexFunction" ] },
    { ordered = Sort @ members },
    Which[
      count === Automatic, If[ ordered === { }, { }, If[ nextFn === Identity, First @ ordered, RandomChoice @ ordered ] ],
      count === All,       members,
      nextFn === Identity, If[ IntegerQ @ count && Length @ ordered < count, { }, Take[ ordered, count ] ],
      IntegerQ @ count && Length @ ordered < count, { },
      True, RandomSample[ ordered, count ] ] ]

RandomProtoCircle[ graph_Graph, center_, radius_,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic,
    opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( ! MatchQ[ First @ { center, radius }, _ProtoCircle ] &&
    SubsetQ[ First /@ Options[ RandomProtoCircle ], First /@ { opts } ] ) :=
  RandomProtoCircle[ graph, ProtoCircle[ center, radius ], count,
    "NextVertexFunction" -> OptionValue[ "NextVertexFunction" ], RandomSeeding -> None ]
