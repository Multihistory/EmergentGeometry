Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoMeasurement *)

PackageScope[ protoDensitySupport ]

(* Keep the weights, including explicit zeros, in the density. A support query
   drops only known zeros, including cancellations in a sum of signed densities. *)
protoDensitySupport[ density_Association ] :=
  Keys @ Select[ density, value |-> ! TrueQ[ value == 0 ] ]

ProtoMeasurement[ graph_Graph, objs : { __ }, spec_ ] /;
    ! VertexQ[ graph, objs ] && ! AllTrue[ objs, vertex |-> VertexQ[ graph, vertex ] ] &&
      ( spec =!= "VertexDensity" || ! MatchQ[ objs, { ( _Graph | _List ) .. } ] ) :=
  ProtoMeasurement[ graph, #, spec ] & /@ objs

ProtoMeasurement[ graph_Graph, vertices : { __ }, property : "Subgraph" | "CountingMeasure" | "RiemannianMeasure" | { __String } | All ] /;
    VertexQ[ graph, vertices ] || AllTrue[ vertices, vertex |-> VertexQ[ graph, vertex ] ] :=
  ProtoMeasurement[ graph, ProtoMeasurement[ graph, vertices, "VertexDensity" ], property ]

ProtoMeasurement[ graph_Graph, density_Association, All ] :=
  ProtoMeasurement[ graph, density, { "VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

(* a List of balls, shells and constant tubes reads every support off one GraphDistanceMatrix, the distance to a core the Min over its columns
   and the interval of a segment the two rows summing to the distance: one single-source GraphDistance costs 34 ms on a 989-vertex mesh, the
   whole matrix 10 ms *)

ProtoMeasurement[ graph_Graph,
    regions : { ( ProtoBall | ProtoShell | ProtoTube )[ _, _?NumericQ | Infinity | { _?NumericQ | Infinity, _?NumericQ | Infinity } ] .. },
    "VertexDensity" ] :=
  With[ { vlist = VertexList @ graph, n = VertexCount @ graph, dm = GraphDistanceMatrix @ graph },
    { index = AssociationThread[ vlist -> Range @ n ],
      bands = Replace[ regions, {
          ( ProtoBall | ProtoTube )[ c_, r : Except[ _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List ] ] :> { { c, 0, r } },
          ( ProtoBall | ProtoShell | ProtoTube )[ c_, { r_, s_ } ] :> { { c, r, s } },
          ProtoShell[ c_, r : Except[ _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List ] ] :> { { c, r, r } } }, { 1 } ] },
    { distances = AssociationMap[
        core |-> Clip[
          Min /@ dm[[ All, Lookup[ index, Which[
            VertexQ[ graph, core ], { core },
            MatchQ[ core, ProtoSegment[ p_, q_ ] /; VertexQ[ graph, p ] && VertexQ[ graph, q ] ],
              With[ { d = dm[[ Lookup[ index, Key @ First @ core ], Lookup[ index, Key @ Last @ core ] ]] },
                If[ d === Infinity, { },
                  Pick[ vlist, dm[[ Lookup[ index, Key @ First @ core ] ]] + dm[[ Lookup[ index, Key @ Last @ core ] ]], d ] ] ],
            True, protoDensitySupport @ ProtoMeasurement[ graph, core, "VertexDensity" ] ] ] ]],
          { 0, n + 1 } ],
        DeleteDuplicates @ Catenate[ bands ][[ All, 1 ]] ] },
    Map[
      triples |-> AssociationThread[
        Sort @ Pick[ vlist,
          Sign @ Total[ ( { core, lo, hi } |-> UnitStep[ Lookup[ distances, Key @ core ] - Ceiling[ lo ] ] *
              UnitStep[ Floor @ Min[ hi, n ] - Lookup[ distances, Key @ core ] ] ) @@@ triples ],
          1 ],
        1 ],
      bands ] ]

ProtoMeasurement[ graph_Graph,
    regions : { ( ProtoBall | ProtoShell | ProtoTube )[ _, _?NumericQ | Infinity | { _?NumericQ | Infinity, _?NumericQ | Infinity } ] .. },
    "CountingMeasure" ] :=
  Length /@ ProtoMeasurement[ graph, regions, "VertexDensity" ]

ProtoMeasurement[ graph_Graph,
    regions : { ( ProtoBall | ProtoShell | ProtoTube )[ _, _?NumericQ | Infinity | { _?NumericQ | Infinity, _?NumericQ | Infinity } ] .. },
    "RiemannianMeasure" ] :=
  With[ { n = VertexCount @ graph, index = AssociationThread[ VertexList @ graph -> Range @ VertexCount @ graph ],
          adjacency = Sign[ AdjacencyMatrix @ graph + Transpose @ AdjacencyMatrix @ graph ] },
    Map[
      support |-> With[ { inside = Normal @ SparseArray[ Thread[ Lookup[ index, support ] -> 1 ], n ] },
        Total[ inside ( 1 - Sign[ adjacency . ( 1 - inside ) ] ) ] ],
      Keys /@ ProtoMeasurement[ graph, regions, "VertexDensity" ] ] ]

ProtoMeasurement[ graph_Graph, obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoEquidistantSet | _List ], props : { __String } ] :=
  AssociationMap[ ProtoMeasurement[ graph, obj, # ] &, props ]

ProtoMeasurement[ graph_Graph,
    obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List |
                  _Association | _ProtoForwardDeformation | ProtoIntersection[ __ ] | ProtoUnion[ __ ] |
                  ( ProtoBall | ProtoShell | ProtoSphere )[ _, _ ] |
                  ( ProtoTube | ProtoCylinder | ProtoCone | ProtoSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ProtoBallHull | ProtoConvexHull | ProtoQuadric )[ _, ___ ] |
                  _ProtoIntegral | _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ], All ] :=
  ProtoMeasurement[ graph, obj,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]

ProtoMeasurement[ _Graph, ( ProtoSegment | ProtoHalfLine | ProtoInfiniteLine )[ __ ], "Faithful" ] :=
  True

ProtoMeasurement[ graph_Graph,
    obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List |
                  _ProtoGeodesic | ProtoSegment[ _, _, __ ] | ProtoArc[ _, Except[ { p_, ___, p_ }, { _, _, __ } ], ___ ] |
                  ( ProtoBall | ProtoShell | ProtoSphere )[ _, _ ] |
                  ( ProtoTube | ProtoCylinder | ProtoCone | ProtoSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ProtoBallHull | ProtoConvexHull | ProtoQuadric )[ _, ___ ] ], "Cardinality" ] :=
  With[ { dags = Replace[ ProtoMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    Total @ Map[
      dag |-> With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ] },
        { alpha = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
                { { } -> 1, ps_ :> Total @ Lookup[ a, Key /@ ps ] } ] ],
            <| |>, TopologicalSort @ dag ] },
        Total @ Lookup[ alpha, Key /@ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] ] ],
      dags ] /; MatchQ[ dags, { ___Graph } ] ]

