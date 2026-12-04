BeginTestSection["WalkSpace"]

walkGraph       = walk |-> PathGraph[ MapIndexed[ { First @ #2, #1 } &, walk ], DirectedEdges -> True ];
closedWalkGraph = walk |-> With[ { core = MapIndexed[ { First @ #2, #1 } &, If[ Length[ walk ] >= 2 && First @ walk === Last @ walk, Most @ walk, walk ] ] },
  Graph[ core, DirectedEdge @@@ Partition[ core, 2, 1, 1 ] ] ];
geodesicGraph   = ProtoGeometry`PackageScope`geodesicGraph;
walkSequence    = ProtoGeometry`PackageScope`walkSequence;
protoSpread     = ProtoGeometry`PackageScope`protoSpread;
walkSeq[ w_Graph ] := Last /@ VertexList[ w ]
walkSeqs[ w_Graph ] := { walkSeq @ w }
walkSeqs[ ws_List ] := walkSeq /@ ws

(* ===== Sublist invariants under default n = All ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, SelectProtoWalk[ g, paths, All, "From" -> "Center" ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-Center-pool-is-sublist"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, SelectProtoWalk[ g, paths, All, "From" -> "Periphery" ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-Periphery-pool-is-sublist"
]

(* "MostVisited" (longest additive-weight path under geodesic-occupation weights)
   selects the same set of most-visited geodesics whether the family arrives as bare
   vertex lists or as walk graphs -- the two SelectProtoWalk code paths must agree *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { paths = RandomProtoSegment[ g, 1, 25, All ] },
      Sort[ SelectProtoWalk[ g, paths, All, "From" -> "MostVisited" ] ] ===
      Sort[ walkSequence /@ SelectProtoWalk[ g, geodesicGraph /@ paths, All,
        "From" -> "MostVisited" ] ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-MostVisited-list-and-graph-forms-agree"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, EmbeddingClosest[ g, paths, { 1, 9 } ] ]
  ],
  True,
  TestID -> "EmbeddingClosest-returns-sublist"
]

(* Arbitrary-curve reference: a bare list of >= 3 plane points picks the
   best-approximating bundle element (a sublist of the input). *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, EmbeddingClosest[ g, paths, { { 0, 0 }, { 1, 1 }, { 2, 2 } } ] ]
  ],
  True,
  TestID -> "EmbeddingClosest-curve-list-returns-sublist"
]

(* a bundle of walk graphs selects on its vertex sequences and comes back as the graphs picked *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], bare = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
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
    Sort @ EmbeddingClosest[ g, RandomProtoSegment[ g, 1, 9, All ], { 1, 9 } ] ],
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
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length @ SelectProtoWalk[ g, paths, 1, "From" -> "Center" ]
  ],
  1,
  TestID -> "SelectProtoWalk-strict-n-1"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length @ SelectProtoWalk[ g, paths, UpTo[ 3 ], "From" -> "Center" ] <= 3
  ],
  True,
  TestID -> "SelectProtoWalk-UpTo-soft"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SelectProtoWalk[ g, paths, 99 ]
  ],
  { },
  TestID -> "SelectProtoWalk-strict-overcount-fails"
]

VerificationTest[
  SelectProtoWalk[ GridGraph[ { 3, 3 } ], { }, 1 ],
  { },
  TestID -> "SelectProtoWalk-empty-strict-fails"
]

VerificationTest[
  SelectProtoWalk[ GridGraph[ { 3, 3 } ], { }, All ],
  { },
  TestID -> "SelectProtoWalk-empty-All-empty"
]

(* ===== Default count = 1, matches RandomProtoPoint ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length @ SelectProtoWalk[ g, paths ]
  ],
  1,
  TestID -> "SelectProtoWalk-default-n-is-1"
]

