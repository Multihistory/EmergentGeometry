BeginTestSection["ProtoRegularPolygon"]

geodesicGraph   = ProtoGeometry`PackageScope`geodesicGraph;
walkSequence    = ProtoGeometry`PackageScope`walkSequence;
polylineToKnots = legs |-> If[ legs === { }, { }, Prepend[ Last @ walkSequence @ # & /@ legs, First @ walkSequence @ First @ legs ] ];
polylineToVertexSeq = ProtoGeometry`PackageScope`polylineToVertexSeq;

(* ===================== a polygon is its List of geodesic legs ===================== *)

(* the length is the total edge count over the legs, the corners its knots *)

VerificationTest[
  With[ { sides = geodesicGraph /@ { { 1, 2, 3 }, { 3, 4 }, { 4, 1 } } },
    Total[ EdgeCount /@ sides ] ],
  4,
  TestID -> "polygon-length-is-total-edge-count"
]

VerificationTest[
  Total[ EdgeCount /@ # ] & /@ {
    geodesicGraph /@ { { 1, 2, 3 }, { 3, 1 } },
    geodesicGraph /@ { { 1, 2 }, { 2, 3 }, { 3, 1 } } },
  { 3, 3 },
  TestID -> "polygon-length-per-member-of-a-family"
]

(* the knots close (first repeated at the end), so Most is the corner set *)
VerificationTest[
  With[ { sides = geodesicGraph /@ { { 1, 2, 3 }, { 3, 4 }, { 4, 1 } } },
    { polylineToKnots @ sides, Most @ polylineToKnots @ sides } ],
  { { 1, 3, 4, 1 }, { 1, 3, 4 } },
  TestID -> "polygon-corners-are-its-knots"
]


(* ===================== RandomProtoRegularPolygon: equilateral case ===================== *)

(* The cycle graph itself: with A_1 = 1, the distance-1 graph IS CycleGraph[6],
   so the unique 6-cycle is found. *)

VerificationTest[
  With[ { res = RandomProtoRegularPolygon[ CycleGraph[ 6 ], { 1 }, 6 ] },
    MatchQ[ res, { __Graph } ] && Length[ res ] == 6
  ],
  True,
  TestID -> "RandomProtoRegularPolygon-cycle6-equilateral"
]

VerificationTest[
  Length @ RandomProtoRegularPolygon[ CycleGraph[ 6 ], { 1 }, 6, All ],
  1,
  TestID -> "RandomProtoRegularPolygon-cycle6-count-All"
]

VerificationTest[
  Length @ RandomProtoRegularPolygon[ CycleGraph[ 6 ], { 1 }, 6, UpTo[ 5 ] ],
  1,
  TestID -> "RandomProtoRegularPolygon-cycle6-count-UpTo"
]


(* ===================== Full metric profile ===================== *)

(* The 6-cycle satisfies the full {1, 2, 3} profile: consecutive at distance 1,
   2-diagonals at distance 2, 3-diagonals (antipodes) at distance 3. *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ CycleGraph[ 6 ], { 1, 2, 3 }, 6, All ],
  1,
  TestID -> "RandomProtoRegularPolygon-cycle6-full-profile"
]

(* Asking for a 2-diagonal at distance 5 in CycleGraph[6] cannot be satisfied
   (max distance is 3); strict count returns $Failed. *)

VerificationTest[
  RandomProtoRegularPolygon[ CycleGraph[ 6 ], { 1, 5 }, 6, 1 ],
  { },
  TestID -> "RandomProtoRegularPolygon-cycle6-impossible-diagonal"
]


(* ===================== GridGraph ===================== *)

(* Unit squares in a 3x3 grid: 4 of them. *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ GridGraph[ { 3, 3 } ], { 1 }, 4, All ],
  4,
  TestID -> "RandomProtoRegularPolygon-grid3x3-unit-squares"
]


(* ===================== PetersenGraph: 12 pentagons ===================== *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ PetersenGraph[ ], { 1 }, 5, All ],
  12,
  TestID -> "RandomProtoRegularPolygon-petersen-12-pentagons"
]


(* ===================== No 4-cycles in a path graph ===================== *)

VerificationTest[
  RandomProtoRegularPolygon[ PathGraph[ Range[ 5 ] ], { 1 }, 4, 1 ],
  { },
  TestID -> "RandomProtoRegularPolygon-pathgraph-no-4-cycle"
]

VerificationTest[
  RandomProtoRegularPolygon[ PathGraph[ Range[ 5 ] ], { 1 }, 4, All ],
  { },
  TestID -> "RandomProtoRegularPolygon-pathgraph-no-4-cycle-All"
]


(* ===================== Wider distance A_1 ===================== *)

(* On PathGraph[Range[5]], the distance-2 graph has edges {1-3, 2-4, 3-5}.
   No 3-cycles or longer cycles, so {2}, n = 3 returns $Failed. *)

