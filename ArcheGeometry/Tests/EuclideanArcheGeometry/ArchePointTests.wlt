BeginTestSection["ArchePoint"]

(* the vertex density of a point token is the set it draws from, every vertex with weight 1 *)
VerificationTest[
  With[ { g = CycleGraph[ 4 ] },
    ArcheMeasurement[ g, #, "VertexDensity" ] & /@ { ArchePoint[ ], ArchePoint[ 2 ], ArchePoint[ ArcheSegment[ 1, 3 ] ] } ],
  { <| 1 -> 1, 2 -> 1, 3 -> 1, 4 -> 1 |>, <| 2 -> 1 |>, <| 1 -> 1, 2 -> 1, 3 -> 1, 4 -> 1 |> },
  TestID -> "ArchePoint-VertexDensity-is-its-pool"
]

(* the support of the density is what RandomArchePoint draws from *)
VerificationTest[
  With[ { g = CycleGraph[ 6 ] },
    AllTrue[ { ArchePoint[ ], ArchePoint[ 3 ], ArchePoint[ ArcheSegment[ 1, 4 ] ], ArchePoint[ ArcheBall[ 1, 1 ] ] },
      token |-> Keys @ ArcheMeasurement[ g, token, "VertexDensity" ] === Sort @ RandomArchePoint[ g, token, All ] ] ],
  True,
  TestID -> "ArchePoint-VertexDensity-support-is-the-sample-space"
]

(* reachability reads point and walk tokens through their vertex densities *)
VerificationTest[
  With[ { g = Graph[ { 1 <-> 2, 3 <-> 4 } ] },
    { ArcheReachableQ[ g, ArchePoint[ 1 ], 2 ], ArcheReachableQ[ g, ArcheWalk[ 1, 2 ], ArchePoint[ 4 ] ] } ],
  { True, False },
  TestID -> "ArcheReachableQ-on-point-and-walk-tokens"
]

(* an object without a vertex density is a non-match *)
VerificationTest[
  Head @ ArcheReachableQ[ PathGraph[ Range[ 3 ] ], ArcheWalk[ 1, 3 ], 2 ],
  ArcheReachableQ,
  TestID -> "ArcheReachableQ-stays-unevaluated-without-a-density"
]

EndTestSection[]
