BeginTestSection["WalkSpace"]

walkGraph       = walk |-> PathGraph[ MapIndexed[ { First @ #2, #1 } &, walk ], DirectedEdges -> True ];
closedWalkGraph = walk |-> With[ { core = MapIndexed[ { First @ #2, #1 } &, If[ Length[ walk ] >= 2 && First @ walk === Last @ walk, Most @ walk, walk ] ] },
  Graph[ core, DirectedEdge @@@ Partition[ core, 2, 1, 1 ] ] ];
geodesicGraph   = ArcheGeometry`PackageScope`geodesicGraph;
walkSequence    = ArcheGeometry`PackageScope`walkSequence;
archeSpread     = ArcheGeometry`PackageScope`archeSpread;
walkSeq[ w_Graph ] := Last /@ VertexList[ w ]
walkSeqs[ w_Graph ] := { walkSeq @ w }
walkSeqs[ ws_List ] := walkSeq /@ ws

(* ===== Sublist invariants under default n = All ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, SelectArcheWalk[ g, paths, All, "From" -> "Center" ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-Center-pool-is-sublist"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, SelectArcheWalk[ g, paths, All, "From" -> "Periphery" ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-Periphery-pool-is-sublist"
]

(* "MostVisited" (longest additive-weight path under geodesic-occupation weights)
   selects the same set of most-visited geodesics whether the family arrives as bare
   vertex lists or as walk graphs -- the two SelectArcheWalk code paths must agree *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { paths = RandomArcheSegment[ g, 1, 25, All ] },
      Sort[ SelectArcheWalk[ g, paths, All, "From" -> "MostVisited" ] ] ===
      Sort[ walkSequence /@ SelectArcheWalk[ g, geodesicGraph /@ paths, All,
        "From" -> "MostVisited" ] ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-MostVisited-list-and-graph-forms-agree"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, EmbeddingClosest[ g, paths, { 1, 9 } ] ]
  ],
  True,
  TestID -> "EmbeddingClosest-returns-sublist"
]

(* Arbitrary-curve reference: a bare list of >= 3 plane points picks the
   best-approximating bundle element (a sublist of the input). *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, EmbeddingClosest[ g, paths, { { 0, 0 }, { 1, 1 }, { 2, 2 } } ] ]
  ],
  True,
  TestID -> "EmbeddingClosest-curve-list-returns-sublist"
]

(* a bundle of walk graphs selects on its vertex sequences and comes back as the graphs picked *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], bare = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    { picked = EmbeddingClosest[ g, walkGraph /@ bare, Line[ { { 0, 0 }, { 1, 1 }, { 2, 2 } } ] ] },
    MatchQ[ picked, { __Graph } ] && SubsetQ[ bare, walkSeqs @ picked ]
  ],
  True,
  TestID -> "EmbeddingClosest-walk-graphs-return-graphs"
]

(* FindEmbeddingClosestPath: generative snap of a curve to a walk graph whose
   vertex sequence is a connected walk (consecutive vertices adjacent), tracing
   the curve under the embedding. *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { p = FindEmbeddingClosestPath[ g, Line[ GraphEmbedding[ g ][[ { 1, 13, 25 } ]] ] ] },
      GraphQ[ p ] &&
      AllTrue[ Partition[ walkSeq @ p, 2, 1 ], EdgeQ[ g, UndirectedEdge @@ # ] & ]
    ]
  ],
  True,
  TestID -> "FindEmbeddingClosestPath-traces-connected-walk"
]

VerificationTest[
  With[ { g = Graph[ GridGraph[ { 5, 5 } ], VertexCoordinates -> Tuples[ Range[ 0, 4 ], 2 ] ] },
    { w = walkSeq @ FindEmbeddingClosestPath[ g, Circle[ { 2, 2 }, 2 ] ] },
    { First @ w === Last @ w, AllTrue[ Partition[ w, 2, 1 ], EdgeQ[ g, UndirectedEdge @@ # ] & ],
      AllTrue[ Tuples[ Range[ 0, 4 ], 2 ][[ w ]], x |-> Abs[ Norm[ x - { 2, 2 } ] - 2 ] <= 1 ] } ],
  { True, True, True },
  TestID -> "FindEmbeddingClosestPath-Circle"
]

VerificationTest[
  With[ { g = Graph[ GridGraph[ { 3, 3 } ], VertexCoordinates -> Tuples[ Range[ 0, 2 ], 2 ] ] },
    Sort @ EmbeddingClosest[ g, RandomArcheSegment[ g, 1, 9, All ], { 1, 9 } ] ],
  { { 1, 2, 5, 6, 9 }, { 1, 2, 5, 8, 9 }, { 1, 4, 5, 6, 9 }, { 1, 4, 5, 8, 9 } },
  TestID -> "EmbeddingClosest-vertex-pair-is-the-straight-segment"
]

VerificationTest[
  With[ { g = Graph[ GridGraph[ { 3, 3 } ], VertexCoordinates -> Tuples[ Range[ 0, 2 ], 2 ] ],
          cycles = { { 1, 2, 3, 6, 9, 8, 7, 4, 1 }, { 1, 2, 5, 4, 1 } } },
    { EmbeddingClosest[ g, cycles, Circle[ { 1, 1 }, 1 ] ],
      VertexCount /@ EmbeddingClosest[ g, Graph[ DirectedEdge @@@ Partition[ Most @ #, 2, 1, 1 ] ] & /@ cycles, Circle[ { 1, 1 }, 1 ] ] } ],
  { { { 1, 2, 3, 6, 9, 8, 7, 4, 1 } }, { 8 } },
  TestID -> "EmbeddingClosest-Circle-keeps-the-closest-cycles-as-lists-and-graphs"
]

VerificationTest[
  With[ { g = Graph[ GridGraph[ { 3, 3 } ], VertexCoordinates -> Tuples[ Range[ 0, 2 ], 2 ] ] },
    Head @ EmbeddingClosest[ g, { { 1, 2, 5, 4, 1 }, { 2, 3, 6, 5, 2 } }, { 5, 1.5 } ] ],
  EmbeddingClosest,
  TestID -> "EmbeddingClosest-centre-radius-pair-is-not-a-reference"
]

(* ===== Count contract: strict n, UpTo, All ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length @ SelectArcheWalk[ g, paths, 1, "From" -> "Center" ]
  ],
  1,
  TestID -> "SelectInfraWalk-strict-n-1"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length @ SelectArcheWalk[ g, paths, UpTo[ 3 ], "From" -> "Center" ] <= 3
  ],
  True,
  TestID -> "SelectInfraWalk-UpTo-soft"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SelectArcheWalk[ g, paths, 99 ]
  ],
  { },
  TestID -> "SelectInfraWalk-strict-overcount-fails"
]

VerificationTest[
  SelectArcheWalk[ GridGraph[ { 3, 3 } ], { }, 1 ],
  { },
  TestID -> "SelectInfraWalk-empty-strict-fails"
]

VerificationTest[
  SelectArcheWalk[ GridGraph[ { 3, 3 } ], { }, All ],
  { },
  TestID -> "SelectInfraWalk-empty-All-empty"
]

(* ===== Default count = 1, matches RandomArchePoint ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length @ SelectArcheWalk[ g, paths ]
  ],
  1,
  TestID -> "SelectInfraWalk-default-n-is-1"
]

(* ===== Operator form ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ] },
    SubsetQ[ paths, SelectArcheWalk[ g, All, "From" -> "Center" ][ paths ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-operator-form-runs"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SelectArcheWalk[ g, paths, All, "From" -> "Center", "Metric" -> "Hausdorff" ] ===
      ( SelectArcheWalk[ g, All, "From" -> "Center", "Metric" -> "Hausdorff" ][ paths ] )
  ],
  True,
  TestID -> "SelectInfraWalk-operator-form-options-agree"
]

(* ===== the shape of the pool comes back ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          walks = geodesicGraph /@ RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ] },
    MatchQ[ SelectArcheWalk[ g, walks, All, "From" -> "Center" ], { __Graph } ]
  ],
  True,
  TestID -> "SelectInfraWalk-preserves-the-path-graph-form"
]

(* a circle's representative family is a plain List of cyclic vertex lists (EuclideanInertHeads),
   so SelectArcheWalk keeps that shape rather than a walk-graph form *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ],
          cycles = RandomArcheCircle[ GridGraph[ { 4, 4 } ], ArcheCircle[ 6, { 1, 2 } ], All ] },
    MatchQ[ SelectArcheWalk[ g, cycles, All, "From" -> "Center" ], { { __Integer } .. } ]
  ],
  True,
  TestID -> "SelectInfraWalk-preserves-the-vertex-list-form"
]

