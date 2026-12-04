BeginTestSection["ProtoLeviCivita"]

(* Translated from ProtoGaugeTheory Tests/LeviCivita.wlt and VectorTransport.wlt at e5dc83b, block by block with the same numbers.
   ProtoGaugeTheory's per-edge transports ProtoParallelTransport[g, p, q, r] and walk transports ProtoParallelTransport[g, walk, r]
   become ProtoParallelTransport[ProtoDisplacementBundle[g, r], walk], a list with one transport per realisation, a vector p -> v
   being the pair {p, v}; ProtoHolonomyAngle[g, loop, r] becomes ProtoHolonomyAngle[ProtoDisplacementBundle[g, r], loop].
   Not translatable: the zero vector (no displacement bundle at scale 0) and the count argument of ProtoCovariantDerivative. *)

(* ===== ProtoParallelTransport, the Levi-Civita transports ===== *)

VerificationTest[
  ProtoParallelTransport[ProtoDisplacementBundle[PathGraph[Range[6]], 1], {3, 4}],
  {<|{3, 2} -> {4, 3}, {3, 4} -> {4, 5}|>},
  TestID -> "ProtoParallelTransport-Levi-Civita-radial-auto-parallel"
]

VerificationTest[
  ProtoParallelTransport[ProtoDisplacementBundle[PathGraph[Range[6]], 1], {4, 3}],
  {<|{4, 3} -> {3, 2}, {4, 5} -> {3, 4}|>},
  TestID -> "ProtoParallelTransport-Levi-Civita-invertible"
]

VerificationTest[
  ProtoParallelTransport[ProtoDisplacementBundle[PathGraph[Range[9]], 2], {4, 5}],
  {<|{4, 2} -> {5, 3}, {4, 6} -> {5, 7}|>},
  TestID -> "ProtoParallelTransport-Levi-Civita-radial-auto-parallel-scale-2"
]

VerificationTest[
  ProtoParallelTransport[ProtoDisplacementBundle[PathGraph[Range[6]], 1], {3, 4}, Method -> "Alexandrov"],
  {<|{3, 2} -> {4, 3}, {3, 4} -> {4, 5}|>},
  TestID -> "ProtoParallelTransport-Levi-Civita-Alexandrov-angle"
]

(* The arc metric tells 120 from 180 degrees, so the bond germ goes to its unique straight continuation and two realisations are left *)
VerificationTest[
  With[{tri = Graph[Flatten[Table[{i, j}, {i, 0, 4}, {j, 0, 4}], 1],
      Flatten[Table[{UndirectedEdge[{i, j}, {Mod[i + 1, 5], j}], UndirectedEdge[{i, j}, {i, Mod[j + 1, 5]}],
        UndirectedEdge[{i, j}, {Mod[i + 1, 5], Mod[j + 1, 5]}]}, {i, 0, 4}, {j, 0, 4}]]]},
    {transports = ProtoParallelTransport[ProtoDisplacementBundle[tri, 1], {{0, 0}, {1, 0}}]},
    {Length @ transports, Lookup[First @ transports, Key[{{0, 0}, {1, 0}}]]}],
  {2, {{1, 0}, {2, 0}}},
  TestID -> "ProtoParallelTransport-Levi-Civita-arc-resolves-triangular-pin"
]

