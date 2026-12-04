Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: CausalTime :: CausalHeight *)

CausalHeight[ graph_Graph ] :=
  With[ { predecessors = GroupBy[ EdgeList @ graph, ( e |-> e[[ 2 ]] ) -> ( e |-> e[[ 1 ]] ) ] },
    KeyTake[
      Fold[
        { time, v } |-> Append[ time, v -> Max[ 0, 1 + Lookup[ time, Lookup[ predecessors, Key[ v ], { } ] ] ] ],
        <| |>,
        TopologicalSort @ graph ],
      VertexList @ graph ] ]

CausalHeightFoliation[ graph_Graph ] :=
  Values @ KeySort @ GroupBy[ Normal @ CausalHeight @ graph, Last -> First, Sort ]

ProtoAntichainQ[ graph_Graph, family_Association ] :=
  ProtoAntichainQ[ graph, Keys @ family ]

ProtoAntichainQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ProtoAntichainQ[ graph, # ] & ]

ProtoAntichainQ[ graph_Graph, vs_List ] :=
  AllTrue[ vs, VertexQ[ graph, # ] & ] && DuplicateFreeQ @ vs &&
    AllTrue[ vs, v |-> Intersection[ VertexOutComponent[ graph, { v } ], vs ] === { v } ]
