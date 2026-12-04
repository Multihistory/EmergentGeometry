Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: ArcheAnalysis :: ArcheDifferential *)

ArcheDifferential /: ArcheMeasurement[ graph_Graph, ArcheDifferential[ head : _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ], "Function" ] :=
  With[ { form = ArcheMeasurement[ graph, head, "Function" ] },
    With[ { result = ArcheMeasurement[ graph, ArcheDifferential[ form ], "Function" ] },
      result /; AssociationQ @ result ] /; AssociationQ @ form ]

ArcheDifferential /: ArcheMeasurement[ graph_Graph,
    ArcheDifferential[ f : Except[ <| ( _DirectedEdge -> _ ) .. |> | _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ] ],
    "Function" ] /; ( DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || UndirectedGraphQ @ graph :=
  With[ { value = If[ AssociationQ @ f, vertex |-> Lookup[ f, Key @ vertex, 0 ], f ] },
    AssociationMap[ e |-> value @ Last @ e - value @ First @ e,
      If[ UndirectedGraphQ @ graph, DirectedEdge @@@ EdgeList @ graph, EdgeList @ TransitiveReductionGraph @ graph ] ] ]

ArcheDifferential /: ArcheMeasurement[ graph_Graph, differential_ArcheDifferential, All ] :=
  With[ { readings = ArcheMeasurement[ graph, differential, { "Function" } ] },
    readings /; AssociationQ @ First @ readings ]

ArcheCodifferential /: ArcheMeasurement[ graph_Graph, ArcheCodifferential[ head_ArcheDifferential ], "Function" ] :=
  With[ { form = ArcheMeasurement[ graph, head, "Function" ] },
    With[ { result = ArcheMeasurement[ graph, ArcheCodifferential[ form ], "Function" ] },
      result /; AssociationQ @ result ] /; AssociationQ @ form ]

ArcheCodifferential /: ArcheMeasurement[ graph_Graph, ArcheCodifferential[ form : <| ( _DirectedEdge -> _ ) ... |> ], "Function" ] /;
    ( DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || UndirectedGraphQ @ graph :=
  With[ { links = If[ UndirectedGraphQ @ graph, DirectedEdge @@@ EdgeList @ graph, EdgeList @ TransitiveReductionGraph @ graph ] },
    { value = edge |-> Lookup[ form, Key @ edge, - Lookup[ form, Key @ Reverse @ edge, 0 ] ],
      incoming = GroupBy[ links, Last ],
      outgoing = GroupBy[ links, First ] },
    AssociationMap[
      v |-> Total[ value /@ Lookup[ incoming, Key @ v, { } ] ] - Total[ value /@ Lookup[ outgoing, Key @ v, { } ] ],
      VertexList @ graph ] ]

ArcheCodifferential /: ArcheMeasurement[ graph_Graph, codifferential_ArcheCodifferential, All ] :=
  With[ { readings = ArcheMeasurement[ graph, codifferential, { "Function" } ] },
    readings /; AssociationQ @ First @ readings ]
