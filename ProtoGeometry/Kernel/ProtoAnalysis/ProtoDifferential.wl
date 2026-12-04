Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: ProtoAnalysis :: ProtoDifferential *)

ProtoDifferential /: ProtoMeasurement[ graph_Graph, ProtoDifferential[ head : _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ], "Function" ] :=
  With[ { form = ProtoMeasurement[ graph, head, "Function" ] },
    With[ { result = ProtoMeasurement[ graph, ProtoDifferential[ form ], "Function" ] },
      result /; AssociationQ @ result ] /; AssociationQ @ form ]

ProtoDifferential /: ProtoMeasurement[ graph_Graph,
    ProtoDifferential[ f : Except[ <| ( _DirectedEdge -> _ ) .. |> | _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ] ],
    "Function" ] /; ( DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || UndirectedGraphQ @ graph :=
  With[ { value = If[ AssociationQ @ f, vertex |-> Lookup[ f, Key @ vertex, 0 ], f ] },
    AssociationMap[ e |-> value @ Last @ e - value @ First @ e,
      If[ UndirectedGraphQ @ graph, DirectedEdge @@@ EdgeList @ graph, EdgeList @ TransitiveReductionGraph @ graph ] ] ]

ProtoDifferential /: ProtoMeasurement[ graph_Graph, differential_ProtoDifferential, All ] :=
  With[ { readings = ProtoMeasurement[ graph, differential, { "Function" } ] },
    readings /; AssociationQ @ First @ readings ]

ProtoCodifferential /: ProtoMeasurement[ graph_Graph, ProtoCodifferential[ head_ProtoDifferential ], "Function" ] :=
  With[ { form = ProtoMeasurement[ graph, head, "Function" ] },
    With[ { result = ProtoMeasurement[ graph, ProtoCodifferential[ form ], "Function" ] },
      result /; AssociationQ @ result ] /; AssociationQ @ form ]

ProtoCodifferential /: ProtoMeasurement[ graph_Graph, ProtoCodifferential[ form : <| ( _DirectedEdge -> _ ) ... |> ], "Function" ] /;
    ( DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || UndirectedGraphQ @ graph :=
  With[ { links = If[ UndirectedGraphQ @ graph, DirectedEdge @@@ EdgeList @ graph, EdgeList @ TransitiveReductionGraph @ graph ] },
    { value = edge |-> Lookup[ form, Key @ edge, - Lookup[ form, Key @ Reverse @ edge, 0 ] ],
      incoming = GroupBy[ links, Last ],
      outgoing = GroupBy[ links, First ] },
    AssociationMap[
      v |-> Total[ value /@ Lookup[ incoming, Key @ v, { } ] ] - Total[ value /@ Lookup[ outgoing, Key @ v, { } ] ],
      VertexList @ graph ] ]

ProtoCodifferential /: ProtoMeasurement[ graph_Graph, codifferential_ProtoCodifferential, All ] :=
  With[ { readings = ProtoMeasurement[ graph, codifferential, { "Function" } ] },
    readings /; AssociationQ @ First @ readings ]
