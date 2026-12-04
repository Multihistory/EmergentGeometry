BeginTestSection["ArcheScene"]

geodesicGraph      = ArcheGeometry`PackageScope`geodesicGraph;
geodesicCycleGraph = ArcheGeometry`PackageScope`geodesicCycleGraph;
archeSpread        = ArcheGeometry`PackageScope`archeSpread;

(* ===== Scene Construction ===== *)

VerificationTest[
  Head @ ArcheScene[{p, q}, {p == ArchePoint[], q == ArchePoint[]}],
  ArcheScene,
  TestID -> "ArcheScene-construction"
]

(* ===== RandomArcheSceneInstance ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{p}, {p == ArchePoint[]}],
    g = PathGraph[Range[5]]
  },
    MatchQ[RandomArcheSceneInstance[ scene, g, All ], {__ArcheSceneInstance}]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-returns-list-of-instances"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p}, {p == ArchePoint[]}],
    g = PathGraph[Range[5]]
  },
    Length[RandomArcheSceneInstance[ scene, g, All ]] >= 1
  ],
  True,
  TestID -> "RandomArcheSceneInstance-nonempty"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[],
      q == ArchePoint[],
      s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomArcheSceneInstance[ scene, g, All ], MatchQ[ArcheSceneInstance[_Association]]]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-instances-wrap-associations"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p}, {p == ArchePoint[]}],
    g = PathGraph[Range[5]]
  },
    Length[RandomArcheSceneInstance[ scene, g, All ]] == 5
  ],
  True,
  TestID -> "RandomArcheSceneInstance-no-pruning-all-branches"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p}, {p == ArchePoint[]}],
    g = PathGraph[Range[5]]
  },
    Length[RandomArcheSceneInstance[ scene, g, All, "NextVertexFunction" -> (Take[#, UpTo[1]] &) ]] >= 1
  ],
  True,
  TestID -> "RandomArcheSceneInstance-pruning-at-least-one-survives"
]

(* ===== Fixed Vertex ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{p}, {p == ArchePoint[3]}],
    g = PathGraph[Range[5]]
  },
    With[{instances = RandomArcheSceneInstance[ scene, g, All ]},
      Length[instances] == 1 && instances[[1]][[1]][p] == 3
    ]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-fixed-vertex"
]

(* ===== ArcheDistance Assertion ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[],
      q == ArchePoint[],
      s == ArcheSegment[p, q],
      ArcheDistance[p, q] >= 3
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomArcheSceneInstance[ scene, g, All ],
      inst |-> GraphDistance[g, inst[[1]][p], inst[[1]][q]] >= 3]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-ArcheDistance-assertion"
]

(* ===== ArcheSegmentQ Assertion ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[],
      q == ArchePoint[],
      s == ArcheSegment[p, q],
      ArcheSegmentQ[s]
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomArcheSceneInstance[ scene, g, All ],
      inst |-> ArcheSegmentQ[g, inst[[1]][s]]]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-ArcheSegmentQ-assertion"
]

(* ===== ArcheShell with ArcheShell ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{p, c}, {
      p == ArchePoint[1],
      c == ArcheShell[p, 2]
    }],
    g = PetersenGraph[]
  },
    With[{instances = RandomArcheSceneInstance[ scene, g, All ]},
      Length[instances] >= 1 &&
      AllTrue[instances, inst |-> ListQ[inst[[1]][c]] && Length[inst[[1]][c]] >= 3]
    ]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-ArcheShell-ArcheShell"
]

(* ===== ArchePlane with FindArcheBisectingHyperplane ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{a, b, h}, {
      a == ArchePoint[1],
      b == ArchePoint[5],
      h == ArchePlane[a, b]
    }],
    g = PathGraph[Range[5]]
  },
    With[{instances = RandomArcheSceneInstance[ scene, g, All ]},
      Length[instances] >= 1 &&
      AllTrue[instances, inst |-> ListQ[inst[[1]][h]] && MemberQ[inst[[1]][h], 3]]
    ]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-ArchePlane-FindArcheBisectingHyperplane"
]

(* ArchePlane[p1, p2, {lo, hi}] threads the window through to FindArcheBisectingHyperplane.
   On PathGraph[6], 1 to 6 has odd distance; the strict {0, 0} bisector is empty
   so the no-window form yields no instances, while {-1, 1} recovers {3} and {4}. *)
VerificationTest[
  With[{
    scene = ArcheScene[{a, b, h}, {
      a == ArchePoint[1],
      b == ArchePoint[6],
      h == ArchePlane[a, b, {-1, 1}]
    }],
    g = PathGraph[Range[6]]
  },
    Sort @ DeleteDuplicates[#[[1]][h] & /@ RandomArcheSceneInstance[ scene, g, All ]]
  ],
  {{3}, {4}},
  TestID -> "RandomArcheSceneInstance-ArchePlane-window"
]

(* ===== ArcheCircle ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{p, c}, {
      p == ArchePoint[6],
      c == ArcheCircle[p, {1, 2}]
    }],
    g = GridGraph[{4, 4}]
  },
    With[{instances = RandomArcheSceneInstance[ scene, g, All ]},
      Length[instances] >= 1 &&
      AllTrue[instances, inst |-> ListQ[inst[[1]][c]] && Length[inst[[1]][c]] >= 3]
    ]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-ArcheCircle"
]

(* ===== the closed polyline: the polygon token ===== *)

(* the triangle on three bound corners is the closed polyline through them, one branch per
   member: the diagonal side of the 3x3 grid gives six *)
