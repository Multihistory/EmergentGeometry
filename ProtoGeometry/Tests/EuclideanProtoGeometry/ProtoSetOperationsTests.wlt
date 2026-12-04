geodesicGraph        = ProtoGeometry`PackageScope`geodesicGraph;
protoSpread          = ProtoGeometry`PackageScope`protoSpread;

BeginTestSection["ProtoSet"]

(* The Alexandrov-topology operators (BallTopology / Topological* / ContinuousMapQ)
   now live in the DiscreteGeometry paclet and are tested there.  A set carries no head:
   it IS a sorted vertex list, and <| v -> m |> is the density, so these tests cover
   both shapes, the anchor rule that produces the density, and the set operators. *)

(* ===== The shape ===== *)

(* Keys is a density's support and Length its size: the two accessors the set head used to own *)
VerificationTest[
  { Keys @ <| 1 -> 1, 3 -> 1, 5 -> 1 |>, Length @ <| 1 -> 1, 3 -> 1, 5 -> 1 |> },
  { {1, 3, 5}, 3 },
  TestID -> "set-support-and-size"
]

(* ===== the anchor rule builds the set ===== *)

(* a vertex is the unit mass, a List its Counts, an Association itself -- and the
   substrate is what tells a vertex labelled {i, j} from a two-element multiset *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 7 ],
          t = Graph[ { {1, 1}, {2, 1} }, { {1, 1} <-> {2, 1} } ] },
    { ProtoMeasurement[ g, 3, "VertexDensity" ], ProtoMeasurement[ g, { 3, 1, 3 }, "VertexDensity" ], ProtoMeasurement[ g, <| 3 -> 2 |>, "VertexDensity" ],
      ProtoMeasurement[ t, {1, 1}, "VertexDensity" ] } ],
  { <| 3 -> 1 |>, <| 1 -> 1, 3 -> 2 |>, <| 3 -> 2 |>, <| {1, 1} -> 1 |> },
  TestID -> "anchor-rule-reads-every-shape"
]

(* a set is already its support, and ProtoUnion sorts it *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 7 ] }, Sort @ ProtoUnion[ g, Keys @ ProtoMeasurement[ g, ProtoBall[4, 2], "VertexDensity" ] ] ],
  {2, 3, 4, 5, 6},
  TestID -> "set-from-ProtoBall-support"
]

(* the set operators return the sorted List, so unions of unions stay one shape *)
VerificationTest[
  Sort @ ProtoUnion[ PathGraph @ Range[ 7 ], <| 1 -> 1, 2 -> 1 |>, <| 2 -> 1, 3 -> 1 |> ],
  {1, 2, 3},
  TestID -> "ProtoUnion-of-multisets"
]

(* ===== ProtoBoundary / ProtoInterior (combinatorial) ===== *)

(* On a path 1-2-3-4-5 the inner boundary of {2,3,4} is {2,4} (each touches an
   outside neighbor) and the interior is the single shielded vertex {3}. *)
VerificationTest[
  Sort @ ProtoBoundary[ PathGraph @ Range[5], {2, 3, 4} ],
  {2, 4},
  TestID -> "ProtoBoundary-path-inner"
]

VerificationTest[
  Sort @ ProtoInterior[ PathGraph @ Range[5], {2, 3, 4} ],
  {3},
  TestID -> "ProtoInterior-path-inner"
]

(* Interior and inner boundary partition S: disjoint, and together reconstruct S. *)
VerificationTest[
  With[ { g = GridGraph[ {3, 3} ], s = {2, 4, 5, 6, 8} },
    { Union[ ProtoInterior[ g, s ], ProtoBoundary[ g, s ] ],
      Intersection[ ProtoInterior[ g, s ], ProtoBoundary[ g, s ] ] } ],
  { {2, 4, 5, 6, 8}, {} },
  TestID -> "ProtoBoundary-Interior-partition"
]

(* Output is the sorted List, and the density over the same support agrees with it. *)
VerificationTest[
  With[ { g = GridGraph[ {3, 3} ], ball = Keys @ ProtoMeasurement[ GridGraph[ {3, 3} ], ProtoBall[5, 1], "VertexDensity" ] },
    { ProtoBoundary[ g, ball ],
      ProtoBoundary[ g, ball ] === ProtoBoundary[ g, <| 2 -> 1, 4 -> 1, 5 -> 1, 6 -> 1, 8 -> 1 |> ] } ],
  { { 2, 4, 6, 8 }, True },
  TestID -> "ProtoBoundary-returns-set-and-coerces"
]

