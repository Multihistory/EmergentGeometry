Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: ArcheAnalysis :: ArcheAntiderivative *)

Options[ ArcheAntiderivative ] = { Method -> "Zeta", "Origin" -> Automatic, "Direction" -> "Past" }

Options[ ArcheDerivative ] = { Method -> "Zeta", "Origin" -> Automatic, "Direction" -> "Past" }

ArcheAntiderivative /: ArcheMeasurement[ graph_Graph,
    ArcheAntiderivative[ head : _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative, opts___ ], "Function" ] :=
  With[ { form = ArcheMeasurement[ graph, head, "Function" ] },
    With[ { result = ArcheMeasurement[ graph, ArcheAntiderivative[ form, opts ], "Function" ] },
      result /; AssociationQ @ result ] /; AssociationQ @ form ]

ArcheAntiderivative /: ArcheMeasurement[ graph_Graph,
    ArcheAntiderivative[ f : Except[ <| ( _DirectedEdge -> _ ) .. |> | _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ],
      opts : OptionsPattern[ ] ], "Function" ] /;
    SubsetQ[ First /@ Options @ ArcheAntiderivative, First /@ { opts } ] &&
    MatchQ[ OptionValue[ ArcheAntiderivative, { opts }, Method ],
      "Zeta" | "PathCount" | "BackwardRandomWalk" | "UniformChain" | "ForwardRandomWalk" | { "Weights", _Association } ] &&
    MatchQ[ OptionValue[ ArcheAntiderivative, { opts }, "Direction" ], "Past" | "Future" ] &&
    With[ { origin = OptionValue[ ArcheAntiderivative, { opts }, "Origin" ] },
      ( origin === Automatic && DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || ( UndirectedGraphQ @ graph && VertexQ[ graph, origin ] ) ] :=
  With[ { method = OptionValue[ ArcheAntiderivative, { opts }, Method ],
          origin = OptionValue[ ArcheAntiderivative, { opts }, "Origin" ],
          value = If[ AssociationQ @ f, vertex |-> Lookup[ f, Key @ vertex, 0 ], f ] },
    { hasse = If[ origin === Automatic, TransitiveReductionGraph @ graph, SprayGraph[ graph, origin ] ] },
    { order = If[ OptionValue[ ArcheAntiderivative, { opts }, "Direction" ] === "Future", ReverseGraph @ hasse, hasse ] },
    { inNbr = GroupBy[ EdgeList @ order, Last -> First ],
      outNbr = GroupBy[ EdgeList @ order, First -> Last ],
      vertices = Select[ VertexList @ graph, v |-> VertexQ[ order, v ] ] },
    KeyTake[
      If[ method === "Zeta",
        AssociationMap[ v |-> Total[ value /@ VertexInComponent[ order, { v } ] ], vertices ],
        With[ { weight = Replace[ method, {
              "PathCount" -> ( { tail, head } |-> 1 ),
              "BackwardRandomWalk" -> ( { tail, head } |-> 1 / Length @ Lookup[ inNbr, Key @ head ] ),
              "ForwardRandomWalk" -> ( { tail, head } |-> 1 / Length @ Lookup[ outNbr, Key @ tail ] ),
              "UniformChain" :> With[ { chains = Fold[
                    { counts, v } |-> Append[ counts, v -> Replace[ Lookup[ inNbr, Key @ v, { } ], { { } -> 1, us_ :> Total @ Lookup[ counts, Key /@ us ] } ] ],
                    <| |>, TopologicalSort @ order ] },
                { tail, head } |-> Lookup[ chains, Key @ tail ] / Lookup[ chains, Key @ head ] ],
              { "Weights", w_ } :> ( { tail, head } |-> Lookup[ w, Key @ DirectedEdge[ tail, head ], Lookup[ w, Key @ DirectedEdge[ head, tail ], 0 ] ] ) } ] },
          Fold[
            { integral, v } |-> Append[ integral,
              v -> value @ v + Total[ ( u |-> weight[ u, v ] Lookup[ integral, Key @ u ] ) /@ Lookup[ inNbr, Key @ v, { } ] ] ],
            <| |>, TopologicalSort @ order ] ] ],
      vertices ] ]

ArcheAntiderivative /: ArcheMeasurement[ graph_Graph,
    ArcheAntiderivative[ Except[ <| ( _DirectedEdge -> _ ) .. |> | _ArcheDifferential ], opts : OptionsPattern[ ] ], "Kernel" ] :=
  With[ { zero = ArcheMeasurement[ graph, ArcheAntiderivative[ <| |>, opts ], "Function" ] },
    Association @ Catenate @ Map[
      u |-> KeyValueMap[ { v, k } |-> { u, v } -> k,
        DeleteCases[ ArcheMeasurement[ graph, ArcheAntiderivative[ <| u -> 1 |>, opts ], "Function" ], _?PossibleZeroQ ] ],
      Keys @ zero ] /; AssociationQ @ zero ]

ArcheAntiderivative /: ArcheMeasurement[ graph_Graph, antiderivative_ArcheAntiderivative, All ] :=
  With[ { readings = ArcheMeasurement[ graph, antiderivative, { "Function", "Kernel" } ] },
    readings /; AllTrue[ readings, AssociationQ ] ]

ArcheDerivative /: ArcheMeasurement[ graph_Graph,
    ArcheDerivative[ head : _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative, opts___ ], "Function" ] :=
  With[ { form = ArcheMeasurement[ graph, head, "Function" ] },
    With[ { result = ArcheMeasurement[ graph, ArcheDerivative[ form, opts ], "Function" ] },
      result /; AssociationQ @ result ] /; AssociationQ @ form ]

ArcheDerivative /: ArcheMeasurement[ graph_Graph,
    ArcheDerivative[ f : Except[ <| ( _DirectedEdge -> _ ) .. |> | _ArcheDifferential | _ArcheCodifferential | _ArcheAntiderivative | _ArcheDerivative ],
      opts : OptionsPattern[ ] ], "Function" ] /;
    SubsetQ[ First /@ Options @ ArcheDerivative, First /@ { opts } ] &&
    MatchQ[ OptionValue[ ArcheDerivative, { opts }, Method ],
      "Zeta" | "PathCount" | "BackwardRandomWalk" | "UniformChain" | "ForwardRandomWalk" | { "Weights", _Association } ] &&
    MatchQ[ OptionValue[ ArcheDerivative, { opts }, "Direction" ], "Past" | "Future" ] &&
    With[ { origin = OptionValue[ ArcheDerivative, { opts }, "Origin" ] },
      ( origin === Automatic && DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || ( UndirectedGraphQ @ graph && VertexQ[ graph, origin ] ) ] :=
  With[ { method = OptionValue[ ArcheDerivative, { opts }, Method ],
          origin = OptionValue[ ArcheDerivative, { opts }, "Origin" ],
          value = If[ AssociationQ @ f, vertex |-> Lookup[ f, Key @ vertex, 0 ], f ] },
    { hasse = If[ origin === Automatic, TransitiveReductionGraph @ graph, SprayGraph[ graph, origin ] ] },
    { order = If[ OptionValue[ ArcheDerivative, { opts }, "Direction" ] === "Future", ReverseGraph @ hasse, hasse ] },
    { inNbr = GroupBy[ EdgeList @ order, Last -> First ],
      outNbr = GroupBy[ EdgeList @ order, First -> Last ],
      vertices = Select[ VertexList @ graph, v |-> VertexQ[ order, v ] ] },
    KeyTake[
      If[ method === "Zeta",
        Fold[
          { derivative, v } |-> Append[ derivative,
            v -> value @ v - Total @ Lookup[ derivative, Key /@ VertexInComponent[ order, Lookup[ inNbr, Key @ v, { } ] ] ] ],
          <| |>, TopologicalSort @ order ],
        With[ { weight = Replace[ method, {
              "PathCount" -> ( { tail, head } |-> 1 ),
              "BackwardRandomWalk" -> ( { tail, head } |-> 1 / Length @ Lookup[ inNbr, Key @ head ] ),
              "ForwardRandomWalk" -> ( { tail, head } |-> 1 / Length @ Lookup[ outNbr, Key @ tail ] ),
              "UniformChain" :> With[ { chains = Fold[
                    { counts, v } |-> Append[ counts, v -> Replace[ Lookup[ inNbr, Key @ v, { } ], { { } -> 1, us_ :> Total @ Lookup[ counts, Key /@ us ] } ] ],
                    <| |>, TopologicalSort @ order ] },
                { tail, head } |-> Lookup[ chains, Key @ tail ] / Lookup[ chains, Key @ head ] ],
              { "Weights", w_ } :> ( { tail, head } |-> Lookup[ w, Key @ DirectedEdge[ tail, head ], Lookup[ w, Key @ DirectedEdge[ head, tail ], 0 ] ] ) } ] },
          AssociationMap[
            v |-> value @ v - Total[ ( u |-> weight[ u, v ] value @ u ) /@ Lookup[ inNbr, Key @ v, { } ] ],
            vertices ] ] ],
      vertices ] ]

ArcheDerivative /: ArcheMeasurement[ graph_Graph,
    ArcheDerivative[ Except[ <| ( _DirectedEdge -> _ ) .. |> | _ArcheDifferential ], opts : OptionsPattern[ ] ], "Kernel" ] :=
  With[ { zero = ArcheMeasurement[ graph, ArcheDerivative[ <| |>, opts ], "Function" ] },
    Association @ Catenate @ Map[
      u |-> KeyValueMap[ { v, k } |-> { u, v } -> k,
        DeleteCases[ ArcheMeasurement[ graph, ArcheDerivative[ <| u -> 1 |>, opts ], "Function" ], _?PossibleZeroQ ] ],
      Keys @ zero ] /; AssociationQ @ zero ]

ArcheDerivative /: ArcheMeasurement[ graph_Graph, derivative_ArcheDerivative, All ] :=
  With[ { readings = ArcheMeasurement[ graph, derivative, { "Function", "Kernel" } ] },
    readings /; AllTrue[ readings, AssociationQ ] ]