VerificationTest[
  With[{scene = ArcheScene[{a, b, c, t}, {t == ArcheSegment[a, b, c, a]}], g = GridGraph[{3, 3}]},
    {instances = RandomArcheSceneInstance[ scene, g, All, <|a -> 1, b -> 3, c -> 9|> ]},
    {Length[instances], AllTrue[instances, inst |-> ArcheMemberQ[g, ArcheSegment[1, 3, 9, 1], inst[[1]][t]]]}],
  {6, True},
  TestID -> "RandomArcheSceneInstance-closed-polyline-is-the-polygon-token"
]

(* ===== ArcheSceneStep ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{a, b, s}, {
      ArcheSceneStep[{a == ArchePoint[], b == ArchePoint[]}, "pick points"],
      ArcheSceneStep[{s == ArcheSegment[a, b]}, "draw segment"]
    }],
    g = PathGraph[Range[5]]
  },
    scene["ManualSteps"] === True &&
    scene["Steps"] === {{a, b}, {s}} &&
    scene["Labels"] === {"pick points", "draw segment"}
  ],
  True,
  TestID -> "ArcheSceneStep-scene-construction"
]

VerificationTest[
  With[{
    scene = ArcheScene[{a, b, s}, {
      ArcheSceneStep[{a == ArchePoint[], b == ArchePoint[]}],
      ArcheSceneStep[{s == ArcheSegment[a, b]}]
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomArcheSceneInstance[ scene, g, All ], MatchQ[ArcheSceneInstance[_Association]]]
  ],
  True,
  TestID -> "ArcheSceneStep-RandomArcheSceneInstance"
]

VerificationTest[
  With[{
    sceneManual = ArcheScene[{p, q, s}, {
      ArcheSceneStep[{p == ArchePoint[], q == ArchePoint[]}],
      ArcheSceneStep[{s == ArcheSegment[p, q]}]
    }],
    sceneAuto = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    Length[RandomArcheSceneInstance[ sceneManual, g, All ]] == Length[RandomArcheSceneInstance[ sceneAuto, g, All ]]
  ],
  True,
  TestID -> "ArcheSceneStep-same-results-as-auto"
]

VerificationTest[
  With[{
    scene = ArcheScene[{a, b, s}, {
      ArcheSceneStep[{a == ArchePoint[], b == ArchePoint[]}],
      ArcheSceneStep[{s == ArcheSegment[a, b]}],
      ArcheDistance[a, b] >= 3
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomArcheSceneInstance[ scene, g, All ],
      inst |-> GraphDistance[g, inst[[1]][a], inst[[1]][b]] >= 3]
  ],
  True,
  TestID -> "ArcheSceneStep-global-assertion"
]

(* ===== Initial Bindings ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    AllTrue[RandomArcheSceneInstance[ scene, g, All, <|p -> 1|> ],
      inst |-> inst[[1]][p] == 1]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-initial-bindings-fix-point"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    Length[RandomArcheSceneInstance[ scene, g, All, <|p -> 1, q -> 5|> ]] <
    Length[RandomArcheSceneInstance[ scene, g, All ]]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-initial-bindings-reduce-branches"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{instances = RandomArcheSceneInstance[ scene, g, All, <|p -> 1, q -> 5|> ]},
      Length[instances] >= 1 &&
      AllTrue[instances, inst |-> inst[[1]][p] == 1 && inst[[1]][q] == 5]
    ]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-initial-bindings-both-fixed"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{
      step1 = RandomArcheSceneInstance[ scene, g, All, "Steps" -> 1 ],
      fixed = RandomArcheSceneInstance[ scene, g, All, "Steps" -> 1 ][[1, 1]]
    },
      With[{step2 = RandomArcheSceneInstance[ scene, g, All, fixed, "Steps" -> 2 ]},
        AllTrue[step2,
          inst |-> inst[[1]][p] == fixed[p] && inst[[1]][q] == fixed[q]]
      ]
    ]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-fix-and-advance"
]


(* ===== ArcheSceneInstance accessor ===== *)

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{inst = First @ RandomArcheSceneInstance[ scene, g, All ]},
      ArcheSceneInstance[inst, p] === inst[[1]][p]
    ]
  ],
  True,
  TestID -> "ArcheSceneInstance-accessor-wrapped-single-symbol"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{inst = First @ RandomArcheSceneInstance[ scene, g, All ]},
      ArcheSceneInstance[inst, {p, q, s}] === {inst[[1]][p], inst[[1]][q], inst[[1]][s]}
    ]
  ],
  True,
  TestID -> "ArcheSceneInstance-accessor-wrapped-symbol-list"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{inst = First @ RandomArcheSceneInstance[ scene, g, All ]},
      ArcheSceneInstance[inst[[1]], p] === inst[[1]][p]
    ]
  ],
  True,
  TestID -> "ArcheSceneInstance-accessor-bare-association-single-symbol"
]

VerificationTest[
  With[{
    scene = ArcheScene[{p, q, s}, {
      p == ArchePoint[], q == ArchePoint[], s == ArcheSegment[p, q]
    }],
    g = PathGraph[Range[5]]
  },
    With[{inst = First @ RandomArcheSceneInstance[ scene, g, All ]},
      ArcheSceneInstance[inst[[1]], {p, q, s}] === {inst[[1]][p], inst[[1]][q], inst[[1]][s]}
    ]
  ],
  True,
  TestID -> "ArcheSceneInstance-accessor-bare-association-symbol-list"
]

(* ===== ArcheDistance top-level form ===== *)

(* Bare vertex pair: behaves like GraphDistance. *)
VerificationTest[
  ArcheDistance[GridGraph[{3, 3}], 1, 9],
  4,
  TestID -> "ArcheDistance-bare-bare"
]

(* Bare vertex paired with a singleton multiset. *)
VerificationTest[
  ArcheDistance[GridGraph[{3, 3}], <| 1 -> 1 |>, 9],
  4,
  TestID -> "ArcheDistance-bare-multiset-singleton"
]