(* ===== Length-1 / empty input ===== *)

VerificationTest[
  SelectArcheWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3 } }, All, "From" -> "Center" ],
  { { 1, 2, 3 } },
  TestID -> "SelectInfraWalk-Center-singleton-identity"
]

VerificationTest[
  SelectArcheWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3 } }, All, "From" -> "Periphery", "Metric" -> "Hausdorff" ],
  { { 1, 2, 3 } },
  TestID -> "SelectInfraWalk-Periphery-singleton-identity"
]

VerificationTest[
  EmbeddingClosest[ GridGraph[ { 3, 3 } ], { { 1, 2, 3 } }, { 1, 3 } ],
  { { 1, 2, 3 } },
  TestID -> "EmbeddingClosest-singleton-identity"
]

(* ===== SelectArcheWalk length-based pool selectors ===== *)

VerificationTest[
  SelectArcheWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3, 4, 5 }, { 1, 2, 3 }, { 1, 2, 3, 4 } }, All,
    "From" -> "MinLength", "Cyclic" -> True ],
  { { 1, 2, 3 } },
  TestID -> "SelectInfraWalk-MinLength-picks-min"
]

VerificationTest[
  SelectArcheWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3, 4, 5 }, { 1, 2, 3 }, { 1, 2, 3, 4 } }, All,
    "From" -> "MaxLength", "Cyclic" -> True ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "SelectInfraWalk-MaxLength-picks-max"
]