ProtoMeasurement[ graph_Graph, vertex_, "VertexDensity" ] /; VertexQ[ graph, vertex ] :=
  <| vertex -> 1 |>

ProtoMeasurement[ graph_Graph, density_Association, "VertexDensity" ] :=
  If[ VertexQ[ graph, density ], <| density -> 1 |>, KeySort @ density ]

ProtoMeasurement[ graph_Graph, object_Graph, "VertexDensity" ] :=
  If[ VertexQ[ graph, object ], <| object -> 1 |>,
    KeySort @ Which[
      AllTrue[ VertexList[ object ], MatchQ[ { _Integer, _ } ] ] &&
          Sort[ First /@ VertexList[ object ] ] === Range[ VertexCount[ object ] ] &&
          ! AllTrue[ VertexList[ object ], vertex |-> VertexQ[ graph, vertex ] ],
        Counts[ Last /@ VertexList[ object ] ],
      ! LoopFreeGraphQ[ object ] || ! AcyclicGraphQ[ object ], Counts[ VertexList[ object ] ],
      True,
        With[ { incoming = GroupBy[ EdgeList[ object ], Last -> First ],
            outgoing = GroupBy[ EdgeList[ object ], First -> Last ], order = TopologicalSort[ object ] },
          { prefixes = Fold[ { counts, vertex } |-> Append[ counts, vertex -> Replace[ Lookup[ incoming, Key[ vertex ], { } ],
                { { } -> 1, previous_ :> Total[ Lookup[ counts, Key /@ previous ] ] } ] ], <| |>, order ],
            suffixes = Fold[ { counts, vertex } |-> Append[ counts, vertex -> Replace[ Lookup[ outgoing, Key[ vertex ], { } ],
                { { } -> 1, following_ :> Total[ Lookup[ counts, Key /@ following ] ] } ] ], <| |>, Reverse[ order ] ] },
          AssociationMap[ vertex |-> Lookup[ prefixes, Key[ vertex ] ] Lookup[ suffixes, Key[ vertex ] ], VertexList[ object ] ] ] ] ]