(* Two points with multiple representatives: default aggregation is Min over the
   cross-product of realisations.  d(1,9)=4, d(1,7)=2, d(3,9)=2, d(3,7)=4
   -> Min = 2. *)
VerificationTest[
  ArcheDistance[GridGraph[{3, 3}], <| 1 -> 1, 3 -> 1 |>, <| 7 -> 1, 9 -> 1 |>],
  2,
  TestID -> "ArcheDistance-ArchePoint-Min-default"
]

(* Same arguments under "Aggregation" -> Max gives the diameter, 4. *)
VerificationTest[
  ArcheDistance[GridGraph[{3, 3}], <| 1 -> 1, 3 -> 1 |>, <| 7 -> 1, 9 -> 1 |>,
    "Aggregation" -> Max],
  4,
  TestID -> "ArcheDistance-ArchePoint-Max"
]

(* Mean over the four pair distances = 3. *)
VerificationTest[
  ArcheDistance[GridGraph[{3, 3}], <| 1 -> 1, 3 -> 1 |>, <| 7 -> 1, 9 -> 1 |>,
    "Aggregation" -> Mean],
  3,
  TestID -> "ArcheDistance-ArchePoint-Mean"
]

(* a walk graph's vertex set is what the distance is taken over.  Segment
   {1,2,3} to vertex 9 in GridGraph[{3,3}]: min over {d(1,9), d(2,9), d(3,9)}
   = min(4, 3, 2) = 2. *)
VerificationTest[
  ArcheDistance[GridGraph[{3, 3}], geodesicGraph @ {1, 2, 3}, 9],
  2,
  TestID -> "ArcheDistance-walk-graph"
]

(* a set: the distance from vertex 1 is the min over its vertices. *)
VerificationTest[
  ArcheDistance[GridGraph[{3, 3}], {2, 4, 6, 8}, 1],
  1,
  TestID -> "ArcheDistance-set"
]

(* RandomArchePoint returns bare vertices; ArcheDistance accepts one directly,
   so callers never index into a wrapper. *)
VerificationTest[
  With[{g = GridGraph[{3, 3}], fp = First @ RandomArchePoint[GridGraph[{3, 3}], 1]},
    ArcheDistance[g, fp, 9] === GraphDistance[g, fp, 9]
  ],
  True,
  TestID -> "ArcheDistance-RandomArchePoint-no-extraction"
]

(* a polyline is its List of legs.  On PathGraph[Range[7]] the polyline
   1-2-3 / 3-4-5 has vertex set {1..5}; nearest reach from vertex 7 is via 5,
   distance 2. *)
VerificationTest[
  ArcheDistance[ PathGraph @ Range @ 7, geodesicGraph /@ { { 1, 2, 3 }, { 3, 4, 5 } }, 7 ],
  2,
  TestID -> "ArcheDistance-polyline-legs"
]

(* a cycle graph reads through its closed walk.  On CycleGraph[6] the closed
   walk {2,3,4,2} has vertex set {2,3,4}; nearest distance to vertex 1 is
   d(1,2) = 1. *)
VerificationTest[
  ArcheDistance[ CycleGraph[ 6 ], geodesicCycleGraph @ { 2, 3, 4, 2 }, 1 ],
  1,
  TestID -> "ArcheDistance-cycle-graph"
]

(* a set against a density.  On PathGraph[Range[5]] the set {2,3,4} is at
   distance 1, 2, 3 from vertex 1; Min = 1. *)
VerificationTest[
  ArcheDistance[ PathGraph @ Range @ 5, { 2, 3, 4 }, <| 1 -> 1 |> ],
  1,
  TestID -> "ArcheDistance-set-against-a-density"
]

(* two multisets.  On PathGraph[Range[5]]
   the pair ({2,3}, {4,5}) has pairwise distances (2, 3, 1, 2); Min = 1. *)
VerificationTest[
  ArcheDistance[ PathGraph @ Range @ 5,
    <| 2 -> 1, 3 -> 1 |>,
    <| 4 -> 1, 5 -> 1 |> ],
  1,
  TestID -> "ArcheDistance-multiset-multiset"
]

VerificationTest[
  With[ { g = PathGraph @ Range @ 5 },
    Table[ ArcheDistance[ g, x, 3, "Aggregation" -> agg ], { x, { { }, <| 2 -> 0 |> } }, { agg, { Min, Max, Mean } } ] ],
  { { Infinity, Infinity, Infinity }, { Infinity, Infinity, Infinity } },
  TestID -> "ArcheDistance-empty-support-is-Infinity-under-every-aggregation"
]

VerificationTest[
  With[ { g = PathGraph @ Range @ 5 },
    Head /@ { ArcheIntersection[ g, { 2, 3 }, { 3, 9 } ], ArcheUnion[ g, { 2, 3 }, <| 9 -> 1 |> ], ArcheIntersection[ g, { 2 }, <| 9 -> 1 |> ] } ],
  { ArcheIntersection, ArcheUnion, ArcheIntersection },
  TestID -> "ArcheIntersection-ArcheUnion-missing-vertex-stays-unevaluated"
]

VerificationTest[
  With[ { g = PathGraph @ Range @ 5 },
    { ArcheIntersection[ g, { 2, 3, 4 }, <| 3 -> 2, 4 -> 1, 5 -> 1 |> ], ArcheUnion[ g, { 1, 2 }, { 2, 4 } ] } ],
  { { 3, 4 }, { 1, 2, 4 } },
  TestID -> "ArcheIntersection-ArcheUnion-vertex-sets"
]

(* Symmetry: ArcheDistance[g, p, q] == ArcheDistance[g, q, p] for any two
   multi-realisation arguments under any aggregator over the pairwise matrix. *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], p = <| 1 -> 1, 3 -> 1 |>, q = <| 7 -> 1, 9 -> 1 |> },
    And @@ Map[
      agg |-> ArcheDistance[ g, p, q, "Aggregation" -> agg ] ===
              ArcheDistance[ g, q, p, "Aggregation" -> agg ],
      { Min, Max, Mean } ]
  ],
  True,
  TestID -> "ArcheDistance-symmetry-Min-Max-Mean"
]