VerificationTest[
  SelectArcheWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3 }, { 4, 5, 6 }, { 1, 2, 3, 4 } }, All,
    "From" -> "MinLength", "Cyclic" -> True ],
  { { 1, 2, 3 }, { 4, 5, 6 } },
  TestID -> "SelectInfraWalk-MinLength-keeps-ties"
]

(* ===== Metric option carries through ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length[ paths ] > 1 &&
      AllTrue[ { "Hausdorff", "Frechet", "MeanFrechet" },
        m |-> SubsetQ[ paths, SelectArcheWalk[ g, paths, All, "From" -> "Center", "Metric" -> m ] ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-Center-all-metrics-return-sublists"
]

(* ===== MostVisited pool ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, SelectArcheWalk[ g, paths, All, "From" -> "MostVisited" ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-MostVisited-returns-sublist"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length @ SelectArcheWalk[ g, paths, All, "From" -> "MostVisited" ] >= 1
  ],
  True,
  TestID -> "SelectInfraWalk-MostVisited-non-empty"
]

VerificationTest[
  With[ { g = PathGraph[ Range @ 5 ], wrapped = RandomArcheSegment[ PathGraph[ Range @ 5 ], 1, 5, All ] },
    SelectArcheWalk[ g, wrapped, All, "From" -> "MostVisited" ] === wrapped
  ],
  True,
  TestID -> "SelectInfraWalk-MostVisited-unique-segment-passthrough"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], cycles = RandomArcheCircle[ GridGraph[ { 4, 4 } ], ArcheCircle[ 6, { 1, 2 } ], All ] },
    SubsetQ[ cycles, SelectArcheWalk[ g, cycles, All, "From" -> "MostVisited", "Cyclic" -> True ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-MostVisited-returns-sublist"
]

(* ===== Bottleneck pool: max-min bundle occupation of vertices + edges ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    With[ { vC = Counts @ Catenate @ paths,
            eC = Counts @ Catenate @ ( Sort /@ Partition[ #, 2, 1 ] & /@ paths ) },
      With[ { scores = Min @ Join[ Lookup[ vC, #, 0 ], Lookup[ eC, Sort /@ Partition[ #, 2, 1 ], 0 ] ] & /@ paths },
        Sort @ SelectArcheWalk[ g, paths, All, "From" -> "Bottleneck" ] ===
          Sort @ Pick[ paths, Thread[ scores == Max @ scores ] ]
      ]
    ]
  ],
  True,
  TestID -> "SelectInfraWalk-Bottleneck-maximin-occupation"
]

(* ===== Distance constraint: Max k-clique in path-space ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], paths = (RandomArcheSegment[ GridGraph[ { 4, 4 } ], 1, 16, All ]) },
    Length @ SelectArcheWalk[ g, paths, 2, "Distance" -> "Max" ]
  ],
  2,
  TestID -> "SelectInfraWalk-Distance-Max-strict-2"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], paths = (RandomArcheSegment[ GridGraph[ { 4, 4 } ], 1, 16, All ]) },
    SubsetQ[ paths, SelectArcheWalk[ g, paths, UpTo[ 3 ], "Distance" -> "Max" ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-Distance-Max-UpTo-3-sublist"
]

(* ===== "From" anchor -> spec ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], paths = (RandomArcheSegment[ GridGraph[ { 4, 4 } ], 1, 16, All ]) },
    With[ { ref = First @ paths,
            others = SelectArcheWalk[ g, paths, All, "From" -> ( First @ paths -> "Max" ) ] },
      SubsetQ[ paths, others ]
    ]
  ],
  True,
  TestID -> "SelectInfraWalk-From-anchor-Max-returns-sublist"
]

(* ===== Empty pool returns empty ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    SelectArcheWalk[ g, { }, All ]
  ],
  { },
  TestID -> "SelectInfraWalk-empty-All-passthrough"
]