VerificationTest[
  RandomProtoRegularPolygon[ PathGraph[ Range[ 5 ] ], { 2 }, 3, 1 ],
  { },
  TestID -> "RandomProtoRegularPolygon-pathgraph-distance2-no-triangle"
]

(* On CycleGraph[8] with A_1 = 2: distance-2 graph is two disjoint CycleGraph[4]s
   ({1,3,5,7} and {2,4,6,8}), so 2 square cycles. *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ CycleGraph[ 8 ], { 2 }, 4, All ],
  2,
  TestID -> "RandomProtoRegularPolygon-cycle8-distance2-squares"
]


(* ===================== ProtoRegularPolygonQ ===================== *)

VerificationTest[
  ProtoRegularPolygonQ[ CycleGraph[ 6 ], { 1, 2, 3, 4, 5, 6 }, { 1, 2, 3 } ],
  True,
  TestID -> "ProtoRegularPolygonQ-cycle6-full-profile"
]

VerificationTest[
  ProtoRegularPolygonQ[ CycleGraph[ 6 ], { 1, 2, 3, 4, 5, 6, 1 }, { 1 } ],
  True,
  TestID -> "ProtoRegularPolygonQ-cycle6-closed-input"
]

VerificationTest[
  ProtoRegularPolygonQ[ CycleGraph[ 6 ], { 1, 2, 3, 4, 5, 6 }, { 1, 5 } ],
  False,
  TestID -> "ProtoRegularPolygonQ-cycle6-wrong-diagonal"
]

VerificationTest[
  ProtoRegularPolygonQ[ PathGraph[ Range[ 5 ] ], { 1, 2, 3, 4 }, { 1 } ],
  False,
  TestID -> "ProtoRegularPolygonQ-pathgraph-not-a-cycle"
]

VerificationTest[
  ProtoRegularPolygonQ[ CycleGraph[ 6 ], { 1, 2 }, { 1 } ],
  False,
  TestID -> "ProtoRegularPolygonQ-too-short"
]


(* ===================== Error messages ===================== *)

(* ===================== Slot grammar: Automatic ===================== *)

(* GridGraph[{3, 3}] unit squares: sides 1, 2-diagonals constant 2.
   {1, Automatic} (any constant 2-diagonal) and {1, {2, 2}} (constant in [2, 2])
   both find them; {1, {3, 3}} finds none. *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ GridGraph[ { 3, 3 } ], { 1, Automatic }, 4, All ],
  4,
  TestID -> "RandomProtoRegularPolygon-grid-Automatic-2diagonal"
]

VerificationTest[
  Length @ RandomProtoRegularPolygon[ GridGraph[ { 3, 3 } ], { 1, { 2, 2 } }, 4, All ],
  4,
  TestID -> "RandomProtoRegularPolygon-grid-range-2diagonal"
]

VerificationTest[
  RandomProtoRegularPolygon[ GridGraph[ { 3, 3 } ], { 1, { 3, 3 } }, 4, 1 ],
  { },
  TestID -> "RandomProtoRegularPolygon-grid-range-2diagonal-impossible"
]

(* PetersenGraph is 3-regular with girth 5; its 12 pentagons are all
   distance-1 5-cycles, so {Automatic} finds the same 12 as {1}. *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ PetersenGraph[ ], { Automatic }, 5, All ],
  12,
  TestID -> "RandomProtoRegularPolygon-petersen-Automatic-equilateral"
]

(* {Automatic, Automatic}: 2-diagonal must also be constant.  In Petersen
   every 2-diagonal in a 5-cycle is at distance 2, so all 12 pass. *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ PetersenGraph[ ], { Automatic, Automatic }, 5, All ],
  12,
  TestID -> "RandomProtoRegularPolygon-petersen-Automatic-pair"
]


(* ===================== ProtoRegularPolygonQ slot grammar ===================== *)

(* A 3x3 grid unit square satisfies {1, Automatic} (sides 1, 2-diagonal
   constant = 2) but not {1, {3, 3}}. *)

VerificationTest[
  ProtoRegularPolygonQ[ GridGraph[ { 3, 3 } ], { 1, 2, 5, 4 }, { 1, Automatic } ],
  True,
  TestID -> "ProtoRegularPolygonQ-grid-Automatic-2diagonal"
]

VerificationTest[
  ProtoRegularPolygonQ[ GridGraph[ { 3, 3 } ], { 1, 2, 5, 4 }, { 1, { 2, 2 } } ],
  True,
  TestID -> "ProtoRegularPolygonQ-grid-range-2diagonal"
]

VerificationTest[
  ProtoRegularPolygonQ[ GridGraph[ { 3, 3 } ], { 1, 2, 5, 4 }, { 1, { 3, 3 } } ],
  False,
  TestID -> "ProtoRegularPolygonQ-grid-range-2diagonal-false"
]


(* ===================== "From" localization ===================== *)