(* ===== ArcheIntersection / ArcheUnion (standalone) ===== *)

(* the operators are graph-first, like every other public function here, and return
   the sorted vertex List on every shape *)

VerificationTest[
  ArcheIntersection[ CompleteGraph @ 7,
    geodesicGraph @ { 1, 2, 3, 4 },
    geodesicGraph @ { 1, 5, 6, 3, 7 } ],
  { 1, 3 },
  TestID -> "ArcheIntersection-two-walks-vertex-set"
]

VerificationTest[
  ArcheIntersection[ CompleteGraph @ 6,
    geodesicGraph /@ { { 1, 2, 3 }, { 1, 4, 3 } },
    geodesicGraph @ { 3, 5, 6 } ],
  { 3 },
  TestID -> "ArcheIntersection-bundle-union-then-intersect"
]

VerificationTest[
  ArcheIntersection[ CompleteGraph @ 5,
    <| 1 -> 1, 2 -> 1, 3 -> 1 |>,
    geodesicGraph @ { 2, 3, 4 },
    { 3, 4, 5 } ],
  { 3 },
  TestID -> "ArcheIntersection-variadic-mixed-shapes"
]

VerificationTest[
  ArcheUnion[ CompleteGraph @ 4,
    <| 1 -> 1, 2 -> 1 |>,
    geodesicGraph @ { 3, 4 } ],
  { 1, 2, 3, 4 },
  TestID -> "ArcheUnion-mixed-shapes"
]

(* Symbolic args stay inert so ArcheScene hypotheses are not perturbed. *)
VerificationTest[
  Head @ ArcheIntersection[ s1, s2 ],
  ArcheIntersection,
  TestID -> "ArcheIntersection-symbolic-args-inert"
]

(* A scene constructor is not a realisation: ArcheCircle[c, r] names a circle
   whose vertex set exists only after dispatch, so folding it here would
   answer with the empty set before the graph is known. *)
VerificationTest[
  Head @ ArcheIntersection[ ArcheCircle[ ctr1, 2 ], ArcheCircle[ ctr2, 2 ] ],
  ArcheIntersection,
  TestID -> "ArcheIntersection-scene-constructor-args-inert"
]


(* ===== Euclid I.1 ===== *)

(* The equilateral-triangle construction: the apexes are the vertices lying on
   both circles of radius d(a, b) centred at a and at b.  On PetersenGraph[]
   with a = 1, b = 7 (d = 2) that intersection is {5, 9, 10}. *)
