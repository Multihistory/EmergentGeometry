BeginTestSection["ProtoEquality"]

geodesicGraph      = ProtoGeometry`PackageScope`geodesicGraph;
geodesicCycleGraph = ProtoGeometry`PackageScope`geodesicCycleGraph;

(* ===== points: the four Method branches ===== *)

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], 4, 4 ],
  True,
  TestID -> "ProtoEqualQ-Point-identical-default"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1 |>, <| 4 -> 1, 5 -> 1 |> ],
  False,
  TestID -> "ProtoEqualQ-Point-half-overlap-Diffuse-False"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1, 5 -> 1 |>, <| 4 -> 1, 5 -> 1 |> ],
  True,
  TestID -> "ProtoEqualQ-Point-majority-overlap-Diffuse-True"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1 |>, <| 4 -> 1, 5 -> 1 |>, Method -> "Overlap" ],
  True,
  TestID -> "ProtoEqualQ-Point-half-overlap-Overlap-True"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], <| 1 -> 1, 2 -> 1 |>, <| 6 -> 1, 7 -> 1 |>, Method -> "Overlap" ],
  False,
  TestID -> "ProtoEqualQ-Point-disjoint-Overlap-False"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1, 5 -> 1 |>, <| 3 -> 1, 4 -> 1, 5 -> 1 |>, Method -> "Set" ],
  True,
  TestID -> "ProtoEqualQ-Point-permuted-Set-True"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1, 5 -> 1 |>, <| 3 -> 1, 4 -> 1, 5 -> 1 |>, Method -> "Multiset" ],
  True,
  TestID -> "ProtoEqualQ-Point-permuted-Multiset-True"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ],
    <| 3 -> 1, 4 -> 2 |>, <| 3 -> 1, 4 -> 1 |>, Method -> "Multiset" ],
  False,
  TestID -> "ProtoEqualQ-effectivepoint-multiplicity-mismatch-Multiset-False"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1 |>, <| 3 -> 1, 4 -> 1 |>, Method -> "Set" ],
  True,
  TestID -> "ProtoEqualQ-repeated-vertex-collapses-to-the-same-multiset"
]

(* ===== Cross-shape: the method says what is compared, so nothing is refused ===== *)

(* the wrapper-era guard refused two objects with different heads.  Under the shape
   ontology the head is Integer against Graph for a vertex and its own one-vertex
   walk, and against List for two integer-labelled vertices -- so the guard is gone
   and every shape is read through the anchor rule *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 5 ] },
    { ProtoEqualQ[ g, 1, geodesicGraph @ { 1 } ],
      ProtoEqualQ[ g, geodesicGraph @ { 1, 2, 3 }, { 1, 2, 3 }, Method -> "Set" ],
      ProtoEqualQ[ g, 3, { 2, 3, 4 }, Method -> "Overlap" ],
      ProtoEqualQ[ g, 1, { 3, 4 }, Method -> "Overlap" ] } ],
  { True, True, True, False },
  TestID -> "ProtoEqualQ-compares-across-shapes"
]

(* ===== Bad method ===== *)

(* ===== ProtoSegment ===== *)

VerificationTest[
  ProtoEqualQ[ GridGraph[ { 3, 3 } ],
    geodesicGraph /@ { { 1, 2, 5 }, { 1, 4, 5 } },
    geodesicGraph /@ { { 1, 4, 5 }, { 1, 2, 5 } },
    Method -> "Multiset" ],
  True,
  TestID -> "ProtoEqualQ-Segment-permuted-realisations-Multiset"
]

VerificationTest[
  ProtoEqualQ[ GridGraph[ { 3, 3 } ],
    RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9 , All],
    RandomProtoSegment[ GridGraph[ { 3, 3 } ], 1, 9 , All] ],
  True,
  TestID -> "ProtoEqualQ-Segment-RandomProtoSegment-self"
]

(* ===== ProtoBall ===== *)

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], Keys @ ProtoMeasurement[ PathGraph[ Range[ 7 ] ], ProtoBall[4, 1], "VertexDensity" ], Keys @ ProtoMeasurement[ PathGraph[ Range[ 7 ] ], ProtoBall[4, 1], "VertexDensity" ] ],
  True,
  TestID -> "ProtoEqualQ-Ball-identical"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], Keys @ ProtoMeasurement[ PathGraph[ Range[ 7 ] ], ProtoBall[4, 1], "VertexDensity" ], Keys @ ProtoMeasurement[ PathGraph[ Range[ 7 ] ], ProtoBall[4, 2], "VertexDensity" ] ],
  True,
  TestID -> "ProtoEqualQ-Ball-nested-Diffuse-True"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], Keys @ ProtoMeasurement[ PathGraph[ Range[ 7 ] ], ProtoBall[4, 1], "VertexDensity" ], Keys @ ProtoMeasurement[ PathGraph[ Range[ 7 ] ], ProtoBall[4, 2], "VertexDensity" ], Method -> "Set" ],
  False,
  TestID -> "ProtoEqualQ-Ball-nested-Set-False"
]