(* ProtoGaugeTheory's zero defect on the octahedron: the transport over an edge preserves every angle, under both angle structures *)
VerificationTest[
  With[{oct = EdgeDelete[CompleteGraph[6], {1 \[UndirectedEdge] 4, 2 \[UndirectedEdge] 5, 3 \[UndirectedEdge] 6}]},
    Table[
      With[{transport = First @ ProtoParallelTransport[ProtoDisplacementBundle[oct, 1], {1, 2}, Method -> method]},
        AllTrue[Tuples[Keys @ transport, 2],
          If[ method === "Alexandrov", ProtoComparisonAngle[ oct, { Last @ #[[1]], 1, Last @ #[[2]] } ],
            GraphDistance[ VertexDelete[ oct, { 1 } ], Last @ #[[1]], Last @ #[[2]] ] ] ==
            If[ method === "Alexandrov",
              ProtoComparisonAngle[ oct, { Last @ transport @ #[[1]], 2, Last @ transport @ #[[2]] } ],
              GraphDistance[ VertexDelete[ oct, { 2 } ], Last @ transport @ #[[1]], Last @ transport @ #[[2]] ] ] &]],
      {method, {"Arclength", "Alexandrov"}}]],
  {True, True},
  TestID -> "ProtoParallelTransport-Levi-Civita-octahedron-is-exact"
]

VerificationTest[
  Lookup[ProtoParallelTransport[ProtoDisplacementBundle[PathGraph[Range[6]], 1], {2, 3, 4}], Key[{2, 3}]],
  {{4, 5}},
  TestID -> "ProtoParallelTransport-Levi-Civita-auto-parallel-frame"
]

(* ===== ProtoHolonomyAngle ===== *)

VerificationTest[
  ProtoHolonomyAngle[ProtoDisplacementBundle[GraphProduct[CycleGraph[4], CycleGraph[4], "Cartesian"], 1], {{1, 1}, {1, 2}, {2, 2}, {2, 1}, {1, 1}}],
  0,
  TestID -> "ProtoHolonomyAngle-flat-is-trivial"
]

VerificationTest[
  With[{tri = Graph[Flatten[Table[{i, j}, {i, 0, 4}, {j, 0, 4}], 1],
      Flatten[Table[{UndirectedEdge[{i, j}, {Mod[i + 1, 5], j}], UndirectedEdge[{i, j}, {i, Mod[j + 1, 5]}],
        UndirectedEdge[{i, j}, {Mod[i + 1, 5], Mod[j + 1, 5]}]}, {i, 0, 4}, {j, 0, 4}]]]},
    ProtoHolonomyAngle[ProtoDisplacementBundle[tri, 1], {{0, 0}, {1, 0}, {1, 1}, {0, 0}}]],
  0,
  TestID -> "ProtoHolonomyAngle-flat-triangular-face-is-trivial"
]

(* An octahedron triangle turns the 4-cycle of directions by one step: 1 arc radian, Pi / 3 under the Alexandrov angle *)
VerificationTest[
  With[{oct = EdgeDelete[CompleteGraph[6], {1 \[UndirectedEdge] 4, 2 \[UndirectedEdge] 5, 3 \[UndirectedEdge] 6}]},
    {ProtoHolonomyAngle[ProtoDisplacementBundle[oct, 1], {1, 2, 3, 1}],
     ProtoHolonomyAngle[ProtoDisplacementBundle[oct, 1], {1, 2, 3, 1}, Method -> "Alexandrov"]}],
  {1, Pi / 3},
  TestID -> "ProtoHolonomyAngle-octahedron-face"
]

(* Connection curvature is the holonomy angle around a face boundary *)
VerificationTest[
  With[{oct = EdgeDelete[CompleteGraph[6], {1 \[UndirectedEdge] 4, 2 \[UndirectedEdge] 5, 3 \[UndirectedEdge] 6}]},
    ProtoHolonomyAngle[ProtoDisplacementBundle[oct, 1], Append[#, First @ #] & @ {1, 2, 3}]],
  1,
  TestID -> "ProtoHolonomyAngle-face-curvature"
]

VerificationTest[
  With[{oct = EdgeDelete[CompleteGraph[6], {1 \[UndirectedEdge] 4, 2 \[UndirectedEdge] 5, 3 \[UndirectedEdge] 6}]},
    AllTrue[ProtoParallelTransport[ProtoDisplacementBundle[oct, 1], {1, 2, 3, 1}], AssociationQ]],
  True,
  TestID -> "ProtoHolonomyAngle-holonomies-are-self-maps"
]

(* The same face under the connection, which keeps the first realisation over each edge *)
VerificationTest[
  With[{oct = EdgeDelete[CompleteGraph[6], {1 \[UndirectedEdge] 4, 2 \[UndirectedEdge] 5, 3 \[UndirectedEdge] 6}]},
    {fib = ProtoDisplacementBundle[oct, 1]},
    {conn = FindProtoLeviCivitaConnection[fib]},
    {ProtoHolonomyAngle[fib, conn, #] & /@ (Append[#[[All, 1]], #[[1, 1]]] & /@ FindCycle[oct, {3}, All]), ProtoHolonomy[fib, conn, {1, 2, 3, 1}]}],
  {{1, 1, 1, 1, 1, 1, 1, 1}, Cycles[{{1, 2, 3, 4}}]},
  TestID -> "ProtoHolonomyAngle-octahedron-faces-under-the-connection"
]

VerificationTest[
  With[{g = TorusTessellation[{6, 6}, "Triangular"]},
    {fib = ProtoDisplacementBundle[g, 1], hexagons = Append[#[[All, 1]], #[[1, 1]]] & /@ FindCycle[g, {6}, All]},
    {Length @ hexagons, Union[ProtoHolonomyAngle[fib, #] & /@ hexagons]}],
  {558, {0}},
  TestID -> "ProtoHolonomyAngle-triangular-torus-hexagons-are-flat"
]

(* The first transport over an edge need not map adjacent directions to adjacent ones: on the triangular torus 12 of the 108 edges
   keep 2 of their 6 lifts, so the connection is not complete there; the square torus keeps every lift and is flat *)
VerificationTest[
  {With[{g = TorusTessellation[{6, 6}, "Triangular"]},
     {fib = ProtoDisplacementBundle[g, 1]},
     {conn = FindProtoLeviCivitaConnection[fib]},
     {ProtoConnectionQ[fib, conn], Counts[Length[ProtoParallelTransport[fib, conn, List @@ #]] & /@ EdgeList[g]]}],
   With[{fib = ProtoDisplacementBundle[TorusTessellation[{6, 6}, "Square"], 1]},
     {conn = FindProtoLeviCivitaConnection[fib]},
     {ProtoConnectionQ[fib, conn], ProtoTrivialMonodromyQ[fib, conn]}]},
  {{False, <|6 -> 96, 2 -> 12|>}, {True, True}},
  TestID -> "FindProtoLeviCivitaConnection-tori"
]

VerificationTest[
  With[{fib = ProtoDisplacementBundle[TorusTessellation[{6, 6}, "Square"], 1]},
    ProtoHolonomyAngle[fib, FindProtoLeviCivitaConnection[fib], {{1, 1}, {1, 2}, {2, 2}, {2, 1}, {1, 1}}]],
  0,
  TestID -> "ProtoHolonomyAngle-square-torus-plaquette-is-flat"
]

(* ===== FindProtoLeviCivitaConnection ===== *)

VerificationTest[
  With[{fib = ProtoDisplacementBundle[PathGraph[Range[6]], 1]},
    {conn = FindProtoLeviCivitaConnection[fib]},
    {ProtoParallelTransport[fib, conn, {3, 4}], ProtoParallelTransport[fib, conn, {4, 3}]}],
  {<|{3, 2} -> {4, 3}, {3, 4} -> {4, 5}|>, <|{4, 3} -> {3, 2}, {4, 5} -> {3, 4}|>},
  TestID -> "FindProtoLeviCivitaConnection-path-auto-parallel-and-invertible"
]

VerificationTest[
  With[{fib = ProtoDisplacementBundle[PathGraph[Range[6]], 1]},
    FindProtoLeviCivitaConnection[fib, Method -> "Alexandrov"] === FindProtoLeviCivitaConnection[fib]],
  True,
  TestID -> "FindProtoLeviCivitaConnection-path-Alexandrov-agrees"
]

(* ProtoGaugeTheory's fibration triple feeding HolonomyMatrix: a connection whose holonomy permutes the four directions *)
VerificationTest[
  With[{oct = EdgeDelete[CompleteGraph[6], {1 \[UndirectedEdge] 4, 2 \[UndirectedEdge] 5, 3 \[UndirectedEdge] 6}]},
    {fib = ProtoDisplacementBundle[oct, 1]},
    {conn = FindProtoLeviCivitaConnection[fib]},
    {Head @ conn, ProtoConnectionQ[fib, conn], ProtoTrivialMonodromyQ[fib, conn], Length @ ProtoParallelTransport[fib, conn, {1, 2, 3, 1}]}],
  {ProtoConnection, True, False, 4},
  TestID -> "FindProtoLeviCivitaConnection-octahedron-is-a-curved-connection"
]

VerificationTest[
  FindProtoLeviCivitaConnection[ProtoDisplacementBundle[CycleGraph[4], 1], Method -> "Ribbon"],
  FindProtoLeviCivitaConnection[ProtoDisplacementBundle[CycleGraph[4], 1], Method -> "Ribbon"],
  TestID -> "FindProtoLeviCivitaConnection-unknown-method-stays-unevaluated"
]

(* ===== transport of vectors along a connection ===== *)

VerificationTest[
  Lookup[ProtoParallelTransport[ProtoDisplacementBundle[PathGraph[Range[9]], 2], {4, 5}], Key[{4, 6}]],
  {{5, 7}},
  TestID -> "ProtoParallelTransport-vector-auto-parallel"
]

VerificationTest[
  Lookup[ProtoParallelTransport[ProtoDisplacementBundle[PathGraph[Range[9]], 1], {4, 5}], Key[{4, 6}], Nothing],
  {},
  TestID -> "ProtoParallelTransport-vector-scale-restriction"
]

VerificationTest[
  With[{field = ProtoSection[<|4 -> {4, 6}|>]},
    Lookup[ProtoParallelTransport[ProtoDisplacementBundle[PathGraph[Range[9]], 2], {4, 5}], Key[First[field][4]]]],
  {{5, 7}},
  TestID -> "ProtoParallelTransport-vector-field-value"
]

VerificationTest[
  Lookup[ProtoParallelTransport[ProtoDisplacementBundle[GridGraph[{7, 7}], 2], {18, 25, 32}], Key[{18, 20}]],
  {{32, 34}},
  TestID -> "ProtoParallelTransport-vector-grid-rigid-scale-2"
]

VerificationTest[
  Lookup[ProtoParallelTransport[ProtoDisplacementBundle[GridGraph[{7, 7}], 2], {25, 26, 33, 32, 25}], Key[{25, 27}]],
  {{25, 27}},
  TestID -> "ProtoParallelTransport-vector-flat-loop-returns"
]

VerificationTest[
  With[{fib = ProtoDisplacementBundle[GridGraph[{7, 7}], 2]},
    {conn = FindProtoLeviCivitaConnection[fib]},
    {ProtoParallelTransport[fib, conn, {18, 25, 32}][{18, 20}], ProtoParallelTransport[fib, conn, {25, 26, 33, 32, 25}][{25, 27}]}],
  {{32, 34}, {25, 27}},
  TestID -> "FindProtoLeviCivitaConnection-grid-scale-2-rigid-and-flat"
]

(* Around a buckyball pentagon a scale-2 vector comes back rotated, in a single realisation *)
VerificationTest[
  With[{bucky = BuckyballGraph[]},
    {pentagon = First[FindCycle[bucky, {5}, 1]][[All, 1]]},
    {fib = ProtoDisplacementBundle[bucky, 2], loop = Append[pentagon, First @ pentagon],
     vector = {First @ pentagon, First @ Pick[VertexList @ bucky, GraphDistance[bucky, First @ pentagon], 2]}},
    {out = Lookup[ProtoParallelTransport[fib, loop], Key @ vector]},
    {Length @ out, out =!= {vector}, ProtoHolonomyAngle[fib, loop] > 0}],
  {1, True, True},
  TestID -> "ProtoParallelTransport-vector-curved-loop-rotates"
]

VerificationTest[
  With[{g = PolyhedronData["TruncatedIcosahedron", "Skeleton"]},
    {fib = ProtoDisplacementBundle[g, 2], loop = Append[#, First @ #] & @ First[FindCycle[g, {5}, 1]][[All, 1]]},
    {transports = ProtoParallelTransport[fib, loop]},
    {Length @ transports, Length @ First @ transports, Count[Normal @ First @ transports, x_ -> x_], ProtoHolonomyAngle[fib, loop]}],
  {1, 6, 0, 4 / 3},
  TestID -> "ProtoHolonomyAngle-buckyball-pentagon-scale-2"
]

(* ===== ProtoCovariantDerivative ===== *)

VerificationTest[
  With[{fib = ProtoDisplacementBundle[PathGraph[Range[9]], 1]},
    ProtoCovariantDerivative[fib, FindProtoLeviCivitaConnection[fib], ProtoSection[AssociationMap[i |-> {i, i + 1}, Range[8]]], {3, 4, 5}]],
  <|3 -> 3, 4 -> 4|>,
  TestID -> "ProtoCovariantDerivative-parallel-field-is-zero"
]

VerificationTest[
  With[{fib = ProtoDisplacementBundle[GridGraph[{7, 7}], 1]},
    ProtoCovariantDerivative[fib, FindProtoLeviCivitaConnection[fib], ProtoSection[<|18 -> {18, 19}, 25 -> {25, 26}, 32 -> {32, 33}|>],
      {18, 25, 32}]],
  <|18 -> 18, 25 -> 25|>,
  TestID -> "ProtoCovariantDerivative-grid-parallel-field"
]

VerificationTest[
  With[{fib = ProtoDisplacementBundle[PathGraph[Range[9]], 1]},
    MissingQ @ ProtoCovariantDerivative[fib, FindProtoLeviCivitaConnection[fib], ProtoSection[<|3 -> {3, 4}|>], {3, 4}][3]],
  True,
  TestID -> "ProtoCovariantDerivative-dead-transport-is-missing"
]

(* The field flips from +1 to -1 and back: the derivatives are -2 and +2 *)
VerificationTest[
  With[{fib = ProtoDisplacementBundle[PathGraph[Range[9]], 1]},
    ProtoCovariantDerivative[fib, FindProtoLeviCivitaConnection[fib], ProtoSection[<|3 -> {3, 4}, 4 -> {4, 3}, 5 -> {5, 6}|>], {3, 4, 5}]],
  <|3 -> 1, 4 -> 6|>,
  TestID -> "ProtoCovariantDerivative-path-flip"
]

(* east then south then east on the grid: the differences south - east and east - south, carried to the base point *)
VerificationTest[
  With[{fib = ProtoDisplacementBundle[GridGraph[{7, 7}], 1]},
    ProtoCovariantDerivative[fib, FindProtoLeviCivitaConnection[fib], ProtoSection[<|18 -> {18, 19}, 25 -> {25, 32}, 32 -> {32, 33}|>],
      {18, 25, 32}]],
  <|18 -> 24, 25 -> 19|>,
  TestID -> "ProtoCovariantDerivative-grid-turning-field"
]

(* ===== ProtoCanonicalOneForm ===== *)

VerificationTest[
  {ProtoCanonicalOneForm[PathGraph[Range[9]], {4, 6}, {4, 7}], ProtoCanonicalOneForm[PathGraph[Range[9]], {4, 6}, {5, 7}],
    ProtoCanonicalOneForm[PathGraph[Range[9]], {4, 6}, {3, 5}]},
  {0, 2, -2},
  TestID -> "ProtoCanonicalOneForm-vertical-spray-antispray"
]

(* On the geodesic spray, a ray of length r stepping to the same geodesic shifted by one, the form is r d(x, y) = r *)
VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    Table[Union[ProtoCanonicalOneForm[g, Most @ #, Rest @ #] & /@ ProtoRays[g, 13, r + 1]], {r, 1, 2}]],
  {{1}, {2}},
  TestID -> "ProtoCanonicalOneForm-grid-geodesic-spray"
]


VerificationTest[
  With[ { fib = ProtoDisplacementBundle[ PathGraph[ Range[ 6 ] ], 1 ],
      connection = ProtoConnection[ { UndirectedEdge[ { 3, 2 }, { 4, 3 } ] } ] },
    { ProtoConnectionQ[ fib, connection ],
      ProtoParallelTransport[ fib, connection, { 3, 4 } ],
      ProtoParallelTransport[ fib, connection, { 3, 4, 5 } ],
      ProtoParallelTransport[ fib, connection, { 3 } ],
      Head @ ProtoParallelTransport[ ProtoFiberedGraph[ fib ], connection, { 3, 4 } ],
      Head @ ProtoParallelTransport[ ProtoFiberedGraph[ fib ], connection, { 3, 4 } ] } ],
  { False, <| { 3, 2 } -> { 4, 3 } |>, <| |>, <| { 3, 2 } -> { 3, 2 }, { 3, 4 } -> { 3, 4 } |>,
    ProtoParallelTransport, ProtoParallelTransport },
  TestID -> "ProtoParallelTransport-Experimental-partial-model-remains-distinct-from-general-reader"
]

VerificationTest[
  With[ { fib = ProtoDisplacementBundle[ CompleteGraph[ 3 ], 1 ] },
    { connection = ProtoConnection[ {
        UndirectedEdge[ { 1, 2 }, { 2, 1 } ], UndirectedEdge[ { 1, 2 }, { 2, 3 } ] } ] },
    Head @ ProtoParallelTransport[ fib, connection, { 1, 2 } ] ],
  ProtoParallelTransport,
  TestID -> "ProtoParallelTransport-Experimental-model-rejects-ambiguous-matching"
]

VerificationTest[
  With[ { fib = ProtoDisplacementBundle[ PathGraph[ { { 1 }, { 2 }, { 3 }, { 4 } } ], 1 ],
      connection = ProtoConnection[ { UndirectedEdge[ { { 2 }, { 1 } }, { { 3 }, { 2 } } ] } ] },
    ProtoParallelTransport[ fib, connection, { { 2 }, { 3 } } ] ],
  <| { { 2 }, { 1 } } -> { { 3 }, { 2 } } |>,
  TestID -> "ProtoParallelTransport-Experimental-partial-model-preserves-literal-list-labels"
]

EndTestSection[]