(* ===== SprayGraph ===== *)

VerificationTest[
  GraphQ @ SprayGraph[ PathGraph[ Range[ 5 ] ], { { 1, 5 } } ],
  True,
  TestID -> "SprayGraph-returns-graph"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    EdgeCount @ SprayGraph[ g, { { 1, 9 } }, "PathThickness" -> Infinity ] >
    EdgeCount @ SprayGraph[ g, { { 1, 9 } }, "PathThickness" -> 0 ]
  ],
  True,
  TestID -> "SprayGraph-thickness-grows"
]

VerificationTest[
  DirectedGraphQ @ SprayGraph[ CycleGraph[ 6 ], { { 1, 4 } }, "Directed" -> False ],
  False,
  TestID -> "SprayGraph-undirected"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    SubsetQ[ VertexList[ g ], VertexList @ SprayGraph[ g, { { 1, 9 }, { 3, 7 } } ] ]
  ],
  True,
  TestID -> "SprayGraph-multi-pair"
]

(* ===== PathSubgraph ===== *)

VerificationTest[
  VertexCount @ PathSubgraph[ PathGraph[ Range[ 6 ] ], 1, 5 ],
  5,
  TestID -> "PathSubgraph-default-is-geodesic"
]

VerificationTest[
  With[ { g = CycleGraph[ 6 ] },
    EdgeCount @ PathSubgraph[ g, 1, 3, UpTo[ 2 ] ] <
    EdgeCount @ PathSubgraph[ g, 1, 3, UpTo[ 4 ] ]
  ],
  True,
  TestID -> "PathSubgraph-length-cap-monotone"
]

