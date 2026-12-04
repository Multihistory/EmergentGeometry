BeginTestSection["ProtoEllipse"]

walkSequence = ProtoGeometry`PackageScope`walkSequence;

(* ===== RandomProtoEllipse: default Properties -> {"Separating", "Shortest"} =====

   Default returns the shortest separating cycle around both foci, as a directed
   cycle graph on the substrate.  A separating cycle requires a non-empty near
   region {sum < cMin}, so c must be > d(p1, p2).  On the 7x7 grid, foci {25, 12}
   are at distance 3 and band {4, 8} gives a non-degenerate level surface that
   supports genuine elliptic loops. *)

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    With[ { cyc = walkSequence @ RandomProtoEllipse[ g, { 25, 12 }, { 4, 8 } ] },
      Length[ cyc ] >= 4 &&
      AllTrue[ Partition[ Append[ cyc, First @ cyc ], 2, 1 ],
        EdgeQ[ g, UndirectedEdge @@ # ] & ]
    ]
  ],
  True,
  TestID -> "RandomProtoEllipse-default-returns-separating-cycle"
]

(* Cycle vertices lie inside the level band *)
VerificationTest[
  With[ {
      g = GridGraph[ { 7, 7 } ],
      dm = GraphDistanceMatrix @ GridGraph[ { 7, 7 } ] },
    With[ { cyc = VertexList @ RandomProtoEllipse[ g, { 25, 12 }, { 4, 8 } ] },
      AllTrue[ cyc, 4 <= dm[[ 25, # ]] + dm[[ 12, # ]] <= 8 & ]
    ]
  ],
  True,
  TestID -> "RandomProtoEllipse-default-cycle-in-level-band"
]

(* Cycle separates near region from far region in the original graph *)
VerificationTest[
  With[ {
      g = GridGraph[ { 7, 7 } ],
      dm = GraphDistanceMatrix @ GridGraph[ { 7, 7 } ] },
    With[ { cyc = VertexList @ RandomProtoEllipse[ g, { 25, 12 }, { 4, 8 } ] },
      With[ {
          near = Select[ VertexList @ g, dm[[ 25, # ]] + dm[[ 12, # ]] < 4 & ],
          far  = Select[ VertexList @ g, dm[[ 25, # ]] + dm[[ 12, # ]] > 8 & ] },
        near =!= { } && far =!= { } &&
        GraphDistance[ VertexDelete[ g, cyc ], First @ near, First @ far ] === Infinity
      ]
    ]
  ],
  True,
  TestID -> "RandomProtoEllipse-default-cycle-separates-near-from-far"
]

(* Properties -> {} reverts to "any simple cycle in level set" *)
VerificationTest[
  VertexCount @ RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, Properties -> { } ],
  4,
  TestID -> "RandomProtoEllipse-NoProperties-Grid4x4-shortest-cycle-length-4"
]

VerificationTest[
  SubsetQ[
    { 2, 3, 6, 7, 10, 11, 14, 15 },
    VertexList @ RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, Properties -> { } ]
  ],
  True,
  TestID -> "RandomProtoEllipse-NoProperties-Grid4x4-cycle-in-level-set"
]

(* All cycles returned with All are within the level set *)
VerificationTest[
  AllTrue[
    RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, All, Properties -> { } ],
    SubsetQ[ { 2, 3, 6, 7, 10, 11, 14, 15 }, VertexList @ # ] &
  ],
  True,
  TestID -> "RandomProtoEllipse-NoProperties-Grid4x4-all-cycles-in-level-set"
]

(* Cycles sorted by length ascending *)
VerificationTest[
  With[ {
      shortest = VertexCount @ RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, Properties -> { } ],
      allLengths = VertexCount /@
        RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, All, Properties -> { } ] },
    shortest <= Min @ allLengths
  ],
  True,
  TestID -> "RandomProtoEllipse-NoProperties-Grid4x4-sorted-by-length"
]

(* Default "Shortest": all returned ties share the minimum length *)
VerificationTest[
  Apply[ SameQ,
    VertexCount /@ RandomProtoEllipse[ GridGraph[ { 7, 7 } ], { 25, 12 }, { 4, 8 }, All ] ],
  True,
  TestID -> "RandomProtoEllipse-default-Shortest-ties-equal-length"
]

(* Empty level set -> $Failed for count=1 *)
VerificationTest[
  RandomProtoEllipse[ PathGraph[ Range[ 5 ] ], { 1, 3 }, 100, 1 ],
  { },
  TestID -> "RandomProtoEllipse-empty-level-set"
]

(* Level set with no cycle (path, not a cycle) -> $Failed for count=1 *)
VerificationTest[
  RandomProtoEllipse[ PathGraph[ Range[ 5 ] ], { 1, 3 }, 2, 1 ],
  { },
  TestID -> "RandomProtoEllipse-PathGraph-no-cycle-in-level-set"
]

(* ===== ProtoEllipseQ ===== *)

(* A 4-cycle in the inner strip of GridGraph[{4,4}] is an ellipse, read as a cycle graph and as its vertex sequence *)
VerificationTest[
  With[ { cycle = RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, Properties -> { } ] },
    { ProtoEllipseQ[ GridGraph[ { 4, 4 } ], cycle ], ProtoEllipseQ[ GridGraph[ { 4, 4 } ], walkSequence @ cycle ] }
  ],
  { True, True },
  TestID -> "ProtoEllipseQ-Grid4x4-found-cycle-true"
]

(* A path is not an ellipse *)
VerificationTest[
  ProtoEllipseQ[ GridGraph[ { 4, 4 } ], { 1, 2, 3, 4 } ],
  False,
  TestID -> "ProtoEllipseQ-Grid4x4-path-false"
]

(* Short cycle: length < 3 is not an ellipse *)
VerificationTest[
  ProtoEllipseQ[ CycleGraph[ 6 ], { 1, 2 } ],
  False,
  TestID -> "ProtoEllipseQ-too-short-false"
]

(* ===== RandomProtoEllipse on the Method ladder ===== *)

(* a count-less call is one witness, as on every ladder symbol; All is the whole grade *)
VerificationTest[
  { GraphQ @ RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, Properties -> { } ],
    Length @ RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, All, Properties -> { } ] },
  { True, 6 },
  TestID -> "RandomProtoEllipse-countless-is-one-witness"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ],
          all = RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, All, Properties -> { } ] },
    RandomProtoEllipse[ g, { 2, 15 }, 4, Properties -> { }, "NextVertexFunction" -> Identity ] === First @ all ],
  True,
  TestID -> "RandomProtoEllipse-Identity-preserves-first-member"
]

