Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: CausalTime :: CausalHeight *)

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

ArcheAntichainQ[ graph_Graph, family_Association ] :=
  ArcheAntichainQ[ graph, Keys @ family ]

ArcheAntichainQ[ graph_Graph, sets : { __List } ] /; ! AllTrue[ sets, VertexQ[ graph, # ] & ] :=
  AllTrue[ sets, ArcheAntichainQ[ graph, # ] & ]

ArcheAntichainQ[ graph_Graph, vs_List ] :=
  AllTrue[ vs, VertexQ[ graph, # ] & ] && DuplicateFreeQ @ vs &&
    AllTrue[ vs, v |-> Intersection[ VertexOutComponent[ graph, { v } ], vs ] === { v } ]
