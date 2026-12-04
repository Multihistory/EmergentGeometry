BeginTestSection["ProtoPoint"]

(* the vertex density of a point token is the set it draws from, every vertex with weight 1 *)
VerificationTest[
  With[ { g = CycleGraph[ 4 ] },
    ProtoMeasurement[ g, #, "VertexDensity" ] & /@ { ProtoPoint[ ], ProtoPoint[ 2 ], ProtoPoint[ ProtoSegment[ 1, 3 ] ] } ],
  { <| 1 -> 1, 2 -> 1, 3 -> 1, 4 -> 1 |>, <| 2 -> 1 |>, <| 1 -> 1, 2 -> 1, 3 -> 1, 4 -> 1 |> },
  TestID -> "ProtoPoint-VertexDensity-is-its-pool"
]

(* the support of the density is what RandomProtoPoint draws from *)
VerificationTest[
  With[ { g = CycleGraph[ 6 ] },
    AllTrue[ { ProtoPoint[ ], ProtoPoint[ 3 ], ProtoPoint[ ProtoSegment[ 1, 4 ] ], ProtoPoint[ ProtoBall[ 1, 1 ] ] },
      token |-> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] === Sort @ RandomProtoPoint[ g, token, All ] ] ],
  True,
  TestID -> "ProtoPoint-VertexDensity-support-is-the-sample-space"
]

(* reachability reads point and walk tokens through their vertex densities *)
VerificationTest[
  With[ { g = Graph[ { 1 <-> 2, 3 <-> 4 } ] },
    { ProtoReachableQ[ g, ProtoPoint[ 1 ], 2 ], ProtoReachableQ[ g, ProtoWalk[ 1, 2 ], ProtoPoint[ 4 ] ] } ],
  { True, False },
  TestID -> "ProtoReachableQ-on-point-and-walk-tokens"
]

(* an object without a vertex density is a non-match *)
VerificationTest[
  Head @ ProtoReachableQ[ PathGraph[ Range[ 3 ] ], ProtoWalk[ 1, 3 ], 2 ],
  ProtoReachableQ,
  TestID -> "ProtoReachableQ-stays-unevaluated-without-a-density"
]

EndTestSection[]
