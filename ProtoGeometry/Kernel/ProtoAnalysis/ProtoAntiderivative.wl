Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: ProtoAnalysis :: ProtoAntiderivative *)

Options[ ProtoAntiderivative ] = { Method -> "Zeta", "Origin" -> Automatic, "Direction" -> "Past" }

Options[ ProtoDerivative ] = { Method -> "Zeta", "Origin" -> Automatic, "Direction" -> "Past" }

ProtoAntiderivative /: ProtoMeasurement[ graph_Graph,
    ProtoAntiderivative[ head : _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative, opts___ ], "Function" ] :=
  With[ { form = ProtoMeasurement[ graph, head, "Function" ] },
    With[ { result = ProtoMeasurement[ graph, ProtoAntiderivative[ form, opts ], "Function" ] },
      result /; AssociationQ @ result ] /; AssociationQ @ form ]

ProtoAntiderivative /: ProtoMeasurement[ graph_Graph,
    ProtoAntiderivative[ f : Except[ <| ( _DirectedEdge -> _ ) .. |> | _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ],
      opts : OptionsPattern[ ] ], "Function" ] /;
    SubsetQ[ First /@ Options @ ProtoAntiderivative, First /@ { opts } ] &&
    MatchQ[ OptionValue[ ProtoAntiderivative, { opts }, Method ],
      "Zeta" | "PathCount" | "BackwardRandomWalk" | "UniformChain" | "ForwardRandomWalk" | { "Weights", _Association } ] &&
    MatchQ[ OptionValue[ ProtoAntiderivative, { opts }, "Direction" ], "Past" | "Future" ] &&
    With[ { origin = OptionValue[ ProtoAntiderivative, { opts }, "Origin" ] },
      ( origin === Automatic && DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || ( UndirectedGraphQ @ graph && VertexQ[ graph, origin ] ) ] :=
  With[ { method = OptionValue[ ProtoAntiderivative, { opts }, Method ],
          origin = OptionValue[ ProtoAntiderivative, { opts }, "Origin" ],
          value = If[ AssociationQ @ f, vertex |-> Lookup[ f, Key @ vertex, 0 ], f ] },
    { hasse = If[ origin === Automatic, TransitiveReductionGraph @ graph, SprayGraph[ graph, origin ] ] },
    { order = If[ OptionValue[ ProtoAntiderivative, { opts }, "Direction" ] === "Future", ReverseGraph @ hasse, hasse ] },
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

ProtoAntiderivative /: ProtoMeasurement[ graph_Graph,
    ProtoAntiderivative[ Except[ <| ( _DirectedEdge -> _ ) .. |> | _ProtoDifferential ], opts : OptionsPattern[ ] ], "Kernel" ] :=
  With[ { zero = ProtoMeasurement[ graph, ProtoAntiderivative[ <| |>, opts ], "Function" ] },
    Association @ Catenate @ Map[
      u |-> KeyValueMap[ { v, k } |-> { u, v } -> k,
        DeleteCases[ ProtoMeasurement[ graph, ProtoAntiderivative[ <| u -> 1 |>, opts ], "Function" ], _?PossibleZeroQ ] ],
      Keys @ zero ] /; AssociationQ @ zero ]

ProtoAntiderivative /: ProtoMeasurement[ graph_Graph, antiderivative_ProtoAntiderivative, All ] :=
  With[ { readings = ProtoMeasurement[ graph, antiderivative, { "Function", "Kernel" } ] },
    readings /; AllTrue[ readings, AssociationQ ] ]

ProtoDerivative /: ProtoMeasurement[ graph_Graph,
    ProtoDerivative[ head : _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative, opts___ ], "Function" ] :=
  With[ { form = ProtoMeasurement[ graph, head, "Function" ] },
    With[ { result = ProtoMeasurement[ graph, ProtoDerivative[ form, opts ], "Function" ] },
      result /; AssociationQ @ result ] /; AssociationQ @ form ]

ProtoDerivative /: ProtoMeasurement[ graph_Graph,
    ProtoDerivative[ f : Except[ <| ( _DirectedEdge -> _ ) .. |> | _ProtoDifferential | _ProtoCodifferential | _ProtoAntiderivative | _ProtoDerivative ],
      opts : OptionsPattern[ ] ], "Function" ] /;
    SubsetQ[ First /@ Options @ ProtoDerivative, First /@ { opts } ] &&
    MatchQ[ OptionValue[ ProtoDerivative, { opts }, Method ],
      "Zeta" | "PathCount" | "BackwardRandomWalk" | "UniformChain" | "ForwardRandomWalk" | { "Weights", _Association } ] &&
    MatchQ[ OptionValue[ ProtoDerivative, { opts }, "Direction" ], "Past" | "Future" ] &&
    With[ { origin = OptionValue[ ProtoDerivative, { opts }, "Origin" ] },
      ( origin === Automatic && DirectedGraphQ @ graph && AcyclicGraphQ @ graph ) || ( UndirectedGraphQ @ graph && VertexQ[ graph, origin ] ) ] :=
  With[ { method = OptionValue[ ProtoDerivative, { opts }, Method ],
          origin = OptionValue[ ProtoDerivative, { opts }, "Origin" ],
          value = If[ AssociationQ @ f, vertex |-> Lookup[ f, Key @ vertex, 0 ], f ] },
    { hasse = If[ origin === Automatic, TransitiveReductionGraph @ graph, SprayGraph[ graph, origin ] ] },
    { order = If[ OptionValue[ ProtoDerivative, { opts }, "Direction" ] === "Future", ReverseGraph @ hasse, hasse ] },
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

ProtoDerivative /: ProtoMeasurement[ graph_Graph,
    ProtoDerivative[ Except[ <| ( _DirectedEdge -> _ ) .. |> | _ProtoDifferential ], opts : OptionsPattern[ ] ], "Kernel" ] :=
  With[ { zero = ProtoMeasurement[ graph, ProtoDerivative[ <| |>, opts ], "Function" ] },
    Association @ Catenate @ Map[
      u |-> KeyValueMap[ { v, k } |-> { u, v } -> k,
        DeleteCases[ ProtoMeasurement[ graph, ProtoDerivative[ <| u -> 1 |>, opts ], "Function" ], _?PossibleZeroQ ] ],
      Keys @ zero ] /; AssociationQ @ zero ]

ProtoDerivative /: ProtoMeasurement[ graph_Graph, derivative_ProtoDerivative, All ] :=
  With[ { readings = ProtoMeasurement[ graph, derivative, { "Function", "Kernel" } ] },
    readings /; AllTrue[ readings, AssociationQ ] ]