(* Alexandrov method dispatches to the closed-r-ball topology and returns the set. *)
VerificationTest[
  ListQ @ ProtoBoundary[ GridGraph[ {3, 3} ], {2, 4, 5, 6, 8},
    Method -> {"Alexandrov", "Radius" -> 1} ],
  True,
  TestID -> "ProtoBoundary-Alexandrov-dispatch"
]

(* ===== the two measures ===== *)

(* the counting measure less the Riemannian measure is the vertex boundary of the support *)
VerificationTest[
  With[ { g = GridGraph[ {5, 5} ], ball = ProtoBall[13, 2] },
    ProtoMeasurement[ g, ball, "CountingMeasure" ] - ProtoMeasurement[ g, ball, "RiemannianMeasure" ]
      == Length @ GraphBoundary[ g, Keys @ ProtoMeasurement[ g, ball, "VertexDensity" ] ] ],
  True,
  TestID -> "measures-counting-less-Riemannian-is-the-boundary"
]

(* A thin geodesic line (top row of a grid) is 1-D in a 2-D graph: every vertex borders the rest of the grid. *)
VerificationTest[
  ProtoMeasurement[ GridGraph[ {4, 4} ], ProtoSegment[ 1, 4 ], { "CountingMeasure", "RiemannianMeasure" } ],
  <| "CountingMeasure" -> 4, "RiemannianMeasure" -> 0 |>,
  TestID -> "measures-thin-line-has-no-Riemannian-measure"
]

(* Thickening the line by a radius-1 tube gives the two top rows; the top row of them is interior. *)
VerificationTest[
  With[ { g = GridGraph[ {4, 4} ], tube = ProtoTube[ ProtoSegment[ 1, 4 ], 1 ] },
    ProtoMeasurement[ g, tube, { "CountingMeasure", "RiemannianMeasure" } ] ],
  <| "CountingMeasure" -> 8, "RiemannianMeasure" -> 4 |>,
  TestID -> "measures-thickened-line-has-Riemannian-measure"
]

(* ===== FindAdvancingProtoFront ===== *)

(* The bouncing front moves each vertex one step outward from the previous front
   and reflects it inward where it cannot advance. On a triangle from 1 it expands
   to {2,3} then turns straight back to {1}, oscillating with no dwell -- never
   empties, unlike the metric sphere. *)
VerificationTest[
  Sort /@ FindAdvancingProtoFront[ CompleteGraph[ 3 ], 1, 5 ],
  {{1}, {2, 3}, {1}, {2, 3}, {1}, {2, 3}},
  TestID -> "FindAdvancingProtoFront-triangle-bounces"
]

(* The defining property: on a finite connected graph the front never empties. *)
VerificationTest[
  Min[ Length /@ FindAdvancingProtoFront[ GridGraph[ {4, 30} ], 2, 120 ] ] >= 1,
  True,
  TestID -> "FindAdvancingProtoFront-never-empties"
]

(* steps + 1 fronts, each a sorted vertex list, the seed front S_0 = {origin}. *)
VerificationTest[
  With[ { f = FindAdvancingProtoFront[ CycleGraph[ 9 ], 1, 4 ] },
    Length[ f ] === 5 && AllTrue[ f, ListQ ] && First[ f ] === { 1 } ],
  True,
  TestID -> "FindAdvancingProtoFront-shape-and-seed"
]

