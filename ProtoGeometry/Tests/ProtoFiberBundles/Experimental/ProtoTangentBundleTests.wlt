BeginTestSection["ProtoTangentBundle"]

(* The numbers are those of the fibration prototype (2026-10-03), on GridGraph[{4, 4}] at scale 2 *)

(* ===== the heads ===== *)

VerificationTest[
  {ProtoTangentBundle[x, 2], ProtoCotangentBundle[x, 2], ProtoDisplacementBundle[x, 2]},
  {ProtoTangentBundle[x, 2], ProtoCotangentBundle[x, 2], ProtoDisplacementBundle[x, 2]},
  TestID -> "ProtoTangentBundle-heads-are-inert"
]

VerificationTest[
  {ProtoTotalSpace[ProtoTangentBundle[GridGraph[{4, 4}], 0]], ProtoProjection[ProtoDisplacementBundle[foo, 2]]},
  {ProtoTotalSpace[ProtoTangentBundle[GridGraph[{4, 4}], 0]], ProtoProjection[ProtoDisplacementBundle[foo, 2]]},
  TestID -> "ProtoTangentBundle-scale-zero-and-non-graph-stay-unevaluated"
]

(* ===== ProtoRays ===== *)

VerificationTest[
  ProtoRays[GridGraph[{4, 4}], 6, 2],
  {{6, 2, 1}, {6, 2, 3}, {6, 5, 1}, {6, 5, 9}, {6, 7, 3}, {6, 7, 8}, {6, 7, 11}, {6, 10, 9}, {6, 10, 11}, {6, 10, 14}},
  TestID -> "ProtoRays-grid-interior"
]

VerificationTest[
  {ProtoRays[GridGraph[{4, 4}], 6, 0], Length[ProtoRays[GridGraph[{4, 4}], 1, 3]], ProtoRays[CycleGraph[6], 1, 3]},
  {{{6}}, 8, {{1, 2, 3, 4}, {1, 6, 5, 4}}},
  TestID -> "ProtoRays-scale-zero-corner-and-cycle"
]

VerificationTest[
  ProtoRays[PathGraph[{{0, 0}, {1, 0}, {2, 0}}], {0, 0}, 2],
  {{{0, 0}, {1, 0}, {2, 0}}},
  TestID -> "ProtoRays-tuple-vertices-are-literal"
]

(* ===== the total graphs ===== *)

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {VertexCount[#], EdgeCount[#]} & /@ (ProtoTotalSpace /@ {ProtoTangentBundle[g, 2], ProtoDisplacementBundle[g, 2], ProtoCotangentBundle[g, 2]})],
  {{104, 520}, {68, 220}, {104, 520}},
  TestID -> "ProtoTangentBundle-grid-counts"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {VertexCount /@ {ProtoFiber[ProtoTangentBundle[g, 2], 6], ProtoFiber[ProtoDisplacementBundle[g, 2], 6]},
      EdgeCount[ProtoFiber[ProtoTangentBundle[g, 2], 6]]}],
  {{10, 6}, 0},
  TestID -> "ProtoTangentBundle-fiber-over-6-ten-rays-six-endpoints-no-edges"
]