(* ===== Operator form ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ] },
    SubsetQ[ paths, SelectProtoWalk[ g, All, "From" -> "Center" ][ paths ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-operator-form-runs"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SelectProtoWalk[ g, paths, All, "From" -> "Center", "Metric" -> "Hausdorff" ] ===
      ( SelectProtoWalk[ g, All, "From" -> "Center", "Metric" -> "Hausdorff" ][ paths ] )
  ],
  True,
  TestID -> "SelectProtoWalk-operator-form-options-agree"
]

(* ===== the shape of the pool comes back ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          walks = geodesicGraph /@ RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ] },
    MatchQ[ SelectProtoWalk[ g, walks, All, "From" -> "Center" ], { __Graph } ]
  ],
  True,
  TestID -> "SelectProtoWalk-preserves-the-path-graph-form"
]

(* a circle's representative family is a plain List of cyclic vertex lists (EuclideanInertHeads),
   so SelectProtoWalk keeps that shape rather than a walk-graph form *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ],
          cycles = RandomProtoCircle[ GridGraph[ { 4, 4 } ], ProtoCircle[ 6, { 1, 2 } ], All ] },
    MatchQ[ SelectProtoWalk[ g, cycles, All, "From" -> "Center" ], { { __Integer } .. } ]
  ],
  True,
  TestID -> "SelectProtoWalk-preserves-the-vertex-list-form"
]

(* ===== Length-1 / empty input ===== *)

VerificationTest[
  SelectProtoWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3 } }, All, "From" -> "Center" ],
  { { 1, 2, 3 } },
  TestID -> "SelectProtoWalk-Center-singleton-identity"
]

VerificationTest[
  SelectProtoWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3 } }, All, "From" -> "Periphery", "Metric" -> "Hausdorff" ],
  { { 1, 2, 3 } },
  TestID -> "SelectProtoWalk-Periphery-singleton-identity"
]

VerificationTest[
  EmbeddingClosest[ GridGraph[ { 3, 3 } ], { { 1, 2, 3 } }, { 1, 3 } ],
  { { 1, 2, 3 } },
  TestID -> "EmbeddingClosest-singleton-identity"
]

(* ===== SelectProtoWalk length-based pool selectors ===== *)

VerificationTest[
  SelectProtoWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3, 4, 5 }, { 1, 2, 3 }, { 1, 2, 3, 4 } }, All,
    "From" -> "MinLength", "Cyclic" -> True ],
  { { 1, 2, 3 } },
  TestID -> "SelectProtoWalk-MinLength-picks-min"
]

VerificationTest[
  SelectProtoWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3, 4, 5 }, { 1, 2, 3 }, { 1, 2, 3, 4 } }, All,
    "From" -> "MaxLength", "Cyclic" -> True ],
  { { 1, 2, 3, 4, 5 } },
  TestID -> "SelectProtoWalk-MaxLength-picks-max"
]

VerificationTest[
  SelectProtoWalk[ GridGraph[ { 3, 3 } ], { { 1, 2, 3 }, { 4, 5, 6 }, { 1, 2, 3, 4 } }, All,
    "From" -> "MinLength", "Cyclic" -> True ],
  { { 1, 2, 3 }, { 4, 5, 6 } },
  TestID -> "SelectProtoWalk-MinLength-keeps-ties"
]

