BeginTestSection["ProtoScene"]

geodesicGraph      = ProtoGeometry`PackageScope`geodesicGraph;
geodesicCycleGraph = ProtoGeometry`PackageScope`geodesicCycleGraph;
protoSpread        = ProtoGeometry`PackageScope`protoSpread;

(* ===== Scene Construction ===== *)

VerificationTest[
  Head @ ProtoScene[{p, q}, {p == ProtoPoint[], q == ProtoPoint[]}],
  ProtoScene,
  TestID -> "ProtoScene-construction"
]

(* ===== RandomProtoSceneInstance ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{p}, {p == ProtoPoint[]}],
    g = PathGraph[Range[5]]
  },
    MatchQ[RandomProtoSceneInstance[ scene, g, All ], {__ProtoSceneInstance}]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-returns-list-of-instances"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p}, {p == ProtoPoint[]}],
    g = PathGraph[Range[5]]
  },
    Length[RandomProtoSceneInstance[ scene, g, All ]] >= 1
  ],
  True,
  TestID -> "RandomProtoSceneInstance-nonempty"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[],
      q == ProtoPoint[],
      s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomProtoSceneInstance[ scene, g, All ], MatchQ[ProtoSceneInstance[_Association]]]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-instances-wrap-associations"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p}, {p == ProtoPoint[]}],
    g = PathGraph[Range[5]]
  },
    Length[RandomProtoSceneInstance[ scene, g, All ]] == 5
  ],
  True,
  TestID -> "RandomProtoSceneInstance-no-pruning-all-branches"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p}, {p == ProtoPoint[]}],
    g = PathGraph[Range[5]]
  },
    Length[RandomProtoSceneInstance[ scene, g, All, "NextVertexFunction" -> (Take[#, UpTo[1]] &) ]] >= 1
  ],
  True,
  TestID -> "RandomProtoSceneInstance-pruning-at-least-one-survives"
]

(* ===== Fixed Vertex ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{p}, {p == ProtoPoint[3]}],
    g = PathGraph[Range[5]]
  },
    With[{instances = RandomProtoSceneInstance[ scene, g, All ]},
      Length[instances] == 1 && instances[[1]][[1]][p] == 3
    ]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-fixed-vertex"
]

(* ===== ProtoDistance Assertion ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[],
      q == ProtoPoint[],
      s == ProtoSegment[p, q],
      ProtoDistance[p, q] >= 3
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomProtoSceneInstance[ scene, g, All ],
      inst |-> GraphDistance[g, inst[[1]][p], inst[[1]][q]] >= 3]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-ProtoDistance-assertion"
]

(* ===== ProtoSegmentQ Assertion ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[],
      q == ProtoPoint[],
      s == ProtoSegment[p, q],
      ProtoSegmentQ[s]
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomProtoSceneInstance[ scene, g, All ],
      inst |-> ProtoSegmentQ[g, inst[[1]][s]]]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-ProtoSegmentQ-assertion"
]

(* ===== ProtoShell with ProtoShell ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{p, c}, {
      p == ProtoPoint[1],
      c == ProtoShell[p, 2]
    }],
    g = PetersenGraph[]
  },
    With[{instances = RandomProtoSceneInstance[ scene, g, All ]},
      Length[instances] >= 1 &&
      AllTrue[instances, inst |-> ListQ[inst[[1]][c]] && Length[inst[[1]][c]] >= 3]
    ]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-ProtoShell-ProtoShell"
]

(* ===== ProtoPlane with FindProtoBisectingHyperplane ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{a, b, h}, {
      a == ProtoPoint[1],
      b == ProtoPoint[5],
      h == ProtoPlane[a, b]
    }],
    g = PathGraph[Range[5]]
  },
    With[{instances = RandomProtoSceneInstance[ scene, g, All ]},
      Length[instances] >= 1 &&
      AllTrue[instances, inst |-> ListQ[inst[[1]][h]] && MemberQ[inst[[1]][h], 3]]
    ]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-ProtoPlane-FindProtoBisectingHyperplane"
]

(* ProtoPlane[p1, p2, {lo, hi}] threads the window through to FindProtoBisectingHyperplane.
   On PathGraph[6], 1 to 6 has odd distance; the strict {0, 0} bisector is empty
   so the no-window form yields no instances, while {-1, 1} recovers {3} and {4}. *)
VerificationTest[
  With[{
    scene = ProtoScene[{a, b, h}, {
      a == ProtoPoint[1],
      b == ProtoPoint[6],
      h == ProtoPlane[a, b, {-1, 1}]
    }],
    g = PathGraph[Range[6]]
  },
    Sort @ DeleteDuplicates[#[[1]][h] & /@ RandomProtoSceneInstance[ scene, g, All ]]
  ],
  {{3}, {4}},
  TestID -> "RandomProtoSceneInstance-ProtoPlane-window"
]

(* ===== ProtoCircle ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{p, c}, {
      p == ProtoPoint[6],
      c == ProtoCircle[p, {1, 2}]
    }],
    g = GridGraph[{4, 4}]
  },
    With[{instances = RandomProtoSceneInstance[ scene, g, All ]},
      Length[instances] >= 1 &&
      AllTrue[instances, inst |-> ListQ[inst[[1]][c]] && Length[inst[[1]][c]] >= 3]
    ]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-ProtoCircle"
]

(* ===== the closed polyline: the polygon token ===== *)

(* the triangle on three bound corners is the closed polyline through them, one branch per
   member: the diagonal side of the 3x3 grid gives six *)