VerificationTest[
  EdgeCount @ PathSubgraph[ CycleGraph[ 5 ], 1, 3, All ],
  5,
  TestID -> "PathSubgraph-all-on-2-connected"
]

VerificationTest[
  With[ { g = GraphDisjointUnion[ PathGraph[ { 1, 2 } ], PathGraph[ { 3, 4 } ] ] },
    EdgeCount @ PathSubgraph[ g, 1, 4 ]
  ],
  0,
  TestID -> "PathSubgraph-disconnected-empty"
]

VerificationTest[
  VertexList @ PathSubgraph[ PathGraph[ Range[ 4 ] ], 2, 2 ],
  { 2 },
  TestID -> "PathSubgraph-self-loop"
]

VerificationTest[
  DirectedGraphQ @ PathSubgraph[ CycleGraph[ 6 ], 1, 4, All, "Directed" -> False ],
  False,
  TestID -> "PathSubgraph-undirected"
]

VerificationTest[
  With[ { g = CycleGraph[ 6 ] },
    EdgeCount @ PathSubgraph[ g, 1, 4, 3 ] === EdgeCount @ PathSubgraph[ g, 1, 4, UpTo[ 3 ] ]
  ],
  True,
  TestID -> "PathSubgraph-integer-equals-UpTo"
]

(* ===== SelectArcheWalk -- {"Min", scoreFn} / {"Max", scoreFn} selectors ===== *)

(* scoreFn is a user-supplied path-aggregated function; pool keeps positions
   where scoreFn is extremal.  degSumScore[path] is a synthetic test scorer
   (sum of edge-degree-sums along the walk). *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]),
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    MemberQ[ paths, First @ SelectArcheWalk[ g, paths, 1, "From" -> { "Min", degSumScore } ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-Min-returns-member-of-bundle"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          segment = RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ],
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    MatchQ[ SelectArcheWalk[ g, segment, 1, "From" -> { "Min", degSumScore } ], { { __Integer } } ]
  ],
  True,
  TestID -> "SelectInfraWalk-Min-on-a-family-keeps-the-vertex-list-form"
]