(* ===== Metric option carries through ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length[ paths ] > 1 &&
      AllTrue[ { "Hausdorff", "Frechet", "MeanFrechet" },
        m |-> SubsetQ[ paths, SelectProtoWalk[ g, paths, All, "From" -> "Center", "Metric" -> m ] ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-Center-all-metrics-return-sublists"
]

(* ===== MostVisited pool ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    SubsetQ[ paths, SelectProtoWalk[ g, paths, All, "From" -> "MostVisited" ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-MostVisited-returns-sublist"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    Length @ SelectProtoWalk[ g, paths, All, "From" -> "MostVisited" ] >= 1
  ],
  True,
  TestID -> "SelectProtoWalk-MostVisited-non-empty"
]

VerificationTest[
  With[ { g = PathGraph[ Range @ 5 ], wrapped = RandomProtoSegment[ PathGraph[ Range @ 5 ], 1, 5, All ] },
    SelectProtoWalk[ g, wrapped, All, "From" -> "MostVisited" ] === wrapped
  ],
  True,
  TestID -> "SelectProtoWalk-MostVisited-unique-segment-passthrough"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], cycles = RandomProtoCircle[ GridGraph[ { 4, 4 } ], ProtoCircle[ 6, { 1, 2 } ], All ] },
    SubsetQ[ cycles, SelectProtoWalk[ g, cycles, All, "From" -> "MostVisited", "Cyclic" -> True ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-MostVisited-returns-sublist"
]

(* ===== Bottleneck pool: max-min bundle occupation of vertices + edges ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]) },
    With[ { vC = Counts @ Catenate @ paths,
            eC = Counts @ Catenate @ ( Sort /@ Partition[ #, 2, 1 ] & /@ paths ) },
      With[ { scores = Min @ Join[ Lookup[ vC, #, 0 ], Lookup[ eC, Sort /@ Partition[ #, 2, 1 ], 0 ] ] & /@ paths },
        Sort @ SelectProtoWalk[ g, paths, All, "From" -> "Bottleneck" ] ===
          Sort @ Pick[ paths, Thread[ scores == Max @ scores ] ]
      ]
    ]
  ],
  True,
  TestID -> "SelectProtoWalk-Bottleneck-maximin-occupation"
]

(* ===== Distance constraint: Max k-clique in path-space ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], paths = (RandomProtoSegment[ GridGraph[ { 4, 4 } ], 1, 16, All ]) },
    Length @ SelectProtoWalk[ g, paths, 2, "Distance" -> "Max" ]
  ],
  2,
  TestID -> "SelectProtoWalk-Distance-Max-strict-2"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], paths = (RandomProtoSegment[ GridGraph[ { 4, 4 } ], 1, 16, All ]) },
    SubsetQ[ paths, SelectProtoWalk[ g, paths, UpTo[ 3 ], "Distance" -> "Max" ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-Distance-Max-UpTo-3-sublist"
]

(* ===== "From" anchor -> spec ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], paths = (RandomProtoSegment[ GridGraph[ { 4, 4 } ], 1, 16, All ]) },
    With[ { ref = First @ paths,
            others = SelectProtoWalk[ g, paths, All, "From" -> ( First @ paths -> "Max" ) ] },
      SubsetQ[ paths, others ]
    ]
  ],
  True,
  TestID -> "SelectProtoWalk-From-anchor-Max-returns-sublist"
]

(* ===== Empty pool returns empty ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    SelectProtoWalk[ g, { }, All ]
  ],
  { },
  TestID -> "SelectProtoWalk-empty-All-passthrough"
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

(* ===== SelectProtoWalk -- {"Min", scoreFn} / {"Max", scoreFn} selectors ===== *)

(* scoreFn is a user-supplied path-aggregated function; pool keeps positions
   where scoreFn is extremal.  degSumScore[path] is a synthetic test scorer
   (sum of edge-degree-sums along the walk). *)

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]),
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    MemberQ[ paths, First @ SelectProtoWalk[ g, paths, 1, "From" -> { "Min", degSumScore } ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-Min-returns-member-of-bundle"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          segment = RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ],
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    MatchQ[ SelectProtoWalk[ g, segment, 1, "From" -> { "Min", degSumScore } ], { { __Integer } } ]
  ],
  True,
  TestID -> "SelectProtoWalk-Min-on-a-family-keeps-the-vertex-list-form"
]