VerificationTest[
  With[{scene = ProtoScene[{a, b, c, t}, {t == ProtoSegment[a, b, c, a]}], g = GridGraph[{3, 3}]},
    {instances = RandomProtoSceneInstance[ scene, g, All, <|a -> 1, b -> 3, c -> 9|> ]},
    {Length[instances], AllTrue[instances, inst |-> ProtoMemberQ[g, ProtoSegment[1, 3, 9, 1], inst[[1]][t]]]}],
  {6, True},
  TestID -> "RandomProtoSceneInstance-closed-polyline-is-the-polygon-token"
]

(* ===== ProtoSceneStep ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{a, b, s}, {
      ProtoSceneStep[{a == ProtoPoint[], b == ProtoPoint[]}, "pick points"],
      ProtoSceneStep[{s == ProtoSegment[a, b]}, "draw segment"]
    }],
    g = PathGraph[Range[5]]
  },
    scene["ManualSteps"] === True &&
    scene["Steps"] === {{a, b}, {s}} &&
    scene["Labels"] === {"pick points", "draw segment"}
  ],
  True,
  TestID -> "ProtoSceneStep-scene-construction"
]

VerificationTest[
  With[{
    scene = ProtoScene[{a, b, s}, {
      ProtoSceneStep[{a == ProtoPoint[], b == ProtoPoint[]}],
      ProtoSceneStep[{s == ProtoSegment[a, b]}]
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomProtoSceneInstance[ scene, g, All ], MatchQ[ProtoSceneInstance[_Association]]]
  ],
  True,
  TestID -> "ProtoSceneStep-RandomProtoSceneInstance"
]

VerificationTest[
  With[{
    sceneManual = ProtoScene[{p, q, s}, {
      ProtoSceneStep[{p == ProtoPoint[], q == ProtoPoint[]}],
      ProtoSceneStep[{s == ProtoSegment[p, q]}]
    }],
    sceneAuto = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    Length[RandomProtoSceneInstance[ sceneManual, g, All ]] == Length[RandomProtoSceneInstance[ sceneAuto, g, All ]]
  ],
  True,
  TestID -> "ProtoSceneStep-same-results-as-auto"
]

VerificationTest[
  With[{
    scene = ProtoScene[{a, b, s}, {
      ProtoSceneStep[{a == ProtoPoint[], b == ProtoPoint[]}],
      ProtoSceneStep[{s == ProtoSegment[a, b]}],
      ProtoDistance[a, b] >= 3
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomProtoSceneInstance[ scene, g, All ],
      inst |-> GraphDistance[g, inst[[1]][a], inst[[1]][b]] >= 3]
  ],
  True,
  TestID -> "ProtoSceneStep-global-assertion"
]

(* ===== Initial Bindings ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomProtoSceneInstance[ scene, g, All, <|p -> 1|> ],
      inst |-> inst[[1]][p] == 1]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-initial-bindings-fix-point"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    Length[RandomProtoSceneInstance[ scene, g, All, <|p -> 1, q -> 5|> ]] <
    Length[RandomProtoSceneInstance[ scene, g, All ]]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-initial-bindings-reduce-branches"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{instances = RandomProtoSceneInstance[ scene, g, All, <|p -> 1, q -> 5|> ]},
      Length[instances] >= 1 &&
      AllTrue[instances, inst |-> inst[[1]][p] == 1 && inst[[1]][q] == 5]
    ]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-initial-bindings-both-fixed"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{
      step1 = RandomProtoSceneInstance[ scene, g, All, "Steps" -> 1 ],
      fixed = RandomProtoSceneInstance[ scene, g, All, "Steps" -> 1 ][[1, 1]]
    },
      With[{step2 = RandomProtoSceneInstance[ scene, g, All, fixed, "Steps" -> 2 ]},
        AllTrue[step2,
          inst |-> inst[[1]][p] == fixed[p] && inst[[1]][q] == fixed[q]]
      ]
    ]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-fix-and-advance"
]


(* ===== ProtoSceneInstance accessor ===== *)

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{inst = First @ RandomProtoSceneInstance[ scene, g, All ]},
      ProtoSceneInstance[inst, p] === inst[[1]][p]
    ]
  ],
  True,
  TestID -> "ProtoSceneInstance-accessor-wrapped-single-symbol"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{inst = First @ RandomProtoSceneInstance[ scene, g, All ]},
      ProtoSceneInstance[inst, {p, q, s}] === {inst[[1]][p], inst[[1]][q], inst[[1]][s]}
    ]
  ],
  True,
  TestID -> "ProtoSceneInstance-accessor-wrapped-symbol-list"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{inst = First @ RandomProtoSceneInstance[ scene, g, All ]},
      ProtoSceneInstance[inst[[1]], p] === inst[[1]][p]
    ]
  ],
  True,
  TestID -> "ProtoSceneInstance-accessor-bare-association-single-symbol"
]

