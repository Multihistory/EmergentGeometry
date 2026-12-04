BeginTestSection["ArcheEquality"]

geodesicGraph      = ArcheGeometry`PackageScope`geodesicGraph;
geodesicCycleGraph = ArcheGeometry`PackageScope`geodesicCycleGraph;

(* ===== points: the four Method branches ===== *)

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], 4, 4 ],
  True,
  TestID -> "ArcheEqualQ-Point-identical-default"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1 |>, <| 4 -> 1, 5 -> 1 |> ],
  False,
  TestID -> "ArcheEqualQ-Point-half-overlap-Diffuse-False"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1, 5 -> 1 |>, <| 4 -> 1, 5 -> 1 |> ],
  True,
  TestID -> "ArcheEqualQ-Point-majority-overlap-Diffuse-True"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1 |>, <| 4 -> 1, 5 -> 1 |>, Method -> "Overlap" ],
  True,
  TestID -> "ArcheEqualQ-Point-half-overlap-Overlap-True"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], <| 1 -> 1, 2 -> 1 |>, <| 6 -> 1, 7 -> 1 |>, Method -> "Overlap" ],
  False,
  TestID -> "ArcheEqualQ-Point-disjoint-Overlap-False"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1, 5 -> 1 |>, <| 3 -> 1, 4 -> 1, 5 -> 1 |>, Method -> "Set" ],
  True,
  TestID -> "ArcheEqualQ-Point-permuted-Set-True"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1, 5 -> 1 |>, <| 3 -> 1, 4 -> 1, 5 -> 1 |>, Method -> "Multiset" ],
  True,
  TestID -> "ArcheEqualQ-Point-permuted-Multiset-True"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ],
    <| 3 -> 1, 4 -> 2 |>, <| 3 -> 1, 4 -> 1 |>, Method -> "Multiset" ],
  False,
  TestID -> "ArcheEqualQ-effectivepoint-multiplicity-mismatch-Multiset-False"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], <| 3 -> 1, 4 -> 1 |>, <| 3 -> 1, 4 -> 1 |>, Method -> "Set" ],
  True,
  TestID -> "ArcheEqualQ-repeated-vertex-collapses-to-the-same-multiset"
]

(* ===== Cross-shape: the method says what is compared, so nothing is refused ===== *)

(* the wrapper-era guard refused two objects with different heads.  Under the shape
   ontology the head is Integer against Graph for a vertex and its own one-vertex
   walk, and against List for two integer-labelled vertices -- so the guard is gone
   and every shape is read through the anchor rule *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 5 ] },
    { ArcheEqualQ[ g, 1, geodesicGraph @ { 1 } ],
      ArcheEqualQ[ g, geodesicGraph @ { 1, 2, 3 }, { 1, 2, 3 }, Method -> "Set" ],
      ArcheEqualQ[ g, 3, { 2, 3, 4 }, Method -> "Overlap" ],
      ArcheEqualQ[ g, 1, { 3, 4 }, Method -> "Overlap" ] } ],
  { True, True, True, False },
  TestID -> "ArcheEqualQ-compares-across-shapes"
]

(* ===== Bad method ===== *)

(* ===== ArcheSegment ===== *)

VerificationTest[
  ArcheEqualQ[ GridGraph[ { 3, 3 } ],
    geodesicGraph /@ { { 1, 2, 5 }, { 1, 4, 5 } },
    geodesicGraph /@ { { 1, 4, 5 }, { 1, 2, 5 } },
    Method -> "Multiset" ],
  True,
  TestID -> "ArcheEqualQ-Segment-permuted-realisations-Multiset"
]

VerificationTest[
  ArcheEqualQ[ GridGraph[ { 3, 3 } ],
    RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9 , All],
    RandomArcheSegment[ GridGraph[ { 3, 3 } ], 1, 9 , All] ],
  True,
  TestID -> "ArcheEqualQ-Segment-RandomArcheSegment-self"
]

