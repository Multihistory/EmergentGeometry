BeginTestSection["ProtoWalk"]

(* the generic class: no cusp, no third visit, no self-tangency *)
genericRules = { { "Simple", "Window" -> 2 }, ( w |-> Count[ w, Last @ w ] <= 2 && WalkSingularities[ w ][ "SelfTangencies" ] === { } ) };

walkGraph       = walk |-> PathGraph[ MapIndexed[ { First @ #2, #1 } &, walk ], DirectedEdges -> True ];
closedWalkGraph = walk |-> With[ { core = MapIndexed[ { First @ #2, #1 } &, If[ Length[ walk ] >= 2 && First @ walk === Last @ walk, Most @ walk, walk ] ] },
  Graph[ core, DirectedEdge @@@ Partition[ core, 2, 1, 1 ] ] ];
walkSeq[ w_Graph ] := Last /@ VertexList[ w ]
(* count-less returns ONE walk graph and a bounded count a List of them, so the
   sequence reader takes either shape *)
walkSeqs[ w_Graph ] := { walkSeq @ w }
walkSeqs[ ws_List ] := walkSeq /@ ws
(* an endpoint is a stopping condition: each walk stops at its first arrival
   at q, and the walks that end there are a Select *)
stopAt[ q_ ] := "StoppingCondition" -> ( Last[ # ] === q & )
endingAt[ ws_List, q_ ] := Select[ ws, Last @ Last @ VertexList @ # === q & ]

(* ===================== The walk shape ===================== *)

(* a walk is a directed path graph on position pairs {i, v}: its edge count is
   the length, Last /@ VertexList its vertex sequence, and every walk of the
   class comes back as one such graph *)
VerificationTest[
  With[ { ws = endingAt[ RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, UpTo[ 4 ], All, stopAt[ 9 ], Properties -> { "Simple" } ], 9 ] },
    { MatchQ[ ws, { __Graph } ],
      AllTrue[ ws, PathGraphQ[ # ] && DirectedGraphQ[ # ] && AcyclicGraphQ[ # ] & ],
      AllTrue[ ws, First /@ VertexList[ # ] === Range @ VertexCount @ # & ],
      Union[ EdgeCount /@ ws ],
      Sort @ walkSeqs @ ws === Sort @ FindPath[ GridGraph[ { 3, 3 } ], 1, 9, 4, All ] } ],
  { True, True, True, { 4 }, True },
  TestID -> "walk-is-a-path-graph-on-position-pairs"
]

(* a walk that revisits is still a path graph, since positions never repeat *)
VerificationTest[
  With[ { w = walkGraph @ { 1, 2, 1, 2, 3 } },
    { PathGraphQ @ w, VertexCount @ w, EdgeCount @ w, walkSeq @ w } ],
  { True, 5, 4, { 1, 2, 1, 2, 3 } },
  TestID -> "walk-graph-revisits-keep-positions"
]

(* a closed walk is a directed cycle on its core; the constant loop is one
   vertex with a self-loop *)
VerificationTest[
  With[ { c = closedWalkGraph @ { 1, 2, 3, 1 }, k = closedWalkGraph @ { 7 } },
    { AcyclicGraphQ @ c, VertexCount @ c, EdgeCount @ c, walkSeq @ c, LoopFreeGraphQ @ k, walkSeq @ k } ],
  { False, 3, 3, { 1, 2, 3 }, False, { 7 } },
  TestID -> "closed-walk-is-a-cycle-graph"
]

(* the bundle of two walks is their GraphUnion, a DAG layered by position *)
VerificationTest[
  With[ { u = GraphUnion[ walkGraph @ { 1, 2, 3 }, walkGraph @ { 1, 4, 3 } ] },
    { AcyclicGraphQ @ u, VertexCount @ u, EdgeCount @ u } ],
  { True, 4, 4 },
  TestID -> "walk-bundle-is-GraphUnion"
]

(* the predicates read a walk graph and a vertex list alike *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], w = { 2, 5, 4, 7, 8, 5, 6 } },
    { ProtoWalkQ[ g, walkGraph @ w ],
      ProtoGenericQ[ g, walkGraph @ w ] === ProtoGenericQ[ g, w ],
      WalkSingularities[ walkGraph @ w ] === WalkSingularities[ w ],
      ProtoGeodesicQ[ g, walkGraph @ { 1, 2, 3 } ] } ],
  { True, True, True, True },
  TestID -> "walk-graph-reads-as-its-vertex-list"
]

(* a bare integer is no budget, so the call stays unevaluated; the budget is UpTo[k] *)
VerificationTest[
  { MatchQ[ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, 2, All, Properties -> { "Simple" } ], _RandomProtoWalk ],
    walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, UpTo[ 2 ], All, Properties -> { "Simple" } ] },
  { True, { { 1, 2, 3 } } },
  TestID -> "RandomProtoWalk-bare-integer-is-no-budget"
]

(* ===================== RandomProtoWalk ===================== *)

(* a vertex is the one-vertex germ, grown until stuck; on the path graph the
   one maximal simple walk from 1 is the full path *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, Properties -> { "Simple" } ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoWalk-pointed-default-witness"
]

(* growth stops at the budget: kspec counts edges *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, UpTo[ 2 ], All, Properties -> { "Simple" } ],
  { { 1, 2, 3 } },
  TestID -> "RandomProtoWalk-pointed-budget"
]

(* from an interior vertex the maximal simple walks run both ways *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 3, Infinity, All, Properties -> { "Simple" } ],
  Sort[ { { 3, 2, 1 }, { 3, 4, 5 } } ],
  TestID -> "RandomProtoWalk-pointed-maximal-both-ways"
]

VerificationTest[
  Sort @ walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], <| 1 -> 1, 2 -> 1 |>, UpTo[ 3 ], All, Properties -> { "Simple" } ],
  Sort[ { { 1, 2, 3, 4 }, { 2, 1 }, { 2, 3, 4, 5 } } ],
  TestID -> "RandomProtoWalk-pointed-multi-source-spread"
]

(* the vertex and the one-vertex walk are the same germ: they agree on every
   budget and count *)
VerificationTest[
  { RandomProtoWalk[ CycleGraph[ 6 ], { 1 }, UpTo[ 4 ], All, Properties -> { "Simple" },
      "NextVertexFunction" -> Identity ] === RandomProtoWalk[ CycleGraph[ 6 ], 1, UpTo[ 4 ], All,
      Properties -> { "Simple" }, "NextVertexFunction" -> Identity ],
    RandomProtoWalk[ GridGraph[ { 3, 3 } ], { 5 }, { 2 }, 3, Properties -> { "Simple" },
      "NextVertexFunction" -> Identity ] === RandomProtoWalk[ GridGraph[ { 3, 3 } ], 5, { 2 }, 3,
        Properties -> { "Simple" }, "NextVertexFunction" -> Identity ],
    RandomProtoWalk[ GridGraph[ { 4, 4 } ], { 6 }, Properties -> { "Simple" }, "NextVertexFunction" -> Identity ] ===
      RandomProtoWalk[ GridGraph[ { 4, 4 } ], 6, Properties -> { "Simple" }, "NextVertexFunction" -> Identity ] },
  { True, True, True },
  TestID -> "RandomProtoWalk-one-vertex-germ-is-the-point"
]

(* under "BothSides" a germ grows at both ends, the budget counted per side:
   from the corner edge {1, 2} of the 4-by-4 grid *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoWalk[ GridGraph[ { 4, 4 } ], { 1, 2 }, UpTo[ 2 ], All, Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  Sort[ { { 6, 5, 1, 2, 3, 4 }, { 6, 5, 1, 2, 3, 7 }, { 9, 5, 1, 2, 3, 4 }, { 9, 5, 1, 2, 3, 7 },
    { 9, 5, 1, 2, 6, 7 }, { 9, 5, 1, 2, 6, 10 }, { 1, 2, 6, 5 } } ],
  TestID -> "RandomProtoWalk-walk-germ-grows-both-sides"
]

(* a germ is a vertex before it is a vertex list: on the list-labelled square
   torus the vertex {1, 1} is one point, not the walk 1, 1, and a list of such
   vertices is a walk *)
VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareTorusGraph", "Small" ] },
    { ws = RandomProtoWalk[ g, { 1, 1 }, UpTo[ 2 ], All, Properties -> { "Simple" } ],
      reps = RandomProtoGeodesic[ g, ProtoGeodesic[ { { 1, 1 }, { 2, 1 } }, 2 ], 2 ] },
    { Length @ ws, ws === RandomProtoWalk[ g, { { 1, 1 } }, UpTo[ 2 ], All, Properties -> { "Simple" } ],
      AllTrue[ walkSeqs @ ws, First[ # ] === { 1, 1 } & ],
      Length @ RandomProtoGeodesic[ g, { 1, 1 }, 2, UpTo[ 2 ], All ],
      Length @ reps,
      AllTrue[ reps, w |-> ProtoGeodesicQ[ g, w, 2 ] && SequenceCount[ w, { { 1, 1 }, { 2, 1 } } ] === 1 ] } ],
  { 12, True, True, 12, 2, True },
  TestID -> "RandomProtoWalk-list-labelled-vertex-is-one-point"
]

(* an endpoint is a stopping condition: each walk stops at its first arrival
   at q, and the walks ending at q are a Select *)
VerificationTest[
  walkSeqs @ endingAt[ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, Infinity, All, stopAt[ 5 ], Properties -> { "Simple" } ], 5 ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoWalk-endpoint-is-a-stopping-condition"
]

(* corner to corner on the 4-by-4 grid: the arrivals are the simple paths of
   FindPath under "Simple", and 800 generic walks, each visiting the endpoint
   once, under no cusp, no third visit and no self-tangency; a vertex visited at
   most twice bounds a walk on 16 vertices by 31 edges *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { simple  = endingAt[ RandomProtoWalk[ g, 1, Infinity, All, stopAt[ 16 ], Properties -> { "Simple" } ], 16 ],
      generic = endingAt[ RandomProtoWalk[ g, 1, UpTo[ 31 ], All, stopAt[ 16 ], Properties -> genericRules ], 16 ] },
    { Sort @ walkSeqs @ simple === Sort @ FindPath[ g, 1, 16, Infinity, All ],
      Length @ generic,
      AllTrue[ walkSeqs @ generic, w |-> ProtoGenericQ[ g, w ] && Count[ w, 16 ] === 1 ] } ],
  { True, 800, True },
  TestID -> "RandomProtoWalk-endpoint-spelling-simple-and-generic"
]

VerificationTest[
  Length @ endingAt[ RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, UpTo[ 4 ], All, stopAt[ 9 ], Properties -> { "Simple" } ], 9 ],
  Length @ FindPath[ GridGraph[ { 3, 3 } ], 1, 9, 4, All ],
  TestID -> "RandomProtoWalk-All-matches-Wolfram-FindPath"
]

VerificationTest[
  MatchQ[
    RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, UpTo[ 4 ], All, Properties -> { "Simple" } ],
    { __Graph } ],
  True,
  TestID -> "RandomProtoWalk-output-shape"
]

VerificationTest[
  AllTrue[
    walkSeqs @ RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, UpTo[ 4 ], All, Properties -> { "Simple" } ],
    p |-> ProtoWalkQ[ GridGraph[ { 3, 3 } ], p ] ],
  True,
  TestID -> "RandomProtoWalk-all-paths-pass-ProtoWalkQ"
]

VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, { 4 }, 1, Properties -> { "Simple" } ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoWalk-exact-length-spec"
]

(* "Simple" is FindPath's class exactly, at every length *)
VerificationTest[
  Length @ endingAt[ RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, { 4, 6 }, All, stopAt[ 9 ], Properties -> { "Simple" } ], 9 ],
  Length @ FindPath[ GridGraph[ { 3, 3 } ], 1, 9, { 4, 6 }, All ],
  TestID -> "RandomProtoWalk-range-length-spec"
]

(* the crossing count is an invariant, never a class option: the exhaustive
   spelling filters the cusp-free class {"Simple", "Window" -> 2} -- on CycleGraph[4]
   every non-backtracking walk is a pure rotation, so the length-6 walks
   1 -> 3 have exactly 3 arrivals at a visited vertex, no walk has exactly 1,
   and "Simple" is empty at this length (a simple walk on C4 has at most
   3 edges).  These walks pass 3 before ending there, so they are reached
   with the exact budget and a Select, not with a first-arrival condition *)