VerificationTest[
  Module[ { g = GridGraph[ { 3, 3 } ], paths, scoreFn, scores, picked },
    paths = RandomArcheSegment[ g, 1, 9, All ];
    scoreFn = path |-> Total[
      ( VertexDegree[ g, #[[ 1 ]] ] + VertexDegree[ g, #[[ 2 ]] ] & ) /@
        Partition[ path, 2, 1 ] ];
    scores = scoreFn /@ paths;
    picked = First @ SelectArcheWalk[ g, paths, 1, "From" -> { "Min", scoreFn } ];
    scoreFn[ picked ] == Min[ scores ]
  ],
  True,
  TestID -> "SelectInfraWalk-Min-score-equals-min"
]

VerificationTest[
  Module[ { g = GridGraph[ { 3, 3 } ], paths, scoreFn, scores, picked },
    paths = RandomArcheSegment[ g, 1, 9, All ];
    scoreFn = path |-> Total[
      ( VertexDegree[ g, #[[ 1 ]] ] + VertexDegree[ g, #[[ 2 ]] ] & ) /@
        Partition[ path, 2, 1 ] ];
    scores = scoreFn /@ paths;
    picked = First @ SelectArcheWalk[ g, paths, 1, "From" -> { "Max", scoreFn } ];
    scoreFn[ picked ] == Max[ scores ]
  ],
  True,
  TestID -> "SelectInfraWalk-Max-score-equals-max"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]),
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    Length @ SelectArcheWalk[ g, paths, UpTo[ 3 ], "From" -> { "Min", degSumScore } ] <= 3
  ],
  True,
  TestID -> "SelectInfraWalk-Min-UpTo-soft"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          paths = (RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]),
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    SubsetQ[ paths, SelectArcheWalk[ g, paths, All, "From" -> { "Min", degSumScore } ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-Min-All-returns-subset"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          segment = RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ],
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    MatchQ[ SelectArcheWalk[ g, 1, "From" -> { "Min", degSumScore } ] @ segment, { { __Integer } } ]
  ],
  True,
  TestID -> "SelectInfraWalk-Min-operator-form-keeps-the-shape"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    With[ { picked = SelectArcheWalk[ g, ArcheMeasurement[ g, ArcheSegment[ 1, 9 ], "Graph" ], 1,
              "From" -> { "Min", degSumScore } ] },
      MatchQ[ picked, { _Graph } ] && MemberQ[ RandomArcheSegment[ g, 1, 9, All ], walkSequence @ First @ picked ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-Min-on-a-DAG-returns-a-path-graph"
]

(* ===== the interval DAG against its enumerated geodesics ===== *)

(* the most-visited geodesics of the DAG are those of the enumerated family *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort[ walkSequence /@ SelectArcheWalk[ g, ArcheMeasurement[ g, ArcheSegment[ 1, 25 ], "Graph" ], All,
      "From" -> "MostVisited" ] ] ===
    Sort[ SelectArcheWalk[ g, RandomArcheSegment[ g, 1, 25, All ], All, "From" -> "MostVisited" ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-MostVisited-DAG-equals-enumeration"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { segs = EmbeddingClosest[ g, { 1, 9 } ] @ SelectArcheWalk[ g, All, "From" -> "Center" ] @
        RandomArcheSegment[ g, 1, 9, All ] },
      Length[ segs ] >= 1 && AllTrue[ segs, Length[ # ] == 5 && ArcheSegmentQ[ g, # ] & ] ]
  ],
  True,
  TestID -> "SelectInfraWalk-EmbeddingClosest-chained-operator-form"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] }, { paths = RandomArcheSegment[ g, 1, 25, All ] },
    { BlockRandom[ SelectArcheWalk[ g, paths, 3, RandomSeeding -> 5 ], RandomSeeding -> 1 ] ===
        BlockRandom[ SelectArcheWalk[ g, paths, 3, RandomSeeding -> 5 ], RandomSeeding -> 2 ],
      SelectArcheWalk[ g, paths, 3, RandomSeeding -> 5 ] ===
        BlockRandom[ SelectArcheWalk[ g, paths, 3, RandomSeeding -> None ], RandomSeeding -> 5 ],
      SelectArcheWalk[ g, 3, RandomSeeding -> 5 ][ paths ] === SelectArcheWalk[ g, paths, 3, RandomSeeding -> 5 ] } ],
  { True, True, True },
  TestID -> "SelectInfraWalk-RandomSeeding-integer-seed-is-reproducible"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] }, { dag = ArcheMeasurement[ g, ArcheSegment[ 1, 25 ], "Graph" ] },
    { VertexList /@ SelectArcheWalk[ g, dag, 2, "From" -> "Center", RandomSeeding -> 3 ] ===
        VertexList /@ SelectArcheWalk[ g, dag, 2, "From" -> "Center", RandomSeeding -> 3 ],
      Length @ DeleteDuplicates @ Table[
        BlockRandom[ SeedRandom[ 1 ]; SelectArcheWalk[ g, RandomArcheSegment[ g, 1, 25, All ], 3 ] ], 10 ] > 1 } ],
  { True, True },
  TestID -> "SelectInfraWalk-RandomSeeding-Automatic-is-fresh-and-graphs-are-seeded"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] }, { paths = RandomArcheSegment[ g, 1, 25, All ] },
    BlockRandom[ SelectArcheWalk[ g, paths, 3, RandomSeeding -> None ]; $RandomGeneratorState, RandomSeeding -> 17 ] =!=
      BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] &&
    BlockRandom[ SelectArcheWalk[ g, paths, 3, RandomSeeding -> 4 ]; $RandomGeneratorState, RandomSeeding -> 17 ] ===
      BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] ],
  True,
  TestID -> "SelectInfraWalk-RandomSeeding-None-draws-from-the-ambient-stream"
]