VerificationTest[
  With[{
    scene = ProtoScene[{p, q, s}, {
      p == ProtoPoint[], q == ProtoPoint[], s == ProtoSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{inst = First @ RandomProtoSceneInstance[ scene, g, All ]},
      ProtoSceneInstance[inst[[1]], {p, q, s}] === {inst[[1]][p], inst[[1]][q], inst[[1]][s]}
    ]
  ],
  True,
  TestID -> "ProtoSceneInstance-accessor-bare-association-symbol-list"
]

(* ===== ProtoDistance top-level form ===== *)

(* Bare vertex pair: behaves like GraphDistance. *)
VerificationTest[
  ProtoDistance[GridGraph[{3, 3}], 1, 9],
  4,
  TestID -> "ProtoDistance-bare-bare"
]

(* Bare vertex paired with a singleton multiset. *)
VerificationTest[
  ProtoDistance[GridGraph[{3, 3}], <| 1 -> 1 |>, 9],
  4,
  TestID -> "ProtoDistance-bare-multiset-singleton"
]

(* Two points with multiple representatives: default aggregation is Min over the
   cross-product of realisations.  d(1,9)=4, d(1,7)=2, d(3,9)=2, d(3,7)=4
   -> Min = 2. *)
VerificationTest[
  ProtoDistance[GridGraph[{3, 3}], <| 1 -> 1, 3 -> 1 |>, <| 7 -> 1, 9 -> 1 |>],
  2,
  TestID -> "ProtoDistance-ProtoPoint-Min-default"
]

(* Same arguments under "Aggregation" -> Max gives the diameter, 4. *)
VerificationTest[
  ProtoDistance[GridGraph[{3, 3}], <| 1 -> 1, 3 -> 1 |>, <| 7 -> 1, 9 -> 1 |>,
    "Aggregation" -> Max],
  4,
  TestID -> "ProtoDistance-ProtoPoint-Max"
]

(* Mean over the four pair distances = 3. *)
VerificationTest[
  ProtoDistance[GridGraph[{3, 3}], <| 1 -> 1, 3 -> 1 |>, <| 7 -> 1, 9 -> 1 |>,
    "Aggregation" -> Mean],
  3,
  TestID -> "ProtoDistance-ProtoPoint-Mean"
]

(* a walk graph's vertex set is what the distance is taken over.  Segment
   {1,2,3} to vertex 9 in GridGraph[{3,3}]: min over {d(1,9), d(2,9), d(3,9)}
   = min(4, 3, 2) = 2. *)
VerificationTest[
  ProtoDistance[GridGraph[{3, 3}], geodesicGraph @ {1, 2, 3}, 9],
  2,
  TestID -> "ProtoDistance-walk-graph"
]

(* a set: the distance from vertex 1 is the min over its vertices. *)
VerificationTest[
  ProtoDistance[GridGraph[{3, 3}], {2, 4, 6, 8}, 1],
  1,
  TestID -> "ProtoDistance-set"
]

(* RandomProtoPoint returns bare vertices; ProtoDistance accepts one directly,
   so callers never index into a wrapper. *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], fp = First @ RandomProtoPoint[GridGraph[{3, 3}], 1]},
    ProtoDistance[g, fp, 9] === GraphDistance[g, fp, 9]
  ],
  True,
  TestID -> "ProtoDistance-RandomProtoPoint-no-extraction"
]

(* a polyline is its List of legs.  On PathGraph[Range[7]] the polyline
   1-2-3 / 3-4-5 has vertex set {1..5}; nearest reach from vertex 7 is via 5,
   distance 2. *)
VerificationTest[
  ProtoDistance[ PathGraph @ Range @ 7, geodesicGraph /@ { { 1, 2, 3 }, { 3, 4, 5 } }, 7 ],
  2,
  TestID -> "ProtoDistance-polyline-legs"
]

(* a cycle graph reads through its closed walk.  On CycleGraph[6] the closed
   walk {2,3,4,2} has vertex set {2,3,4}; nearest distance to vertex 1 is
   d(1,2) = 1. *)
VerificationTest[
  ProtoDistance[ CycleGraph[ 6 ], geodesicCycleGraph @ { 2, 3, 4, 2 }, 1 ],
  1,
  TestID -> "ProtoDistance-cycle-graph"
]

(* a set against a density.  On PathGraph[Range[5]] the set {2,3,4} is at
   distance 1, 2, 3 from vertex 1; Min = 1. *)
VerificationTest[
  ProtoDistance[ PathGraph @ Range @ 5, { 2, 3, 4 }, <| 1 -> 1 |> ],
  1,
  TestID -> "ProtoDistance-set-against-a-density"
]

(* two multisets.  On PathGraph[Range[5]]
   the pair ({2,3}, {4,5}) has pairwise distances (2, 3, 1, 2); Min = 1. *)
VerificationTest[
  ProtoDistance[ PathGraph @ Range @ 5,
    <| 2 -> 1, 3 -> 1 |>,
    <| 4 -> 1, 5 -> 1 |> ],
  1,
  TestID -> "ProtoDistance-multiset-multiset"
]

VerificationTest[
  With[ { g = PathGraph @ Range @ 5 },
    Table[ ProtoDistance[ g, x, 3, "Aggregation" -> agg ], { x, { { }, <| 2 -> 0 |> } }, { agg, { Min, Max, Mean } } ] ],
  { { Infinity, Infinity, Infinity }, { Infinity, Infinity, Infinity } },
  TestID -> "ProtoDistance-empty-support-is-Infinity-under-every-aggregation"
]

VerificationTest[
  With[ { g = PathGraph @ Range @ 5 },
    Head /@ { ProtoIntersection[ g, { 2, 3 }, { 3, 9 } ], ProtoUnion[ g, { 2, 3 }, <| 9 -> 1 |> ], ProtoIntersection[ g, { 2 }, <| 9 -> 1 |> ] } ],
  { ProtoIntersection, ProtoUnion, ProtoIntersection },
  TestID -> "ProtoIntersection-ProtoUnion-missing-vertex-stays-unevaluated"
]

VerificationTest[
  With[ { g = PathGraph @ Range @ 5 },
    { ProtoIntersection[ g, { 2, 3, 4 }, <| 3 -> 2, 4 -> 1, 5 -> 1 |> ], ProtoUnion[ g, { 1, 2 }, { 2, 4 } ] } ],
  { { 3, 4 }, { 1, 2, 4 } },
  TestID -> "ProtoIntersection-ProtoUnion-vertex-sets"
]

(* Symmetry: ProtoDistance[g, p, q] == ProtoDistance[g, q, p] for any two
   multi-realisation arguments under any aggregator over the pairwise matrix. *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], p = <| 1 -> 1, 3 -> 1 |>, q = <| 7 -> 1, 9 -> 1 |> },
    And @@ Map[
      agg |-> ProtoDistance[ g, p, q, "Aggregation" -> agg ] ===
              ProtoDistance[ g, q, p, "Aggregation" -> agg ],
      { Min, Max, Mean } ]
  ],
  True,
  TestID -> "ProtoDistance-symmetry-Min-Max-Mean"
]