ProtoMeasurement[ graph_Graph, objects_List, "VertexDensity" ] /;
    VertexQ[ graph, objects ] || AllTrue[ objects, vertex |-> VertexQ[ graph, vertex ] ] :=
  If[ VertexQ[ graph, objects ], <| objects -> 1 |>, KeySort[ Counts[ objects ] ] ]

(* GroupBy sums 16000 walk marginals in 0.2 s; Merge[..., Total] took 18 s. *)
ProtoMeasurement[ graph_Graph, objects : { ( _Graph | _List ) .. }, "VertexDensity" ] /;
    ! VertexQ[ graph, objects ] && ! AllTrue[ objects, vertex |-> VertexQ[ graph, vertex ] ] :=
  With[ { densities = ProtoMeasurement[ graph, #, "VertexDensity" ] & /@ objects },
    KeySort @ GroupBy[ Catenate[ Normal /@ densities ], First -> Last, Total ] /;
      AllTrue[ densities, AssociationQ ] ]

ProtoMeasurement[ graph_Graph,
    obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List |
                  _Graph | _Association | _ProtoGeodesic | _ProtoWalk | _ProtoPoint | _ProtoForwardDeformation |
                  ProtoIntersection[ __ ] | ProtoUnion[ __ ] | ProtoCircle[ _, _, ___ ] |
                  ( ProtoBall | ProtoShell | ProtoSphere )[ _, _ ] |
                  ( ProtoTube | ProtoCylinder | ProtoCone | ProtoSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ProtoBallHull | ProtoConvexHull | ProtoQuadric )[ _, ___ ] |
                  ProtoSegment[ _, _, __ ] | ProtoArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] ], "VertexDensity" ] /; ! VertexQ[ graph, obj ] :=
  With[ { graphObject = ProtoMeasurement[ graph, obj, "Graph" ] },
    KeySort @ Merge[
    Map[
      dag |-> With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ],
                      outNbr = GroupBy[ EdgeList @ dag, First -> Last ],
                      order = TopologicalSort @ dag },
        { alpha = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
                { { } -> 1, ps_ :> Total @ Lookup[ a, Key /@ ps ] } ] ], <| |>, order ],
          beta = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ outNbr, Key @ w, { } ],
                { { } -> 1, qs_ :> Total @ Lookup[ a, Key /@ qs ] } ] ], <| |>, Reverse @ order ] },
        AssociationMap[ Lookup[ alpha, Key @ # ] Lookup[ beta, Key @ # ] &, VertexList @ dag ] ],
      Replace[ graphObject, dag_Graph :> { dag } ] ],
    Total ] /; MatchQ[ graphObject, _Graph | { ___Graph } ] ]

ProtoMeasurement[ graph_Graph,
    obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List |
                  _ProtoGeodesic | _ProtoForwardDeformation | ProtoIntersection[ __ ] | ProtoUnion[ __ ] | ProtoCircle[ _, _, ___ ] |
                  ( ProtoBall | ProtoShell | ProtoSphere )[ _, _ ] |
                  ( ProtoTube | ProtoCylinder | ProtoCone | ProtoSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ProtoBallHull | ProtoConvexHull | ProtoQuadric )[ _, ___ ] |
                  ProtoSegment[ _, _, __ ] | ProtoArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] ], "EdgeDensity" ] :=
  With[ { dags = Replace[ ProtoMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    KeySort @ Merge[
      Map[
        dag |-> With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ],
                        outNbr = GroupBy[ EdgeList @ dag, First -> Last ],
                        order = TopologicalSort @ dag },
          { alpha = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
                  { { } -> 1, ps_ :> Total @ Lookup[ a, Key /@ ps ] } ] ], <| |>, order ],
            beta = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ outNbr, Key @ w, { } ],
                  { { } -> 1, qs_ :> Total @ Lookup[ a, Key /@ qs ] } ] ], <| |>, Reverse @ order ] },
          Association[ # -> Lookup[ alpha, Key @ First @ # ] Lookup[ beta, Key @ Last @ # ] & /@ EdgeList @ dag ] ],
        dags ],
      Total ] /; MatchQ[ dags, { ___Graph } ] ]