(* ===== ArcheDeformationSize ===== *)

(* the number of reference edges a deformation replaces *)
VerificationTest[
  { ArcheDeformationSize[ { 1, 2, 5 }, { 1, 3, 5 } ],
    ArcheDeformationSize[ { 1, 2, 5 }, { 1, 4, 2, 5 } ],
    ArcheDeformationSize[ { 1, 2, 5 }, { 1, 2, 4, 2, 5 } ] },
  { 2, 1, 0 },
  TestID -> "InfraDeformationSize-counts-replaced-reference-edges"
]

(* a deformation sharing a prefix and a suffix with the reference replaces only
   the edges between them *)
VerificationTest[
  With[ { ref = Range[ 6 ] },
    { ArcheDeformationSize[ ref, { 1, 2, 3, 9, 5, 6 } ],
      ArcheDeformationSize[ ref, { 1, 2, 8, 9, 5, 6 } ],
      ArcheDeformationSize[ ref, ref ] }
  ],
  { 2, 3, 0 },
  TestID -> "InfraDeformationSize-is-the-replaced-window"
]

(* bundle form: one number per realisation *)
VerificationTest[
  ArcheDeformationSize[ { 1, 2, 5 },
    walkGraph /@ { { 1, 3, 5 }, { 1, 4, 2, 5 }, { 1, 2, 4, 2, 5 } } ],
  { 2, 1, 0 },
  TestID -> "InfraDeformationSize-maps-over-a-bundle"
]

(* the invariant composes as a walk-space score: grouping and extremising by it
   happen at the call site, not through an option *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], ref = { 1, 2, 3, 6, 9 },
          ws = walkGraph /@ { { 1, 2, 3, 6, 9 }, { 1, 2, 5, 6, 9 }, { 1, 4, 7, 8, 9 } } },
    { ArcheDeformationSize[ ref, ws ],
      With[ { picked = SelectArcheWalk[ g, ws, All,
                "From" -> { "Min", w |-> ArcheDeformationSize[ ref, w ] } ] },
        Union[ ArcheDeformationSize[ ref, picked ] ] ===
          { Min @ ArcheDeformationSize[ ref, ws ] } ] }
  ],
  { { 0, 2, 4 }, True },
  TestID -> "InfraDeformationSize-drives-SelectInfraWalk-at-the-call-site"
]


(* the spray carries the base graph's embedding, so figures carved out of it
   stay aligned with the substrate *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { spray = SprayGraph[ g, 1 ] },
      Sort @ Cases[ Options[ spray, VertexCoordinates ], _ -> vc_ :> Length @ vc ] =!= { } &&
        VertexList[ spray ] === VertexList[ g ] ]
  ],
  True,
  TestID -> "SprayGraph-keeps-base-coordinates"
]

(* FindArcheCommonPoint accepts the compact geodesic-DAG segment form *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { s1 = RandomArcheSegment[ g, 1, 9 , All], s2 = RandomArcheSegment[ g, 3, 7 , All] },
      Sort[ FindArcheCommonPoint[ g, { s1, s2 } ] ] ===
        Sort @ Intersection[
          Union @@ RandomArcheSegment[ g, 1, 9, All ],
          Union @@ RandomArcheSegment[ g, 3, 7, All ] ] ]
  ],
  True,
  TestID -> "FindInfraCommonPoint-accepts-DAG-segments"
]

(* a vertex is the natural single source of a spray; a vertex list and a
   multiset are the multi-source forms *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { SprayGraph[ g, 1 ] === SprayGraph[ g, 1 ],
      SprayGraph[ g, { 1, 4 } ] === SprayGraph[ g, <| 1 -> 1, 4 -> 1 |> ] } ],
  { True, True },
  TestID -> "SprayGraph-accepts-vertices-and-multisets"
]
(* ===== "From" validation ===== *)

