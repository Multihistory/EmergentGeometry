Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: ArcheAnalysis :: ArcheIntegral *)

ArcheIntegral /: ArcheMeasurement[ graph_Graph,
    ArcheIntegral[ head : _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative, obj_ ],
    property : "Value" | "ValueDensity" | "Mean" | "Cardinality" | "Flux" ] :=
  With[ { form = ArcheMeasurement[ graph, head, "Function" ] },
    With[ { result = ArcheMeasurement[ graph, ArcheIntegral[ form, obj ], property ] },
      result /; Head @ result =!= ArcheMeasurement ] /; AssociationQ @ form ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph,
    ArcheIntegral[ f : Except[ _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ],
      obj : Except[ ArcheSegment[ _, _, __ ] | ArcheArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] | ArcheCircle[ _, _, ___ ] ] ],
    "ValueDensity" ] :=
  With[ { dags = Replace[ ArcheMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    With[ { value = If[ AssociationQ @ f, vertex |-> Lookup[ f, Key @ vertex, 0 ], f ],
            oneForm = MatchQ[ f, <| ( _DirectedEdge -> _ ) .. |> ] },
      { start = If[ oneForm, vertex |-> 0, value ],
        step = If[ oneForm,
          { tail, head } |-> Lookup[ f, Key @ DirectedEdge[ tail, head ], - Lookup[ f, Key @ DirectedEdge[ head, tail ], 0 ] ],
          { tail, head } |-> value @ head ] },
      KeySort @ Merge[
        Map[
          dag |-> With[ { inNbr = GroupBy[ EdgeList @ dag, Last -> First ] },
            { sums = Fold[
                { acc, v } |-> Append[ acc, v -> Replace[ Lookup[ inNbr, Key @ v, { } ], {
                    { } :> <| start @ v -> 1 |>,
                    us_ :> Merge[ Map[ u |-> With[ { s = step[ u, v ] }, KeyMap[ x |-> x + s, Lookup[ acc, Key @ u ] ] ], us ], Total ] } ] ],
                <| |>, TopologicalSort @ dag ] },
            Merge[ Lookup[ sums, Key /@ Pick[ VertexList @ dag, VertexOutDegree @ dag, 0 ] ], Total ] ],
          dags ],
        Total ] ] /;
      MatchQ[ dags, { ___Graph } ] && AllTrue[ dags, dag |-> AcyclicGraphQ @ dag && SubsetQ[ VertexList @ graph, VertexList @ dag ] ] ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph,
    ArcheIntegral[ f : Except[ <| ( _DirectedEdge -> _ ) .. |> | _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ], obj_ ],
    "ValueDensity" ] :=
  With[ { carrier = ArcheMeasurement[ graph, obj, "Graph" ] },
    With[ { support = ArcheMeasurement[ graph, obj, "VertexDensity" ] },
      <| Total[ If[ AssociationQ @ f, Lookup[ f, Key /@ Keys @ support, 0 ], f /@ Keys @ support ] ] -> 1 |> /; AssociationQ @ support ] /;
      ! MatchQ[ carrier, _Graph | { ___Graph } ] ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph,
    integral : ArcheIntegral[ Except[ _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ], _ ], "Value" ] :=
  With[ { density = ArcheMeasurement[ graph, integral, "ValueDensity" ] },
    Replace[ Keys @ density, { one_ } :> one ] /; AssociationQ @ density ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph,
    ArcheIntegral[ f : Except[ _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ],
      obj : Except[ ArcheSegment[ _, _, __ ] | ArcheArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] | ArcheCircle[ _, _, ___ ] ] ],
    "Mean" ] :=
  With[ { dags = Replace[ ArcheMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    With[ { members = ArcheMeasurement[ graph, obj, "Cardinality" ] },
      If[ MatchQ[ f, <| ( _DirectedEdge -> _ ) .. |> ],
        Total @ KeyValueMap[ { e, n } |-> n Lookup[ f, Key @ e, - Lookup[ f, Key @ Reverse @ e, 0 ] ], ArcheMeasurement[ graph, obj, "EdgeDensity" ] ],
        Total @ KeyValueMap[ { v, n } |-> n If[ AssociationQ @ f, Lookup[ f, Key @ v, 0 ], f @ v ], ArcheMeasurement[ graph, obj, "VertexDensity" ] ] ] / members /;
        members > 0 ] /;
      MatchQ[ dags, { ___Graph } ] && AllTrue[ dags, dag |-> AcyclicGraphQ @ dag && SubsetQ[ VertexList @ graph, VertexList @ dag ] ] ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph,
    integral : ArcheIntegral[ Except[ _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ], obj_ ], "Mean" ] :=
  With[ { carrier = ArcheMeasurement[ graph, obj, "Graph" ] },
    With[ { density = ArcheMeasurement[ graph, integral, "ValueDensity" ] },
      First @ Keys @ density /; AssociationQ @ density ] /;
      ! MatchQ[ carrier, _Graph | { ___Graph } ] ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph,
    ArcheIntegral[ Except[ _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ],
      obj : Except[ ArcheSegment[ _, _, __ ] | ArcheArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] | ArcheCircle[ _, _, ___ ] ] ],
    "Cardinality" ] :=
  With[ { dags = Replace[ ArcheMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    ArcheMeasurement[ graph, obj, "Cardinality" ] /;
      MatchQ[ dags, { ___Graph } ] && AllTrue[ dags, dag |-> AcyclicGraphQ @ dag && SubsetQ[ VertexList @ graph, VertexList @ dag ] ] ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph,
    ArcheIntegral[ Except[ _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ], obj_ ], "Cardinality" ] :=
  With[ { carrier = ArcheMeasurement[ graph, obj, "Graph" ] },
    With[ { support = ArcheMeasurement[ graph, obj, "VertexDensity" ] },
      1 /; AssociationQ @ support ] /;
      ! MatchQ[ carrier, _Graph | { ___Graph } ] ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph, ArcheIntegral[ form : <| ( _DirectedEdge -> _ ) ... |>, obj_ ], "Flux" ] /;
    ( DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || UndirectedGraphQ @ graph :=
  With[ { carrier = ArcheMeasurement[ graph, obj, "Graph" ] },
    With[ { support = ArcheMeasurement[ graph, obj, "VertexDensity" ] },
      With[ { inside = AssociationThread[ Keys @ support, 1 ] },
        Total @ Map[
          e |-> ( Lookup[ inside, Key @ Last @ e, 0 ] - Lookup[ inside, Key @ First @ e, 0 ] ) Lookup[ form, Key @ e, - Lookup[ form, Key @ Reverse @ e, 0 ] ],
          If[ UndirectedGraphQ @ graph, DirectedEdge @@@ EdgeList @ graph, EdgeList @ TransitiveReductionGraph @ graph ] ] ] /;
        AssociationQ @ support ] /;
      ! MatchQ[ carrier, _Graph | { ___Graph } ] ]

ArcheIntegral /: ArcheMeasurement[ graph_Graph, integral_ArcheIntegral, All ] :=
  With[ { readings = Select[ ArcheMeasurement[ graph, integral, { "Value", "ValueDensity", "Mean", "Cardinality", "Flux" } ],
      reading |-> Head @ reading =!= ArcheMeasurement ] },
    readings /; readings =!= <| |> ]
