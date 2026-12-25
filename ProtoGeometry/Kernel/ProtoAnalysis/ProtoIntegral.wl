Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: ProtoAnalysis :: ProtoIntegral *)

ProtoIntegral /: ProtoMeasurement[ graph_Graph,
    ProtoIntegral[ head : _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative, obj_ ],
    property : "Value" | "ValueDensity" | "Mean" | "Cardinality" | "Flux" ] :=
  With[ { form = ProtoMeasurement[ graph, head, "Function" ] },
    With[ { result = ProtoMeasurement[ graph, ProtoIntegral[ form, obj ], property ] },
      result /; Head @ result =!= ProtoMeasurement ] /; AssociationQ @ form ]

ProtoIntegral /: ProtoMeasurement[ graph_Graph,
    ProtoIntegral[ f : Except[ _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ],
      obj : Except[ ProtoSegment[ _, _, __ ] | ProtoArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] | ProtoCircle[ _, _, ___ ] ] ],
    "ValueDensity" ] :=
  With[ { dags = Replace[ ProtoMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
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

ProtoIntegral /: ProtoMeasurement[ graph_Graph,
    ProtoIntegral[ f : Except[ <| ( _DirectedEdge -> _ ) .. |> | _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ], obj_ ],
    "ValueDensity" ] :=
  With[ { carrier = ProtoMeasurement[ graph, obj, "Graph" ] },
    With[ { density = ProtoMeasurement[ graph, obj, "VertexDensity" ] },
      With[ { support = protoDensitySupport[ density ] },
        <| Total[ If[ AssociationQ @ f, Lookup[ f, Key /@ support, 0 ], f /@ support ] ] -> 1 |> ] /; AssociationQ @ density ] /;
      ! MatchQ[ carrier, _Graph | { ___Graph } ] ]

ProtoIntegral /: ProtoMeasurement[ graph_Graph,
    integral : ProtoIntegral[ Except[ _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ], _ ], "Value" ] :=
  With[ { density = ProtoMeasurement[ graph, integral, "ValueDensity" ] },
    Replace[ Keys @ density, { one_ } :> one ] /; AssociationQ @ density ]

ProtoIntegral /: ProtoMeasurement[ graph_Graph,
    ProtoIntegral[ f : Except[ _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ],
      obj : Except[ ProtoSegment[ _, _, __ ] | ProtoArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] | ProtoCircle[ _, _, ___ ] ] ],
    "Mean" ] :=
  With[ { dags = Replace[ ProtoMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    With[ { members = ProtoMeasurement[ graph, obj, "Cardinality" ] },
      If[ MatchQ[ f, <| ( _DirectedEdge -> _ ) .. |> ],
        Total @ KeyValueMap[ { e, n } |-> n Lookup[ f, Key @ e, - Lookup[ f, Key @ Reverse @ e, 0 ] ], ProtoMeasurement[ graph, obj, "EdgeDensity" ] ],
        Total @ KeyValueMap[ { v, n } |-> n If[ AssociationQ @ f, Lookup[ f, Key @ v, 0 ], f @ v ], ProtoMeasurement[ graph, obj, "VertexDensity" ] ] ] / members /;
        members > 0 ] /;
      MatchQ[ dags, { ___Graph } ] && AllTrue[ dags, dag |-> AcyclicGraphQ @ dag && SubsetQ[ VertexList @ graph, VertexList @ dag ] ] ]

ProtoIntegral /: ProtoMeasurement[ graph_Graph,
    integral : ProtoIntegral[ Except[ _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ], obj_ ], "Mean" ] :=
  With[ { carrier = ProtoMeasurement[ graph, obj, "Graph" ] },
    With[ { density = ProtoMeasurement[ graph, integral, "ValueDensity" ] },
      First @ Keys @ density /; AssociationQ @ density ] /;
      ! MatchQ[ carrier, _Graph | { ___Graph } ] ]

ProtoIntegral /: ProtoMeasurement[ graph_Graph,
    ProtoIntegral[ Except[ _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ],
      obj : Except[ ProtoSegment[ _, _, __ ] | ProtoArc[ _, { _, _, __ } | { p_, p_ } | { _ }, ___ ] | ProtoCircle[ _, _, ___ ] ] ],
    "Cardinality" ] :=
  With[ { dags = Replace[ ProtoMeasurement[ graph, obj, "Graph" ], dag_Graph :> { dag } ] },
    ProtoMeasurement[ graph, obj, "Cardinality" ] /;
      MatchQ[ dags, { ___Graph } ] && AllTrue[ dags, dag |-> AcyclicGraphQ @ dag && SubsetQ[ VertexList @ graph, VertexList @ dag ] ] ]

ProtoIntegral /: ProtoMeasurement[ graph_Graph,
    ProtoIntegral[ Except[ _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ], obj_ ], "Cardinality" ] :=
  With[ { carrier = ProtoMeasurement[ graph, obj, "Graph" ] },
    With[ { support = ProtoMeasurement[ graph, obj, "VertexDensity" ] },
      1 /; AssociationQ @ support ] /;
      ! MatchQ[ carrier, _Graph | { ___Graph } ] ]

ProtoIntegral /: ProtoMeasurement[ graph_Graph, ProtoIntegral[ form : <| ( _DirectedEdge -> _ ) ... |>, obj_ ], "Flux" ] /;
    ( DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || UndirectedGraphQ @ graph :=
  With[ { carrier = ProtoMeasurement[ graph, obj, "Graph" ] },
    With[ { density = ProtoMeasurement[ graph, obj, "VertexDensity" ] },
      With[ { inside = AssociationThread[ protoDensitySupport[ density ], 1 ] },
        Total @ Map[
          e |-> ( Lookup[ inside, Key @ Last @ e, 0 ] - Lookup[ inside, Key @ First @ e, 0 ] ) Lookup[ form, Key @ e, - Lookup[ form, Key @ Reverse @ e, 0 ] ],
          If[ UndirectedGraphQ @ graph, DirectedEdge @@@ EdgeList @ graph, EdgeList @ TransitiveReductionGraph @ graph ] ] ] /;
        AssociationQ @ density ] /;
      ! MatchQ[ carrier, _Graph | { ___Graph } ] ]

ProtoIntegral /: ProtoMeasurement[ graph_Graph, integral_ProtoIntegral, All ] :=
  With[ { readings = Select[ ProtoMeasurement[ graph, integral, { "Value", "ValueDensity", "Mean", "Cardinality", "Flux" } ],
      reading |-> Head @ reading =!= ProtoMeasurement ] },
    readings /; readings =!= <| |> ]