VerificationTest[
  With[ { g = CycleGraph[ 4 ] },
    { reps = Select[ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { { "Simple", "Window" -> 2 } } ], Last[ # ] === 3 & ] },
    { Select[ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { "Simple" } ], Last[ # ] === 3 & ],
      Select[ reps, Length[ # ] - Length[ DeleteDuplicates @ # ] === 1 & ],
      Sort @ Select[ reps, Length[ # ] - Length[ DeleteDuplicates @ # ] === 3 & ] } ],
  { { }, { }, Sort[ { { 1, 2, 3, 4, 1, 2, 3 }, { 1, 4, 3, 2, 1, 4, 3 } } ] },
  TestID -> "RandomProtoWalk-crossing-count-exhaustive-spelling"
]

(* the pointed random walk stopped at its first self-intersection: the tip is
   the one doubled vertex -- drawn under the ambient seed.  A simple walk
   cannot self-intersect, so the generic class is asked for *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { w = BlockRandom[
        First @ walkSeqs @ RandomProtoWalk[ g, 1, UpTo[ 20 ], Properties -> genericRules,
            "StoppingCondition" -> ( Length[ # ] - Length[ DeleteDuplicates @ # ] >= 1 & ),
          "NextVertexFunction" -> RandomSample, RandomSeeding -> None ],
        RandomSeeding -> 7 ] },
    { First[ w ] === 1, Count[ w, Last @ w ] === 2,
      Length[ w ] - Length[ DeleteDuplicates[ w ] ] === 1 } ],
  { True, True, True },
  TestID -> "RandomProtoWalk-random-walk-stops-at-first-crossing"
]

(* a bounded count is the certified lazy descent: the
   instances are genuine, distinct members of the exhaustive class, exactly as
   many as asked *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { class = walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { "Simple" } ] },
    { got = walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, 3, Properties -> { "Simple" } ] },
    Length[ got ] === 3 && DuplicateFreeQ[ got ] && SubsetQ[ class, got ] ],
  True,
  TestID -> "RandomProtoWalk-Automatic-greedy-members-of-class"
]

(* "Simple" is the census filter DuplicateFreeQ over the bare walk class, and
   the generic class -- no cusp, no third visit, no self-tangency -- widens it:
   on the 3-by-3 grid at length <= 8 it strictly exceeds the simple paths (the
   degree-4 centre supports an isolated crossing) and is exactly
   ProtoGenericQ's filter over the bare class *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { bare    = walkSeqs @ endingAt[ RandomProtoWalk[ g, 1, UpTo[ 8 ], All, stopAt[ 9 ], Properties -> { } ], 9 ],
      simple  = walkSeqs @ endingAt[ RandomProtoWalk[ g, 1, UpTo[ 8 ], All, stopAt[ 9 ], Properties -> { "Simple" } ], 9 ],
      generic = walkSeqs @ endingAt[ RandomProtoWalk[ g, 1, UpTo[ 8 ], All, stopAt[ 9 ], Properties -> genericRules ], 9 ] },
    { Sort @ simple === Sort @ Select[ bare, DuplicateFreeQ ],
      SubsetQ[ generic, simple ] && AnyTrue[ generic, ! DuplicateFreeQ[ # ] & ],
      Sort @ generic === Sort @ Select[ bare, ProtoGenericQ[ g, # ] & ] } ],
  { True, True, True },
  TestID -> "RandomProtoWalk-default-class-is-simple-Generic-opt-in"
]

(* Properties -> {} is the bare walk class: backtracking walks are members,
   and a walk may pass through q and return to end there, which the exact
   budget and a Select reach *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { reps = Select[ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { } ], Last[ # ] === 9 & ] },
    AnyTrue[ reps, ! ProtoImmersedQ[ g, # ] & ] &&
    AnyTrue[ reps, Count[ #, 9 ] >= 2 & ] ],
  True,
  TestID -> "RandomProtoWalk-empty-properties-bare-walk-class"
]

VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, Infinity, UpTo[ 10 ], Properties -> { "Simple" } ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoWalk-UpTo-no-failure"
]

VerificationTest[
  RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, Infinity, 7, Properties -> { "Simple" } ],
  { },
  TestID -> "RandomProtoWalk-strict-shortfall-Failed"
]

(* the condition is not read on a one-vertex germ, and a simple walk never
   returns: no walk ends at its own start *)
VerificationTest[
  walkSeqs @ endingAt[ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 3, Infinity, All, stopAt[ 3 ], Properties -> { "Simple" } ], 3 ],
  { },
  TestID -> "RandomProtoWalk-endpoint-at-the-germ"
]

(* ===================== Multi-anchor spread ===================== *)

VerificationTest[
  Sort[ #[[ { 1, -1 } ]] & /@
    walkSeqs @ endingAt[ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], <| 1 -> 1, 2 -> 1 |>, Infinity, All, stopAt[ 5 ],
        Properties -> { "Simple" } ], 5 ] ],
  Sort[ { { 1, 5 }, { 2, 5 } } ],
  TestID -> "RandomProtoWalk-multi-source-spread"
]

(* ===================== ProtoGeodesicQ: the scale ladder ===================== *)

(* The ladder is exact at both ends: scale 1 is the walk class, scale Infinity
   the segment class. *)

VerificationTest[
  With[ { g = CycleGraph[ 6 ], w = { 1, 2, 3, 4, 5, 6, 1 } },
    { ProtoGeodesicQ[ g, w, 1 ], ProtoWalkQ[ g, w ],
      ProtoGeodesicQ[ g, { 1, 2, 3, 4 }, Infinity ], ProtoSegmentQ[ g, { 1, 2, 3, 4 } ] }
  ],
  { True, True, True, True },
  TestID -> "ProtoGeodesicQ-ladder-ends"
]

(* A walk that winds all the way around C6 is minimizing at every scale <= 3
   (each window is a shortest path) and fails beyond it. *)
VerificationTest[
  ProtoGeodesicQ[ CycleGraph[ 6 ], { 1, 2, 3, 4, 5, 6, 1 }, # ] & /@ { 1, 2, 3, 4, Infinity },
  { True, True, True, False, False },
  TestID -> "ProtoGeodesicQ-winding-walk-scale-threshold"
]

(* Doubling back fails already at scale 2: d(1, 1) == 0, not 2. *)
VerificationTest[
  { ProtoGeodesicQ[ PathGraph[ Range[ 5 ] ], { 1, 2, 1 }, 1 ],
    ProtoGeodesicQ[ PathGraph[ Range[ 5 ] ], { 1, 2, 1 }, 2 ] },
  { True, False },
  TestID -> "ProtoGeodesicQ-backtrack-fails-at-scale-2"
]

(* A non-walk (non-adjacent consecutive vertices) is no geodesic at any scale. *)
VerificationTest[
  ProtoGeodesicQ[ PathGraph[ Range[ 5 ] ], { 1, 3, 5 }, Infinity ],
  False,
  TestID -> "ProtoGeodesicQ-non-walk-rejected"
]


(* ===================== RandomProtoGeodesic ===================== *)

(* Scale Infinity, the shortest window on the whole walk, is exactly the segment class:
   the arrivals at 9 are the geodesics from 1 to 9. *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    Sort @ walkSeqs @ endingAt[ RandomProtoGeodesic[ g, 1, Infinity, Infinity, All, stopAt[ 9 ] ], 9 ] ===
      Sort @ RandomProtoSegment[ g, 1, 9, All ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-scale-Infinity-is-the-segment-class"
]

(* Finder and predicate agree: every realisation is a geodesic at the scale asked for. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { walks = walkSeqs @ endingAt[ RandomProtoGeodesic[ g, 1, 2, Infinity, All, stopAt[ 16 ],
              Properties -> { "Simple" } ], 16 ] },
      walks =!= { } && AllTrue[ walks, w |-> ProtoGeodesicQ[ g, w, 2 ] ]
    ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-realisations-pass-ProtoGeodesicQ"
]

(* Scale-2 minimizing simple walks on C6 from 1 to 4 are the two geodesics: a shorter local
   window cannot be met by winding the long way round. *)
VerificationTest[
  Sort @ walkSeqs @ endingAt[ RandomProtoGeodesic[ CycleGraph[ 6 ], 1, 2, Infinity, All, stopAt[ 4 ],
    Properties -> { "Simple" } ], 4 ],
  Sort[ { { 1, 2, 3, 4 }, { 1, 6, 5, 4 } } ],
  TestID -> "RandomProtoGeodesic-scale-2-cycle-geodesics"
]

(* a next-vertex function only chooses among admissible candidates, so it can only
   refine: its output is a subset of the class it selects from. *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    SubsetQ[
      Sort @ RandomProtoSegment[ g, 1, 9, All ],
      Sort @ walkSeqs @ endingAt[ RandomProtoGeodesic[ g, 1, Infinity, Infinity, All, stopAt[ 9 ],
          "NextVertexFunction" -> MinimalBy[ w |-> -GraphDistance[ g, w[[ -2 ]], Last @ w ] ] ], 9 ] ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-NextVertexFunction-refines-the-class"
]

(* A constant score discriminates nothing, so the function is vacuous. *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    Sort @ walkSeqs @ endingAt[ RandomProtoGeodesic[ g, 1, Infinity, Infinity, All, stopAt[ 9 ], "NextVertexFunction" -> MinimalBy[ 1 & ] ], 9 ] ===
      Sort @ RandomProtoSegment[ g, 1, 9, All ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-constant-selector-is-vacuous"
]

(* Minimising the degree sum keeps the two boundary geodesics of the grid: the
   interior vertex 5 costs more than any boundary step. *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    Sort @ walkSeqs @ endingAt[ RandomProtoGeodesic[ g, 1, Infinity, Infinity, All, stopAt[ 9 ],
      "NextVertexFunction" -> MinimalBy[ w |-> VertexDegree[ g, w[[ -2 ]] ] + VertexDegree[ g, w[[ -1 ]] ] ] ], 9 ]
  ],
  Sort[ { { 1, 2, 3, 6, 9 }, { 1, 4, 7, 8, 9 } } ],
  TestID -> "RandomProtoGeodesic-MinimalBy-degree-sum-hugs-the-boundary"
]

(* At scale 1 the window is an edge -- the last vertex and the candidate -- so an
   edge function ports as w |-> f @@ w.  A law that only accepts two-vertex
   windows keeps the whole bare walk class exactly when that is so. *)
VerificationTest[
  With[ { g = CycleGraph[ 6 ] },
    Sort @ walkSeqs @ RandomProtoGeodesic[ g, 1, 1, { 3 }, All,
      Properties -> { { ( w |-> Length[ w ] == 2 ), "Window" -> 1 } } ] ===
      Sort @ walkSeqs @ RandomProtoWalk[ g, 1, { 3 }, All, Properties -> { } ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-scale-1-window-is-an-edge"
]

(* A bare predicate is a custom local law; True keeps the whole class. *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    Sort @ walkSeqs @ RandomProtoGeodesic[ g, 1, 1, { 4 }, All, Properties -> { "Simple", { ( True & ), "Window" -> 1 } } ] ===
      Sort @ walkSeqs @ RandomProtoWalk[ g, 1, { 4 }, All, Properties -> { "Simple" } ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-bare-predicate-True-keeps-the-class"
]

(* the least window defect on the square with a chord: the straightest walks to 3 are
   the two two-step walks, not the chord route. *)
VerificationTest[
  With[ { g = Graph[ { 1 <-> 2, 2 <-> 3, 3 <-> 4, 4 <-> 1, 2 <-> 4 } ] },
    Sort @ walkSeqs @ endingAt[ RandomProtoGeodesic[ g, 1, 2, Infinity, All, stopAt[ 3 ], Properties -> { "Simple" },
      "NextVertexFunction" -> { MinimalBy[ w |-> Length[ w ] - 1 - GraphDistance[ g, First @ w, Last @ w ] ], 2 } ], 3 ] ],
  Sort[ { { 1, 2, 3 }, { 1, 4, 3 } } ],
  TestID -> "RandomProtoGeodesic-least-defect-pull-apart"
]

(* kspec bounds the sweep depth, and an exact-length spec is honoured. *)
VerificationTest[
  With[ { walks = walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], 1, 1, { 5 }, All ] },
    walks =!= { } && DeleteDuplicates[ Length[ # ] - 1 & /@ walks ] === { 5 }
  ],
  True,
  TestID -> "RandomProtoGeodesic-kspec-bounds-the-sweep"
]

(* on the 6-cycle the generic walks 1 -> 4 are exactly the two geodesics
   (anything longer repeats an edge or returns to an endpoint); a vertex
   visited at most twice bounds them by 11 edges *)
VerificationTest[
  Sort @ walkSeqs @ endingAt[ RandomProtoGeodesic[ CycleGraph[ 6 ], 1, 1, UpTo[ 11 ], All, stopAt[ 4 ],
    Properties -> genericRules ], 4 ],
  Sort @ { { 1, 2, 3, 4 }, { 1, 6, 5, 4 } },
  TestID -> "RandomProtoGeodesic-Generic-bounds-the-class"
]

(* the pointed geodesic: the maximal minimizing walks from 1 are the two
   geodesics to the antipode *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], 1, Infinity, Infinity, All ],
  Sort[ { { 1, 2, 3, 4 }, { 1, 6, 5, 4 } } ],
  TestID -> "RandomProtoGeodesic-pointed-maximal-minimizing"
]

(* at scale 1 every step minimizes, so the budget is the only stop: all 2^3
   walks of length 3 from the germ *)
VerificationTest[
  Length @ walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], 1, 1, { 3 }, All ],
  8,
  TestID -> "RandomProtoGeodesic-pointed-scale-1-budget-class"
]

(* under a finite-scale rule a walk may pass through q and return to end
   there: the exact budget and a Select reach it, a first-arrival condition
   would cut it at the first pass *)
VerificationTest[
  AnyTrue[ Select[ walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], 1, 1, { 5 }, All ], Last[ # ] === 4 & ],
    Count[ #, 4 ] >= 2 & ],
  True,
  TestID -> "RandomProtoGeodesic-exact-budget-reaches-later-arrivals"
]

(* the canonical order is deterministic; a random tie-break varies with the ambient seed. *)
VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ],
          f = w |-> VertexDegree[ GridGraph[ { 6, 6 } ], w[[ -2 ]] ] +
                    VertexDegree[ GridGraph[ { 6, 6 } ], w[[ -1 ]] ] },
    RandomProtoGeodesic[ g, 1, Infinity, Infinity, 1, "NextVertexFunction" -> MinimalBy[ f ] ] ===
      RandomProtoGeodesic[ g, 1, Infinity, Infinity, 1, "NextVertexFunction" -> MinimalBy[ f ] ]
  ],
  True,
  TestID -> "RandomProtoGeodesic-canonical-order-deterministic"
]

VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ],
          f = w |-> VertexDegree[ GridGraph[ { 6, 6 } ], w[[ -2 ]] ] +
                    VertexDegree[ GridGraph[ { 6, 6 } ], w[[ -1 ]] ] },
    Length @ DeleteDuplicates @ Table[
      BlockRandom[
        First @ walkSeqs @ RandomProtoGeodesic[ g, 1, Infinity, Infinity, 1, "NextVertexFunction" -> MinimalBy[ f ] /* RandomSample, RandomSeeding -> None ],
        RandomSeeding -> s ],
      { s, 1, 8 } ]
  ],
  _Integer?( # > 1 & ),
  SameTest -> MatchQ,
  TestID -> "RandomProtoGeodesic-random-tie-break-varies-across-seeds"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    BlockRandom[
      Length @ walkSeqs @ RandomProtoGeodesic[ g, 1, Infinity, Infinity, All, "NextVertexFunction" -> ( RandomSample[ #, UpTo[ 1 ] ] & ), RandomSeeding -> None ],
      RandomSeeding -> 42 ]
  ],
  1,
  TestID -> "RandomProtoGeodesic-pruning-one-branch-per-node"
]


(* ===================== RandomProtoGeodesic is RandomProtoWalk with a shortest window ===================== *)

(* the geodesic finder is the general finder with the window of scale s a
   shortest path, first among the rules: the predicate d(w_1, w_m) == m - 1 at
   window s, read as a forbidding energy; the bare class at scale 1 is
   RandomProtoWalk's Properties -> { } *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], c = CycleGraph[ 6 ] },
    { shortest = { h, s } |-> { ( w |-> GraphDistance[ h, First @ w, Last @ w ] == Length[ w ] - 1 ), "Window" -> s } },
    { Sort @ walkSeqs @ RandomProtoGeodesic[ g, 1, 2, UpTo[ 6 ], All, Properties -> { "Simple" } ] ===
        Sort @ walkSeqs @ RandomProtoWalk[ g, 1, UpTo[ 6 ], All,
          Properties -> { shortest[ g, 2 ], "Simple" } ],
      Sort @ walkSeqs @ RandomProtoGeodesic[ c, 1, 3, { 6 }, All, Properties -> { { "Simple", "Window" -> 2 } } ] ===
        Sort @ walkSeqs @ RandomProtoWalk[ c, 1, { 6 }, All,
          Properties -> { shortest[ c, 3 ], { "Simple", "Window" -> 2 } } ],
      Sort @ walkSeqs @ RandomProtoGeodesic[ g, 1, 1, { 6 }, All ] ===
        Sort @ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { } ] } ],
  { True, True, True },
  TestID -> "RandomProtoGeodesic-is-RandomProtoWalk-with-a-shortest-window"
]

(* the window is the horizon of the rule: the walk winding once round
   C6 is minimizing in every window of 3 vertices with the next one and fails
   at 4, so the finder emits it at scale 3 and not at 4 -- exactly
   ProtoGeodesicQ's threshold *)
VerificationTest[
  With[ { g = CycleGraph[ 6 ], winding = { 1, 2, 3, 4, 5, 6, 1 } },
    { MemberQ[ walkSeqs @ RandomProtoGeodesic[ g, 1, #, { 6 }, All, Properties -> { { "Simple", "Window" -> 2 } } ], winding ],
      ProtoGeodesicQ[ g, winding, # ] } & /@ { 2, 3, 4, Infinity } ],
  { { True, True }, { True, True }, { False, False }, { False, False } },
  TestID -> "RandomProtoGeodesic-window-semantics"
]

(* a geodesic between two points is an endpoint condition on the geodesics
   from the first: from the centre of the 9-by-9 grid the arrivals at 61 are
   the segment class from 41 to 61 *)
VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Sort @ walkSeqs @ endingAt[ RandomProtoGeodesic[ g, 41, Infinity, Infinity, All, stopAt[ 61 ] ], 61 ] ===
      Sort @ RandomProtoSegment[ g, 41, 61, All ] ],
  True,
  TestID -> "RandomProtoGeodesic-endpoint-from-the-centre"
]

(* the argument after the germ is the scale, also when it names a vertex:
   the simple geodesics from 1 at scale 3 on C6 run round to the far side and
   do not stop at 3 *)
VerificationTest[
  With[ { g = CycleGraph[ 6 ] },
    { Sort @ walkSeqs @ RandomProtoGeodesic[ g, 1, 3, Infinity, All, Properties -> { "Simple" },
          "NextVertexFunction" -> Identity ] ===
        Sort @ walkSeqs @ RandomProtoWalk[ g, 1, Infinity, All,
          Properties -> { { ( w |-> GraphDistance[ g, First @ w, Last @ w ] == Length[ w ] - 1 ), "Window" -> 3 }, "Simple" },
          "NextVertexFunction" -> Identity ],
      Sort @ walkSeqs @ RandomProtoGeodesic[ g, 1, 3, Infinity, All, Properties -> { "Simple" },
        "NextVertexFunction" -> Identity ] } ],
  { True, { { 1, 2, 3, 4, 5, 6 }, { 1, 6, 5, 4, 3, 2 } } },
  TestID -> "RandomProtoGeodesic-scale-naming-a-vertex-is-a-scale"
]

(* the three-argument form grows the germ 1 at scale 3 with no budget *)
VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], 1, 3, Properties -> { "Simple" },
    "NextVertexFunction" -> Identity ],
  { { 1, 2, 3, 4, 5, 6 } },
  TestID -> "RandomProtoGeodesic-three-argument-form-is-pointed"
]


(* ===================== Walk germs ===================== *)

(* on a walk germ too the geodesic finder is the general finder with a
   shortest window of the scale added to the rules; under "BothSides" that
   window is read on the joined walk *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    Sort @ walkSeqs @ RandomProtoGeodesic[ g, { 4, 5 }, 2, UpTo[ 3 ], All, Properties -> { "Simple" }, "Direction" -> "BothSides" ] ===
      Sort @ walkSeqs @ RandomProtoWalk[ g, { 4, 5 }, UpTo[ 3 ], All,
        Properties -> { { ( w |-> GraphDistance[ g, First @ w, Last @ w ] == Length[ w ] - 1 ), "Window" -> 2 }, "Simple" },
        "Direction" -> "BothSides" ] ],
  True,
  TestID -> "RandomProtoGeodesic-walk-germ-is-RandomProtoWalk-with-a-shortest-window"
]

(* the extensions of a germ at a scale are geodesics at that scale, so a germ
   that is not one has none: the backtrack 41, 42, 41 fails at scale 2, the
   U-turn 1, 2, 5, 4 on the 3 x 3 grid passes at 2 and fails at 3 *)
VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ], h = GridGraph[ { 3, 3 } ] },
    { RandomProtoGeodesic[ g, { 41, 42, 41 }, 2, { 2 }, All, "Direction" -> "BothSides" ],
      RandomProtoGeodesic[ g, { 41, 42, 41 }, 2, { 2 }, "Direction" -> "BothSides" ],
      RandomProtoGeodesic[ g, { 41, 42, 41 }, Infinity, UpTo[ 2 ], All, "Direction" -> "BothSides" ],
      RandomProtoGeodesic[ h, { 1, 2, 5, 4 }, 3, UpTo[ 2 ], All, "Direction" -> "BothSides" ],
      With[ { exts = walkSeqs @ RandomProtoGeodesic[ h, { 1, 2, 5, 4 }, 2, UpTo[ 2 ], All, "Direction" -> "BothSides" ] },
        exts =!= { } && AllTrue[ exts, w |-> ProtoGeodesicQ[ h, w, 2 ] ] ] } ],
  { { }, { }, { }, { }, True },
  TestID -> "RandomProtoGeodesic-non-geodesic-germ-has-no-extension"
]

(* both sides grown from a germ shorter than the scale meet in a window the
   two sides cannot see alone; it is re-checked, so every extension of one
   vertex at both ends is a geodesic -- without the check 23, 32, 41, 32, 23
   comes back at scale 2 *)
VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Table[
      With[ { exts = walkSeqs @ RandomProtoGeodesic[ g, seed, sc, { 2 }, All, "Direction" -> "BothSides" ] },
        exts =!= { } && AllTrue[ exts, w |-> ProtoGeodesicQ[ g, w, sc ] ] ],
      { seed, { { 41 }, { 41, 42 } } }, { sc, { 2, 3, 4 } } ] ],
  { { True, True, True }, { True, True, True } },
  TestID -> "RandomProtoGeodesic-BothSides-short-germ-joins-as-a-geodesic"
]

(* under "Simple" the growth is bounded by itself: a simple walk
   cannot revisit, so kspec Infinity is legal and the two-sided growth of a
   middle edge is the whole path *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], { 2, 3 }, Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoWalk-walk-germ-default-simple-bounds-the-class"
]

VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 3, 4 }, Infinity, UpTo[ 1 ], 1, Properties -> { "Simple" },
    "Direction" -> "Forward" ],
  { { 3, 4, 5 } },
  TestID -> "RandomProtoGeodesic-PathGraph-forward"
]

VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 3, 4 }, Infinity, UpTo[ 2 ], 1, Properties -> { "Simple" },
    "Direction" -> "Backward" ],
  { { 1, 2, 3, 4 } },
  TestID -> "RandomProtoGeodesic-PathGraph-backward"
]

(* a one-vertex germ grows forward by default; "BothSides" gives the geodesics through it *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 3 }, Infinity, Infinity, All,
      Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  Sort[ { { 1, 2, 3, 4, 5 }, { 5, 4, 3, 2, 1 } } ],
  TestID -> "RandomProtoGeodesic-PathGraph-both-unbudgeted"
]

VerificationTest[
  Sort @ walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], RandomProtoSegment[ CycleGraph[ 6 ], 1, 4, All ],
      Infinity, UpTo[ 0 ], All, Properties -> { "Simple" } ],
  Sort[ { { 1, 2, 3, 4 }, { 1, 6, 5, 4 } } ],
  TestID -> "RandomProtoGeodesic-bundle-of-segments-spread"
]

VerificationTest[
  Sort @ walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], { 1 }, Infinity, UpTo[ 2 ], All, Properties -> { "Simple" },
      "NextVertexFunction" -> MinimalBy[ w |-> Length[ w ] - 1 - GraphDistance[ CycleGraph[ 6 ], First @ w, Last @ w ] ],
      "Direction" -> "Forward" ],
  Sort[ { { 1, 2, 3 }, { 1, 6, 5 } } ],
  TestID -> "RandomProtoGeodesic-CycleGraph-least-defect-forward"
]

VerificationTest[
  AllTrue[
    walkSeqs @ RandomProtoGeodesic[ GridGraph[ { 3, 3 } ], { 1 }, Infinity, UpTo[ 3 ], All, Properties -> { "Simple" },
      "Direction" -> "Forward" ],
    p |-> ProtoWalkQ[ GridGraph[ { 3, 3 } ], p ] ],
  True,
  TestID -> "RandomProtoGeodesic-all-extensions-pass-ProtoWalkQ"
]

VerificationTest[
  MatchQ[
    RandomProtoGeodesic[ GridGraph[ { 3, 3 } ], { 1, 2 }, Infinity, UpTo[ 2 ], All, "Direction" -> "BothSides" ],
    { __Graph } ],
  True,
  TestID -> "RandomProtoGeodesic-output-shape"
]

VerificationTest[
  Length @
    ( walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 7 ] ], { 4, 5 }, Infinity, UpTo[ 2 ], 1,
      Properties -> { "Simple" },
      "Direction" -> "Forward" ] )[[ 1 ]],
  4,
  TestID -> "RandomProtoGeodesic-budget-truncation"
]

(* a bundle germ: each of its walks is grown, each with its own
   relative budget *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 7 ] ],
      walkGraph /@ { { 3 }, { 5 } }, Infinity, UpTo[ 1 ], All, Properties -> { "Simple" },
      "Direction" -> "Forward" ],
  Sort[ { { 3, 2 }, { 3, 4 }, { 5, 4 }, { 5, 6 } } ],
  TestID -> "RandomProtoGeodesic-bundle-germ"
]

(* Dead-end freeze: forward growth of the right endpoint freezes *)
VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 4, 5 }, Infinity, UpTo[ 5 ], 1, Properties -> { "Simple" },
    "Direction" -> "Forward" ],
  { { 4, 5 } },
  TestID -> "RandomProtoGeodesic-dead-end-freeze"
]

VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 2, 3 }, Infinity, Infinity, 1,
    Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoGeodesic-BothSides-extends-segment-to-line"
]

(* on "BothSides" the budget counts edges added per growing side -- outer
   steps -- so kspec 1 buys one symmetric step *)
VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 3, 4 }, Infinity, UpTo[ 1 ], 1,
    Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  { { 2, 3, 4, 5 } },
  TestID -> "RandomProtoGeodesic-BothSides-symmetric-one-step"
]

(* a frozen side stops paying: at kspec 2 the live side keeps growing one
   edge per step, four edges added in total *)
VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 3, 4 }, Infinity, UpTo[ 2 ], 1,
    Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoGeodesic-BothSides-budget-per-side"
]

(* Asymmetric tail: forward freezes immediately, backward keeps growing one
   edge per step until it reaches vertex 1 *)
VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 4, 5 }, Infinity, UpTo[ 5 ], 1,
    Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoGeodesic-BothSides-asymmetric-tail"
]

(* the two-sided Cartesian is re-checked as a whole geodesic: without the
   joined shortest-window filter C6 emits {5, 6, 1, 2, 3}, with d(5, 3) = 2 *)
VerificationTest[
  AllTrue[
    walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], { 1 }, Infinity, Infinity, All, "Direction" -> "BothSides" ],
    w |-> ProtoGeodesicQ[ CycleGraph[ 6 ], w ] ],
  True,
  TestID -> "RandomProtoGeodesic-BothSides-joined-Shortest-filter"
]

(* the two sides move independently: in C4 no joint step survives the joined
   shortest-window filter -- {4, 1, 2, 3} has d(4, 3) = 1 -- and the maximal
   geodesics through the edge {1, 2} are reached one side at a time *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 4 ], { 1, 2 }, Infinity, Infinity, All, "Direction" -> "BothSides" ],
  Sort[ { { 1, 2, 3 }, { 4, 1, 2 } } ],
  TestID -> "RandomProtoGeodesic-BothSides-single-side-move"
]

(* the two L-shaped lines carrying the top row of a 4x4 grid: each needs the
   row extended on one side only *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoGeodesic[ GridGraph[ { 4, 4 } ], { 1, 2, 3, 4 }, Infinity, Infinity,
    All, "Direction" -> "BothSides" ],
  Sort[ { { 1, 2, 3, 4, 8, 12, 16 }, { 13, 9, 5, 1, 2, 3, 4 } } ],
  TestID -> "RandomProtoGeodesic-BothSides-grid-row-L-lines"
]

(* at scale Infinity the two-sided growth of a geodesic is the class of lines
   through it: the walk engine and RandomProtoInfiniteLine agree, here on a torus where
   the two ends interact *)
VerificationTest[
  With[ { g = TorusGraph[ { 4, 5 } ], unoriented = w |-> Sort[ { w, Reverse @ w } ] },
    Sort[ unoriented /@ walkSeqs @ RandomProtoGeodesic[ g, { 1, 2 }, Infinity, Infinity, All, "Direction" -> "BothSides" ] ] ===
    Sort[ unoriented /@ RandomProtoInfiniteLine[ g, { 1, 2 }, All ] ] ],
  True,
  TestID -> "RandomProtoGeodesic-BothSides-agrees-with-RandomProtoInfiniteLine"
]

(* an unbudgeted growth is maximal: growing a returned line again returns it *)
VerificationTest[
  AllTrue[
    walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], { 1, 2 }, Infinity, Infinity, All, "Direction" -> "BothSides" ],
    w |-> walkSeqs @ RandomProtoGeodesic[ CycleGraph[ 6 ], w, Infinity, Infinity, All ] === { w } ],
  True,
  TestID -> "RandomProtoGeodesic-BothSides-extension-is-maximal"
]

(* kspec bounds the edges added per side, not the moves taken: at kspec 1 the
   only walk both capped and maximal is the symmetric one, the one-sided
   {3, 4, 5} and {4, 5, 6} still having room to grow *)
VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 7 ] ], { 4, 5 }, Infinity, UpTo[ 1 ], All,
    Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  { { 3, 4, 5, 6 } },
  TestID -> "RandomProtoGeodesic-BothSides-budget-caps-each-side"
]

(* exact kspec on both sides: a budget the graph cannot pay returns nothing *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 6 ] ], { 3, 4 }, { 10 }, All, Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  { },
  TestID -> "RandomProtoWalk-BothSides-exact-kspec-unreachable"
]

(* exact relative kspec: the branch frozen after one added edge fails {2} *)
VerificationTest[
  walkSeqs @ RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 4 }, Infinity, { 2 }, All, Properties -> { "Simple" },
    "Direction" -> "Forward" ],
  { { 4, 3, 2 } },
  TestID -> "RandomProtoGeodesic-exact-kspec-drops-short-freeze"
]

(* a stopping condition on a class that may self-intersect: the winding walk
   stops at its first return.  The direction is "Forward" by default, also
   on a walk germ *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ CycleGraph[ 6 ], { 1, 2 }, UpTo[ 20 ], 1,
    Properties -> { { "Simple", "Window" -> 2 } }, "StoppingCondition" -> ( Length[ # ] - Length[ DeleteDuplicates @ # ] >= 1 & ) ],
  { { 1, 2, 3, 4, 5, 6, 1 } },
  TestID -> "RandomProtoWalk-stopping-condition-on-a-walk-germ"
]

(* a delay is the condition read on the walk without its last edges: two
   further edges after the first arrival at a visited vertex *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ CycleGraph[ 6 ], { 1, 2 }, UpTo[ 20 ], 1, Properties -> { { "Simple", "Window" -> 2 } },
    "StoppingCondition" -> ( With[ { w = Drop[ #, -2 ] }, Length[ w ] - Length[ DeleteDuplicates @ w ] >= 1 ] & ) ],
  { { 1, 2, 3, 4, 5, 6, 1, 2, 3 } },
  TestID -> "RandomProtoWalk-walk-germ-stopping-condition-delay"
]

(* events replay over the germ: a deadline that already passed inside the
   germ returns it unextended *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ CycleGraph[ 6 ], { 1, 2, 3, 4, 5, 6, 1 }, UpTo[ 10 ], 1, Properties -> { { "Simple", "Window" -> 2 } },
    "StoppingCondition" -> ( Length[ # ] - Length[ DeleteDuplicates @ # ] >= 1 & ),
    "Direction" -> "Forward" ],
  { { 1, 2, 3, 4, 5, 6, 1 } },
  TestID -> "RandomProtoWalk-events-replay-over-the-germ"
]

(* under "Simple" no arrival at a visited vertex can happen: the
   condition never fires and the walk runs to its budget *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], { 3 }, UpTo[ 5 ], All, Properties -> { "Simple" },
      "StoppingCondition" -> ( Length[ # ] - Length[ DeleteDuplicates @ # ] >= 1 & ),
      "Direction" -> "Forward" ],
  Sort[ { { 3, 2, 1 }, { 3, 4, 5 } } ],
  TestID -> "RandomProtoWalk-germ-dead-event-runs-to-the-budget"
]

VerificationTest[
  RandomProtoGeodesic[ PathGraph[ Range[ 5 ] ], { 3 }, Infinity, Infinity, 99,
    Properties -> { "Simple" }, "Direction" -> "BothSides" ],
  { },
  TestID -> "RandomProtoGeodesic-germ-strict-shortfall"
]

VerificationTest[
  BlockRandom[
    With[ { r = RandomProtoGeodesic[ GridGraph[ { 3, 3 } ], { 1 }, Infinity, UpTo[ 4 ], 1, Properties -> { "Simple" },
        "NextVertexFunction" -> RandomSample,
        "Direction" -> "Forward", RandomSeeding -> None ] },
      MatchQ[ r, { _Graph } ] && VertexCount[ First @ r ] == 5 ],
    RandomSeeding -> 7 ],
  True,
  TestID -> "RandomProtoGeodesic-RandomSample-forward-trajectory"
]

VerificationTest[
  BlockRandom[
    MatchQ[
      RandomProtoGeodesic[ GridGraph[ { 3, 3 } ], { 5 }, Infinity, UpTo[ 4 ], 1,
        Properties -> { "Simple" }, "NextVertexFunction" -> RandomSample, "Direction" -> "BothSides", RandomSeeding -> None ],
      { _Graph } ],
    RandomSeeding -> 7 ],
  True,
  TestID -> "RandomProtoGeodesic-RandomSample-BothSides-trajectory"
]


(* ===================== The next-vertex function ===================== *)

(* First keeps the first candidate of the canonical order and never backtracks:
   from a vertex it is the default witness, the first leaf of the descent;
   with an endpoint it reaches the target only when the first branch does,
   which the grid's first branch 1, 2, 3, 4, 8, 7, ... does not *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { RandomProtoWalk[ g, 1, UpTo[ 6 ], Properties -> { "Simple" }, "NextVertexFunction" -> First ] ===
        RandomProtoWalk[ g, 1, UpTo[ 6 ], Properties -> { "Simple" }, "NextVertexFunction" -> Identity ],
      endingAt[ RandomProtoWalk[ g, 1, { 6 }, All, stopAt[ 16 ], Properties -> { "Simple" }, "NextVertexFunction" -> First ], 16 ] } ],
  { True, { } },
  TestID -> "RandomProtoWalk-First-is-the-first-branch"
]

(* RandomChoice is the random walk: one admissible step at a time, no
   backtracking, so a count is that many independent runs, and All is no count *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { one = BlockRandom[ RandomProtoWalk[ g, 13, UpTo[ 6 ], Properties -> { "Simple" }, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], RandomSeeding -> 2 ],
      three = BlockRandom[ RandomProtoWalk[ g, 13, UpTo[ 6 ], 3, Properties -> { "Simple" },
          "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], RandomSeeding -> 2 ] },
    { GraphQ @ one && ProtoWalkQ[ g, walkSeq @ one ] && DuplicateFreeQ[ walkSeq @ one ],
      Length @ three, AllTrue[ walkSeqs @ three, First[ # ] === 13 && DuplicateFreeQ[ # ] & ],
      MatchQ[ RandomProtoWalk[ g, 13, UpTo[ 6 ], All, Properties -> { "Simple" }, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], _RandomProtoWalk ] } ],
  { True, 3, True, True },
  TestID -> "RandomProtoWalk-RandomChoice-is-the-random-walk"
]

(* the five walks of a count are five runs, not five branches of one descent:
   over twenty seeds their first steps are not always equal *)
VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    { firsts = Table[ BlockRandom[
        walkSeqs[ RandomProtoWalk[ g, 41, UpTo[ 8 ], 5, Properties -> { "Simple" }, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ] ][[ All, 2 ]],
        RandomSeeding -> seed ], { seed, 20 } ] },
    { AllTrue[ firsts, Length[ # ] == 5 & ], AnyTrue[ firsts, ! SameQ @@ # & ] } ],
  { True, True },
  TestID -> "RandomProtoWalk-RandomChoice-count-is-independent-runs"
]

(* the random walk straightened: the window defect is the number of edges the
   window wastes against a shortest path.  Forbidding a defect above 1 in the last
   eight steps, or drawing the next vertex with weight Exp[ -2 Δ ], Δ the excess
   of the summed defect, carries the walk farther from its start per edge than
   the uniform draw, in the mean over forty seeds *)
VerificationTest[
  With[ { g = GridGraph[ { 24, 24 } ], k = 30, r = 8, start = 300 },
    { defect = w |-> Length[ w ] - 1 - GraphDistance[ g, First @ w, Last @ w ],
      stretch = w |-> N[ GraphDistance[ g, First @ w, Last @ w ] / ( Length[ w ] - 1 ) ] },
    { draw = rules |-> Mean @ Table[
        BlockRandom[ stretch @ walkSeq @ RandomProtoWalk[ g, start, UpTo[ k ], Properties -> rules, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
          RandomSeeding -> seed ],
        { seed, 40 } ] },
    { uniform = draw[ { "Simple" } ] },
    { draw[ { "Simple", { ( w |-> defect[ w ] <= 1 ), "Window" -> r } } ] > uniform,
      draw[ { "Simple", { "Geodesic", "Window" -> r, "Straightness" -> 2 } } ] > uniform } ],
  { True, True },
  TestID -> "RandomProtoWalk-random-walk-straightened-by-the-window-defect"
]


(* ===================== ProtoWalk scene-DSL constructor ===================== *)

VerificationTest[
  With[{
    scene = ProtoScene[ { path }, { path == ProtoWalk[ 1, 2, 3 ] } ],
    g = PathGraph[ Range[ 5 ] ]
  },
    With[{ instances = RandomProtoSceneInstance[ scene, g, All ] },
      Length[ instances ] == 1 && instances[[ 1 ]][[ 1 ]][ path ] === { 1, 2, 3 }
    ]
  ],
  True,
  TestID -> "ProtoWalk-scene-DSL-bare-chain"
]

(* No edge between 1 and 3 on P5 => empty result. *)
VerificationTest[
  With[{
    scene = ProtoScene[ { path }, { path == ProtoWalk[ 1, 3 ] } ],
    g = PathGraph[ Range[ 5 ] ]
  },
    RandomProtoSceneInstance[ scene, g, All ]
  ],
  { },
  TestID -> "ProtoWalk-scene-DSL-no-edge-empty"
]

(* Non-simple chain 1-2-1 on P3 is kept (no DuplicateFreeQ filter). *)
VerificationTest[
  With[{
    scene = ProtoScene[ { path }, { path == ProtoWalk[ 1, 2, 1 ] } ],
    g = PathGraph[ Range[ 3 ] ]
  },
    With[{ instances = RandomProtoSceneInstance[ scene, g, All ] },
      Length[ instances ] == 1 && instances[[ 1 ]][[ 1 ]][ path ] === { 1, 2, 1 }
    ]
  ],
  True,
  TestID -> "ProtoWalk-scene-DSL-non-simple-kept"
]

(* the graph carries what the accessors used to: the length is the edge count,
   the ends are read off the vertex sequence, and the end multiset is Counts *)
VerificationTest[
  With[ { reps = { { 1, 2, 4 }, { 5, 6, 4 }, { 7, 8, 9 } } },
    { ws = walkGraph /@ reps },
    { EdgeCount /@ ws, walkSeqs @ ws === reps,
      KeySort @ Counts[ Last /@ walkSeqs @ ws ] }
  ],
  { { 2, 2, 2 }, True, <| 4 -> 2, 9 -> 1 |> },
  TestID -> "walk-graph-length-ends-and-end-multiset"
]

(* kspec bounds the walk-space sweep itself: past kmax the bare walk class is
   infinite, so the enumeration must terminate. *)
VerificationTest[
  With[ { walks = Select[ walkSeqs @ RandomProtoWalk[ CycleGraph[ 4 ], 1, { 6 }, All, Properties -> { } ], Last[ # ] === 3 & ] },
    walks =!= { } && AllTrue[ walks,
      w |-> Length[ w ] - 1 == 6 && First[ w ] == 1 && Last[ w ] == 3 &&
        AllTrue[ Partition[ w, 2, 1 ], Apply[ EdgeQ[ CycleGraph[ 4 ], UndirectedEdge[ #1, #2 ] ] & ] ] ]
  ],
  True,
  TestID -> "RandomProtoWalk-property-sweep-depth-bounded"
]

(* the first walk of the endpoint spelling is the first branch of the
   descent, not a geodesic; the geodesic witness is RandomProtoGeodesic's *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { EdgeCount /@ endingAt[ RandomProtoWalk[ g, 1, Infinity, 1, stopAt[ 16 ], Properties -> { "Simple" },
          "NextVertexFunction" -> Identity ], 16 ],
      EdgeCount /@ RandomProtoGeodesic[ g, 1, Infinity, Infinity, 1, "NextVertexFunction" -> Identity ] } ],
  { { 12 }, { 6 } },
  TestID -> "RandomProtoWalk-endpoint-witness-is-the-first-branch"
]

(* bare k means at most k: same class as the explicit {0, k} range *)
VerificationTest[
  Sort @ walkSeqs @ RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, UpTo[ 6 ], All,
    Properties -> { } ],
  Sort @ walkSeqs @ RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, { 0, 6 }, All,
    Properties -> { } ],
  TestID -> "RandomProtoWalk-bare-k-at-most-both-paths"
]

(* a lower length bound must not be starved by the early-stop count *)
VerificationTest[
  Length @ walkSeqs @ RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, { 8 }, 2,
    Properties -> { } ],
  2,
  TestID -> "RandomProtoWalk-exact-length-strict-count"
]

(* lazy DFS, one instance; "Simple" bounds the unconstrained descent
   by itself. *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, Infinity, 1, Properties -> { "Simple" } ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoWalk-unconstrained-canonical-witness"
]

(* a bounded kspec in canonical order: from the high end of the path graph
   the one walk runs down to vertex 1. *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 5, UpTo[ 4 ], 1, Properties -> { "Simple" } ],
  { { 5, 4, 3, 2, 1 } },
  TestID -> "RandomProtoWalk-canonical-bounded-succeeds"
]


(* ===================== The method ladder ===================== *)

(* The lazy descent is COMPLETE, so every finite count is exact: from vertex 1
   on CycleGraph[4] there are exactly 2 immersed walks of length 6 (the two
   rotations), and asking for k of them in the canonical order
   returns k distinct genuine ones for every k <= 2.  Asking for 3 is the
   honest $Failed. *)
VerificationTest[
  With[ { g = CycleGraph[ 4 ] },
    { whole = walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { { "Simple", "Window" -> 2 } } ] },
    { AllTrue[ Range[ 1, Length @ whole ],
        k |-> With[ { got = walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, k, Properties -> { { "Simple", "Window" -> 2 } } ] },
          Length[ got ] === k && DuplicateFreeQ[ got ] && SubsetQ[ whole, got ] &&
          AllTrue[ got, w |-> ProtoWalkQ[ g, w ] && Length[ w ] - 1 === 6 ] ] ],
      RandomProtoWalk[ g, 1, { 6 }, Length[ whole ] + 1, Properties -> { { "Simple", "Window" -> 2 } } ] } ],
  { True, { } },
  TestID -> "RandomProtoWalk-finite-count-is-exact"
]

(* Count-coupling: the count-less call is one instance -- a genuine member of the
   class, and the class itself is bigger.  This is what makes exponential
   enumeration opt-in. *)
VerificationTest[
  With[ { g = CycleGraph[ 4 ] },
    { one = walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, Properties -> { { "Simple", "Window" -> 2 } } ] },
    { Length @ one === 1,
      ProtoWalkQ[ g, First @ one ] && Length[ First @ one ] - 1 === 6,
      Length @ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { { "Simple", "Window" -> 2 } } ] > 1 } ],
  { True, True, True },
  TestID -> "RandomProtoWalk-countless-is-one-instance"
]

(* RandomSample moves which walks come out first, never which
   exist: the random descent is as complete as the deterministic one, so a
   strict count is still exact and All still recovers the class. *)
VerificationTest[
  With[ { g = CycleGraph[ 4 ] },
    { class = Sort @ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { { "Simple", "Window" -> 2 } } ] },
    { Sort @ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { { "Simple", "Window" -> 2 } },
          "NextVertexFunction" -> RandomSample ] === class,
      Union @ Table[
        Length @ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, 2, Properties -> { { "Simple", "Window" -> 2 } } ],
        { 20 } ],
      SubsetQ[ class,
        walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, 2, Properties -> { { "Simple", "Window" -> 2 } } ] ] } ],
  { True, { 2 }, True },
  TestID -> "RandomProtoWalk-RandomSample-is-complete"
]

(* a bounded count draws by default; a seed reproduces it and Identity retains the former order *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { BlockRandom[ RandomProtoWalk[ g, 1, { 6 }, Properties -> { "Simple" }, RandomSeeding -> None ], RandomSeeding -> 4 ] ===
        BlockRandom[ RandomProtoWalk[ g, 1, { 6 }, Properties -> { "Simple" }, RandomSeeding -> None ], RandomSeeding -> 4 ],
      Length @ DeleteDuplicates @ Table[
        BlockRandom[ walkSeq @ RandomProtoWalk[ g, 1, { 6 }, Properties -> { "Simple" }, RandomSeeding -> None ], RandomSeeding -> s ],
        { s, 1, 8 } ] > 1,
      walkSeq @ RandomProtoWalk[ g, 1, { 6 }, Properties -> { "Simple" }, "NextVertexFunction" -> Identity, RandomSeeding -> None ] ===
        First @ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { "Simple" }, RandomSeeding -> None ] } ],
  { True, True, True },
  TestID -> "RandomProtoWalk-default-is-seeded-and-Identity-preserves-first-member"
]

(* RandomSample draws the witness from the ambient random state -- SeedRandom
   reproduces it, and the seeds disagree *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { BlockRandom[ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, Properties -> { "Simple" }, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ],
        RandomSeeding -> 3 ] ===
      BlockRandom[ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, Properties -> { "Simple" }, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ],
        RandomSeeding -> 3 ],
      Length @ Union @ Table[
        First @ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, Properties -> { "Simple" }, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ],
        { 30 } ] > 1 } ],
  { True, True },
  TestID -> "RandomProtoWalk-RandomSample-witness-is-ambient-seeded"
]

(* the count-less default is a seeded geodesic; Identity retains the former first member *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { w = walkSeq @ RandomProtoGeodesic[ g, 1, Infinity, RandomSeeding -> None ] },
    { Length[ w ] - 1 == GraphDistance[ g, 1, 16 ], Last @ w,
      BlockRandom[ RandomProtoGeodesic[ g, 1, Infinity, RandomSeeding -> None ], RandomSeeding -> 4 ] ===
        BlockRandom[ RandomProtoGeodesic[ g, 1, Infinity, RandomSeeding -> None ], RandomSeeding -> 4 ],
      walkSeq @ RandomProtoGeodesic[ g, 1, Infinity, "NextVertexFunction" -> Identity, RandomSeeding -> None ] ===
        First @ walkSeqs @ RandomProtoGeodesic[ g, 1, Infinity, Infinity, All, RandomSeeding -> None ] } ],
  { True, 16, True, True },
  TestID -> "RandomProtoGeodesic-countless-is-seeded-and-Identity-preserves-first-member"
]


(* ===================== Stopping conditions ===================== *)

(* the deadline arithmetic is exact: on the single edge the walk can only
   bounce, so its first arrival at a visited vertex is the third vertex, and
   the condition read without the last two vertices grants two further edges *)
VerificationTest[
  { walkSeqs @ RandomProtoWalk[ PathGraph[ { 1, 2 } ], 1, UpTo[ 9 ], Properties -> { },
      "StoppingCondition" -> ( Length[ # ] - Length[ DeleteDuplicates @ # ] >= 1 & ) ],
    walkSeqs @ RandomProtoWalk[ PathGraph[ { 1, 2 } ], 1, UpTo[ 9 ], Properties -> { },
      "StoppingCondition" -> ( With[ { w = Drop[ #, -2 ] }, Length[ w ] - Length[ DeleteDuplicates @ w ] >= 1 ] & ) ] },
  { { { 1, 2, 1 } }, { { 1, 2, 1, 2, 1 } } },
  TestID -> "RandomProtoWalk-stopping-delay-arithmetic"
]

(* n counts arrivals at visited vertices, whichever vertex: the bounce's
   second arrival is its fourth vertex *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ { 1, 2 } ], 1, UpTo[ 9 ], Properties -> { },
    "StoppingCondition" -> ( Length[ # ] - Length[ DeleteDuplicates @ # ] >= 2 & ) ],
  { { 1, 2, 1, 2 } },
  TestID -> "RandomProtoWalk-stopping-count-second-arrival"
]

(* the second firing, on the generic class: two isolated double points *)
VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    { w = BlockRandom[
        First @ walkSeqs @ RandomProtoWalk[ g, 1, UpTo[ 200 ], Properties -> genericRules,
            "StoppingCondition" -> ( Length[ # ] - Length[ DeleteDuplicates @ # ] >= 2 & ),
          "NextVertexFunction" -> RandomSample, RandomSeeding -> None ],
        RandomSeeding -> 1 ] },
    Length[ w ] - Length[ DeleteDuplicates @ w ] ],
  2,
  TestID -> "RandomProtoWalk-stopping-count-second-firing"
]

(* a condition awaiting a self-intersection the constraints exclude warns and
   runs to the budget *)
VerificationTest[
  walkSeqs @ RandomProtoWalk[ PathGraph[ Range[ 5 ] ], 1, Properties -> { "Simple" },
    "StoppingCondition" -> ( Length[ # ] - Length[ DeleteDuplicates @ # ] >= 1 & ) ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "RandomProtoWalk-dead-event-warns"
]

(* the endpoint is one stopping condition among many, and one predicate
   carries several: a walk touching 5 stops there and never reaches 9 *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { reps = walkSeqs @ endingAt[ RandomProtoWalk[ g, 1, UpTo[ 8 ], All, Properties -> { "Simple" },
        "StoppingCondition" -> ( Last[ # ] === 9 || MemberQ[ #, 5 ] & ) ], 9 ] },
    reps =!= { } && AllTrue[ reps, FreeQ[ #, 5 ] & ] ],
  True,
  TestID -> "RandomProtoWalk-endpoint-and-predicate-in-one-condition"
]

(* ===================== WalkSingularities ===================== *)

(* a simple path is free of every singularity *)
VerificationTest[
  WalkSingularities[ { 1, 2, 5, 8, 9 } ],
  <| "SelfIntersections" -> { }, "SelfTangencies" -> { }, "Cusps" -> { } |>,
  TestID -> "WalkSingularities-simple-path-empty"
]

(* the retraced arc around an apex is one cusp block, however deep; its
   coincidences are self-intersections, not a repeated arc *)
VerificationTest[
  WalkSingularities[ { 6, 5, 4, 3, 2, 3, 4, 7 } ],
  <| "SelfIntersections" -> { { 3, 7 }, { 4, 6 } }, "SelfTangencies" -> { },
     "Cusps" -> { { 3, 4, 5, 6, 7 } } |>,
  TestID -> "WalkSingularities-deep-cusp-one-block"
]

(* a walk revisiting a tree edge: the fold is one cusp, nothing else *)
VerificationTest[
  WalkSingularities[ { 2, 1, 3, 1, 4 } ],
  <| "SelfIntersections" -> { { 2, 4 } }, "SelfTangencies" -> { }, "Cusps" -> { { 2, 3, 4 } } |>,
  TestID -> "WalkSingularities-tree-fold-is-a-cusp"
]

(* an arc re-run in the same direction: both intervals ascend *)
VerificationTest[
  WalkSingularities[ { 1, 2, 5, 6, 3, 2, 5, 8 } ][ "SelfTangencies" ],
  { { { 2, 3 }, { 6, 7 } } },
  TestID -> "WalkSingularities-direct-tangency"
]

(* an arc retraced in reverse: the second interval descends *)
VerificationTest[
  WalkSingularities[ { 3, 2, 5, 8, 7, 4, 5, 2, 1 } ][ "SelfTangencies" ],
  { { { 2, 3 }, { 8, 7 } } },
  TestID -> "WalkSingularities-inverse-tangency"
]

(* an isolated double visit is a self-intersection and nothing else *)
VerificationTest[
  WalkSingularities[ { 2, 5, 4, 7, 8, 5, 6 } ],
  <| "SelfIntersections" -> { { 2, 6 } }, "SelfTangencies" -> { }, "Cusps" -> { } |>,
  TestID -> "WalkSingularities-double-visit"
]

(* a triple point is a self-intersection group of three positions *)
VerificationTest[
  WalkSingularities[ { 0, 1, 2, 3, 1, 4, 5, 1, 6 } ],
  <| "SelfIntersections" -> { { 2, 5, 8 } }, "SelfTangencies" -> { }, "Cusps" -> { } |>,
  TestID -> "WalkSingularities-triple-point"
]

(* winding twice round a loop repeats the arc, the intervals overlapping at
   one parameter *)
VerificationTest[
  WalkSingularities[ { 1, 2, 3, 1, 2, 3, 1 } ],
  <| "SelfIntersections" -> { { 1, 4, 7 }, { 2, 5 }, { 3, 6 } },
     "SelfTangencies" -> { { { 1, 4 }, { 4, 7 } } }, "Cusps" -> { } |>,
  TestID -> "WalkSingularities-open-winding"
]

(* an arc traversed three times is one group of three intervals *)
VerificationTest[
  WalkSingularities[ { 0, 1, 2, 5, 1, 2, 6, 1, 2, 7 } ][ "SelfTangencies" ],
  { { { 2, 3 }, { 5, 6 }, { 8, 9 } } },
  TestID -> "WalkSingularities-arc-traversed-thrice"
]

(* bouncing on one edge: three overlapping cusp blocks, and the fold arc
   re-run in the same direction *)
VerificationTest[
  WalkSingularities[ { 1, 2, 1, 2, 1 } ],
  <| "SelfIntersections" -> { { 1, 3, 5 }, { 2, 4 } }, "SelfTangencies" -> { { { 1, 3 }, { 3, 5 } } },
     "Cusps" -> { { 1, 2, 3 }, { 1, 2, 3, 4, 5 }, { 3, 4, 5 } } |>,
  TestID -> "WalkSingularities-bounce"
]

(* the same closed sequence: coincident endpoints as an open list, clean as a loop *)
VerificationTest[
  { WalkSingularities[ { 1, 2, 3, 4, 5, 6, 1 } ][ "SelfIntersections" ],
    WalkSingularities[ closedWalkGraph /@ { { 1, 2, 3, 4, 5, 6, 1 } } ] },
  { { { 1, 7 } }, { <| "SelfIntersections" -> { }, "SelfTangencies" -> { }, "Cusps" -> { } |> } },
  TestID -> "WalkSingularities-loop-closes-endpoint-coincidence"
]

(* wraparound on closed heads: the doubled edge folds at both vertices, each
   block cut where it would wrap onto itself *)
VerificationTest[
  WalkSingularities[ closedWalkGraph /@ { { 1, 2, 1 } } ][[ 1, "Cusps" ]],
  { { 1 }, { 2 } },
  TestID -> "WalkSingularities-loop-wraparound-cusps"
]

(* a doubled interval folds at both ends: two cusp blocks, positions in
   cyclic order *)
VerificationTest[
  WalkSingularities[ closedWalkGraph /@ { { 1, 2, 5, 2, 1 } } ][[ 1 ]],
  <| "SelfIntersections" -> { { 2, 4 } }, "SelfTangencies" -> { }, "Cusps" -> { { 4, 1, 2 }, { 2, 3, 4 } } |>,
  TestID -> "WalkSingularities-doubled-interval-two-cusps"
]

(* a periodic core is the multiply covered loop: one repeated arc tiling the cycle *)
VerificationTest[
  WalkSingularities[ closedWalkGraph /@ { { 1, 2, 3, 1, 2, 3, 1 } } ][[ 1 ]],
  <| "SelfIntersections" -> { { 1, 4 }, { 2, 5 }, { 3, 6 } },
     "SelfTangencies" -> { { { 1, 3 }, { 4, 6 } } }, "Cusps" -> { } |>,
  TestID -> "WalkSingularities-multiply-covered-loop"
]

(* figure-eight based at the cut vertex of the bowtie: one double visit *)
VerificationTest[
  WalkSingularities[ closedWalkGraph /@ { { 1, 2, 3, 4, 5, 3, 1 } } ][[ 1 ]],
  <| "SelfIntersections" -> { { 3, 6 } }, "SelfTangencies" -> { }, "Cusps" -> { } |>,
  TestID -> "WalkSingularities-figure-eight"
]

(* a repeated arc across the wrap of a closed core is read in lifted
   positions, mod m *)
VerificationTest[
  WalkSingularities[ closedWalkGraph /@ { { 3, 7, 1, 2, 3, 4, 5, 6, 2, 3 } } ][[ 1 ]],
  <| "SelfIntersections" -> { { 1, 5 }, { 4, 9 } }, "SelfTangencies" -> { { { 4, 5 }, { 9, 10 } } },
     "Cusps" -> { } |>,
  TestID -> "WalkSingularities-loop-wrapped-arc"
]

(* an arc retraced in reverse on a closed core *)
VerificationTest[
  WalkSingularities[ closedWalkGraph /@ { { 5, 2, 3, 6, 7, 8, 9, 3, 2, 4, 5 } } ][[ 1 ]],
  <| "SelfIntersections" -> { { 2, 9 }, { 3, 8 } }, "SelfTangencies" -> { { { 2, 3 }, { 9, 8 } } },
     "Cusps" -> { } |>,
  TestID -> "WalkSingularities-loop-inverse-tangency"
]

(* ===================== ProtoImmersedQ / ProtoGenericQ ===================== *)

(* hierarchy walk > immersed > generic on one crossing walk *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], w = { 2, 5, 4, 7, 8, 5, 6 } },
    { ProtoWalkQ[ g, w ], ProtoImmersedQ[ g, w ], ProtoGenericQ[ g, w ] } ],
  { True, True, True },
  TestID -> "ProtoGenericQ-crossing-is-generic"
]

(* a self-tangency is immersed but not generic *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], w = { 3, 2, 5, 8, 7, 4, 5, 2, 1 } },
    { ProtoImmersedQ[ g, w ], ProtoGenericQ[ g, w ] } ],
  { True, False },
  TestID -> "ProtoGenericQ-tangency-not-generic"
]

(* a cusp breaks immersion *)
VerificationTest[
  ProtoImmersedQ[ Graph[ { 1 <-> 2, 1 <-> 3, 1 <-> 4 } ], { 2, 1, 3, 1, 4 } ],
  False,
  TestID -> "ProtoImmersedQ-cusp-not-immersed"
]

VerificationTest[
  { ProtoImmersedQ[ GridGraph[ { 3, 3 } ], walkGraph /@ { { 1, 2, 5 }, { 1, 2, 1 } } ],
    ProtoImmersedQ[ GridGraph[ { 3, 3 } ], walkGraph /@ { { 1, 2, 5 }, { 2, 5, 8 } } ] },
  { False, True },
  TestID -> "ProtoImmersedQ-wrapper-AllTrue"
]

(* a self-crossing walk on the square torus grid is generic *)
VerificationTest[
  With[ { g = Graph[ Flatten @ Table[ UndirectedEdge[ { i, j }, # ] & /@
        { { Mod[ i + 1, 4 ], j }, { i, Mod[ j + 1, 4 ] } }, { i, 0, 3 }, { j, 0, 3 } ] ],
      w = { { 1, 2 }, { 2, 2 }, { 2, 1 }, { 3, 1 }, { 3, 2 }, { 2, 2 }, { 2, 3 } } },
    { WalkSingularities[ w ][ "SelfIntersections" ], ProtoGenericQ[ g, w ] } ],
  { { { 2, 6 } }, True },
  TestID -> "ProtoGenericQ-torus-grid-crossing"
]

(* open endpoint coincidence is an incidence, the closed heads are clean *)
VerificationTest[
  { ProtoGenericQ[ CycleGraph[ 6 ], { 1, 2, 3, 4, 5, 6, 1 } ],
    ProtoGenericQ[ CycleGraph[ 6 ], closedWalkGraph /@ { { 1, 2, 3, 4, 5, 6, 1 } } ],
    ProtoGenericQ[ CycleGraph[ 6 ], closedWalkGraph /@ { { 1, 2, 3, 4, 5, 6 } } ] },
  { False, True, True },
  TestID -> "ProtoGenericQ-open-vs-closed-endpoint"
]

(* the closing step of a string must be a graph edge *)
VerificationTest[
  ProtoGenericQ[ CycleGraph[ 6 ], closedWalkGraph /@ { { 1, 2, 3 } } ],
  False,
  TestID -> "ProtoGenericQ-string-wrap-edge-checked"
]

(* a multiply covered loop is not generic *)
VerificationTest[
  ProtoGenericQ[ Graph[ { 1 <-> 2, 2 <-> 3, 3 <-> 1, 3 <-> 4, 4 <-> 5, 5 <-> 3 } ],
    closedWalkGraph /@ { { 1, 2, 3, 1, 2, 3, 1 } } ],
  False,
  TestID -> "ProtoGenericQ-multiple-cover-not-generic"
]

(* the default RandomProtoWalk class (simple paths) is generic *)
VerificationTest[
  AllTrue[ walkSeqs @ RandomProtoWalk[ GridGraph[ { 3, 3 } ], 1, UpTo[ 4 ], All, Properties -> { "Simple" } ],
    w |-> ProtoGenericQ[ GridGraph[ { 3, 3 } ], w ] ],
  True,
  TestID -> "ProtoGenericQ-simple-paths-are-generic"
]

(* ===================== Singularity classes ===================== *)

(* each singularity class is a rule: "Simple" the census filter DuplicateFreeQ,
   {"Simple", "Window" -> 2} no cusp, and the rarer classes predicates on WalkSingularities,
   each exactly its filter over the bare walk class *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { bare = walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All ] },
    { class = rule |-> Sort @ walkSeqs @ RandomProtoWalk[ g, 1, { 6 }, All, Properties -> { rule } ] },
    { class[ "Simple" ] === Sort @ Select[ bare, DuplicateFreeQ ],
      class[ { "Simple", "Window" -> 2 } ] === Sort @ Select[ bare, WalkSingularities[ # ][ "Cusps" ] === { } & ],
      class[ w |-> Count[ w, Last @ w ] <= 2 ] === Sort @ Select[ bare, Max[ Counts @ # ] <= 2 & ],
      class[ w |-> WalkSingularities[ w ][ "SelfTangencies" ] === { } ] ===
        Sort @ Select[ bare, WalkSingularities[ # ][ "SelfTangencies" ] === { } & ] } ],
  { True, True, True, True },
  TestID -> "singularity-classes-equal-census-filters"
]

(* only "Simple" and "Geodesic" on the whole walk bound the class of RandomProtoWalk, so
   only they admit an unbounded budget: a window, a finite straightness, a user
   energy or a predicate does not; RandomProtoGeodesic at scale Infinity is bounded too *)
VerificationTest[
  With[ { g = PathGraph[ Range[ 4 ] ] },
    { MatchQ[ RandomProtoWalk[ g, 1, Infinity, All, Properties -> { w |-> Count[ w, Last @ w ] <= 2 } ], _RandomProtoWalk ],
      MatchQ[ RandomProtoWalk[ g, 1, Infinity, All, Properties -> { { "Simple", "Window" -> 3 } } ], _RandomProtoWalk ],
      MatchQ[ RandomProtoWalk[ g, 1, Infinity, All, Properties -> { w |-> 0.7 ( Count[ w, Last @ w ] - 1 ) } ], _RandomProtoWalk ],
      MatchQ[ RandomProtoWalk[ g, 1, Infinity, All, Properties -> { { "Geodesic", "Straightness" -> 5 } } ], _RandomProtoWalk ],
      walkSeqs @ RandomProtoWalk[ g, 1, Infinity, All, Properties -> { { "Simple", "Window" -> Infinity } } ],
      walkSeqs @ RandomProtoWalk[ g, 1, Infinity, All, Properties -> { "Geodesic" } ],
      walkSeqs @ RandomProtoGeodesic[ g, 1, Infinity, Infinity, All ] } ],
  { True, True, True, True, { { 1, 2, 3, 4 } }, { { 1, 2, 3, 4 } }, { { 1, 2, 3, 4 } } },
  TestID -> "only-a-bare-hard-rule-bounds-the-class"
]

(* ===================== ProtoWalkCrossingQ ===================== *)

(* straight through the centre of the 3-by-3 grid twice, once along each
   axis: the passes separate each other on the shell {1, 2}, a transverse
   crossing at scale 1; the ambient point, its multiset and the position pair
   all name it *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], w = { 1, 4, 5, 6, 9, 8, 5, 2, 3 } },
    { ProtoWalkCrossingQ[ g, w, 5, 1 ], ProtoWalkCrossingQ[ g, w, 5, 1 ],
      ProtoWalkCrossingQ[ g, w, { 3, 7 }, 1 ] } ],
  { True, True, True },
  TestID -> "ProtoWalkCrossingQ-straight-crossing-is-transverse"
]

(* two corner turns at the centre kiss on the shell: a double visit the
   census cannot tell from a crossing, and the sphere can *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], w = { 1, 2, 5, 4, 7, 8, 5, 6, 9 } },
    { ProtoGenericQ[ g, w ], ProtoWalkCrossingQ[ g, w, 5, 1 ] } ],
  { True, False },
  TestID -> "ProtoWalkCrossingQ-corner-kiss-is-not-a-crossing"
]

(* a pass has to leave the shell for its radial arc to cut it: a walk ending
   on the sphere resolves nothing *)
VerificationTest[
  ProtoWalkCrossingQ[ GridGraph[ { 3, 3 } ], { 4, 5, 6, 9, 8, 5, 2 }, 5, 1 ],
  False,
  TestID -> "ProtoWalkCrossingQ-truncated-pass-unresolved"
]

(* a point visited three times is no crossing *)
VerificationTest[
  ProtoWalkCrossingQ[ GridGraph[ { 3, 3 } ], { 2, 5, 4, 1, 2, 5, 8, 7, 4, 5, 6 }, 5, 1 ],
  False,
  TestID -> "ProtoWalkCrossingQ-triple-point-is-no-crossing"
]

(* the wrapper answers for all its realisations *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ProtoWalkCrossingQ[ g,
        walkGraph /@ { { 1, 4, 5, 6, 9, 8, 5, 2, 3 }, { 3, 6, 5, 4, 1, 2, 5, 8, 7 } }, 5, 1 ],
      ProtoWalkCrossingQ[ g,
        walkGraph /@ { { 1, 4, 5, 6, 9, 8, 5, 2, 3 }, { 1, 2, 5, 4, 7, 8, 5, 6, 9 } }, 5, 1 ] } ],
  { True, False },
  TestID -> "ProtoWalkCrossingQ-wrapper-AllTrue"
]

(* on the square torus grid the walk turns W -> S and E -> N at {2, 2}:
   generic, not a crossing; list-valued labels take the position pair *)
VerificationTest[
  With[ { g = Graph[ Flatten @ Table[ UndirectedEdge[ { i, j }, # ] & /@
        { { Mod[ i + 1, 4 ], j }, { i, Mod[ j + 1, 4 ] } }, { i, 0, 3 }, { j, 0, 3 } ] ],
      w = { { 0, 2 }, { 1, 2 }, { 2, 2 }, { 2, 1 }, { 3, 1 }, { 3, 2 }, { 2, 2 }, { 2, 3 }, { 2, 0 } } },
    { ProtoGenericQ[ g, w ], ProtoWalkCrossingQ[ g, w, { 3, 7 }, 1 ] } ],
  { True, False },
  TestID -> "ProtoWalkCrossingQ-torus-corner-kiss"
]

(* on a larger grid the straight crossing holds at scales 1 and 2 and is
   unresolved at scale 3, where the passes never leave the ball; two corner
   turns are no crossing at any scale *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ],
      straight = { 4, 11, 18, 25, 32, 39, 46, 47, 48, 41, 34, 27, 26, 25, 24, 23, 22 },
      corners = { 4, 11, 18, 25, 24, 23, 22, 29, 36, 43, 44, 45, 46, 39, 32, 25, 26, 27, 28 } },
    { ProtoWalkCrossingQ[ g, straight, 25, # ] & /@ { 1, 2, 3 },
      ProtoWalkCrossingQ[ g, corners, 25, # ] & /@ { 1, 2 } } ],
  { { True, True, False }, { False, False } },
  TestID -> "ProtoWalkCrossingQ-grid-scales"
]

(* in three dimensions the shell minus two radial cuts stays connected: no
   double point is a crossing *)
VerificationTest[
  ProtoWalkCrossingQ[ GridGraph[ { 5, 5, 5 } ],
    { 61, 62, 63, 64, 65, 90, 115, 114, 113, 88, 63, 38, 13 }, 63, 1 ],
  False,
  TestID -> "ProtoWalkCrossingQ-three-dimensions-no-crossing"
]

(* on a triangulated patch, where the exact sphere is itself a cycle, the
   straight crossing and a diagonal one are transverse at scales 1 and 2 *)
VerificationTest[
  With[ { g = EdgeAdd[ GridGraph[ { 7, 7 } ],
        UndirectedEdge[ #, # + 8 ] & /@ Select[ Range[ 42 ], Mod[ #, 7 ] != 0 & ] ],
      straight = { 4, 11, 18, 25, 32, 39, 46, 47, 48, 41, 34, 27, 26, 25, 24, 23, 22 },
      diagonal = { 4, 11, 18, 25, 32, 39, 46, 47, 48, 41, 33, 25, 17, 9, 1 } },
    { ProtoWalkCrossingQ[ g, straight, 25, # ] & /@ { 1, 2 },
      ProtoWalkCrossingQ[ g, diagonal, 25, # ] & /@ { 1, 2 } } ],
  { { True, True }, { True, True } },
  TestID -> "ProtoWalkCrossingQ-triangulated-patch"
]

(* a figure eight through the centre of the 5-by-5 grid, both passes
   straight: a crossing on the closed heads too *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { ProtoWalkCrossingQ[ g, closedWalkGraph /@ { { 13, 14, 19, 18, 13, 8, 7, 12, 13 } }, 13, 1 ],
      ProtoWalkCrossingQ[ g, closedWalkGraph /@ { { 13, 14, 19, 18, 13, 8, 7, 12 } }, 13, 1 ] } ],
  { True, True },
  TestID -> "ProtoWalkCrossingQ-figure-eight-loop"
]

(* ProtoGeodesic head: the representatives are the simple geodesics grown on
   both sides of the germ, returned as vertex lists *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Sort @ RandomProtoGeodesic[ g, ProtoGeodesic[ { 6, 7 }, Infinity ], All ] ===
      Sort @ walkSeqs @ RandomProtoGeodesic[ g, { 6, 7 }, Infinity, Infinity, All,
        Properties -> { "Simple" }, "Direction" -> "BothSides" ] ],
  True,
  TestID -> "ProtoGeodesic-representatives-are-RandomProtoGeodesic-BothSides"
]

(* a one-vertex germ is grown on both sides too: through the centre of the
   5-by-5 grid run 144 maximal geodesics, against 24 grown forward from it *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { Length @ RandomProtoGeodesic[ g, ProtoGeodesic[ { 13 }, Infinity ], All ],
      Length @ RandomProtoGeodesic[ g, 13, Infinity, Infinity, All ] } ],
  { 144, 24 },
  TestID -> "ProtoGeodesic-one-vertex-germ-runs-both-ways"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { Length @ RandomProtoGeodesic[ g, ProtoGeodesic[ { 6, 7 }, Infinity ], 2 ],
      MatchQ[ RandomProtoGeodesic[ g, ProtoGeodesic[ { 6, 7 }, Infinity ] ], { __Integer } ],
      MemberQ[ RandomProtoGeodesic[ g, ProtoGeodesic[ { 6, 7 }, Infinity ], All ],
      RandomProtoGeodesic[ g, ProtoGeodesic[ { 6, 7 }, Infinity ], 1 ][[ 1 ]] ] } ],
  { 2, True, True },
  TestID -> "ProtoGeodesic-count-and-random-sample"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { members = RandomProtoGeodesic[ g, ProtoGeodesic[ { 6, 7 }, Infinity ], All ] },
    ProtoMeasurement[ g, members, "VertexDensity" ] === KeySort @ Counts @ Catenate @ members ],
  True,
  TestID -> "ProtoGeodesic-members-ProtoMeasurement"
]

(* the representative of a germ at a finite scale is a simple geodesic at that scale: without the
   simple class the budget Infinity would leave the class unbounded and the call unevaluated *)
VerificationTest[
  With[ { g = GridGraph[ { 6, 6 } ] },
    { one = RandomProtoGeodesic[ g, ProtoGeodesic[ { 1 }, 2 ] ],
      some = RandomProtoGeodesic[ g, ProtoGeodesic[ { 1, 2 }, 3 ], 3 ] },
    { ProtoGeodesicQ[ g, one, 2 ] && DuplicateFreeQ[ one ],
      Length[ some ] === 3 && AllTrue[ some, ProtoGeodesicQ[ g, #, 3 ] && DuplicateFreeQ[ # ] && SequenceCount[ #, { 1, 2 } ] === 1 & ] } ],
  { True, True },
  TestID -> "ProtoGeodesic-representative-at-finite-scale-is-simple"
]

(* ===================== The window graph of ProtoGeodesic ===================== *)

(* the vertex sequences of the walks of k edges from the germ's window: the germ, then the last vertex of each window *)
windowWalks[ g_Graph, germ_List, scale_, k_Integer ] :=
  With[ { wg = ProtoMeasurement[ g, ProtoGeodesic[ germ, scale ], "Graph" ] },
    { out = GroupBy[ EdgeList @ wg, First -> Last ] },
    Sort @ Map[
      walk |-> Join[ germ, If[ scale === Infinity, Rest @ walk, Last /@ Rest @ walk ] ],
      Nest[ walks |-> Catenate[ ( walk |-> ( Append[ walk, # ] & ) /@ Lookup[ out, Key @ Last @ walk, { } ] ) /@ walks ],
        { { If[ scale === Infinity, Last @ germ, Take[ germ, -Min[ scale, Length @ germ ] ] ] } }, k ] ] ]

(* the walks of the window graph from the germ's window are exactly the scale-r geodesics extending the germ forward, revisits included *)
VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    Table[
      windowWalks[ g, germ, scale, 5 ] ===
        Sort[ Last /@ VertexList[ # ] & /@ RandomProtoGeodesic[ g, germ, scale, { 5 }, All, Properties -> { }, "Direction" -> "Forward" ] ],
      { germ, { { 41 }, { 41, 42, 51 } } }, { scale, { 2, 3, Infinity } } ] ],
  { { True, True, True }, { True, True, True } },
  TestID -> "ProtoGeodesic-window-graph-walks-are-the-finder-geodesics"
]

(* the window graph has no budget, so its cycles are the closed geodesics: at scale 2 the squares of the grid, at scale 1 the grid itself
   with both orientations of every edge *)
VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    { AcyclicGraphQ @ ProtoMeasurement[ g, ProtoGeodesic[ { 41, 42 }, 2 ], "Graph" ],
      { VertexCount @ #, EdgeCount @ # } & @ ProtoMeasurement[ g, ProtoGeodesic[ { 41, 42 }, 1 ], "Graph" ] } ],
  { False, { 81, 288 } },
  TestID -> "ProtoGeodesic-window-graph-has-cycles"
]

(* at scale Infinity the window is the last vertex: from a vertex germ the graph is the pencil's ray DAG, from a longer germ the part of
   the ray DAG of its ends reachable from its last vertex *)
VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ],
          sameQ = { a, b } |-> Sort @ VertexList @ a === Sort @ VertexList @ b && Sort @ EdgeList @ a === Sort @ EdgeList @ b },
    { ray = ProtoMeasurement[ g, ProtoHalfLine[ 41, 51 ], "Graph" ] },
    { sameQ[ ProtoMeasurement[ g, ProtoGeodesic[ { 41 }, Infinity ], "Graph" ], ProtoMeasurement[ g, ProtoHalfLine[ 41, 41 ], "Graph" ] ],
      sameQ[ ProtoMeasurement[ g, ProtoGeodesic[ { 41, 42, 51 }, Infinity ], "Graph" ], Subgraph[ ray, VertexOutComponent[ ray, 51 ] ] ] } ],
  { True, True },
  TestID -> "ProtoGeodesic-window-graph-at-Infinity-is-the-ray-graph"
]

(* a germ that is no geodesic at the scale has no window graph *)
VerificationTest[
  With[ { g = GridGraph[ { 9, 9 } ] },
    { MatchQ[ ProtoMeasurement[ g, ProtoGeodesic[ { 41, 42, 41 }, 2 ], "Graph" ], _ProtoMeasurement ],
      MatchQ[ ProtoMeasurement[ g, ProtoGeodesic[ { 41, 43 }, 2 ], "Graph" ], _ProtoMeasurement ] } ],
  { True, True },
  TestID -> "ProtoGeodesic-window-graph-non-geodesic-germ-unevaluated"
]


(* ===== Refused calls stay unevaluated ===== *)

(* the cusp-free class {"Simple", "Window" -> 2} is infinite -- winding a long cycle never cusps -- so an unbounded kspec is a non-match *)
VerificationTest[
  MatchQ[ RandomProtoWalk[ GridGraph[ { 4, 4 } ], 1, Infinity, 1, Properties -> { { "Simple", "Window" -> 2 } } ], _RandomProtoWalk ],
  True,
  TestID -> "RandomProtoWalk-pointed-unbounded-unevaluated"
]

VerificationTest[
  MatchQ[ RandomProtoWalk[ GridGraph[ { 3, 3 } ], { 1, 2 }, Infinity, 1, Properties -> { { "Simple", "Window" -> 2 } },
      "Direction" -> "BothSides" ], _RandomProtoWalk ],
  True,
  TestID -> "RandomProtoWalk-walk-germ-unbounded-unevaluated"
]

(* the argument after the germ is the scale: at a scale naming a vertex, the
   class of shortest windows at a finite scale is unbounded, so kspec Infinity is
   refused -- there is no two-point reading *)
VerificationTest[
  MatchQ[ RandomProtoGeodesic[ GridGraph[ { 9, 9 } ], 41, 61, Infinity, All ], _RandomProtoGeodesic ],
  True,
  TestID -> "RandomProtoGeodesic-vertex-after-the-germ-is-a-scale"
]

(* the shortest window at a finite scale does not bound the class *)
VerificationTest[
  MatchQ[ RandomProtoGeodesic[ CycleGraph[ 6 ], { 1 }, 2 ], _RandomProtoGeodesic ],
  True,
  TestID -> "RandomProtoGeodesic-unbounded-finite-scale-unevaluated"
]

(* under "BothSides" the condition reads the whole walk, both tips: on the
   middle row of the 7-by-7 grid the walk through {24, 25} stops at whichever
   tip arrives first, at 22 on the left or at 28 on the right *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { ws = walkSeqs @ RandomProtoGeodesic[ g, { 24, 25 }, Infinity, Infinity, All, "Direction" -> "BothSides",
        "StoppingCondition" -> ( First[ # ] === 22 || Last[ # ] === 28 & ) ] },
    { ws =!= { },
      AllTrue[ ws, Count[ Most @ Rest @ #, 22 | 28 ] == 0 & ],
      MemberQ[ ws, { 22, 23, 24, 25, 26, 27 } ], MemberQ[ ws, { 23, 24, 25, 26, 27, 28 } ] } ],
  { True, True, True, True },
  TestID -> "RandomProtoWalk-BothSides-condition-reads-both-tips"
]

(* ===================== Rules: a window and a weight ===================== *)

(* the blog's controlled randomness, one line per walk: nine steps from the
   centre of the square mesh, the straightness at window 5 at β = 0, 1, 5; at
   β = 0 the property is indifferent, so Automatic draws the uniform walk,
   not the canonical one, which goes back and forth on one edge *)
VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareMeshGraph", "Medium", "KeepCoordinates" -> True ] },
    { c = ( SeedRandom[ 1 ]; RandomProtoPoint[ g, GraphCenter[ g ], RandomSeeding -> None ] ) },
    { ws = Table[ BlockRandom[ RandomProtoWalk[ g, c, UpTo[ 9 ], Properties -> { { "Geodesic", "Window" -> 5, "Straightness" -> b } }, RandomSeeding -> None ], RandomSeeding -> 3 ],
        { b, { 0, 1, 5 } } ] },
    { AllTrue[ ws, GraphQ ], EdgeCount /@ ws, AllTrue[ walkSeq /@ ws, First[ # ] === c && ProtoWalkQ[ g, # ] & ],
      Length @ DeleteDuplicates @ walkSeq @ First @ ws > 2 } ],
  { True, { 9, 9, 9 }, True, True },
  TestID -> "RandomProtoWalk-soft-shortest-one-line-per-walk"
]

(* the walk that rarely crosses itself, a return weighed p by the user energy
   -Log[p] (visits): at p = 0.01 a return is rare, at p = 1 every walk weighs alike *)
VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareMeshGraph", "Medium", "KeepCoordinates" -> True ] },
    { c = ( SeedRandom[ 1 ]; RandomProtoPoint[ g, GraphCenter[ g ], RandomSeeding -> None ] ) },
    { ws = Table[ BlockRandom[ walkSeq @ RandomProtoWalk[ g, c, UpTo[ 12 ], Properties -> { w |-> -Log[ p ] ( Count[ w, Last @ w ] - 1 ) },
        "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], RandomSeeding -> 3 ], { p, { 0.01, 0.1, 1 } } ] },
    { Length[ # ] - Length[ DeleteDuplicates @ # ] & /@ ws, AllTrue[ ws, ProtoWalkQ[ g, # ] & ] } ],
  { { 0, 0, 3 }, True },
  TestID -> "RandomProtoWalk-soft-simple-rarely-crosses"
]

(* a property is any energy of the window: the walk pulled toward q by the
   weight Exp[ -1.2 d(tip, q) ] at window 1 ends nearer q than the uniform
   random walk, in the mean over forty seeds *)
VerificationTest[
  With[ { g = GridGraph[ { 20, 20 } ], start = 1, q = 400 },
    { endDistance = rules |-> Mean @ Table[
        BlockRandom[ GraphDistance[ g, Last @ walkSeq @ RandomProtoWalk[ g, start, UpTo[ 20 ], Properties -> rules,
          "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ], q ], RandomSeeding -> seed ], { seed, 40 } ] },
    endDistance[ { { w |-> 1.2 GraphDistance[ g, Last @ w, q ], "Window" -> 1 } } ] < endDistance[ { } ] ],
  True,
  TestID -> "RandomProtoWalk-energy-function-pulls-toward-a-point"
]

(* a predicate is the 0/Infinity energy, False forbidding the window: the
   predicate at window 2 gives the walks 2.0.2 gave with its global window at 2 *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort @ walkSeqs @ RandomProtoWalk[ g, 13, { 4 }, All,
      Properties -> { "Simple", { ( w |-> VertexDegree[ g, First @ w ] + VertexDegree[ g, Last @ w ] >= 7 ), "Window" -> 2 } } ] ],
  { { 13, 8, 3, 2, 7 }, { 13, 8, 3, 4, 9 }, { 13, 8, 7, 2, 3 }, { 13, 8, 7, 6, 11 }, { 13, 8, 7, 12, 11 }, { 13, 8, 7, 12, 17 },
    { 13, 8, 9, 4, 3 }, { 13, 8, 9, 10, 15 }, { 13, 8, 9, 14, 15 }, { 13, 8, 9, 14, 19 }, { 13, 12, 7, 2, 3 }, { 13, 12, 7, 6, 11 },
    { 13, 12, 7, 8, 3 }, { 13, 12, 7, 8, 9 }, { 13, 12, 11, 6, 7 }, { 13, 12, 11, 16, 17 }, { 13, 12, 17, 16, 11 }, { 13, 12, 17, 18, 19 },
    { 13, 12, 17, 18, 23 }, { 13, 12, 17, 22, 23 }, { 13, 14, 9, 4, 3 }, { 13, 14, 9, 8, 3 }, { 13, 14, 9, 8, 7 }, { 13, 14, 9, 10, 15 },
    { 13, 14, 15, 10, 9 }, { 13, 14, 15, 20, 19 }, { 13, 14, 19, 18, 17 }, { 13, 14, 19, 18, 23 }, { 13, 14, 19, 20, 15 },
    { 13, 14, 19, 24, 23 }, { 13, 18, 17, 12, 7 }, { 13, 18, 17, 12, 11 }, { 13, 18, 17, 16, 11 }, { 13, 18, 17, 22, 23 },
    { 13, 18, 19, 14, 9 }, { 13, 18, 19, 14, 15 }, { 13, 18, 19, 20, 15 }, { 13, 18, 19, 24, 23 }, { 13, 18, 23, 22, 17 },
    { 13, 18, 23, 24, 19 } },
  TestID -> "RandomProtoWalk-windowed-predicate-is-the-2.0.2-class"
]

(* no combination of property and order is refused: Identity and a function
   order ignore the weights, so a weighted property under them gives the walks
   of the hard rules alone *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { soft = { order, rules } |-> RandomProtoWalk[ g, 6, { 4 }, 5, Properties -> rules, "NextVertexFunction" -> order, RandomSeeding -> None ] },
    { soft[ Identity, { "Simple", { "Geodesic", "Window" -> 3, "Straightness" -> 1.2 } } ] === soft[ Identity, { "Simple" } ],
      soft[ Reverse, { "Simple", { "Geodesic", "Window" -> 3, "Straightness" -> 1.2 } } ] === soft[ Reverse, { "Simple" } ] } ],
  { True, True },
  TestID -> "RandomProtoWalk-no-rule-and-order-is-refused"
]

(* the straightness of "Geodesic" is one minus the mean gain g(c) = Mean[ d(w_i, c) - d(w_i, tip) ] over
   the window vertices before the tip: written out as a user energy scaled by β it gives the same walks,
   walk for walk, under every weighted order, window and finite β *)
VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareMeshGraph", "Medium", "KeepCoordinates" -> True ] },
    { c = First @ GraphCenter @ g,
      energy = w |-> If[ Length[ w ] < 3, 0,
        1 - Mean @ Table[ GraphDistance[ g, w[[ i ]], Last @ w ] - GraphDistance[ g, w[[ i ]], w[[ -2 ]] ], { i, Length[ w ] - 2 } ] ] },
    Union @ Flatten @ Table[
      RandomProtoWalk[ g, c, { 8 }, Properties -> { "Simple", { "Geodesic", "Window" -> r, "Straightness" -> b } }, "NextVertexFunction" -> order, RandomSeeding -> seed ] ===
        RandomProtoWalk[ g, c, { 8 }, Properties -> { "Simple", { w |-> b energy[ w ], "Window" -> r } }, "NextVertexFunction" -> order, RandomSeeding -> seed ],
      { order, { Automatic, RandomSample, RandomChoice } }, { b, { 0, 1.2, 5 } }, { r, { 3, Infinity } }, { seed, 2 } ] ],
  { True },
  TestID -> "RandomProtoWalk-Straightness-is-one-minus-the-mean-gain"
]

(* on the square grid the step straight on and the two turns by 90 degrees all move away from every earlier
   vertex, gain 1 and energy 0, while the step back has gain -1 and energy 2: "Geodesic" keeps the three, the
   staircase limit of the rule *)
VerificationTest[
  With[ { g = NearestNeighborGraph[ Tuples[ Range @ 5, 2 ] ] },
    Sort[ Last /@ walkSeqs @ RandomProtoWalk[ g, { { 1, 3 }, { 2, 3 }, { 3, 3 } }, { 1 }, All, Properties -> { "Geodesic" } ] ] ],
  { { 3, 2 }, { 3, 4 }, { 4, 3 } },
  TestID -> "RandomProtoWalk-Straightness-keeps-the-grid-turns"
]

(* at a large β every step takes a candidate of least energy, and a walk whose
   steps all have energy 0 is a shortest path at the scale of its window: on the
   square grid from the centre it always is *)
VerificationTest[
  With[ { g = GridGraph[ { 11, 11 } ] },
    Table[ ProtoGeodesicQ[ g, walkSeq @ RandomProtoWalk[ g, 61, { 5 }, Properties -> { "Simple", { "Geodesic", "Window" -> r, "Straightness" -> 1000 } },
        RandomSeeding -> seed ], r ], { r, { 2, 3, Infinity } }, { seed, 5 } ] ],
  ConstantArray[ True, { 3, 5 } ],
  TestID -> "RandomProtoWalk-Straightness-Infinity-is-geodesic-on-the-grid"
]

(* under "BothSides" the window of a step is the joined walk: a joint move
   draws the back end, then the front end on the walk with its new back end,
   so at a large β the two halves are one shortest path *)
VerificationTest[
  With[ { g = GridGraph[ { 11, 11 } ] },
    Table[ ProtoGeodesicQ[ g, walkSeq @ RandomProtoWalk[ g, 61, { 4 }, Properties -> { "Simple", { "Geodesic", "Straightness" -> 1000 } },
        "Direction" -> "BothSides", "NextVertexFunction" -> order, RandomSeeding -> seed ] ],
      { order, { Automatic, RandomChoice } }, { seed, 10 } ] ],
  ConstantArray[ True, { 2, 10 } ],
  TestID -> "RandomProtoWalk-Straightness-BothSides-is-one-walk"
]

(* a weight far below $MachineEpsilon of the step's best is never drawn and is
   tried last, so no β draws a candidate twice: the two-sided walk of Renata's
   item 4 at β = 20, 30, 700 and 10^6 has its full 24 edges and no repeat *)
VerificationTest[
  With[ { core = CenterGraph[ ProtoSubstrate[ "SquareMeshGraph", "Large", "KeepCoordinates" -> True ], Scaled[ 9 / 10 ] ] },
    { c = First @ GraphCenter @ core },
    Table[ With[ { w = RandomProtoWalk[ core, c, { 12 }, Properties -> { "Simple", { "Geodesic", "Straightness" -> b } }, "Direction" -> "BothSides", RandomSeeding -> 1 ] },
        { EdgeCount @ w, DuplicateFreeQ @ walkSeq @ w } ], { b, { 20, 30, 700, 10^6 } } ] ],
  ConstantArray[ { 24, True }, 4 ],
  TestID -> "RandomProtoWalk-Straightness-large-beta-no-repeat"
]

(* the rule triples and "Stretched" of 2.11 and the soft "Simple" of 2.12 are refused,
   unevaluated, with a message naming the property that replaces them *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    MatchQ[ RandomProtoWalk[ g, 1, { 3 }, Properties -> { "Simple", { "Shortest", 3, 0.3 } } ], _RandomProtoWalk ] ],
  True,
  TestID -> "RandomProtoWalk-soft-Shortest-unevaluated"
]

(* bare "Geodesic" is the rule of RandomProtoGeodesic: the same walks seed for seed in
   either direction, and the same class *)
VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareMeshGraph", "Medium" ] },
    { c = First @ GraphCenter @ g },
    Union @ Flatten @ {
      Table[ walkSeq @ RandomProtoGeodesic[ g, c, r, { 8 }, "Direction" -> dir, RandomSeeding -> seed ] ===
          walkSeq @ RandomProtoWalk[ g, c, { 8 }, Properties -> { { "Geodesic", "Window" -> r } }, "Direction" -> dir, RandomSeeding -> seed ],
        { r, { 2, Infinity } }, { dir, { "Forward", "BothSides" } }, { seed, 3 } ],
      Table[ Sort @ walkSeqs @ RandomProtoGeodesic[ g, c, r, { 5 }, All ] ===
          Sort @ walkSeqs @ RandomProtoWalk[ g, c, { 5 }, All, Properties -> { { "Geodesic", "Window" -> r } } ], { r, { 2, 3, Infinity } } ] } ],
  { True },
  TestID -> "RandomProtoWalk-Geodesic-is-RandomProtoGeodesic"
]

(* the candidates of least energy are the ones MinimalBy returns as the next-vertex
   function: with the end defect of the window of scale 3 as the energy it is the
   class of the order MaximalBy[w |-> d(First @ w, Last @ w)] on 2.0.2, 246 of the 2730
   simple walks of five edges from the centre of the triangular tiling *)
VerificationTest[
  With[ { t = ProtoSubstrate[ "TriangularTilingGraph", "Small" ] },
    { c = First @ GraphCenter @ t },
    { defect = w |-> Length[ w ] - 1 - GraphDistance[ t, First @ w, Last @ w ] },
    { least = Sort @ walkSeqs @ RandomProtoWalk[ t, c, { 5 }, All, Properties -> { "Simple" },
        "NextVertexFunction" -> { windows |-> MinimalBy[ windows, defect ], 3 } ],
      farthest = Sort @ walkSeqs @ RandomProtoWalk[ t, c, { 5 }, All, Properties -> { "Simple" },
        "NextVertexFunction" -> { MaximalBy[ w |-> GraphDistance[ t, First @ w, Last @ w ] ], 3 } ] },
    { Length @ least, least === farthest, Take[ least, 3 ] } ],
  { 246, True, { { 2, 1, 6, 17, 34, 57 }, { 2, 1, 6, 17, 34, 58 }, { 2, 1, 6, 17, 35, 47 } } },
  TestID -> "RandomProtoWalk-least-energy-is-MinimalBy"
]

(* Unsupported options and removed spellings remain unevaluated: the global window, the old rule
   names, the automatic direction, the integer and delayed conditions, and the
   property spellings of 2.12 *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    MatchQ[ #, _RandomProtoWalk ] & /@ {
      RandomProtoWalk[ g, 1, { 3 }, "ProtoScale" -> 2 ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { "Minimizing" } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { "Immersed" } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { "Generic" } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { "Exclude" -> "Cusps" } ],
      RandomProtoWalk[ g, { 1, 2 }, { 3 }, "Direction" -> Automatic ],
      RandomProtoWalk[ g, 1, { 3 }, "StoppingCondition" -> 1 ],
      RandomProtoWalk[ g, 1, { 3 }, "StoppingCondition" -> { Last[ # ] === 4 &, "Delay" -> 1 } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { { "Simple", 2 } } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { "Straightness" -> 1.2 } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { ( Length[ # ] & ) -> 2 } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { { "Simple", Infinity, 0.5 } } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { { "Stretched", 2 } } ],
      RandomProtoWalk[ g, 1, Infinity, Properties -> { "Shortest" } ],
      RandomProtoWalk[ g, 1, { 3 }, Properties -> { { Length[ # ] &, 2, 0.5 } } ] } ],
  ConstantArray[ True, 15 ],
  TestID -> "RandomProtoWalk-removed-spellings-unevaluated"
]

(* "Simple" at a window forbids a return only within it: round a hexagon of
   the hexagonal tiling the walk comes back after six edges, which window 3 and
   window 5 admit and window 6 and the bare rule refuse *)
VerificationTest[
  With[ { h = ProtoSubstrate[ "HexagonalTilingGraph", "Small" ] },
    { c = First @ GraphCenter @ h },
    { closed = rules |-> Count[ walkSeqs @ RandomProtoWalk[ h, c, { 6 }, All, Properties -> rules ], w_ /; Last @ w === c ] },
    closed /@ { { { "Simple", "Window" -> 3 } }, { { "Simple", "Window" -> 5 } }, { { "Simple", "Window" -> 6 } }, { "Simple" } } ],
  { 6, 6, 0, 0 },
  TestID -> "RandomProtoWalk-windowed-Simple-admits-the-hexagon"
]

(* a soft rule never changes the class, only its order: under All every
   order gives the class of the hard rules alone *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { class = Sort @ walkSeqs @ RandomProtoWalk[ g, 6, { 4 }, All, Properties -> { "Simple" }, "NextVertexFunction" -> Identity, RandomSeeding -> None ] },
    BlockRandom[
      Sort @ walkSeqs @ RandomProtoWalk[ g, 6, { 4 }, All, Properties -> { "Simple", { "Geodesic", "Window" -> 3, "Straightness" -> 1.2 } }, "NextVertexFunction" -> #, RandomSeeding -> None ] === class,
      RandomSeeding -> 5 ] & /@ { Identity, Automatic, RandomSample } ],
  { True, True, True },
  TestID -> "RandomProtoWalk-soft-rule-keeps-the-class"
]

(* β = 0 weighs every candidate alike: under a seed it is the plain
   RandomSample, written or as Automatic; and the weighted permutation still
   backtracks, so an exact budget finds a walk wherever the canonical order does *)
VerificationTest[
  With[ { g = GridGraph[ { 12, 12 } ] },
    { BlockRandom[ RandomProtoWalk[ g, 66, UpTo[ 8 ], 3, Properties -> { "Simple", { "Geodesic", "Window" -> 3, "Straightness" -> 0 } }, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ],
        RandomSeeding -> 4 ] ===
        BlockRandom[ RandomProtoWalk[ g, 66, UpTo[ 8 ], 3, Properties -> { "Simple", { "Geodesic", "Window" -> 3, "Straightness" -> 0 } }, RandomSeeding -> None ], RandomSeeding -> 4 ] ===
        BlockRandom[ RandomProtoWalk[ g, 66, UpTo[ 8 ], 3, Properties -> { "Simple" }, "NextVertexFunction" -> RandomSample, RandomSeeding -> None ], RandomSeeding -> 4 ],
      AllTrue[ Tuples[ { { 1, 66, 144 }, { 10, 40 } } ], Apply[ { v, k } |->
        GraphQ @ RandomProtoWalk[ g, v, { k }, Properties -> { "Simple" }, RandomSeeding -> None ] ===
          GraphQ @ BlockRandom[ RandomProtoWalk[ g, v, { k }, Properties -> { "Simple", { "Geodesic", "Window" -> 4, "Straightness" -> 1.2 } }, RandomSeeding -> None ], RandomSeeding -> 6 ] ] ] } ],
  { True, True },
  TestID -> "RandomProtoWalk-weight-one-is-uniform-and-exact-budgets-are-met"
]

(* the physicist's walk on the 30-by-30 grid, forty seeds, thirty steps: the
   end-to-end distance per edge falls as the straightness at window 8 is
   weighted more weakly, β = 1.2, 0.5, 0 (above β = 1 it saturates near 0.91:
   on the grid every staircase is a shortest path), and the self-intersections
   rise as they cost less *)
VerificationTest[
  With[ { g = GridGraph[ { 30, 30 } ], start = 435 },
    { mean = { rules, f } |-> Mean @ Table[
        BlockRandom[ f @ walkSeq @ RandomProtoWalk[ g, start, UpTo[ 30 ], Properties -> rules, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
          RandomSeeding -> seed ], { seed, 40 } ],
      stretch = w |-> N[ GraphDistance[ g, First @ w, Last @ w ] / ( Length[ w ] - 1 ) ],
      crossings = w |-> Length[ w ] - Length[ DeleteDuplicates @ w ] },
    { Greater @@ ( mean[ { { "Geodesic", "Window" -> 8, "Straightness" -> # } }, stretch ] & /@ { 1.2, 0.5, 0 } ),
      Less @@ ( mean[ #, crossings ] & /@ { { "Simple" }, { w |-> -Log[ 0.1 ] ( Count[ w, Last @ w ] - 1 ) }, { } } ) } ],
  { True, True },
  TestID -> "RandomProtoWalk-soft-rules-interpolate"
]

(* "Forward" is the default for every germ: a two-vertex germ grows after its
   last vertex only; "Backward" grows before its first *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { fwd = walkSeqs @ RandomProtoWalk[ g, { 1, 2 }, UpTo[ 2 ], All, Properties -> { "Simple" } ],
      bwd = walkSeqs @ RandomProtoWalk[ g, { 1, 2 }, UpTo[ 2 ], All, Properties -> { "Simple" }, "Direction" -> "Backward" ] },
    { AllTrue[ fwd, Take[ #, 2 ] === { 1, 2 } & ], AllTrue[ bwd, Take[ #, -2 ] === { 1, 2 } & ],
      Sort @ bwd === Sort[ Reverse /@ walkSeqs @ RandomProtoWalk[ g, { 2, 1 }, UpTo[ 2 ], All, Properties -> { "Simple" } ] ] } ],
  { True, True, True },
  TestID -> "RandomProtoWalk-Forward-default-for-every-germ"
]

(* the straightening tutorial's beams on the square tiling: RandomProtoGeodesic
   with All returns the class 2.0.2 returned, at every scale (count and hash
   of the sorted vertex sequences) *)
VerificationTest[
  With[ { g = ( SeedRandom[ 2 ]; ProtoSubstrate[ "SquareTilingGraph", "Large", "KeepCoordinates" -> True ] ) },
    { c = First @ GraphCenter @ g },
    { germ = First @ RandomProtoSegment[ g, ProtoSegment[ First @ Keys @ ProtoMeasurement[ g, ProtoShell[ c, 8 ], "VertexDensity" ], c ], 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ] },
    { walks = Sort @ walkSeqs @ RandomProtoGeodesic[ g, germ, 2, { 10 }, All, RandomSeeding -> None ] },
    { Length @ walks, Hash @ walks } ],
  { 59049, 4937401386186909691 },
  TestID -> "RandomProtoGeodesic-tutorial-beam-scale-2"
]

VerificationTest[
  With[ { g = ( SeedRandom[ 2 ]; ProtoSubstrate[ "SquareTilingGraph", "Large", "KeepCoordinates" -> True ] ) },
    { c = First @ GraphCenter @ g },
    { germ = First @ RandomProtoSegment[ g, ProtoSegment[ First @ Keys @ ProtoMeasurement[ g, ProtoShell[ c, 8 ], "VertexDensity" ], c ], 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ] },
    { walks = Sort @ walkSeqs @ RandomProtoGeodesic[ g, germ, 3, { 10 }, All, RandomSeeding -> None ] },
    { Length @ walks, Hash @ walks } ],
  { 5741, 1211033947011603389 },
  TestID -> "RandomProtoGeodesic-tutorial-beam-scale-3"
]

VerificationTest[
  With[ { g = ( SeedRandom[ 2 ]; ProtoSubstrate[ "SquareTilingGraph", "Large", "KeepCoordinates" -> True ] ) },
    { c = First @ GraphCenter @ g },
    { germ = First @ RandomProtoSegment[ g, ProtoSegment[ First @ Keys @ ProtoMeasurement[ g, ProtoShell[ c, 8 ], "VertexDensity" ], c ], 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ] },
    { walks = Sort @ walkSeqs @ RandomProtoGeodesic[ g, germ, 4, { 10 }, All, RandomSeeding -> None ] },
    { Length @ walks, Hash @ walks } ],
  { 2296, 7425623505775655544 },
  TestID -> "RandomProtoGeodesic-tutorial-beam-scale-4"
]

VerificationTest[
  With[ { g = ( SeedRandom[ 2 ]; ProtoSubstrate[ "SquareTilingGraph", "Large", "KeepCoordinates" -> True ] ) },
    { c = First @ GraphCenter @ g },
    { germ = First @ RandomProtoSegment[ g, ProtoSegment[ First @ Keys @ ProtoMeasurement[ g, ProtoShell[ c, 8 ], "VertexDensity" ], c ], 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ] },
    { walks = Sort @ walkSeqs @ RandomProtoGeodesic[ g, germ, 5, { 10 }, All, RandomSeeding -> None ] },
    { Length @ walks, Hash @ walks } ],
  { 1496, 1532773979078602271 },
  TestID -> "RandomProtoGeodesic-tutorial-beam-scale-5"
]

VerificationTest[
  With[ { g = ( SeedRandom[ 2 ]; ProtoSubstrate[ "SquareTilingGraph", "Large", "KeepCoordinates" -> True ] ) },
    { c = First @ GraphCenter @ g },
    { germ = First @ RandomProtoSegment[ g, ProtoSegment[ First @ Keys @ ProtoMeasurement[ g, ProtoShell[ c, 8 ], "VertexDensity" ], c ], 1, "NextVertexFunction" -> Identity, RandomSeeding -> None ] },
    { walks = Sort @ walkSeqs @ RandomProtoGeodesic[ g, germ, Infinity, { 10 }, All, RandomSeeding -> None ] },
    { Length @ walks, Hash @ walks } ],
  { 1024, 2474424299912191782 },
  TestID -> "RandomProtoGeodesic-tutorial-beam-scale-Infinity"
]

(* ===== the readings of ProtoGeodesic are read off its members ===== *)

(* on the 6-cycle the members at scale 2 through an edge are the five Hamiltonian paths holding it: every vertex lies on all five *)
VerificationTest[
  ProtoMeasurement[ CycleGraph[ 6 ], ProtoGeodesic[ { 1, 2 }, 2 ], { "VertexDensity", "Cardinality", "Length" } ],
  <| "VertexDensity" -> <| 1 -> 5, 2 -> 5, 3 -> 5, 4 -> 5, 5 -> 5, 6 -> 5 |>, "Cardinality" -> 5, "Length" -> 5 |>,
  TestID -> "ProtoGeodesic-readings-on-the-6-cycle"
]

(* on a path the one member through an edge at scale Infinity is the whole path, extended backwards as well as forwards *)
VerificationTest[
  ProtoMeasurement[ PathGraph[ Range[ 5 ] ], ProtoGeodesic[ { 2, 3 }, Infinity ], { "VertexDensity", "EdgeDensity", "Cardinality" } ],
  <| "VertexDensity" -> <| 1 -> 1, 2 -> 1, 3 -> 1, 4 -> 1, 5 -> 1 |>,
     "EdgeDensity" -> <| DirectedEdge[ 1, 2 ] -> 1, DirectedEdge[ 2, 3 ] -> 1, DirectedEdge[ 3, 4 ] -> 1, DirectedEdge[ 4, 5 ] -> 1 |>,
     "Cardinality" -> 1 |>,
  TestID -> "ProtoGeodesic-readings-on-a-path"
]

(* the vertex density counts the members through each vertex, at a finite scale and at Infinity *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 4 } ] },
    Table[ ProtoMeasurement[ g, ProtoGeodesic[ { 5, 6 }, s ], "VertexDensity" ] ===
        KeySort @ Counts @ Catenate @ RandomProtoGeodesic[ g, ProtoGeodesic[ { 5, 6 }, s ], All ], { s, { 2, Infinity } } ] ],
  { True, True },
  TestID -> "ProtoGeodesic-VertexDensity-counts-the-members"
]

(* a member is a maximal geodesic through the germ; a proper part of one is not a member *)
VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ] },
    { ProtoMemberQ[ g, ProtoGeodesic[ { 2, 3 }, Infinity ], { 1, 2, 3, 4, 5 } ],
      ProtoMemberQ[ g, ProtoGeodesic[ { 2, 3 }, Infinity ], { 2, 3, 4, 5 } ] } ],
  { True, False },
  TestID -> "ProtoGeodesic-member-is-a-maximal-geodesic"
]

(* ===== the vertex density of a walk token ===== *)

(* a walk counts each vertex as often as it visits it, in both spellings *)
VerificationTest[
  With[ { g = PathGraph[ Range[ 4 ] ] },
    { ProtoMeasurement[ g, ProtoWalk[ 1, 2, 3, 2 ], "VertexDensity" ], ProtoMeasurement[ g, ProtoWalk[ { 1, 2, 3, 2 } ], "VertexDensity" ] } ],
  { <| 1 -> 1, 2 -> 2, 3 -> 1 |>, <| 1 -> 1, 2 -> 2, 3 -> 1 |> },
  TestID -> "ProtoWalk-VertexDensity-counts-the-visits"
]

(* a vertex sequence that is not a walk of the graph has no density *)
VerificationTest[
  Head @ ProtoMeasurement[ PathGraph[ Range[ 4 ] ], ProtoWalk[ 1, 3 ], "VertexDensity" ],
  ProtoMeasurement,
  TestID -> "ProtoWalk-VertexDensity-of-a-non-walk-stays-unevaluated"
]

EndTestSection[]