(* ===== ArcheBall ===== *)

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], Keys @ ArcheMeasurement[ PathGraph[ Range[ 7 ] ], ArcheBall[4, 1], "VertexDensity" ], Keys @ ArcheMeasurement[ PathGraph[ Range[ 7 ] ], ArcheBall[4, 1], "VertexDensity" ] ],
  True,
  TestID -> "ArcheEqualQ-Ball-identical"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], Keys @ ArcheMeasurement[ PathGraph[ Range[ 7 ] ], ArcheBall[4, 1], "VertexDensity" ], Keys @ ArcheMeasurement[ PathGraph[ Range[ 7 ] ], ArcheBall[4, 2], "VertexDensity" ] ],
  True,
  TestID -> "ArcheEqualQ-Ball-nested-Diffuse-True"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], Keys @ ArcheMeasurement[ PathGraph[ Range[ 7 ] ], ArcheBall[4, 1], "VertexDensity" ], Keys @ ArcheMeasurement[ PathGraph[ Range[ 7 ] ], ArcheBall[4, 2], "VertexDensity" ], Method -> "Set" ],
  False,
  TestID -> "ArcheEqualQ-Ball-nested-Set-False"
]

(* ===== Boundary case |A cap B| == |A delta B| (strict inequality) ===== *)

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], { 2, 3, 4 }, { 3, 4, 5 } ],
  False,
  TestID -> "ArcheEqualQ-Ball-boundary-tie-Diffuse-False"
]

(* ===== ArcheShell, multisets ===== *)

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ], { 2, 4 }, { 2, 4 } ],
  True,
  TestID -> "ArcheEqualQ-Shell-identical"
]

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 5 ] ], <| 1 -> 1, 2 -> 1, 3 -> 1 |>, <| 1 -> 1, 2 -> 1, 3 -> 1 |> ],
  True,
  TestID -> "ArcheEqualQ-Object-identical"
]

(* ===== cycle graphs are multiset-equal under rotation ===== *)

VerificationTest[
  ArcheEqualQ[ CycleGraph[ 6 ],
    geodesicCycleGraph @ { 1, 2, 3, 4, 5, 6 },
    geodesicCycleGraph @ { 2, 3, 4, 5, 6, 1 },
    Method -> "Multiset" ],
  True,
  TestID -> "ArcheEqualQ-Circle-rotation-Multiset"
]

(* ===== a polyline is its List of legs ===== *)

VerificationTest[
  ArcheEqualQ[ PathGraph[ Range[ 7 ] ],
    geodesicGraph /@ { { 1, 2, 3 }, { 3, 4, 5 } },
    geodesicGraph /@ { { 1, 2, 3 }, { 3, 4, 5 } } ],
  True,
  TestID -> "ArcheEqualQ-Polyline-identical"
]

(* ===== Lattice: Multiset => Set => Diffuse => Overlap ===== *)

VerificationTest[
  Module[ { g = PathGraph[ Range[ 7 ] ],
            check = { graph, a, b } |-> With[ {
              ov = ArcheEqualQ[ graph, a, b, Method -> "Overlap" ],
              df = ArcheEqualQ[ graph, a, b, Method -> "Diffuse" ],
              st = ArcheEqualQ[ graph, a, b, Method -> "Set" ],
              ms = ArcheEqualQ[ graph, a, b, Method -> "Multiset" ] },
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
  TestID -> "ArcheEqualQ-lattice-monotonicity"
]

(* point and walk tokens are compared through their vertex densities: a walk's revisits count as multiplicity *)
VerificationTest[
  With[ { g = PathGraph[ Range[ 4 ] ] },
    { ArcheEqualQ[ g, ArchePoint[ 2 ], 2 ], ArcheEqualQ[ g, ArcheWalk[ 1, 2, 3 ], { 1, 2, 3 }, Method -> "Multiset" ],
      ArcheEqualQ[ g, ArcheWalk[ 1, 2, 1 ], { 1, 2 }, Method -> "Multiset" ], ArcheEqualQ[ g, ArcheWalk[ 1, 2, 1 ], { 1, 2 }, Method -> "Set" ] } ],
  { True, True, False, True },
  TestID -> "ArcheEqualQ-on-point-and-walk-tokens"
]

(* an object without a vertex density is a non-match *)
VerificationTest[
  Head @ ArcheEqualQ[ PathGraph[ Range[ 3 ] ], ArcheWalk[ 1, 3 ], 1 ],
  ArcheEqualQ,
  TestID -> "ArcheEqualQ-stays-unevaluated-without-a-density"
]

EndTestSection[]