(* An unrecognised "From" selector is refused rather than silently read as the
   whole bundle.  "MinCurvature" / "MaxCurvature" were replaced by
   {"Min", scoreFn} / {"Max", scoreFn}, so they are the names a reader is most
   likely to copy from older prose. *)

(* Refusing a legitimate selector would be worse than the silence it replaces:
   every admissible "From" shape must still produce a pool. *)

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { paths = walkSeqs @ Select[ RandomArcheWalk[ g, 1, UpTo[ 6 ], All, Properties -> { "Simple" },
        "StoppingCondition" -> ( Last[ # ] === 13 & ) ], Last @ Last @ VertexList @ # === 13 & ] },
    FreeQ[
      SelectArcheWalk[ g, paths, All, "From" -> # ] & /@
        { All, "Center", "Periphery", "MostVisited", "Bottleneck", "MinLength", "MaxLength",
          First[ paths ] -> 2, { "Min", Length }, { "Max", Length } },
      _SelectArcheWalk ]
  ],
  True,
  TestID -> "SelectInfraWalk-From-vocabulary-not-refused"
]


(* ===== the ray graph past q: the geodesic extensions of p -> q beyond q ===== *)

(* on C_6 the extensions of 1 -> 2 beyond 2 are 2 -> 3 -> 4: vertex 5 is excluded, d(1, 5) = 2 < 1 + d(2, 5) = 4 *)
VerificationTest[
  With[ { ray = ArcheMeasurement[ CycleGraph[ 6 ], ArcheHalfLine[ 1, 2 ], "Graph" ] },
    { ext = Subgraph[ ray, VertexOutComponent[ ray, 2 ] ] },
    { Sort @ VertexList @ ext, Sort @ EdgeList @ ext } ],
  { { 2, 3, 4 }, { DirectedEdge[ 2, 3 ], DirectedEdge[ 3, 4 ] } },
  TestID -> "InfraHalfLine-past-q-C6"
]

(* the vertex set is the distance condition, and every directed path from q is a geodesic that stays geodesic behind p *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], p1 = 6, p2 = 7 },
    { ray = ArcheMeasurement[ g, ArcheHalfLine[ p1, p2 ], "Graph" ] },
    { ext = Subgraph[ ray, VertexOutComponent[ ray, p2 ] ] },
    Sort @ VertexList @ ext ===
      Sort @ Select[ VertexList @ g,
        GraphDistance[ g, p1, # ] == GraphDistance[ g, p1, p2 ] + GraphDistance[ g, p2, # ] & ] &&
    AllTrue[ archeSpread @ ext,
      w |-> First[ w ] === p2 && ArcheSegmentQ[ g, w ] &&
        GraphDistance[ g, p1, Last @ w ] == GraphDistance[ g, p1, p2 ] + Length[ w ] - 1 ]
  ],
  True,
  TestID -> "InfraHalfLine-past-q-GridGraph-geodesic-extensions"
]

(* the sinks of the ray graph are the inextensible ray ends *)
VerificationTest[
  With[ { ray = ArcheMeasurement[ GridGraph[ { 3, 3 } ], ArcheHalfLine[ 5, 6 ], "Graph" ] },
    Sort @ Select[ VertexList @ ray, VertexOutDegree[ ray, # ] == 0 & ] ],
  { 3, 9 },
  TestID -> "InfraHalfLine-past-q-sinks-are-ray-ends"
]

(* two anchors through one point: one ray graph each, ending at the opposite corner *)
VerificationTest[
  Map[ ray |-> Select[ VertexList @ ray, VertexOutDegree[ ray, # ] == 0 & ],
    ArcheMeasurement[ GridGraph[ { 3, 3 } ], { ArcheHalfLine[ 1, 5 ], ArcheHalfLine[ 3, 5 ] }, "Graph" ] ],
  { { 9 }, { 7 } },
  TestID -> "InfraHalfLine-past-q-two-anchors"
]

EndTestSection[]