(* ===== ProtoIntersection / ProtoUnion (standalone) ===== *)

(* the operators are graph-first, like every other public function here, and return
   the sorted vertex List on every shape *)

VerificationTest[
  ProtoIntersection[ CompleteGraph @ 7,
    geodesicGraph @ { 1, 2, 3, 4 },
    geodesicGraph @ { 1, 5, 6, 3, 7 } ],
  { 1, 3 },
  TestID -> "ProtoIntersection-two-walks-vertex-set"
]

VerificationTest[
  ProtoIntersection[ CompleteGraph @ 6,
    geodesicGraph /@ { { 1, 2, 3 }, { 1, 4, 3 } },
    geodesicGraph @ { 3, 5, 6 } ],
  { 3 },
  TestID -> "ProtoIntersection-bundle-union-then-intersect"
]

VerificationTest[
  ProtoIntersection[ CompleteGraph @ 5,
    <| 1 -> 1, 2 -> 1, 3 -> 1 |>,
    geodesicGraph @ { 2, 3, 4 },
    { 3, 4, 5 } ],
  { 3 },
  TestID -> "ProtoIntersection-variadic-mixed-shapes"
]

VerificationTest[
  ProtoUnion[ CompleteGraph @ 4,
    <| 1 -> 1, 2 -> 1 |>,
    geodesicGraph @ { 3, 4 } ],
  { 1, 2, 3, 4 },
  TestID -> "ProtoUnion-mixed-shapes"
]

(* Symbolic args stay inert so ProtoScene hypotheses are not perturbed. *)
VerificationTest[
  Head @ ProtoIntersection[ s1, s2 ],
  ProtoIntersection,
  TestID -> "ProtoIntersection-symbolic-args-inert"
]

(* A scene constructor is not a realisation: ProtoCircle[c, r] names a circle
   whose vertex set exists only after dispatch, so folding it here would
   answer with the empty set before the graph is known. *)
VerificationTest[
  Head @ ProtoIntersection[ ProtoCircle[ ctr1, 2 ], ProtoCircle[ ctr2, 2 ] ],
  ProtoIntersection,
  TestID -> "ProtoIntersection-scene-constructor-args-inert"
]


(* ===== Euclid I.1 ===== *)

(* The equilateral-triangle construction: the apexes are the vertices lying on
   both circles of radius d(a, b) centred at a and at b.  On PetersenGraph[]
   with a = 1, b = 7 (d = 2) that intersection is {5, 9, 10}. *)