(* the vertexwise rule: {6, 5, 1} and {6, 2, 1} share both ends, but 5 and 2 are not adjacent *)
VerificationTest[
  With[{total = ProtoTotalSpace[ProtoTangentBundle[GridGraph[{4, 4}], 2]]},
    {EdgeQ[total, UndirectedEdge[{6, 5, 1}, {6, 2, 1}]], EdgeQ[total, UndirectedEdge[{6, 5, 1}, {7, 6, 2}]]}],
  {False, True},
  TestID -> "ProtoTangentBundle-vertexwise-adjacency"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {Lookup[ProtoProjection[ProtoTangentBundle[g, 2]], Key[{6, 5, 1}]],
      Lookup[ProtoProjection[ProtoCotangentBundle[g, 2]], Key[{1, 5, 6}]],
      Lookup[ProtoProjection[ProtoDisplacementBundle[g, 2]], Key[{6, 1}]]}],
  {6, 6, 6},
  TestID -> "ProtoTangentBundle-projections-first-last-first"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {fib = ProtoDisplacementBundle[g, 2]},
    {Head[ProtoFiberedGraph[fib]], ProtoTotalSpace[ProtoFiberedGraph[fib]] === ProtoTotalSpace[fib],
      ProtoProjection[ProtoFiberedGraph[fib]] === ProtoProjection[fib],
      IsomorphicGraphQ[ProtoBaseSpace[ProtoFiberedGraph[fib]], g], IsomorphicGraphQ[ProtoBaseSpace[ProtoTangentBundle[g, 2]], g]}],
  {ProtoFiberedGraph, True, True, True, True},
  TestID -> "ProtoFiberedGraph-of-a-construction-is-literal"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    Options[ProtoTotalSpace[#], VertexCoordinates] & /@
      {ProtoTangentBundle[g, 2], ProtoDisplacementBundle[g, 2], ProtoCotangentBundle[g, 2]}],
  ConstantArray[{VertexCoordinates -> Automatic}, 3],
  TestID -> "ProtoTangentBundle-totals-do-not-store-layout"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {drawn = Graph[g, VertexCoordinates -> Table[{i, (-1)^i}, {i, VertexCount[g]}]]},
    Map[head |-> {ProtoTotalSpace[head[g, 2]] === ProtoTotalSpace[head[drawn, 2]],
        ProtoProjection[head[g, 2]] === ProtoProjection[head[drawn, 2]]},
      {ProtoTangentBundle, ProtoDisplacementBundle, ProtoCotangentBundle}]],
  ConstantArray[{True, True}, 3],
  TestID -> "ProtoTangentBundle-structure-is-independent-of-base-layout"
]

VerificationTest[
  Table[With[{fib = head[g, 2]},
      {VertexCount[ProtoTotalSpace[fib]], EdgeCount[ProtoTotalSpace[fib]], ProtoProjection[fib]}],
    {g, {Graph[{}, {}], PathGraph[{1, 2}]}}, {head, {ProtoTangentBundle, ProtoDisplacementBundle, ProtoCotangentBundle}}],
  ConstantArray[{0, 0, <||>}, {2, 3}],
  TestID -> "ProtoTangentBundle-empty-ray-and-displacement-sets"
]

VerificationTest[
  Table[{ProtoFibrationQ[head[g, 2]], ProtoFiberBundleQ[head[g, 2]]},
    {g, {GridGraph[{4, 4}], CycleGraph[8]}}, {head, {ProtoTangentBundle, ProtoCotangentBundle, ProtoDisplacementBundle}}],
  {{{True, False}, {True, False}, {True, False}}, {{True, True}, {True, True}, {True, True}}},
  TestID -> "ProtoTangentBundle-fibration-everywhere-bundle-on-the-cycle"
]

(* ===== ProtoBundleMorphism ===== *)

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {tangent = ProtoTangentBundle[g, 2], displacement = ProtoDisplacementBundle[g, 2], tangent1 = ProtoTangentBundle[g, 1],
      cotangent = ProtoCotangentBundle[g, 2]},
    {ProtoBundleMorphismQ[tangent, displacement, ProtoBundleMorphism[tangent, displacement]],
      ProtoBundleMorphismQ[tangent, tangent1, ProtoBundleMorphism[tangent, tangent1]],
      ProtoBundleMorphismQ[tangent, displacement, ray |-> {First[ray], ray[[2]]}],
      ProtoBundleMorphismQ[tangent, cotangent, Reverse],
      ProtoBundleMorphismQ[cotangent, tangent, ProtoBundleMorphism[cotangent, tangent]]}],
  {True, True, False, True, True},
  TestID -> "ProtoBundleMorphism-endpoint-truncation-reversal"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {ProtoBundleMorphism[ProtoTangentBundle[g, 2], ProtoTangentBundle[g, 2]], ProtoBundleMorphism[ProtoTangentBundle[g, 2], ProtoDisplacementBundle[g, 1]]}],
  With[{g = GridGraph[{4, 4}]},
    {ProtoBundleMorphism[ProtoTangentBundle[g, 2], ProtoTangentBundle[g, 2]], ProtoBundleMorphism[ProtoTangentBundle[g, 2], ProtoDisplacementBundle[g, 1]]}],
  TestID -> "ProtoBundleMorphism-no-natural-map-stays-unevaluated"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {tangent = ProtoTangentBundle[g, 2]},
    {displacement = ProtoDisplacementBundle[ProtoBaseSpace[tangent], 2]},
    {ProtoBundleMorphismQ[tangent, displacement, ProtoBundleMorphism[tangent, displacement]],
      Head[ProtoBundleMorphism[tangent, ProtoDisplacementBundle[GridGraph[{4, 5}], 2]]]}],
  {True, ProtoBundleMorphism},
  TestID -> "ProtoBundleMorphism-base-equal-not-identical"
]