VerificationTest[
  With[ { g = PetersenGraph[ ],
          scene = ArcheScene[ { ea, eb, ec }, {
            ec == ArchePoint[ ArcheIntersection[
              ArcheCircle[ ea, ArcheDistance[ ea, eb ] ],
              ArcheCircle[ eb, ArcheDistance[ ea, eb ] ] ] ] } ] },
    Sort @ DeleteDuplicates[
      #[[ 1 ]][ ec ] & /@ RandomArcheSceneInstance[ scene, g, All, <| ea -> 1, eb -> 7 |> ] ]
  ],
  { 5, 9, 10 },
  TestID -> "RandomArcheSceneInstance-EuclidI1-apexes"
]

(* Each apex is equidistant from both foci, at exactly the base length. *)
VerificationTest[
  With[ { g = PetersenGraph[ ],
          scene = ArcheScene[ { ea, eb, ec }, {
            ec == ArchePoint[ ArcheIntersection[
              ArcheCircle[ ea, ArcheDistance[ ea, eb ] ],
              ArcheCircle[ eb, ArcheDistance[ ea, eb ] ] ] ] } ] },
    With[ { apexes = #[[ 1 ]][ ec ] & /@ RandomArcheSceneInstance[ scene, g, All, <| ea -> 1, eb -> 7 |> ] },
      apexes =!= { } &&
      AllTrue[ apexes,
        v |-> GraphDistance[ g, 1, v ] == GraphDistance[ g, 7, v ] == GraphDistance[ g, 1, 7 ] ]
    ]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-EuclidI1-equilateral"
]

(* The scene agrees with the intersection of the two circles' representatives taken by hand. *)
VerificationTest[
  With[ { g = PetersenGraph[ ],
          scene = ArcheScene[ { ea, eb, ec }, {
            ec == ArchePoint[ ArcheIntersection[
              ArcheCircle[ ea, ArcheDistance[ ea, eb ] ],
              ArcheCircle[ eb, ArcheDistance[ ea, eb ] ] ] ] } ] },
    Sort @ DeleteDuplicates[
      #[[ 1 ]][ ec ] & /@ RandomArcheSceneInstance[ scene, g, All, <| ea -> 1, eb -> 7 |> ] ] ===
    Sort @ Quiet @ Intersection[
      Union @@ RandomArcheCircle[ g, ArcheCircle[ 1, GraphDistance[ g, 1, 7 ] ], All ],
      Union @@ RandomArcheCircle[ g, ArcheCircle[ 7, GraphDistance[ g, 1, 7 ] ], All ] ]
  ],
  True,
  TestID -> "RandomArcheSceneInstance-EuclidI1-agrees-with-the-circles"
]


(* ===== Undecidable assertions ===== *)

(* An Arche*Q head the scene cannot inject the graph into would reject every
   branch silently; the scene refuses to build instead. *)
VerificationTest[
  MatchQ[ ArcheScene[ { ua, uc }, { ArchePointQ[ ua ], uc == ArchePoint[ ] } ], ArcheScene[ _List, _List ] ],
  True,
  TestID -> "ArcheScene-unknown-assertion-head-refused"
]

(* A real predicate outside the scene table is refused on the same grounds. *)
VerificationTest[
  MatchQ[ ArcheScene[ { ua, us }, {
    ArcheSceneStep[ { ua == ArchePoint[ ] } ], ArcheGeodesicQ[ us ] } ], ArcheScene[ _List, _List ] ],
  True,
  TestID -> "ArcheScene-unknown-assertion-head-refused-manual-steps"
]

(* Heads in the table are untouched by the guard. *)
VerificationTest[
  Head @ ArcheScene[ { ka, kb, ks }, {
    ka == ArchePoint[ ], kb == ArchePoint[ ], ks == ArcheSegment[ ka, kb ],
    ArcheSegmentQ[ ks ], ArcheDistance[ ka, kb ] >= 3 } ],
  ArcheScene,
  TestID -> "ArcheScene-known-assertion-heads-accepted"
]

(* A known head at an arity the table has no rule for misses its rewrite and
   stays inert, exactly like an unknown head -- so it is refused the same way. *)
VerificationTest[
  MatchQ[ ArcheScene[ { ya, yb, ys }, {
    ys == ArcheSegment[ ya, yb ], ArcheSegmentQ[ ys, 2 ] } ], ArcheScene[ _List, _List ] ],
  True,
  TestID -> "ArcheScene-known-head-wrong-arity-refused"
]


(* ===== Structural invariants ===== *)

(* An exported symbol with no definitions of any kind can only be a scene token:
   an assertion head, a construction constructor, or the step container.  The
   symbols below are exactly those.  The Euclidean object heads -- ArcheSegment,
   ArcheHalfLine, ArcheInfiniteLine, ArcheCircle, ArcheArc -- rejoined the list on 2026-09-26
   (EuclideanInertHeads): the heads themselves are always inert now, with no clause of
   their own at any arity -- every behaviour lives on ArcheMeasurement, NamedConstructionSampler
   and dispatchConstruction instead.  One more means a symbol was exported with a usage
   message and no meaning, which is how ArchePlaneQ hid. *)
VerificationTest[
  Select[ Names[ "ArcheGeometry`*" ],
    n |-> AllTrue[
      { DownValues, UpValues, SubValues, OwnValues, FormatValues, NValues },
      f |-> ReleaseHold @ Map[ f, ToExpression[ n, InputForm, Hold ] ] === { } ] ],
  (* InflatedVertex is not a scene token: it is the inert label InflateGraph stamps on the
     copies it makes.  It arrived with ExampleGraphs.wl in the paclet split (T2a).  Nor is
     ArcheSection and ArcheConnection, the inert maps read by the section and connection functions
     (fibration work, T2), nor ArcheTangentBundle, ArcheCotangentBundle and ArcheDisplacementBundle,
     the fibration constructions read by ArcheTotalSpace and ArcheProjection (fibration work, T3).
     ArcheFiberedGraph left the list in T3: its one-argument form converts a construction.  The hull heads ArcheBallHull and
     ArcheConvexHull joined it with APISurfaceCleanup T4, region heads read like ArcheBall, and ArcheSolidOfRevolution replaced
     the former revolution token in T5; ArcheQuadric replaced the elliptic-shell token in T6.
     ArcheDeformation and ArcheForwardDeformation are inert walk families read by ArcheMeasurement;
     ArcheHomotopy is an inert relation request read by FindArcheHomotopy. *)
  { "ArcheArc", "ArcheBall", "ArcheBallHull", "ArcheCircle", "ArcheCircleThrough", "ArcheCone", "ArcheConnection", "ArcheConvexHull",
    "ArcheCotangentBundle", "ArcheCylinder", "ArcheDeformation",
    "ArcheDisplacementBundle", "ArcheEllipse", "ArcheEquidistantSet", "ArcheForwardDeformation", "ArcheGeodesic", "ArcheGeometricAssertion", "ArcheHalfLine", "ArcheHomotopy", "ArcheInfiniteLine",
    "ArcheIntersectQ", "ArcheMidpoint", "ArchePerpendicularBisector", "ArchePlane", "ArchePoint",
    "ArcheQuadric", "ArcheRegionNearest", "ArcheRegularPolygon", "ArcheSceneStep", "ArcheSection", "ArcheSegment",
    "ArcheShell", "ArcheSolidOfRevolution", "ArcheSphere", "ArcheTangentBundle", "ArcheTube", "ArcheWalk", "InflatedVertex" },
  TestID -> "ArcheScene-valueless-exports-are-scene-tokens"
]

(* And each is a live token, not a leftover: the assertion head is
   accepted by the guard, the constructor is dispatched into vertex sets, and the
   container carries a manual step. *)
VerificationTest[
  Head @ ArcheScene[ { ta, tb }, { ArcheIntersectQ[ ta, tb ] } ],
  ArcheScene,
  TestID -> "ArcheScene-token-ArcheIntersectQ-is-an-assertion-head"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    And @@ ( inst |-> With[ { vs = inst[[ 1 ]][ tr ] },
        SubsetQ[ vs, { 1, 2, 3, 4 } ] && SubsetQ[ VertexList @ g, vs ] ] ) /@
      RandomArcheSceneInstance[ ArcheScene[ { tr }, { tr == ArcheSolidOfRevolution[ { 1, 2, 3, 4 }, 1 ] } ], g, All ] ],
  True,
  TestID -> "ArcheScene-token-ArcheSolidOfRevolution-is-a-constructor"
]

(* ArcheMemberQ is a decidable assertion: the solid's one member passes as itself and fails against another solid *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    Length @ RandomArcheSceneInstance[ ArcheScene[ { s }, { s == ArcheCylinder[ { 1, 2, 3 }, 1 ], ArcheMemberQ[ #, s ] } ], g, All ] & /@
      { ArcheCylinder[ { 1, 2, 3 }, 1 ], ArcheTube[ { 1, 2, 3 }, 1 ] } ],
  { 1, 0 },
  TestID -> "ArcheScene-ArcheMemberQ-is-an-assertion"
]

VerificationTest[
  With[ { scene = ArcheScene[ { sa, sb }, {
      ArcheSceneStep[ { sa == ArchePoint[ ] } ],
      ArcheSceneStep[ { sb == ArchePoint[ ] } ] } ] },
    scene[ "ManualSteps" ] === True && scene[ "Steps" ] === { { sa }, { sb } } ],
  True,
  TestID -> "ArcheScene-token-ArcheSceneStep-carries-a-step"
]

(* Every scene assertion delegates to a named predicate.  ArchePlaneQ was the
   one entry whose semantics lived inlined in the rule table instead of behind a
   name, which is why ArchePlane was the only level set with no *Q at all. *)
VerificationTest[
  With[ { heldRHS = Cases[
      ArcheGeometry`PackageScope`sceneAssertionRules[ Null ],
      RuleDelayed[ _, rhs_ ] :> Hold[ rhs ] ] },
    { Select[ heldRHS, ! MatchQ[ #, Hold[ _Symbol[ ___ ] ] ] & ],
      Select[ Extract[ #, { 1, 0 } ] & /@ heldRHS,
        Context[ # ] =!= "System`" &&
          ! MemberQ[ Names[ "ArcheGeometry`*" ],
            SymbolName[ # ] ] & ] } ],
  { { }, { } },
  TestID -> "ArcheScene-assertion-rules-delegate-to-named-predicates"
]


(* ===== The scene reads vertex sets by shape, not by AtomQ ===== *)

(* ArcheIntersection inside a scene resolves each operand to its vertex set through
   the anchor rule.  On a list-labelled substrate the wrapper-era reading -- a bare
   vertex is AtomQ -- split every vertex into its coordinates *)
VerificationTest[
  With[{g = TessellationGraph[{4, 4}, 2]},
    {c = First @ VertexList @ g},
    Sort @ ArcheIntersection[ g, Keys @ ArcheMeasurement[ g, ArcheBall[c, 1], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheBall[c, 2], "VertexDensity" ] ] ===
      Sort @ Keys @ ArcheMeasurement[ g, ArcheBall[c, 1], "VertexDensity" ]],
  True,
  TestID -> "ArcheIntersection-on-a-list-labelled-substrate"
]

(* the same through the scene engine: the intersection of two balls about one
   centre is the smaller ball, and every binding is a substrate vertex *)
VerificationTest[
  With[{g = TessellationGraph[{4, 4}, 2]},
    {c = First @ VertexList @ g},
    {scene = ArcheScene[{p}, {p == ArchePoint[ ArcheIntersection[ArcheBall[c, 1], ArcheBall[c, 2]] ]}]},
    {instances = RandomArcheSceneInstance[ scene, g, All ]},
    AllTrue[instances, VertexQ[g, ArcheSceneInstance[#, p]] &] &&
      Sort[ArcheSceneInstance[#, p] & /@ instances] === Sort @ Keys @ ArcheMeasurement[ g, ArcheBall[c, 1], "VertexDensity" ]],
  True,
  TestID -> "ArcheScene-intersection-binds-substrate-vertices"
]


(* the union token: every vertex of either of two named balls is one branch, and
   the branches are exactly the union of the two balls taken by hand *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {scene = ArcheScene[{ba, bb, m}, {ba == ArcheBall[7, 1], bb == ArcheBall[9, 1], m == ArchePoint[ ArcheUnion[ba, bb] ]}]},
    Sort[ArcheSceneInstance[#, m] & /@ RandomArcheSceneInstance[ scene, g, All ]] ===
      Union[Keys @ ArcheMeasurement[ g, ArcheBall[7, 1], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheBall[9, 1], "VertexDensity" ]]],
  True,
  TestID -> "ArcheScene-union-token-binds-every-vertex-of-either"
]

(* the meet is contained in the union, scene for scene *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {meet = ArcheScene[{ba, bb, m}, {ba == ArcheBall[7, 1], bb == ArcheBall[9, 1], m == ArchePoint[ ArcheIntersection[ba, bb] ]}],
     join = ArcheScene[{ba, bb, m}, {ba == ArcheBall[7, 1], bb == ArcheBall[9, 1], m == ArchePoint[ ArcheUnion[ba, bb] ]}]},
    {ps = ArcheSceneInstance[#, m] & /@ RandomArcheSceneInstance[ meet, g, All ], qs = ArcheSceneInstance[#, m] & /@ RandomArcheSceneInstance[ join, g, All ]},
    ps =!= {} && SubsetQ[qs, ps] && Length[qs] > Length[ps]],
  True,
  TestID -> "ArcheScene-meet-inside-union"
]

(* Euclid I.1 with the union in place of the meet: every vertex at distance d(a, b)
   from a or from b, the two circles taken by hand *)
VerificationTest[
  With[{g = PetersenGraph[]},
    {scene = ArcheScene[{ea, eb, ec}, {
       ec == ArchePoint[ ArcheUnion[ArcheCircle[ea, ArcheDistance[ea, eb]], ArcheCircle[eb, ArcheDistance[ea, eb]]] ]}]},
    Sort @ DeleteDuplicates[ArcheSceneInstance[#, ec] & /@
        RandomArcheSceneInstance[ scene, g, All, <|ea -> 1, eb -> 7|> ]] ===
      Sort @ Quiet @ Union[
        Union @@ RandomArcheCircle[ g, ArcheCircle[1, GraphDistance[g, 1, 7]], All ],
        Union @@ RandomArcheCircle[ g, ArcheCircle[7, GraphDistance[g, 1, 7]], All ]]],
  True,
  TestID -> "ArcheScene-union-of-two-circles-agrees-with-the-circles"
]

(* "EmbeddingClosest" on a segment keeps the geodesic nearest the straight line through its endpoints *)
VerificationTest[
  With[{d = ({ graph, token } |-> ( instance |-> instance[[ 1 ]][ syntheticTarget ] ) /@ RandomArcheSceneInstance[ ArcheScene[ { syntheticTarget }, { syntheticTarget == token } ], graph, All ]), g = GridGraph[{5, 5}]},
    {Length @ d[g, ArcheSegment[1, 25]], d[g, ArcheSegment[1, 25, "Select" -> "EmbeddingClosest"]]}],
  {70, {{1, 2, 7, 8, 13, 14, 19, 20, 25}}},
  TestID -> "ArcheScene-select-embedding-closest-segment"
]

VerificationTest[
  BlockRandom[
    With[ { scene = ArcheScene[ { p }, { p == ArchePoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
      { MatchQ[ RandomArcheSceneInstance[ scene, graph, RandomSeeding -> Inherited ], ArcheSceneInstance[ _Association ] ],
        Length @ RandomArcheSceneInstance[ scene, graph, 1, RandomSeeding -> Inherited ],
        ArcheSceneInstance[ RandomArcheSceneInstance[ scene, graph, <| p -> 3 |>, RandomSeeding -> Inherited ], p ] } ],
    RandomSeeding -> 41 ],
  { True, 1, 3 },
  TestID -> "RandomArcheSceneInstance-default-one-count-list-initial-association"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePoint[] } ], graph = PathGraph[ Range[ 8 ] ] },
    With[ { samples = Table[ RandomArcheSceneInstance[ scene, graph, RandomSeeding -> seed ], { seed, 12 } ] },
      { samples === Table[ RandomArcheSceneInstance[ scene, graph, RandomSeeding -> seed ], { seed, 12 } ],
        AllTrue[ samples, instance |-> VertexQ[ graph, ArcheSceneInstance[ instance, p ] ] ] } ] ],
  { True, True },
  TestID -> "RandomArcheSceneInstance-explicit-seed-reproducible-admissible"
]

VerificationTest[
  BlockRandom[
    With[ { scene = ArcheScene[ { p }, { p == ArchePoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
      With[ { three = RandomArcheSceneInstance[ scene, graph, 3, RandomSeeding -> Inherited ],
          upto = RandomArcheSceneInstance[ scene, graph, UpTo[ 8 ], RandomSeeding -> Inherited ] },
        { Length @ three, DuplicateFreeQ @ three, Length @ upto, DuplicateFreeQ @ upto,
          RandomArcheSceneInstance[ scene, graph, 6, RandomSeeding -> Inherited ], RandomArcheSceneInstance[ scene, graph, 0, RandomSeeding -> Inherited ],
          RandomArcheSceneInstance[ scene, graph, 0, "Steps" -> 0, RandomSeeding -> Inherited ],
          RandomArcheSceneInstance[ scene, graph, UpTo[ 0 ], RandomSeeding -> Inherited ] } ] ],
    RandomSeeding -> 41 ],
  { 3, True, 5, True, { }, { }, { }, { } },
  TestID -> "RandomArcheSceneInstance-distinct-counts-shortage-zero"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePoint[ 1 ], p > 2 } ], graph = PathGraph[ Range[ 5 ] ] },
    BlockRandom[ { RandomArcheSceneInstance[ scene, graph, RandomSeeding -> Inherited ],
      RandomArcheSceneInstance[ scene, graph, UpTo[ 3 ], RandomSeeding -> Inherited ],
      RandomArcheSceneInstance[ scene, graph, All ] }, RandomSeeding -> 41 ] ],
  { { }, { }, { } },
  TestID -> "RandomArcheSceneInstance-impossible-scene"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[ ArcheIntersection[ ArcheShell[ p, 3 ], ArcheShell[ p, 3 ] ] ] } ],
          graph = PathGraph[ Range[ 4 ] ] },
    AllTrue[ Range[ 20 ], seed |->
      With[ { instance = RandomArcheSceneInstance[ scene, graph, RandomSeeding -> seed ] },
        MatchQ[ instance, ArcheSceneInstance[ _Association ] ] &&
          GraphDistance[ graph, Sequence @@ ArcheSceneInstance[ instance, { p, q } ] ] == 3 ] ] ],
  True,
  TestID -> "RandomArcheSceneInstance-backtracks-from-empty-construction"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[ ArcheIntersection[ ArcheShell[ p, 1 ], ArcheShell[ p, 1 ] ] ], p >= 3 } ],
          graph = PathGraph[ Range[ 4 ] ] },
    ArcheSceneInstance[ RandomArcheSceneInstance[ scene, graph, "NextVertexFunction" -> Identity ], { p, q } ] ],
  { 3, 2 },
  TestID -> "RandomArcheSceneInstance-backtracks-after-bound-assertion"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[ ArcheIntersection[ ArcheShell[ p, 2 ], ArcheShell[ p, 2 ] ] ], p < q } ],
          graph = PathGraph[ Range[ 3 ] ] },
    { ArcheSceneInstance[ #, p ] & /@ RandomArcheSceneInstance[ scene, graph, All, "Steps" -> 1 ],
      ArcheSceneInstance[ #, { p, q } ] & /@ RandomArcheSceneInstance[ scene, graph, All ] } ],
  { { 1, 2, 3 }, { { 1, 3 } } },
  TestID -> "RandomArcheSceneInstance-partial-steps-defer-unbound-assertions"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { { p, q } == ArcheSegment[ { 1, 2 }, { 3, 4 } ] } ],
          graph = CompleteGraph[ 4 ] },
    { ArcheSceneInstance[ #, { p, q } ] & /@ RandomArcheSceneInstance[ scene, graph, All, <| p -> 1 |> ],
      RandomArcheSceneInstance[ scene, graph, All, <| p -> 4 |> ] } ],
  { { { 1, 3 }, { 1, 4 } }, { } },
  TestID -> "RandomArcheSceneInstance-partly-fixed-tuple-preserved"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { { p, q } == ArcheSegment[ { 1, 2 }, { 3, 4 } ] } ],
          graph = CompleteGraph[ 4 ] },
    ArcheSceneInstance[ RandomArcheSceneInstance[ scene, graph, <| p -> 1, q -> 3 |> ], { p, q } ] ],
  { 1, 3 },
  TestID -> "RandomArcheSceneInstance-fully-fixed-tuple"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePoint[] } ], graph = PathGraph[ Range[ 5 ] ] },
    { ArcheSceneInstance[ #, p ] & /@ RandomArcheSceneInstance[ scene, graph, All ],
      RandomArcheSceneInstance[ scene, graph, "NextVertexFunction" -> Identity ] ===
        First @ RandomArcheSceneInstance[ scene, graph, All ],
      BlockRandom[ RandomArcheSceneInstance[ scene, graph, All, RandomSeeding -> Inherited ]; RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ===
        BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ],
      BlockRandom[ RandomArcheSceneInstance[ scene, graph, 3, "NextVertexFunction" -> Identity, RandomSeeding -> Inherited ];
        RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ===
        BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ] } ],
  { { 1, 2, 3, 4, 5 }, True, True, True },
  TestID -> "RandomArcheSceneInstance-All-Identity-deterministic-no-random-draw"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[ ArcheIntersection[ ArcheShell[ p, 3 ], ArcheShell[ p, 3 ] ] ] } ],
          graph = PathGraph[ Range[ 4 ] ] },
    { Head @ RandomArcheSceneInstance[ scene, graph, All, "NextVertexFunction" -> RandomChoice ],
      MemberQ[ Table[ RandomArcheSceneInstance[ scene, graph, "NextVertexFunction" -> RandomChoice,
        RandomSeeding -> seed ], { seed, 20 } ], { } ] } ],
  { RandomArcheSceneInstance, True },
  TestID -> "RandomArcheSceneInstance-RandomChoice-one-route-refuses-All"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePoint[], p > 2 } ], graph = PathGraph[ Range[ 4 ] ] },
    { RandomArcheSceneInstance[ scene, graph, "NextVertexFunction" -> (Take[ #, UpTo[ 1 ] ] &) ],
      ArcheSceneInstance[ RandomArcheSceneInstance[ scene, graph, "NextVertexFunction" -> Identity ], p ] } ],
  { { }, 3 },
  TestID -> "RandomArcheSceneInstance-pruned-failure-is-local-to-retained-tree"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[ ArcheIntersection[ ArcheShell[ p, 1 ], ArcheShell[ p, 1 ] ] ] } ],
          graph = PathGraph[ Range[ 4 ] ] },
    With[ { partial = RandomArcheSceneInstance[ scene, graph, All, "Steps" -> 1 ] },
      With[ { fixed = First[ partial ][[ 1 ]] },
        { Length @ partial,
          ArcheSceneInstance[ #, { p, q } ] & /@ RandomArcheSceneInstance[ scene, graph, All, fixed, "Steps" -> 2 ],
          RandomArcheSceneInstance[ scene, graph, All, "Steps" -> 1 ] === partial } ] ] ],
  { 4, { { 1, 2 } }, True },
  TestID -> "RandomArcheSceneInstance-viewer-partial-fix-advance-stable"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p }, { p == ArchePoint[] } ], graph = PathGraph[ Range[ 2 ] ] },
    { Length @ RandomArcheSceneInstance[ scene, graph, All, "NextVertexFunction" -> (Join[ #, # ] &) ],
      RandomArcheSceneInstance[ scene, graph, 3, "NextVertexFunction" -> (Join[ #, # ] &) ] } ],
  { 2, { } },
  TestID -> "RandomArcheSceneInstance-repeated-extensions-do-not-count-as-distinct"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q, a, b, c, d },
            { p == ArchePoint[], q == ArchePoint[], a == ArchePoint[], b == ArchePoint[], c == ArchePoint[], d == ArchePoint[] } ],
          graph = PathGraph[ Range[ 20 ] ] },
    MatchQ[ TimeConstrained[ RandomArcheSceneInstance[ scene, graph, RandomSeeding -> 41 ], 10 ],
      ArcheSceneInstance[ bindings_Association /; Length[ bindings ] == 6 ] ] ],
  True,
  TestID -> "RandomArcheSceneInstance-bounded-search-avoids-full-branch-product"
]

VerificationTest[
  With[ { scene = ArcheScene[ { p, q }, { p == ArchePoint[], q == ArchePoint[], p > 3 } ],
          graph = PathGraph[ Range[ 3 ] ] },
    BlockRandom[
      RandomArcheSceneInstance[ scene, graph, <| p -> 1 |>, RandomSeeding -> Inherited ]; RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ===
      BlockRandom[ RandomInteger[ 1000000 ], RandomSeeding -> 41 ] ],
  True,
  TestID -> "RandomArcheSceneInstance-bound-assertions-reject-before-further-draws"
]

(* the walk of a directed graph stops at a sink: a branching DAG gives one source-to-sink path *)
VerificationTest[
  MatchQ[ ArcheGeometry`PackageScope`walkSequence /@ { Graph[ { 1 -> 2, 1 -> 3 } ], Graph[ { 1 -> 2, 2 -> 3, 1 -> 4, 4 -> 3 } ] },
    { { 1, 2 | 3 }, { 1, 2 | 4, 3 } } ],
  True,
  TestID -> "walkSequence-stops-at-a-sink"
]

EndTestSection[]