VerificationTest[
  With[ { g = PetersenGraph[ ],
          scene = ProtoScene[ { ea, eb, ec }, {
            ec == ProtoPoint[ ProtoIntersection[
              ProtoCircle[ ea, ProtoDistance[ ea, eb ] ],
              ProtoCircle[ eb, ProtoDistance[ ea, eb ] ] ] ] } ] },
    Sort @ DeleteDuplicates[
      #[[ 1 ]][ ec ] & /@ RandomProtoSceneInstance[ scene, g, All, <| ea -> 1, eb -> 7 |> ] ]
  ],
  { 5, 9, 10 },
  TestID -> "RandomProtoSceneInstance-EuclidI1-apexes"
]

(* Each apex is equidistant from both foci, at exactly the base length. *)
VerificationTest[
  With[ { g = PetersenGraph[ ],
          scene = ProtoScene[ { ea, eb, ec }, {
            ec == ProtoPoint[ ProtoIntersection[
              ProtoCircle[ ea, ProtoDistance[ ea, eb ] ],
              ProtoCircle[ eb, ProtoDistance[ ea, eb ] ] ] ] } ] },
    With[ { apexes = #[[ 1 ]][ ec ] & /@ RandomProtoSceneInstance[ scene, g, All, <| ea -> 1, eb -> 7 |> ] },
      apexes =!= { } &&
      AllTrue[ apexes,
        v |-> GraphDistance[ g, 1, v ] == GraphDistance[ g, 7, v ] == GraphDistance[ g, 1, 7 ] ]
    ]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-EuclidI1-equilateral"
]

(* The scene agrees with the intersection of the two circles' representatives taken by hand. *)
VerificationTest[
  With[ { g = PetersenGraph[ ],
          scene = ProtoScene[ { ea, eb, ec }, {
            ec == ProtoPoint[ ProtoIntersection[
              ProtoCircle[ ea, ProtoDistance[ ea, eb ] ],
              ProtoCircle[ eb, ProtoDistance[ ea, eb ] ] ] ] } ] },
    Sort @ DeleteDuplicates[
      #[[ 1 ]][ ec ] & /@ RandomProtoSceneInstance[ scene, g, All, <| ea -> 1, eb -> 7 |> ] ] ===
    Sort @ Quiet @ Intersection[
      Union @@ RandomProtoCircle[ g, ProtoCircle[ 1, GraphDistance[ g, 1, 7 ] ], All ],
      Union @@ RandomProtoCircle[ g, ProtoCircle[ 7, GraphDistance[ g, 1, 7 ] ], All ] ]
  ],
  True,
  TestID -> "RandomProtoSceneInstance-EuclidI1-agrees-with-the-circles"
]


(* ===== Undecidable assertions ===== *)

(* An Proto*Q head the scene cannot inject the graph into would reject every
   branch silently; the scene refuses to build instead. *)
VerificationTest[
  MatchQ[ ProtoScene[ { ua, uc }, { ProtoPointQ[ ua ], uc == ProtoPoint[ ] } ], ProtoScene[ _List, _List ] ],
  True,
  TestID -> "ProtoScene-unknown-assertion-head-refused"
]

(* A real predicate outside the scene table is refused on the same grounds. *)
VerificationTest[
  MatchQ[ ProtoScene[ { ua, us }, {
    ProtoSceneStep[ { ua == ProtoPoint[ ] } ], ProtoGeodesicQ[ us ] } ], ProtoScene[ _List, _List ] ],
  True,
  TestID -> "ProtoScene-unknown-assertion-head-refused-manual-steps"
]

(* Heads in the table are untouched by the guard. *)
VerificationTest[
  Head @ ProtoScene[ { ka, kb, ks }, {
    ka == ProtoPoint[ ], kb == ProtoPoint[ ], ks == ProtoSegment[ ka, kb ],
    ProtoSegmentQ[ ks ], ProtoDistance[ ka, kb ] >= 3 } ],
  ProtoScene,
  TestID -> "ProtoScene-known-assertion-heads-accepted"
]

(* A known head at an arity the table has no rule for misses its rewrite and
   stays inert, exactly like an unknown head -- so it is refused the same way. *)
VerificationTest[
  MatchQ[ ProtoScene[ { ya, yb, ys }, {
    ys == ProtoSegment[ ya, yb ], ProtoSegmentQ[ ys, 2 ] } ], ProtoScene[ _List, _List ] ],
  True,
  TestID -> "ProtoScene-known-head-wrong-arity-refused"
]


(* ===== Structural invariants ===== *)

(* An exported symbol with no definitions of any kind can only be a scene token:
   an assertion head, a construction constructor, or the step container.  The
   symbols below are exactly those.  The Euclidean object heads -- ProtoSegment,
   ProtoHalfLine, ProtoInfiniteLine, ProtoCircle, ProtoArc -- rejoined the list on 2026-09-26
   (EuclideanInertHeads): the heads themselves are always inert now, with no clause of
   their own at any arity -- every behaviour lives on ProtoMeasurement, NamedConstructionSampler
   and dispatchConstruction instead.  One more means a symbol was exported with a usage
   message and no meaning, which is how ProtoPlaneQ hid. *)
VerificationTest[
  Select[ Names[ "ProtoGeometry`*" ],
    n |-> AllTrue[
      { DownValues, UpValues, SubValues, OwnValues, FormatValues, NValues },
      f |-> ReleaseHold @ Map[ f, ToExpression[ n, InputForm, Hold ] ] === { } ] ],
  (* InflatedVertex is not a scene token: it is the inert label InflateGraph stamps on the
     copies it makes.  It arrived with ExampleGraphs.wl in the paclet split (T2a).  Nor is
     ProtoSection and ProtoConnection, the inert maps read by the section and connection functions
     (fibration work, T2), nor ProtoTangentBundle, ProtoCotangentBundle and ProtoDisplacementBundle,
     the fibration constructions read by ProtoTotalSpace and ProtoProjection (fibration work, T3).
     ProtoFiberedGraph left the list in T3: its one-argument form converts a construction.  The hull heads ProtoBallHull and
     ProtoConvexHull joined it with APISurfaceCleanup T4, region heads read like ProtoBall, and ProtoSolidOfRevolution replaced
     the former revolution token in T5; ProtoQuadric replaced the elliptic-shell token in T6.
     ProtoDeformation and ProtoForwardDeformation are inert walk families read by ProtoMeasurement;
     ProtoHomotopy is an inert relation request read by FindProtoHomotopy. *)
  { "InflatedVertex", "ProtoArc", "ProtoBall", "ProtoBallHull", "ProtoCircle", "ProtoCircleThrough", "ProtoCone", "ProtoConnection", "ProtoConvexHull",
    "ProtoCotangentBundle", "ProtoCylinder", "ProtoDeformation",
    "ProtoDisplacementBundle", "ProtoEllipse", "ProtoEquidistantSet", "ProtoForwardDeformation", "ProtoGeodesic", "ProtoGeometricAssertion", "ProtoHalfLine", "ProtoHomotopy", "ProtoInfiniteLine",
    "ProtoIntersectQ", "ProtoMidpoint", "ProtoPerpendicularBisector", "ProtoPlane", "ProtoPoint",
    "ProtoQuadric", "ProtoRegionNearest", "ProtoRegularPolygon", "ProtoSceneStep", "ProtoSection", "ProtoSegment",
    "ProtoShell", "ProtoSolidOfRevolution", "ProtoSphere", "ProtoTangentBundle", "ProtoTube", "ProtoWalk" },
  TestID -> "ProtoScene-valueless-exports-are-scene-tokens"
]

(* And each is a live token, not a leftover: the assertion head is
   accepted by the guard, the constructor is dispatched into vertex sets, and the
   container carries a manual step. *)
VerificationTest[
  Head @ ProtoScene[ { ta, tb }, { ProtoIntersectQ[ ta, tb ] } ],
  ProtoScene,
  TestID -> "ProtoScene-token-ProtoIntersectQ-is-an-assertion-head"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    And @@ ( inst |-> With[ { vs = inst[[ 1 ]][ tr ] },
        SubsetQ[ vs, { 1, 2, 3, 4 } ] && SubsetQ[ VertexList @ g, vs ] ] ) /@
      RandomProtoSceneInstance[ ProtoScene[ { tr }, { tr == ProtoSolidOfRevolution[ { 1, 2, 3, 4 }, 1 ] } ], g, All ] ],
  True,
  TestID -> "ProtoScene-token-ProtoSolidOfRevolution-is-a-constructor"
]

(* ProtoMemberQ is a decidable assertion: the solid's one member passes as itself and fails against another solid *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    Length @ RandomProtoSceneInstance[ ProtoScene[ { s }, { s == ProtoCylinder[ { 1, 2, 3 }, 1 ], ProtoMemberQ[ #, s ] } ], g, All ] & /@
      { ProtoCylinder[ { 1, 2, 3 }, 1 ], ProtoTube[ { 1, 2, 3 }, 1 ] } ],
  { 1, 0 },
  TestID -> "ProtoScene-ProtoMemberQ-is-an-assertion"
]

VerificationTest[
  With[ { scene = ProtoScene[ { sa, sb }, {
      ProtoSceneStep[ { sa == ProtoPoint[ ] } ],
      ProtoSceneStep[ { sb == ProtoPoint[ ] } ] } ] },
    scene[ "ManualSteps" ] === True && scene[ "Steps" ] === { { sa }, { sb } } ],
  True,
  TestID -> "ProtoScene-token-ProtoSceneStep-carries-a-step"
]

(* Every scene assertion delegates to a named predicate.  ProtoPlaneQ was the
   one entry whose semantics lived inlined in the rule table instead of behind a
   name, which is why ProtoPlane was the only level set with no *Q at all. *)
VerificationTest[
  With[ { heldRHS = Cases[
      ProtoGeometry`PackageScope`sceneAssertionRules[ Null ],
      RuleDelayed[ _, rhs_ ] :> Hold[ rhs ] ] },
    { Select[ heldRHS, ! MatchQ[ #, Hold[ _Symbol[ ___ ] ] ] & ],
      Select[ Extract[ #, { 1, 0 } ] & /@ heldRHS,
        Context[ # ] =!= "System`" &&
          ! MemberQ[ Names[ "ProtoGeometry`*" ],
            SymbolName[ # ] ] & ] } ],
  { { }, { } },
  TestID -> "ProtoScene-assertion-rules-delegate-to-named-predicates"
]


(* ===== The scene reads vertex sets by shape, not by AtomQ ===== *)

(* ProtoIntersection inside a scene resolves each operand to its vertex set through
   the anchor rule.  On a list-labelled substrate the wrapper-era reading -- a bare
   vertex is AtomQ -- split every vertex into its coordinates *)
VerificationTest[
  With[{g = TessellationGraph[{4, 4}, 2]},
    {c = First @ VertexList @ g},
    Sort @ ProtoIntersection[ g, Keys @ ProtoMeasurement[ g, ProtoBall[c, 1], "VertexDensity" ], Keys @ ProtoMeasurement[ g, ProtoBall[c, 2], "VertexDensity" ] ] ===
      Sort @ Keys @ ProtoMeasurement[ g, ProtoBall[c, 1], "VertexDensity" ]],
  True,
  TestID -> "ProtoIntersection-on-a-list-labelled-substrate"
]

(* the same through the scene engine: the intersection of two balls about one
   centre is the smaller ball, and every binding is a substrate vertex *)
VerificationTest[
  With[{g = TessellationGraph[{4, 4}, 2]},
    {c = First @ VertexList @ g},
    {scene = ProtoScene[{p}, {p == ProtoPoint[ ProtoIntersection[ProtoBall[c, 1], ProtoBall[c, 2]] ]}]},
    {instances = RandomProtoSceneInstance[ scene, g, All ]},
    AllTrue[instances, VertexQ[g, ProtoSceneInstance[#, p]] &] &&
      Sort[ProtoSceneInstance[#, p] & /@ instances] === Sort @ Keys @ ProtoMeasurement[ g, ProtoBall[c, 1], "VertexDensity" ]],
  True,
  TestID -> "ProtoScene-intersection-binds-substrate-vertices"
]


(* the union token: every vertex of either of two named balls is one branch, and
   the branches are exactly the union of the two balls taken by hand *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {scene = ProtoScene[{ba, bb, m}, {ba == ProtoBall[7, 1], bb == ProtoBall[9, 1], m == ProtoPoint[ ProtoUnion[ba, bb] ]}]},
    Sort[ProtoSceneInstance[#, m] & /@ RandomProtoSceneInstance[ scene, g, All ]] ===
      Union[Keys @ ProtoMeasurement[ g, ProtoBall[7, 1], "VertexDensity" ], Keys @ ProtoMeasurement[ g, ProtoBall[9, 1], "VertexDensity" ]]],
  True,
  TestID -> "ProtoScene-union-token-binds-every-vertex-of-either"
]

(* the meet is contained in the union, scene for scene *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {meet = ProtoScene[{ba, bb, m}, {ba == ProtoBall[7, 1], bb == ProtoBall[9, 1], m == ProtoPoint[ ProtoIntersection[ba, bb] ]}],
     join = ProtoScene[{ba, bb, m}, {ba == ProtoBall[7, 1], bb == ProtoBall[9, 1], m == ProtoPoint[ ProtoUnion[ba, bb] ]}]},
    {ps = ProtoSceneInstance[#, m] & /@ RandomProtoSceneInstance[ meet, g, All ], qs = ProtoSceneInstance[#, m] & /@ RandomProtoSceneInstance[ join, g, All ]},
    ps =!= {} && SubsetQ[qs, ps] && Length[qs] > Length[ps]],
  True,
  TestID -> "ProtoScene-meet-inside-union"
]

(* Euclid I.1 with the union in place of the meet: every vertex at distance d(a, b)
   from a or from b, the two circles taken by hand *)
VerificationTest[
  With[{g = PetersenGraph[]},
    {scene = ProtoScene[{ea, eb, ec}, {
       ec == ProtoPoint[ ProtoUnion[ProtoCircle[ea, ProtoDistance[ea, eb]], ProtoCircle[eb, ProtoDistance[ea, eb]]] ]}]},
    Sort @ DeleteDuplicates[ProtoSceneInstance[#, ec] & /@
        RandomProtoSceneInstance[ scene, g, All, <|ea -> 1, eb -> 7|> ]] ===
      Sort @ Quiet @ Union[
        Union @@ RandomProtoCircle[ g, ProtoCircle[1, GraphDistance[g, 1, 7]], All ],
        Union @@ RandomProtoCircle[ g, ProtoCircle[7, GraphDistance[g, 1, 7]], All ]]],
  True,
  TestID -> "ProtoScene-union-of-two-circles-agrees-with-the-circles"
]

(* "EmbeddingClosest" on a segment keeps the geodesic nearest the straight line through its endpoints *)
VerificationTest[
  With[{d = ({ graph, token } |-> ( instance |-> instance[[ 1 ]][ syntheticTarget ] ) /@ RandomProtoSceneInstance[ ProtoScene[ { syntheticTarget }, { syntheticTarget == token } ], graph, All ]), g = GridGraph[{5, 5}]},
    {Length @ d[g, ProtoSegment[1, 25]], d[g, ProtoSegment[1, 25, "Select" -> "EmbeddingClosest"]]}],
  {70, {{1, 2, 7, 8, 13, 14, 19, 20, 25}}},
  TestID -> "ProtoScene-select-embedding-closest-segment"
]

VerificationTest[
  BlockRandom[
    With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
      { MatchQ[ RandomProtoSceneInstance[ scene, graph, RandomSeeding -> Inherited ], ProtoSceneInstance[ _Association ] ],
        Length @ RandomProtoSceneInstance[ scene, graph, 1, RandomSeeding -> Inherited ],
        ProtoSceneInstance[ RandomProtoSceneInstance[ scene, graph, <| p -> 3 |>, RandomSeeding -> Inherited ], p ] } ],
    RandomSeeding -> 41 ],
  { True, 1, 3 },
  TestID -> "RandomProtoSceneInstance-default-one-count-list-initial-association"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 8 ] ] },
    With[ { samples = Table[ RandomProtoSceneInstance[ scene, graph, RandomSeeding -> seed ], { seed, 12 } ] },
      { samples === Table[ RandomProtoSceneInstance[ scene, graph, RandomSeeding -> seed ], { seed, 12 } ],
        AllTrue[ samples, instance |-> VertexQ[ graph, ProtoSceneInstance[ instance, p ] ] ] } ] ],
  { True, True },
  TestID -> "RandomProtoSceneInstance-explicit-seed-reproducible-admissible"
]

VerificationTest[
  BlockRandom[
    With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
      With[ { three = RandomProtoSceneInstance[ scene, graph, 3, RandomSeeding -> Inherited ],
          upto = RandomProtoSceneInstance[ scene, graph, UpTo[ 8 ], RandomSeeding -> Inherited ] },
        { Length @ three, DuplicateFreeQ @ three, Length @ upto, DuplicateFreeQ @ upto,
          RandomProtoSceneInstance[ scene, graph, 6, RandomSeeding -> Inherited ], RandomProtoSceneInstance[ scene, graph, 0, RandomSeeding -> Inherited ],
          RandomProtoSceneInstance[ scene, graph, 0, "Steps" -> 0, RandomSeeding -> Inherited ],
          RandomProtoSceneInstance[ scene, graph, UpTo[ 0 ], RandomSeeding -> Inherited ] } ] ],
    RandomSeeding -> 41 ],
  { 3, True, 5, True, { }, { }, { }, { } },
  TestID -> "RandomProtoSceneInstance-distinct-counts-shortage-zero"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[ 1 ], p > 2 } ], graph = PathGraph[ Range[ 5 ] ] },
    BlockRandom[ { RandomProtoSceneInstance[ scene, graph, RandomSeeding -> Inherited ],
      RandomProtoSceneInstance[ scene, graph, UpTo[ 3 ], RandomSeeding -> Inherited ],
      RandomProtoSceneInstance[ scene, graph, All ] }, RandomSeeding -> 41 ] ],
  { { }, { }, { } },
  TestID -> "RandomProtoSceneInstance-impossible-scene"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[ ProtoIntersection[ ProtoShell[ p, 3 ], ProtoShell[ p, 3 ] ] ] } ],
          graph = PathGraph[ Range[ 4 ] ] },
    AllTrue[ Range[ 20 ], seed |->
      With[ { instance = RandomProtoSceneInstance[ scene, graph, RandomSeeding -> seed ] },
        MatchQ[ instance, ProtoSceneInstance[ _Association ] ] &&
          GraphDistance[ graph, Sequence @@ ProtoSceneInstance[ instance, { p, q } ] ] == 3 ] ] ],
  True,
  TestID -> "RandomProtoSceneInstance-backtracks-from-empty-construction"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[ ProtoIntersection[ ProtoShell[ p, 1 ], ProtoShell[ p, 1 ] ] ], p >= 3 } ],
          graph = PathGraph[ Range[ 4 ] ] },
    ProtoSceneInstance[ RandomProtoSceneInstance[ scene, graph, "NextVertexFunction" -> Identity ], { p, q } ] ],
  { 3, 2 },
  TestID -> "RandomProtoSceneInstance-backtracks-after-bound-assertion"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[ ProtoIntersection[ ProtoShell[ p, 2 ], ProtoShell[ p, 2 ] ] ], p < q } ],
          graph = PathGraph[ Range[ 3 ] ] },
    { ProtoSceneInstance[ #, p ] & /@ RandomProtoSceneInstance[ scene, graph, All, "Steps" -> 1 ],
      ProtoSceneInstance[ #, { p, q } ] & /@ RandomProtoSceneInstance[ scene, graph, All ] } ],
  { { 1, 2, 3 }, { { 1, 3 } } },
  TestID -> "RandomProtoSceneInstance-partial-steps-defer-unbound-assertions"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { { p, q } == ProtoSegment[ { 1, 2 }, { 3, 4 } ] } ],
          graph = CompleteGraph[ 4 ] },
    { ProtoSceneInstance[ #, { p, q } ] & /@ RandomProtoSceneInstance[ scene, graph, All, <| p -> 1 |> ],
      RandomProtoSceneInstance[ scene, graph, All, <| p -> 4 |> ] } ],
  { { { 1, 3 }, { 1, 4 } }, { } },
  TestID -> "RandomProtoSceneInstance-partly-fixed-tuple-preserved"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { { p, q } == ProtoSegment[ { 1, 2 }, { 3, 4 } ] } ],
          graph = CompleteGraph[ 4 ] },
    ProtoSceneInstance[ RandomProtoSceneInstance[ scene, graph, <| p -> 1, q -> 3 |> ], { p, q } ] ],
  { 1, 3 },
  TestID -> "RandomProtoSceneInstance-fully-fixed-tuple"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
    { ProtoSceneInstance[ #, p ] & /@ RandomProtoSceneInstance[ scene, graph, All ],
      RandomProtoSceneInstance[ scene, graph, "NextVertexFunction" -> Identity ] ===
        First @ RandomProtoSceneInstance[ scene, graph, All ],
      BlockRandom[ RandomProtoSceneInstance[ scene, graph, All, RandomSeeding -> Inherited ]; RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ===
        BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ],
      BlockRandom[ RandomProtoSceneInstance[ scene, graph, 3, "NextVertexFunction" -> Identity, RandomSeeding -> Inherited ];
        RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ===
        BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ] } ],
  { { 1, 2, 3, 4, 5 }, True, True, True },
  TestID -> "RandomProtoSceneInstance-All-Identity-deterministic-no-random-draw"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[ ProtoIntersection[ ProtoShell[ p, 3 ], ProtoShell[ p, 3 ] ] ] } ],
          graph = PathGraph[ Range[ 4 ] ] },
    { Head @ RandomProtoSceneInstance[ scene, graph, All, "NextVertexFunction" -> RandomChoice ],
      MemberQ[ Table[ RandomProtoSceneInstance[ scene, graph, "NextVertexFunction" -> RandomChoice,
        RandomSeeding -> seed ], { seed, 20 } ], { } ] } ],
  { RandomProtoSceneInstance, True },
  TestID -> "RandomProtoSceneInstance-RandomChoice-one-route-refuses-All"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[], p > 2 } ], graph = PathGraph[ Range[ 4 ] ] },
    { RandomProtoSceneInstance[ scene, graph, "NextVertexFunction" -> (Take[ #, UpTo[ 1 ] ] &) ],
      ProtoSceneInstance[ RandomProtoSceneInstance[ scene, graph, "NextVertexFunction" -> Identity ], p ] } ],
  { { }, 3 },
  TestID -> "RandomProtoSceneInstance-pruned-failure-is-local-to-retained-tree"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[ ProtoIntersection[ ProtoShell[ p, 1 ], ProtoShell[ p, 1 ] ] ] } ],
          graph = PathGraph[ Range[ 4 ] ] },
    With[ { partial = RandomProtoSceneInstance[ scene, graph, All, "Steps" -> 1 ] },
      With[ { fixed = First[ partial ][[ 1 ]] },
        { Length @ partial,
          ProtoSceneInstance[ #, { p, q } ] & /@ RandomProtoSceneInstance[ scene, graph, All, fixed, "Steps" -> 2 ],
          RandomProtoSceneInstance[ scene, graph, All, "Steps" -> 1 ] === partial } ] ] ],
  { 4, { { 1, 2 } }, True },
  TestID -> "RandomProtoSceneInstance-viewer-partial-fix-advance-stable"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p }, { p == ProtoPoint[] } ], graph = PathGraph[ Range[ 2 ] ] },
    { Length @ RandomProtoSceneInstance[ scene, graph, All, "NextVertexFunction" -> (Join[ #, # ] &) ],
      RandomProtoSceneInstance[ scene, graph, 3, "NextVertexFunction" -> (Join[ #, # ] &) ] } ],
  { 2, { } },
  TestID -> "RandomProtoSceneInstance-repeated-extensions-do-not-count-as-distinct"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q, a, b, c, d },
            { p == ProtoPoint[], q == ProtoPoint[], a == ProtoPoint[], b == ProtoPoint[], c == ProtoPoint[], d == ProtoPoint[] } ],
          graph = PathGraph[ Range[ 20 ] ] },
    MatchQ[ TimeConstrained[ RandomProtoSceneInstance[ scene, graph, RandomSeeding -> 41 ], 10 ],
      ProtoSceneInstance[ bindings_Association /; Length[ bindings ] == 6 ] ] ],
  True,
  TestID -> "RandomProtoSceneInstance-bounded-search-avoids-full-branch-product"
]

VerificationTest[
  With[ { scene = ProtoScene[ { p, q }, { p == ProtoPoint[], q == ProtoPoint[], p > 3 } ],
          graph = PathGraph[ Range[ 3 ] ] },
    BlockRandom[
      RandomProtoSceneInstance[ scene, graph, <| p -> 1 |>, RandomSeeding -> Inherited ]; RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ===
      BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "RandomProtoSceneInstance-bound-assertions-reject-before-further-draws"
]

(* the walk of a directed graph stops at a sink: a branching DAG gives one source-to-sink path *)
VerificationTest[
  MatchQ[ ProtoGeometry`PackageScope`walkSequence /@ { Graph[ { 1 -> 2, 1 -> 3 } ], Graph[ { 1 -> 2, 2 -> 3, 1 -> 4, 4 -> 3 } ] },
    { { 1, 2 | 3 }, { 1, 2 | 4, 3 } } ],
  True,
  TestID -> "walkSequence-stops-at-a-sink"
]

EndTestSection[]