(* ===== Boundary case |A cap B| == |A delta B| (strict inequality) ===== *)

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], { 2, 3, 4 }, { 3, 4, 5 } ],
  False,
  TestID -> "ProtoEqualQ-Ball-boundary-tie-Diffuse-False"
]

(* ===== ProtoShell, multisets ===== *)

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ], { 2, 4 }, { 2, 4 } ],
  True,
  TestID -> "ProtoEqualQ-Shell-identical"
]

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 5 ] ], <| 1 -> 1, 2 -> 1, 3 -> 1 |>, <| 1 -> 1, 2 -> 1, 3 -> 1 |> ],
  True,
  TestID -> "ProtoEqualQ-Object-identical"
]

(* ===== cycle graphs are multiset-equal under rotation ===== *)

VerificationTest[
  ProtoEqualQ[ CycleGraph[ 6 ],
    geodesicCycleGraph @ { 1, 2, 3, 4, 5, 6 },
    geodesicCycleGraph @ { 2, 3, 4, 5, 6, 1 },
    Method -> "Multiset" ],
  True,
  TestID -> "ProtoEqualQ-Circle-rotation-Multiset"
]

(* ===== a polyline is its List of legs ===== *)

VerificationTest[
  ProtoEqualQ[ PathGraph[ Range[ 7 ] ],
    geodesicGraph /@ { { 1, 2, 3 }, { 3, 4, 5 } },
    geodesicGraph /@ { { 1, 2, 3 }, { 3, 4, 5 } } ],
  True,
  TestID -> "ProtoEqualQ-Polyline-identical"
]

(* ===== Lattice: Multiset => Set => Diffuse => Overlap ===== *)

VerificationTest[
  Module[ { g = PathGraph[ Range[ 7 ] ],
            check = { graph, a, b } |-> With[ {
              ov = ProtoEqualQ[ graph, a, b, Method -> "Overlap" ],
              df = ProtoEqualQ[ graph, a, b, Method -> "Diffuse" ],
              st = ProtoEqualQ[ graph, a, b, Method -> "Set" ],
              ms = ProtoEqualQ[ graph, a, b, Method -> "Multiset" ] },
              Implies[ ms, st ] && Implies[ st, df ] && Implies[ df, ov ] ] },
    AllTrue[ {
      check[ g, 1, 1 ],
      check[ g, <| 3 -> 1, 4 -> 1 |>, <| 4 -> 1, 5 -> 1 |> ],
      check[ g, <| 3 -> 1, 4 -> 1, 5 -> 1 |>, <| 4 -> 1, 5 -> 1 |> ],
      check[ g, <| 3 -> 1, 4 -> 1 |>, <| 3 -> 1, 4 -> 1 |> ],
      check[ g, { 2, 3, 4 }, { 3, 4, 5 } ],
      check[ g, { { 1, 5 }, { 2, 4 } }, { { 1, 5 } } ]
    }, # === True & ]
  ],
  True,
  TestID -> "ProtoEqualQ-lattice-monotonicity"
]

(* point and walk tokens are compared through their vertex densities: a walk's revisits count as multiplicity *)
VerificationTest[
  With[ { g = PathGraph[ Range[ 4 ] ] },
    { ProtoEqualQ[ g, ProtoPoint[ 2 ], 2 ], ProtoEqualQ[ g, ProtoWalk[ 1, 2, 3 ], { 1, 2, 3 }, Method -> "Multiset" ],
      ProtoEqualQ[ g, ProtoWalk[ 1, 2, 1 ], { 1, 2 }, Method -> "Multiset" ], ProtoEqualQ[ g, ProtoWalk[ 1, 2, 1 ], { 1, 2 }, Method -> "Set" ] } ],
  { True, True, False, True },
  TestID -> "ProtoEqualQ-on-point-and-walk-tokens"
]

(* an object without a vertex density is a non-match *)
VerificationTest[
  Head @ ProtoEqualQ[ PathGraph[ Range[ 3 ] ], ProtoWalk[ 1, 3 ], 1 ],
  ProtoEqualQ,
  TestID -> "ProtoEqualQ-stays-unevaluated-without-a-density"
]

EndTestSection[]
