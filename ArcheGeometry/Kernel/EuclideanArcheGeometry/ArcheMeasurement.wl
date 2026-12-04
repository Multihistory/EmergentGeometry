Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheMeasurement *)

ArcheMeasurement[ graph_Graph, objs : { __ }, spec_ ] /;
    ! VertexQ[ graph, objs ] && ! AllTrue[ objs, vertex |-> VertexQ[ graph, vertex ] ] &&
      ( spec =!= "VertexDensity" || ! MatchQ[ objs, { ( _Graph | _List ) .. } ] ) :=
  ArcheMeasurement[ graph, #, spec ] & /@ objs

ArcheMeasurement[ graph_Graph, vertices : { __ }, property : "Subgraph" | "CountingMeasure" | "RiemannianMeasure" | { __String } | All ] /;
    VertexQ[ graph, vertices ] || AllTrue[ vertices, vertex |-> VertexQ[ graph, vertex ] ] :=
  ArcheMeasurement[ graph, ArcheMeasurement[ graph, vertices, "VertexDensity" ], property ]

ArcheMeasurement[ graph_Graph, density_Association, All ] :=
  ArcheMeasurement[ graph, density, { "VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

(* a List of balls, shells and constant tubes reads every support off one GraphDistanceMatrix, the distance to a core the Min over its columns
   and the interval of a segment the two rows summing to the distance: one single-source GraphDistance costs 34 ms on a 989-vertex mesh, the
   whole matrix 10 ms *)

ArcheMeasurement[ graph_Graph,
    regions : { ( ArcheBall | ArcheShell | ArcheTube )[ _, _?NumericQ | Infinity | { _?NumericQ | Infinity, _?NumericQ | Infinity } ] .. },
    "VertexDensity" ] :=
  With[ { vlist = VertexList @ graph, n = VertexCount @ graph, dm = GraphDistanceMatrix @ graph },
    { index = AssociationThread[ vlist -> Range @ n ],
      bands = Replace[ regions, {
          ( ArcheBall | ArcheTube )[ c_, r : Except[ _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List ] ] :> { { c, 0, r } },
          ( ArcheBall | ArcheShell | ArcheTube )[ c_, { r_, s_ } ] :> { { c, r, s } },
          ArcheShell[ c_, r : Except[ _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List ] ] :> { { c, r, r } } }, { 1 } ] },
    { distances = AssociationMap[
        core |-> Clip[
          Min /@ dm[[ All, Lookup[ index, Which[
            VertexQ[ graph, core ], { core },
            MatchQ[ core, _List | _Association | _Graph ], Keys @ ArcheMeasurement[ graph, core, "VertexDensity" ],
            MatchQ[ core, ArcheSegment[ p_, q_ ] /; VertexQ[ graph, p ] && VertexQ[ graph, q ] ],
              With[ { d = dm[[ Lookup[ index, Key @ First @ core ], Lookup[ index, Key @ Last @ core ] ]] },
                If[ d === Infinity, { },
                  Pick[ vlist, dm[[ Lookup[ index, Key @ First @ core ] ]] + dm[[ Lookup[ index, Key @ Last @ core ] ]], d ] ] ],
            True, Keys @ ArcheMeasurement[ graph, core, "VertexDensity" ] ] ] ]],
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

ArcheMeasurement[ graph_Graph,
    regions : { ( ArcheBall | ArcheShell | ArcheTube )[ _, _?NumericQ | Infinity | { _?NumericQ | Infinity, _?NumericQ | Infinity } ] .. },
    "CountingMeasure" ] :=
  Length /@ ArcheMeasurement[ graph, regions, "VertexDensity" ]

ArcheMeasurement[ graph_Graph,
    regions : { ( ArcheBall | ArcheShell | ArcheTube )[ _, _?NumericQ | Infinity | { _?NumericQ | Infinity, _?NumericQ | Infinity } ] .. },
    "RiemannianMeasure" ] :=
  With[ { n = VertexCount @ graph, index = AssociationThread[ VertexList @ graph -> Range @ VertexCount @ graph ],
          adjacency = Sign[ AdjacencyMatrix @ graph + Transpose @ AdjacencyMatrix @ graph ] },
    Map[
      support |-> With[ { inside = Normal @ SparseArray[ Thread[ Lookup[ index, support ] -> 1 ], n ] },
        Total[ inside ( 1 - Sign[ adjacency . ( 1 - inside ) ] ) ] ],
      Keys /@ ArcheMeasurement[ graph, regions, "VertexDensity" ] ] ]

ArcheMeasurement[ graph_Graph, obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheEquidistantSet | _List ], props : { __String } ] :=
  AssociationMap[ ArcheMeasurement[ graph, obj, # ] &, props ]

ArcheMeasurement[ graph_Graph,
    obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List |
                  _Association | _ArcheForwardDeformation | ArcheIntersection[ __ ] | ArcheUnion[ __ ] |
                  ( ArcheBall | ArcheShell | ArcheSphere )[ _, _ ] |
                  ( ArcheTube | ArcheCylinder | ArcheCone | ArcheSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ArcheBallHull | ArcheConvexHull | ArcheQuadric )[ _, ___ ] |
                  _ArcheIntegral | _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ], All ] :=
  ArcheMeasurement[ graph, obj,
    { "Graph", "Faithful", "Cardinality", "Length", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]

ArcheMeasurement[ _Graph, ( ArcheSegment | ArcheHalfLine | ArcheInfiniteLine )[ __ ], "Faithful" ] :=
  True

ArcheMeasurement[ graph_Graph,
    obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List |
                  _ArcheGeodesic | ArcheSegment[ _, _, __ ] | ArcheArc[ _, Except[ { p_, ___, p_ }, { _, _, __ } ], ___ ] |
                  ( ArcheBall | ArcheShell | ArcheSphere )[ _, _ ] |
                  ( ArcheTube | ArcheCylinder | ArcheCone | ArcheSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ArcheBallHull | ArcheConvexHull | ArcheQuadric )[ _, ___ ] ], "Cardinality" ] :=
  With[ { dags = Replace[ ArcheMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    Total @ Map[
      dag |-> With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ] },
        { alpha = Fold[ { a, w } |-> Append[ a, w -> Replace[ Lookup[ inNbr, Key @ w, { } ],
                { { } -> 1, ps_ :> Total @ Lookup[ a, Key /@ ps ] } ] ],
            <| |>, TopologicalSort @ dag ] },
        Total @ Lookup[ alpha, Key /@ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] ] ],
      dags ] /; MatchQ[ dags, { ___Graph } ] ]

ArcheMeasurement[ graph_Graph, vertex_, "VertexDensity" ] /; VertexQ[ graph, vertex ] :=
  <| vertex -> 1 |>

ArcheMeasurement[ graph_Graph, density_Association, "VertexDensity" ] :=
  If[ VertexQ[ graph, density ], <| density -> 1 |>, KeySort @ density ]

ArcheMeasurement[ graph_Graph, object_Graph, "VertexDensity" ] :=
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

ArcheMeasurement[ graph_Graph, objects_List, "VertexDensity" ] /;
    VertexQ[ graph, objects ] || AllTrue[ objects, vertex |-> VertexQ[ graph, vertex ] ] :=
  If[ VertexQ[ graph, objects ], <| objects -> 1 |>, KeySort[ Counts[ objects ] ] ]

(* GroupBy sums 16000 walk marginals in 0.2 s; Merge[..., Total] took 18 s. *)
ArcheMeasurement[ graph_Graph, objects : { ( _Graph | _List ) .. }, "VertexDensity" ] /;
    ! VertexQ[ graph, objects ] && ! AllTrue[ objects, vertex |-> VertexQ[ graph, vertex ] ] :=
  With[ { densities = ArcheMeasurement[ graph, #, "VertexDensity" ] & /@ objects },
    KeySort @ GroupBy[ Catenate[ Normal /@ densities ], First -> Last, Total ] /;
      AllTrue[ densities, AssociationQ ] ]

ArcheMeasurement[ graph_Graph,
    obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List |
                  _Graph | _Association | _ArcheGeodesic | _ArcheWalk | _ArchePoint | _ArcheForwardDeformation |
                  ArcheIntersection[ __ ] | ArcheUnion[ __ ] | ArcheCircle[ _, _, ___ ] |
                  ( ArcheBall | ArcheShell | ArcheSphere )[ _, _ ] |
                  ( ArcheTube | ArcheCylinder | ArcheCone | ArcheSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ArcheBallHull | ArcheConvexHull | ArcheQuadric )[ _, ___ ] |
                  ArcheSegment[ _, _, __ ] | ArcheArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] ], "VertexDensity" ] /; ! VertexQ[ graph, obj ] :=
  With[ { graphObject = ArcheMeasurement[ graph, obj, "Graph" ] },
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

ArcheMeasurement[ graph_Graph,
    obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List |
                  _ArcheGeodesic | _ArcheForwardDeformation | ArcheIntersection[ __ ] | ArcheUnion[ __ ] | ArcheCircle[ _, _, ___ ] |
                  ( ArcheBall | ArcheShell | ArcheSphere )[ _, _ ] |
                  ( ArcheTube | ArcheCylinder | ArcheCone | ArcheSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ArcheBallHull | ArcheConvexHull | ArcheQuadric )[ _, ___ ] |
                  ArcheSegment[ _, _, __ ] | ArcheArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] ], "EdgeDensity" ] :=
  With[ { dags = Replace[ ArcheMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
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

ArcheMeasurement[ graph_Graph,
    obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List |
                  _ArcheGeodesic | ArcheSegment[ _, _, __ ] | ArcheArc[ _, Except[ { p_, ___, p_ }, { _, _, __ } ], ___ ] |
                  ( ArcheBall | ArcheShell | ArcheSphere )[ _, _ ] |
                  ( ArcheTube | ArcheCylinder | ArcheCone | ArcheSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ArcheBallHull | ArcheConvexHull | ArcheQuadric )[ _, ___ ] ], "Length" ] :=
  With[ { dags = Replace[ ArcheMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    Replace[
      Union @@ Map[
        dag |-> DeleteCases[ Infinity ] @ Union @ Flatten @ Table[ GraphDistance[ dag, s, t ],
            { s, Pick[ VertexList @ dag, VertexInDegree @ dag, 0 ] },
            { t, Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] } ],
        dags ],
      { one_ } :> one ] /; MatchQ[ dags, { ___Graph } ] ]

ArcheMeasurement[ graph_Graph, obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List ], "Subgraph" ] :=
  With[ { density = ArcheMeasurement[ graph, obj, "VertexDensity" ] },
    Subgraph[ graph, Keys @ Select[ density, value |-> ! TrueQ[ value == 0 ] ] ] /; AssociationQ @ density ]

ArcheMeasurement[ graph_Graph, obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List ], "CountingMeasure" ] :=
  With[ { density = ArcheMeasurement[ graph, obj, "VertexDensity" ] },
    Count[ Values[ density ], value_ /; ! TrueQ[ value == 0 ] ] /; AssociationQ @ density ]

ArcheMeasurement[ graph_Graph, obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List ], "RiemannianMeasure" ] :=
  With[ { density = ArcheMeasurement[ graph, obj, "VertexDensity" ] },
    With[ { support = Keys @ Select[ density, value |-> ! TrueQ[ value == 0 ] ] },
      { inside = AssociationThread[ support, True ] },
      Count[ support, v_ /; AllTrue[ AdjacencyList[ graph, v ], TrueQ @ Lookup[ inside, Key @ # ] & ] ] ] /; AssociationQ @ density ]

ArcheMemberQ[ graph_Graph,
    obj : Except[ _ArcheDeformation | _ArcheCircleThrough | _ArcheMidpoint | _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArcheRegionNearest | _List |
                  _ArcheGeodesic | _ArcheForwardDeformation | ArcheSegment[ _, _, __ ] | ArcheArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] |
                  ArcheCircle[ _, _, ___ ] |
                  ( ArcheBall | ArcheShell | ArcheSphere )[ _, _ ] |
                  ( ArcheTube | ArcheCylinder | ArcheCone | ArcheSolidOfRevolution )[ _, _, ___Rule ] |
                  ( ArcheBallHull | ArcheConvexHull | ArcheQuadric )[ _, ___ ] ], path_List ] :=
  With[ { dags = Replace[ ArcheMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    path =!= { } &&
    AnyTrue[ dags,
      dag |-> VertexQ[ dag, First @ path ] && VertexInDegree[ dag, First @ path ] == 0 &&
        VertexQ[ dag, Last @ path ] && VertexOutDegree[ dag, Last @ path ] == 0 &&
        AllTrue[ Partition[ path, 2, 1 ], EdgeQ[ dag, DirectedEdge @@ # ] & ] ] /; MatchQ[ dags, { ___Graph } ] ]

ArcheMeasurement[ graph_Graph, ArcheIntersection[ objs__ ], "VertexDensity" ] :=
  With[ { densities = ArcheMeasurement[ graph, #, "VertexDensity" ] & /@ { objs } },
    KeySort @ KeyTake[ Merge[ densities, Apply[ Times ] ], Intersection @@ ( Keys /@ densities ) ] ]

ArcheMeasurement[ graph_Graph, ArcheUnion[ objs__ ], "VertexDensity" ] :=
  KeySort @ Merge[ ArcheMeasurement[ graph, #, "VertexDensity" ] & /@ { objs }, Total ]

ArcheMeasurement[ graph_Graph, ArcheUnion[ objs__ ], "EdgeDensity" ] :=
  KeySort @ Merge[ ArcheMeasurement[ graph, #, "EdgeDensity" ] & /@ { objs }, Total ]

ArcheMeasurement[ graph_Graph, obj : ArcheIntersection[ __ ], All ] :=
  ArcheMeasurement[ graph, obj,
    { "VertexDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]

ArcheMeasurement[ graph_Graph, obj : ArcheUnion[ __ ], All ] :=
  ArcheMeasurement[ graph, obj,
    { "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" } ]