VerificationTest[
  Module[ { g = GridGraph[ { 3, 3 } ], paths, scoreFn, scores, picked },
    paths = RandomProtoSegment[ g, 1, 9, All ];
    scoreFn = path |-> Total[
      ( VertexDegree[ g, #[[ 1 ]] ] + VertexDegree[ g, #[[ 2 ]] ] & ) /@
        Partition[ path, 2, 1 ] ];
    scores = scoreFn /@ paths;
    picked = First @ SelectProtoWalk[ g, paths, 1, "From" -> { "Min", scoreFn } ];
    scoreFn[ picked ] == Min[ scores ]
  ],
  True,
  TestID -> "SelectProtoWalk-Min-score-equals-min"
]

VerificationTest[
  Module[ { g = GridGraph[ { 3, 3 } ], paths, scoreFn, scores, picked },
    paths = RandomProtoSegment[ g, 1, 9, All ];
    scoreFn = path |-> Total[
      ( VertexDegree[ g, #[[ 1 ]] ] + VertexDegree[ g, #[[ 2 ]] ] & ) /@
        Partition[ path, 2, 1 ] ];
    scores = scoreFn /@ paths;
    picked = First @ SelectProtoWalk[ g, paths, 1, "From" -> { "Max", scoreFn } ];
    scoreFn[ picked ] == Max[ scores ]
  ],
  True,
  TestID -> "SelectProtoWalk-Max-score-equals-max"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]),
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    Length @ SelectProtoWalk[ g, paths, UpTo[ 3 ], "From" -> { "Min", degSumScore } ] <= 3
  ],
  True,
  TestID -> "SelectProtoWalk-Min-UpTo-soft"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          paths = (RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ]),
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    SubsetQ[ paths, SelectProtoWalk[ g, paths, All, "From" -> { "Min", degSumScore } ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-Min-All-returns-subset"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          segment = RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9, All ],
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    MatchQ[ SelectProtoWalk[ g, 1, "From" -> { "Min", degSumScore } ] @ segment, { { __Integer } } ]
  ],
  True,
  TestID -> "SelectProtoWalk-Min-operator-form-keeps-the-shape"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ],
          degSumScore = path |-> Total[
            ( VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 1 ]] ] +
              VertexDegree[ GridGraph[ { 3, 3 } ], #[[ 2 ]] ] & ) /@
              Partition[ path, 2, 1 ] ] },
    With[ { picked = SelectProtoWalk[ g, ProtoMeasurement[ g, ProtoSegment[ 1, 9 ], "Graph" ], 1,
              "From" -> { "Min", degSumScore } ] },
      MatchQ[ picked, { _Graph } ] && MemberQ[ RandomProtoSegment[ g, 1, 9, All ], walkSequence @ First @ picked ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-Min-on-a-DAG-returns-a-path-graph"
]

(* ===== the interval DAG against its enumerated geodesics ===== *)

(* the most-visited geodesics of the DAG are those of the enumerated family *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort[ walkSequence /@ SelectProtoWalk[ g, ProtoMeasurement[ g, ProtoSegment[ 1, 25 ], "Graph" ], All,
      "From" -> "MostVisited" ] ] ===
    Sort[ SelectProtoWalk[ g, RandomProtoSegment[ g, 1, 25, All ], All, "From" -> "MostVisited" ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-MostVisited-DAG-equals-enumeration"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { segs = EmbeddingClosest[ g, { 1, 9 } ] @ SelectProtoWalk[ g, All, "From" -> "Center" ] @
        RandomProtoSegment[ g, 1, 9, All ] },
      Length[ segs ] >= 1 && AllTrue[ segs, Length[ # ] == 5 && ProtoSegmentQ[ g, # ] & ] ]
  ],
  True,
  TestID -> "SelectProtoWalk-EmbeddingClosest-chained-operator-form"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] }, { paths = RandomProtoSegment[ g, 1, 25, All ] },
    { BlockRandom[ SelectProtoWalk[ g, paths, 3, RandomSeeding -> 5 ], RandomSeeding -> 1 ] ===
        BlockRandom[ SelectProtoWalk[ g, paths, 3, RandomSeeding -> 5 ], RandomSeeding -> 2 ],
      SelectProtoWalk[ g, paths, 3, RandomSeeding -> 5 ] ===
        BlockRandom[ SelectProtoWalk[ g, paths, 3, RandomSeeding -> None ], RandomSeeding -> 5 ],
      SelectProtoWalk[ g, 3, RandomSeeding -> 5 ][ paths ] === SelectProtoWalk[ g, paths, 3, RandomSeeding -> 5 ] } ],
  { True, True, True },
  TestID -> "SelectProtoWalk-RandomSeeding-integer-seed-is-reproducible"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] }, { dag = ProtoMeasurement[ g, ProtoSegment[ 1, 25 ], "Graph" ] },
    { VertexList /@ SelectProtoWalk[ g, dag, 2, "From" -> "Center", RandomSeeding -> 3 ] ===
        VertexList /@ SelectProtoWalk[ g, dag, 2, "From" -> "Center", RandomSeeding -> 3 ],
      Length @ DeleteDuplicates @ Table[
        BlockRandom[ SeedRandom[ 1 ]; SelectProtoWalk[ g, RandomProtoSegment[ g, 1, 25, All ], 3 ] ], 10 ] > 1 } ],
  { True, True },
  TestID -> "SelectProtoWalk-RandomSeeding-Automatic-is-fresh-and-graphs-are-seeded"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] }, { paths = RandomProtoSegment[ g, 1, 25, All ] },
    BlockRandom[ SelectProtoWalk[ g, paths, 3, RandomSeeding -> None ]; $RandomGeneratorState, RandomSeeding -> 17 ] =!=
      BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] &&
    BlockRandom[ SelectProtoWalk[ g, paths, 3, RandomSeeding -> 4 ]; $RandomGeneratorState, RandomSeeding -> 17 ] ===
      BlockRandom[ $RandomGeneratorState, RandomSeeding -> 17 ] ],
  True,
  TestID -> "SelectProtoWalk-RandomSeeding-None-draws-from-the-ambient-stream"
]