(* GridGraph[{5, 5}] has 16 unit squares.  Center vertex is 13; the four
   unit squares incident to vertex 13 are {7, 8, 13, 12}, {8, 9, 14, 13},
   {12, 13, 18, 17}, {13, 14, 19, 18}. *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All ],
  16,
  TestID -> "RandomProtoRegularPolygon-grid5-default-From-All"
]

VerificationTest[
  Length @ RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All, "From" -> 13 ],
  4,
  TestID -> "RandomProtoRegularPolygon-grid5-From-center-membership"
]

(* "From" -> v -> 1: squares whose vertices all lie in N_1(13) = {8, 12, 13, 14, 18}.
   No 4-cycle fits in this 5-vertex star, so the result is empty. *)

VerificationTest[
  RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All, "From" -> 13 -> 1 ],
  { },
  TestID -> "RandomProtoRegularPolygon-grid5-From-radius1-empty"
]

(* "From" -> v -> 2: N_2(13) is large enough for unit squares around 13 to fit. *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All, "From" -> 13 -> 2 ] >= 4,
  True,
  TestID -> "RandomProtoRegularPolygon-grid5-From-radius2-localized"
]

(* "From" accepts a bare vertex. *)

VerificationTest[
  RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All,
    "From" -> 13 ] ===
  RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All, "From" -> 13 ],
  True,
  TestID -> "RandomProtoRegularPolygon-From-bare-vertex"
]

(* "From" accepts the vertex list returned by RandomProtoPoint. *)

VerificationTest[
  RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All,
    "From" -> RandomProtoPoint[ GridGraph[ { 5, 5 } ], GraphCenter @ GridGraph[ { 5, 5 } ] ] -> 2 ] ===
  RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All,
    "From" -> 13 -> 2 ],
  True,
  TestID -> "RandomProtoRegularPolygon-From-RandomProtoPoint-pipe"
]

(* Multi-anchor density in localization: NeighborhoodGraph
   accepts a list, giving N_r(v1) union N_r(v2). *)

VerificationTest[
  Sort @ RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All,
    "From" -> <| 1 -> 1, 25 -> 1 |> -> 1 ] ===
  Sort @ RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All,
    "From" -> { 1, 25 } -> 1 ],
  True,
  TestID -> "RandomProtoRegularPolygon-From-density-multi-radius"
]

(* Multi-anchor membership: cycles containing at least one of the listed
   vertices.  In GridGraph[{5,5}], "From" -> <| 1 -> 1, 25 -> 1 |> should
   pick squares incident to corner 1 OR corner 25 = 2 squares total
   (one per corner). *)

VerificationTest[
  Length @ RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All,
    "From" -> <| 1 -> 1, 25 -> 1 |> ],
  2,
  TestID -> "RandomProtoRegularPolygon-From-density-multi-membership"
]


(* ===================== the regular polygon is a closed polyline ===================== *)

(* its legs are geodesics between consecutive corners, so the closed walk they spell is a
   member of the closed polyline ProtoSegment[c1, ..., cn, c1] on its corners *)
VerificationTest[
  With[ { g = CycleGraph[ 6 ], legs = RandomProtoRegularPolygon[ CycleGraph[ 6 ], { 1 }, 6 ] },
    ProtoMemberQ[ g, ProtoSegment @@ polylineToKnots @ legs, polylineToVertexSeq @ legs ] ],
  True,
  TestID -> "RandomProtoRegularPolygon-is-a-member-of-the-closed-polyline-on-its-corners"
]


(* ===== RandomProtoRegularPolygon on the Method ladder ===== *)

(* a count-less call is one witness -- one List of legs, not a List of them *)
VerificationTest[
  With[ { res = RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4 ] },
    { MatchQ[ res, { __Graph } ], Length @ res } ],
  { True, 4 },
  TestID -> "RandomProtoRegularPolygon-countless-is-one-witness"
]

VerificationTest[
  Length @ RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All ],
  16,
  TestID -> "RandomProtoRegularPolygon-All-is-the-whole-class"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ],
          all = RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, All ] },
    RandomProtoRegularPolygon[ g, { 1 }, 4, "NextVertexFunction" -> Identity ] === First @ all ],
  True,
  TestID -> "RandomProtoRegularPolygon-Identity-preserves-first-member"
]

VerificationTest[
  Length @ DeleteDuplicates @ Table[
    BlockRandom[ RandomProtoRegularPolygon[ GridGraph[ { 5, 5 } ], { 1 }, 4, RandomSeeding -> None ],
      RandomSeeding -> s ],
    { s, 1, 8 } ] > 1,
  True,
  TestID -> "RandomProtoRegularPolygon-default-varies-across-seeds"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    BlockRandom[ RandomProtoRegularPolygon[ g, { 1 }, 4, RandomSeeding -> None ], RandomSeeding -> 23 ] ===
      BlockRandom[ RandomProtoRegularPolygon[ g, { 1 }, 4, RandomSeeding -> None ], RandomSeeding -> 23 ] ],
  True,
  TestID -> "RandomProtoRegularPolygon-default-is-seeded"
]

EndTestSection[]