(* ===== the Prototype example (the item's Acceptance) ===== *)

VerificationTest[
  With[
    {g = GridGraph[{4, 4}]},
    {tangent = ProtoTangentBundle[g, 2], displacement = ProtoDisplacementBundle[g, 2], tangent1 = ProtoTangentBundle[g, 1]},
    {endpoint = ProtoBundleMorphism[tangent, displacement], truncate = ProtoBundleMorphism[tangent, tangent1]},
    {up = ProtoSection @ AssociationMap[p |-> {p, p + 1, p + 2}, {1, 2, 5, 6, 9, 10, 13, 14}]},
    {conn = RandomProtoConnection[displacement, "NextVertexFunction" -> Identity]},
    {ProtoBundleMorphismQ[tangent, displacement, endpoint],
      ProtoBundleMorphismQ[tangent, tangent1, truncate],
      ProtoBundleMorphismQ[tangent, displacement, ray |-> {First @ ray, ray[[2]]}],
      ProtoContinuousSectionQ[tangent, up],
      ProtoContinuousSectionQ[displacement, ProtoSection[endpoint /@ First @ up]],
      VertexCount /@ {ProtoFiber[tangent, 6], ProtoFiber[displacement, 6]},
      IsomorphicGraphQ[ProtoBaseSpace @ ProtoFiberedGraph @ displacement, g],
      conn === {}}],
  {True, True, False, True, True, {10, 6}, True, True},
  TestID -> "ProtoTangentBundle-prototype-acceptance"
]

VerificationTest[
  With[ { graph = CycleGraph[ 8 ] },
    Map[ head |-> With[ { model = head[ graph, 2 ] },
        { literal = ProtoFiberedGraph[ model ], legacy = ProtoFiberedGraph[ model ] },
        { Head[ literal ], Head[ legacy ], ProtoTotalSpace[ literal ] === ProtoTotalSpace[ model ],
          ProtoProjection[ literal ] === ProtoProjection[ model ],
          ProtoBaseSpace[ literal ] === ProtoBaseSpace[ model ],
          ProtoTotalSpace[ legacy ] === ProtoTotalSpace[ literal ] } ],
      { ProtoTangentBundle, ProtoCotangentBundle, ProtoDisplacementBundle } ] ],
  ConstantArray[ { ProtoFiberedGraph, ProtoFiberedGraph, True, True, True, True }, 3 ],
  TestID -> "ProtoTangentBundle-canonical-readers-and-both-literal-materializers"
]

VerificationTest[
  With[ { graph = CycleGraph[ 8 ] },
    Table[ predicate[ head[ graph, 2 ] ],
      { head, { ProtoTangentBundle, ProtoCotangentBundle, ProtoDisplacementBundle } },
      { predicate, { ProtoFiberedGraphQ, ProtoEqualFiberSizesQ, ProtoIsomorphicFibersQ,
          ProtoAtMostOneEdgeLiftQ, ProtoUniqueEdgeLiftingQ, ProtoCoveringQ } } ] ],
  ConstantArray[ True, { 3, 6 } ],
  TestID -> "ProtoTangentBundle-model-predicates-use-canonical-fibered-graphs"
]

EndTestSection[]