(* Locality: S_{i+1} subset of S_i union N(S_i) (each vertex moves to a neighbour). *)
VerificationTest[
  With[ { g = GridGraph[ {5, 5} ] },
    AllTrue[
      Partition[ FindAdvancingProtoFront[ g, 13, 6 ], 2, 1 ],
      SubsetQ[ Union[ #[[ 1 ]], Union @@ ( AdjacencyList[ g, # ] & /@ #[[ 1 ]] ) ], #[[ 2 ]] ] & ] ],
  True,
  TestID -> "FindAdvancingProtoFront-local-step"
]

(* It bounces: from the centre of a path the wave runs to the ends, reflects, and
   refocuses back at the origin, so {5} recurs as a later front. *)
VerificationTest[
  MemberQ[ Rest @ FindAdvancingProtoFront[ PathGraph @ Range @ 9, 5, 12 ], {5} ],
  True,
  TestID -> "FindAdvancingProtoFront-refocuses-at-origin"
]

(* Immediate bounce: no two consecutive fronts are equal (longest run is 1). *)
VerificationTest[
  Max[ Length /@ Split[ Sort /@ FindAdvancingProtoFront[ PathGraph @ Range @ 9, 5, 30 ] ] ],
  1,
  TestID -> "FindAdvancingProtoFront-immediate-bounce"
]

(* a multiset origin seeds a multi-source front: S_0 is the source set. *)
VerificationTest[
  First @ FindAdvancingProtoFront[ GridGraph[ {6, 6} ], <| 1 -> 1, 36 -> 1 |>, 5 ],
  {1, 36},
  TestID -> "FindAdvancingProtoFront-multi-source-seed"
]


(* ===== the two projections of a bundle: support and occupation ===== *)

(* a set projects two ways: it IS its support, and its density is the all-ones
   measure on that same support, which agrees with the occupation reader *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { ball = Keys @ ProtoMeasurement[ g, ProtoBall[13, 2], "VertexDensity" ] },
      { d = ProtoMeasurement[ g, ball, "VertexDensity" ] },
      { Keys @ d === Sort @ ball,
        Values @ d === ConstantArray[ 1, Length @ d ],
        d === KeySort @ Counts @ ball } ]
  ],
  { True, True, True },
  TestID -> "set-density-is-all-ones-on-the-support"
]

(* the shape is the kind: a vertex, a multiset and a walk graph are three reads *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ProtoMeasurement[ g, 7, "VertexDensity" ], ProtoMeasurement[ g, <| 3 -> 1, 4 -> 1 |>, "VertexDensity" ],
      ProtoMeasurement[ g, geodesicGraph @ { 1, 2, 3 }, "VertexDensity" ] } ],
  { <| 7 -> 1 |>, <| 3 -> 1, 4 -> 1 |>, <| 1 -> 1, 2 -> 1, 3 -> 1 |> },
  TestID -> "shapes-stay-distinct"
]

(* ===== the DAG form marginalises to the metric interval ===== *)

(* RandomProtoSegment returns the compact DAG form by default, and its support is the
   metric interval -- read without enumerating the family. *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    Sort @ ProtoUnion[ g, RandomProtoSegment[g, 1, 16, All] ] === Sort @ MetricInterval[g, 1, 16]],
  True,
  TestID -> "DAG-support-is-MetricInterval"
]

(* ===== density canonical form ===== *)

(* The weights are the true geodesic occupation: counted by brute force over the
   whole enumerated family, they agree with the raw ProtoMeasurement merge. *)
VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {m = ProtoMeasurement[g, RandomProtoSegment[g, 1, 16, All], "VertexDensity" ]},
    {paths = RandomProtoSegment[g, 1, 16, All]},
    AllTrue[Keys[m], m[#] == Count[paths, p_ /; MemberQ[p, #]] &]],
  True,
  TestID -> "density-weights-are-true-occupation"
]

(* Densities come out key-sorted, so equal ones built by different routes are SameQ
   even when their supports were discovered in different orders. *)
VerificationTest[
  With[{g = GridGraph[{3, 3}]},
    ProtoMeasurement[g, <| 9 -> 1, 1 -> 1 |>, "VertexDensity" ] === ProtoMeasurement[g, {9, 1}, "VertexDensity" ] === <| 1 -> 1, 9 -> 1 |>],
  True,
  TestID -> "density-key-order-canonicalised"
]

(* a set is a sorted, duplicate-free vertex List: the equidistant set, the boundary and the interior are sets *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {sets = {FindProtoEquidistantSet[g, {1, 5}], ProtoBoundary[g, Range[15]], ProtoInterior[g, Range[15]]}},
    AllTrue[sets, ListQ[#] && # =!= {} && # === Union[#] && SubsetQ[VertexList[g], #] &]],
  True,
  TestID -> "set-valued-results-are-sorted-vertex-lists"
]

(* a walk or a point token has the boundary and interior of its support *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ProtoBoundary[ g, ProtoWalk[ 1, 2, 5, 2 ] ] === ProtoBoundary[ g, { 1, 2, 5 } ],
      ProtoInterior[ g, ProtoPoint[ ] ] === VertexList[ g ],
      ProtoBoundary[ g, ProtoPoint[ 5 ] ] === ProtoBoundary[ g, { 5 } ] } ],
  { True, True, True },
  TestID -> "ProtoBoundary-and-ProtoInterior-of-walk-and-point-tokens"
]

(* an object without a vertex density is a non-match *)
VerificationTest[
  With[ { g = PathGraph[ Range[ 3 ] ] }, { Head @ ProtoBoundary[ g, ProtoWalk[ 1, 3 ] ], Head @ ProtoInterior[ g, ProtoWalk[ 1, 3 ] ] } ],
  { ProtoBoundary, ProtoInterior },
  TestID -> "ProtoBoundary-and-ProtoInterior-stay-unevaluated-without-a-density"
]

EndTestSection[]