(* ===== ProtoDeformationSize ===== *)

(* the number of reference edges a deformation replaces *)
VerificationTest[
  { ProtoDeformationSize[ { 1, 2, 5 }, { 1, 3, 5 } ],
    ProtoDeformationSize[ { 1, 2, 5 }, { 1, 4, 2, 5 } ],
    ProtoDeformationSize[ { 1, 2, 5 }, { 1, 2, 4, 2, 5 } ] },
  { 2, 1, 0 },
  TestID -> "ProtoDeformationSize-counts-replaced-reference-edges"
]

(* a deformation sharing a prefix and a suffix with the reference replaces only
   the edges between them *)
VerificationTest[
  With[ { ref = Range[ 6 ] },
    { ProtoDeformationSize[ ref, { 1, 2, 3, 9, 5, 6 } ],
      ProtoDeformationSize[ ref, { 1, 2, 8, 9, 5, 6 } ],
      ProtoDeformationSize[ ref, ref ] }
  ],
  { 2, 3, 0 },
  TestID -> "ProtoDeformationSize-is-the-replaced-window"
]

(* bundle form: one number per realisation *)
VerificationTest[
  ProtoDeformationSize[ { 1, 2, 5 },
    walkGraph /@ { { 1, 3, 5 }, { 1, 4, 2, 5 }, { 1, 2, 4, 2, 5 } } ],
  { 2, 1, 0 },
  TestID -> "ProtoDeformationSize-maps-over-a-bundle"
]

(* the invariant composes as a walk-space score: grouping and extremising by it
   happen at the call site, not through an option *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], ref = { 1, 2, 3, 6, 9 },
          ws = walkGraph /@ { { 1, 2, 3, 6, 9 }, { 1, 2, 5, 6, 9 }, { 1, 4, 7, 8, 9 } } },
    { ProtoDeformationSize[ ref, ws ],
      With[ { picked = SelectProtoWalk[ g, ws, All,
                "From" -> { "Min", w |-> ProtoDeformationSize[ ref, w ] } ] },
        Union[ ProtoDeformationSize[ ref, picked ] ] ===
          { Min @ ProtoDeformationSize[ ref, ws ] } ] }
  ],
  { { 0, 2, 4 }, True },
  TestID -> "ProtoDeformationSize-drives-SelectProtoWalk-at-the-call-site"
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