ProtoMeasurement[ graph_Graph,
    obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List |
                  _ProtoGeodesic | ProtoSegment[ _, _, __ ] | ProtoArc[ _, Except[ { p_, ___, p_ }, { _, _, __ } ], ___ ] |
                  ( ProtoBall | ProtoShell | ProtoSphere )[ _, _ ] |
                  ( ProtoTube | ProtoCylinder | ProtoCone | ProtoSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ProtoBallHull | ProtoConvexHull | ProtoQuadric )[ _, ___ ] ], "Length" ] :=
  With[ { dags = Replace[ ProtoMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    Replace[
      Union @@ Map[
        dag |-> DeleteCases[ Infinity ] @ Union @ Flatten @ Table[ GraphDistance[ dag, s, t ],
            { s, Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ] },
            { t, Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] } ],
        dags ],
      { one_ } :> one ] /; MatchQ[ dags, { ___Graph } ] ]

ProtoMeasurement[ graph_Graph, obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List ], "Subgraph" ] :=
  With[ { density = ProtoMeasurement[ graph, obj, "VertexDensity" ] },
    Subgraph[ graph, protoDensitySupport[ density ] ] /; AssociationQ @ density ]

ProtoMeasurement[ graph_Graph, obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List ], "CountingMeasure" ] :=
  With[ { density = ProtoMeasurement[ graph, obj, "VertexDensity" ] },
    Length @ protoDensitySupport[ density ] /; AssociationQ @ density ]

ProtoMeasurement[ graph_Graph, obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List ], "RiemannianMeasure" ] :=
  With[ { density = ProtoMeasurement[ graph, obj, "VertexDensity" ] },
    With[ { support = protoDensitySupport[ density ] },
      { inside = AssociationThread[ support, True ] },
      Count[ support, v_ /; AllTrue[ AdjacencyList[ graph, v ], TrueQ @ Lookup[ inside, Key @ # ] & ] ] ] /; AssociationQ @ density ]

ProtoMemberQ[ graph_Graph,
    obj : Except[ _ProtoDeformation | _ProtoCircleThrough | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest | _List |
                  _ProtoGeodesic | _ProtoForwardDeformation | ProtoSegment[ _, _, __ ] | ProtoArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] |
                  ProtoCircle[ _, _, ___ ] |
                  ( ProtoBall | ProtoShell | ProtoSphere )[ _, _ ] |
                  ( ProtoTube | ProtoCylinder | ProtoCone | ProtoSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ProtoBallHull | ProtoConvexHull | ProtoQuadric )[ _, ___ ] ], path_List ] :=
  With[ { dags = Replace[ ProtoMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    path =!= { } &&
    AnyTrue[ dags,
      dag |-> VertexQ[ dag, First @ path ] && VertexInDegree[ dag, First @ path ] == 0 &&
        VertexQ[ dag, Last @ path ] && VertexOutDegree[ dag, Last @ path ] == 0 &&
        AllTrue[ Partition[ path, 2, 1 ], EdgeQ[ dag, DirectedEdge @@ # ] & ] ] /; MatchQ[ dags, { ___Graph } ] ]

ProtoMeasurement[ graph_Graph, ProtoIntersection[ objs__ ], "VertexDensity" ] :=
  With[ { densities = ProtoMeasurement[ graph, #, "VertexDensity" ] & /@ { objs } },
    KeySort @ KeyTake[ Merge[ densities, Apply[ Times ] ], Intersection @@ ( Keys /@ densities ) ] ]

ProtoMeasurement[ graph_Graph, ProtoUnion[ objs__ ], "VertexDensity" ] :=
  KeySort @ Merge[ ProtoMeasurement[ graph, #, "VertexDensity" ] & /@ { objs }, Total ]

ProtoMeasurement[ graph_Graph, ProtoUnion[ objs__ ], "EdgeDensity" ] :=
  KeySort @ Merge[ ProtoMeasurement[ graph, #, "EdgeDensity" ] & /@ { objs }, Total ]

ProtoMeasurement[ graph_Graph, obj : ProtoIntersection[ __ ], All ] :=
  ProtoMeasurement[ graph, obj,
    { "VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ProtoMeasurement[ graph_Graph, obj : ProtoUnion[ __ ], All ] :=
  ProtoMeasurement[ graph, obj,
    { "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]
