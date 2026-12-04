BeginTestSection["ProtoPolyline"]

geodesicGraph = ProtoGeometry`PackageScope`geodesicGraph;
walkSequence  = ProtoGeometry`PackageScope`walkSequence;
polylineToKnots = legs |-> If[ legs === { }, { }, Prepend[ Last @ walkSequence @ # & /@ legs, First @ walkSequence @ First @ legs ] ];

(* the subdivision of a walk is its geodesic legs: a List of directed path graphs on the substrate, consecutive legs sharing their knot *)


(* ===================== FindProtoPolylineSubdivision: trivial cases ===================== *)

VerificationTest[
  FindProtoPolylineSubdivision[ PathGraph @ Range[ 5 ], { } ],
  { },
  TestID -> "FindProtoPolylineSubdivision-empty-path"
]

VerificationTest[
  FindProtoPolylineSubdivision[ PathGraph @ Range[ 5 ], { 3 } ],
  { },
  TestID -> "FindProtoPolylineSubdivision-single-vertex-path"
]


(* ===================== FindProtoPolylineSubdivision: no constraint ===================== *)

(* On PathGraph[1..6], the whole geodesic 1-2-3-4-5-6 is a single shortest
   path when MaxLength = Infinity, so one leg. *)

VerificationTest[
  walkSequence /@ FindProtoPolylineSubdivision[ PathGraph @ Range[ 6 ], Range[ 6 ] ],
  { Range[ 6 ] },
  TestID -> "FindProtoPolylineSubdivision-infinite-maxlength"
]


(* ===================== FindProtoPolylineSubdivision: max-length chunking ===================== *)

(* On PathGraph[1..11], geodesic 1..11 with MaxLength = 3 yields legs of
   lengths 3, 3, 3, 1 (knots at indices 1, 4, 7, 10, 11). *)

VerificationTest[
  walkSequence /@ FindProtoPolylineSubdivision[ PathGraph @ Range[ 11 ], Range[ 11 ], "MaxLength" -> 3 ],
  { { 1, 2, 3, 4 }, { 4, 5, 6, 7 }, { 7, 8, 9, 10 }, { 10, 11 } },
  TestID -> "FindProtoPolylineSubdivision-maxlength-3-on-PathGraph-11"
]

VerificationTest[
  polylineToKnots @ FindProtoPolylineSubdivision[ PathGraph @ Range[ 11 ], Range[ 11 ], "MaxLength" -> 3 ],
  { 1, 4, 7, 10, 11 },
  TestID -> "FindProtoPolylineSubdivision-knots-are-the-leg-ends"
]


(* Shared-endpoint invariant: consecutive legs of the result must agree
   on their joining vertex.  *)

VerificationTest[
  With[ { legs = walkSequence /@ FindProtoPolylineSubdivision[
      PathGraph @ Range[ 11 ], Range[ 11 ], "MaxLength" -> 3 ] },
    AllTrue[ Partition[ legs, 2, 1 ], pair |-> Last[ pair[[ 1 ]] ] === First[ pair[[ 2 ]] ] ] ],
  True,
  TestID -> "FindProtoPolylineSubdivision-shared-endpoints"
]


(* Non-geodesic walk: detour 1-2-3-4-3-2-1 on PathGraph[1..4] is not a
   shortest path past index 4, so a break is forced at the apex.        *)

VerificationTest[
  walkSequence /@ FindProtoPolylineSubdivision[ PathGraph @ Range[ 4 ], { 1, 2, 3, 4, 3, 2, 1 } ],
  { { 1, 2, 3, 4 }, { 4, 3, 2, 1 } },
  TestID -> "FindProtoPolylineSubdivision-detour-break"
]


(* ===================== the walk is a member of the polyline on its knots ===================== *)

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], walk = { 1, 2, 6, 5, 9, 13, 14, 15, 16 } },
    ProtoMemberQ[ g, ProtoSegment @@ polylineToKnots @ FindProtoPolylineSubdivision[ g, walk, "MaxLength" -> 2 ], walk ] ],
  True,
  TestID -> "FindProtoPolylineSubdivision-walk-is-a-member-of-the-polyline-on-its-knots"
]

(* a closed walk subdivides into a closed polyline *)
VerificationTest[
  With[ { g = CycleGraph[ 8 ], walk = Append[ Range[ 8 ], 1 ] },
    { knots = polylineToKnots @ FindProtoPolylineSubdivision[ g, walk ] },
    { knots, ProtoMemberQ[ g, ProtoSegment @@ knots, walk ] } ],
  { { 1, 5, 1 }, True },
  TestID -> "FindProtoPolylineSubdivision-closed-walk-gives-a-closed-polyline"
]


(* ===================== Visualisation ===================== *)

(* a polyline is a legal HighlightGraph argument and draws through ProtoSubstrateHighlight *)

VerificationTest[
  With[ { poly = FindProtoPolylineSubdivision[ PathGraph @ Range[ 11 ], Range[ 11 ], "MaxLength" -> 3 ] },
    { Head @ HighlightGraph[ PathGraph @ Range[ 11 ], poly ],
      Head @ ProtoSubstrateHighlight[ PathGraph @ Range[ 11 ], { poly } ] } ],
  { Graph, Graph },
  TestID -> "ProtoSubstrateHighlight-accepts-polyline"
]

EndTestSection[]