VerificationTest[
  Length @ DeleteDuplicates @ Table[
    BlockRandom[ RandomProtoEllipse[ GridGraph[ { 4, 4 } ], { 2, 15 }, 4, Properties -> { }, RandomSeeding -> None ],
      RandomSeeding -> s ],
    { s, 1, 8 } ] > 1,
  True,
  TestID -> "RandomProtoEllipse-default-varies-across-seeds"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    BlockRandom[ RandomProtoEllipse[ g, { 2, 15 }, 4, Properties -> { }, RandomSeeding -> None ], RandomSeeding -> 23 ] ===
      BlockRandom[ RandomProtoEllipse[ g, { 2, 15 }, 4, Properties -> { }, RandomSeeding -> None ], RandomSeeding -> 23 ] ],
  True,
  TestID -> "RandomProtoEllipse-default-is-seeded"
]

(* with the 2-side of K_{2,3} as foci every vertex has distance sum 2, so the members are the three 4-cycles: 3 through a focus, 2 through
   every other vertex and through every edge; the separating class there is empty *)
VerificationTest[
  With[ { k = CompleteGraph[ { 2, 3 } ] },
    { ProtoMeasurement[ k, ProtoEllipse[ { 1, 2 }, 2, Properties -> { } ], { "VertexDensity", "EdgeDensity", "Cardinality" } ],
      ProtoMeasurement[ k, ProtoEllipse[ { 1, 2 }, 2 ], { "VertexDensity", "EdgeDensity", "Cardinality" } ] } ],
  { <| "VertexDensity" -> <| 1 -> 3, 2 -> 3, 3 -> 2, 4 -> 2, 5 -> 2 |>,
       "EdgeDensity" -> AssociationThread[ UndirectedEdge @@@ { { 1, 3 }, { 1, 4 }, { 1, 5 }, { 2, 3 }, { 2, 4 }, { 2, 5 } }, 2 ],
       "Cardinality" -> 3 |>,
    <| "VertexDensity" -> <| |>, "EdgeDensity" -> <| |>, "Cardinality" -> 0 |> },
  TestID -> "ProtoMeasurement-ProtoEllipse-counts-members-through-vertices-and-edges"
]

EndTestSection[]