(* FindProtoCommonPoint accepts the compact geodesic-DAG segment form *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    With[ { s1 = RandomProtoSegment[ g, 1, 9 , All], s2 = RandomProtoSegment[ g, 3, 7 , All] },
      Sort[ FindProtoCommonPoint[ g, { s1, s2 } ] ] ===
        Sort @ Intersection[
          Union @@ RandomProtoSegment[ g, 1, 9, All ],
          Union @@ RandomProtoSegment[ g, 3, 7, All ] ] ]
  ],
  True,
  TestID -> "FindProtoCommonPoint-accepts-DAG-segments"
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
    { paths = walkSeqs @ Select[ RandomProtoWalk[ g, 1, UpTo[ 6 ], All, Properties -> { "Simple" },
        "StoppingCondition" -> ( Last[ # ] === 13 & ) ], Last @ Last @ VertexList @ # === 13 & ] },
    FreeQ[
      SelectProtoWalk[ g, paths, All, "From" -> # ] & /@
        { All, "Center", "Periphery", "MostVisited", "Bottleneck", "MinLength", "MaxLength",
          First[ paths ] -> 2, { "Min", Length }, { "Max", Length } },
      _SelectProtoWalk ]
  ],
  True,
  TestID -> "SelectProtoWalk-From-vocabulary-not-refused"
]


(* ===== the ray graph past q: the geodesic extensions of p -> q beyond q ===== *)

(* on C_6 the extensions of 1 -> 2 beyond 2 are 2 -> 3 -> 4: vertex 5 is excluded, d(1, 5) = 2 < 1 + d(2, 5) = 4 *)
VerificationTest[
  With[ { ray = ProtoMeasurement[ CycleGraph[ 6 ], ProtoHalfLine[ 1, 2 ], "Graph" ] },
    { ext = Subgraph[ ray, VertexOutComponent[ ray, 2 ] ] },
    { Sort @ VertexList @ ext, Sort @ EdgeList @ ext } ],
  { { 2, 3, 4 }, { DirectedEdge[ 2, 3 ], DirectedEdge[ 3, 4 ] } },
  TestID -> "ProtoHalfLine-past-q-C6"
]

(* the vertex set is the distance condition, and every directed path from q is a geodesic that stays geodesic behind p *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], p1 = 6, p2 = 7 },
    { ray = ProtoMeasurement[ g, ProtoHalfLine[ p1, p2 ], "Graph" ] },
    { ext = Subgraph[ ray, VertexOutComponent[ ray, p2 ] ] },
    Sort @ VertexList @ ext ===
      Sort @ Select[ VertexList @ g,
        GraphDistance[ g, p1, # ] == GraphDistance[ g, p1, p2 ] + GraphDistance[ g, p2, # ] & ] &&
    AllTrue[ protoSpread @ ext,
      w |-> First[ w ] === p2 && ProtoSegmentQ[ g, w ] &&
        GraphDistance[ g, p1, Last @ w ] == GraphDistance[ g, p1, p2 ] + Length[ w ] - 1 ]
  ],
  True,
  TestID -> "ProtoHalfLine-past-q-GridGraph-geodesic-extensions"
]

(* the sinks of the ray graph are the inextensible ray ends *)
VerificationTest[
  With[ { ray = ProtoMeasurement[ GridGraph[ { 3, 3 } ], ProtoHalfLine[ 5, 6 ], "Graph" ] },
    Sort @ Select[ VertexList @ ray, VertexOutDegree[ ray, # ] == 0 & ] ],
  { 3, 9 },
  TestID -> "ProtoHalfLine-past-q-sinks-are-ray-ends"
]

(* two anchors through one point: one ray graph each, ending at the opposite corner *)
VerificationTest[
  Map[ ray |-> Select[ VertexList @ ray, VertexOutDegree[ ray, # ] == 0 & ],
    ProtoMeasurement[ GridGraph[ { 3, 3 } ], { ProtoHalfLine[ 1, 5 ], ProtoHalfLine[ 3, 5 ] }, "Graph" ] ],
  { { 9 }, { 7 } },
  TestID -> "ProtoHalfLine-past-q-two-anchors"
]

EndTestSection[]
