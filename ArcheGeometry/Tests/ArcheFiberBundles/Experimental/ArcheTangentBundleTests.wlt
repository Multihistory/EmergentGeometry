BeginTestSection["ArcheTangentBundle"]

(* The numbers are those of the InfraFibrations Prototype (2026-10-03), on GridGraph[{4, 4}] at scale 2 *)

(* ===== the heads ===== *)

VerificationTest[
  {ArcheTangentBundle[x, 2], ArcheCotangentBundle[x, 2], ArcheDisplacementBundle[x, 2]},
  {ArcheTangentBundle[x, 2], ArcheCotangentBundle[x, 2], ArcheDisplacementBundle[x, 2]},
  TestID -> "InfraTangentBundle-heads-are-inert"
]

VerificationTest[
  {ArcheTotalSpace[ArcheTangentBundle[GridGraph[{4, 4}], 0]], ArcheProjection[ArcheDisplacementBundle[foo, 2]]},
  {ArcheTotalSpace[ArcheTangentBundle[GridGraph[{4, 4}], 0]], ArcheProjection[ArcheDisplacementBundle[foo, 2]]},
  TestID -> "InfraTangentBundle-scale-zero-and-non-graph-stay-unevaluated"
]

(* ===== ArcheRays ===== *)

VerificationTest[
  ArcheRays[GridGraph[{4, 4}], 6, 2],
  {{6, 2, 1}, {6, 2, 3}, {6, 5, 1}, {6, 5, 9}, {6, 7, 3}, {6, 7, 8}, {6, 7, 11}, {6, 10, 9}, {6, 10, 11}, {6, 10, 14}},
  TestID -> "InfraRays-grid-interior"
]

VerificationTest[
  {ArcheRays[GridGraph[{4, 4}], 6, 0], Length[ArcheRays[GridGraph[{4, 4}], 1, 3]], ArcheRays[CycleGraph[6], 1, 3]},
  {{{6}}, 8, {{1, 2, 3, 4}, {1, 6, 5, 4}}},
  TestID -> "InfraRays-scale-zero-corner-and-cycle"
]

VerificationTest[
  ArcheRays[PathGraph[{{0, 0}, {1, 0}, {2, 0}}], {0, 0}, 2],
  {{{0, 0}, {1, 0}, {2, 0}}},
  TestID -> "InfraRays-tuple-vertices-are-literal"
]

(* ===== the total graphs ===== *)

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {VertexCount[#], EdgeCount[#]} & /@ (ArcheTotalSpace /@ {ArcheTangentBundle[g, 2], ArcheDisplacementBundle[g, 2], ArcheCotangentBundle[g, 2]})],
  {{104, 520}, {68, 220}, {104, 520}},
  TestID -> "InfraTangentBundle-grid-counts"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {VertexCount /@ {ArcheFiber[ArcheTangentBundle[g, 2], 6], ArcheFiber[ArcheDisplacementBundle[g, 2], 6]},
      EdgeCount[ArcheFiber[ArcheTangentBundle[g, 2], 6]]}],
  {{10, 6}, 0},
  TestID -> "InfraTangentBundle-fiber-over-6-ten-rays-six-endpoints-no-edges"
]

(* the vertexwise rule: {6, 5, 1} and {6, 2, 1} share both ends, but 5 and 2 are not adjacent *)
VerificationTest[
  With[{total = ArcheTotalSpace[ArcheTangentBundle[GridGraph[{4, 4}], 2]]},
    {EdgeQ[total, UndirectedEdge[{6, 5, 1}, {6, 2, 1}]], EdgeQ[total, UndirectedEdge[{6, 5, 1}, {7, 6, 2}]]}],
  {False, True},
  TestID -> "InfraTangentBundle-vertexwise-adjacency"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {Lookup[ArcheProjection[ArcheTangentBundle[g, 2]], Key[{6, 5, 1}]],
      Lookup[ArcheProjection[ArcheCotangentBundle[g, 2]], Key[{1, 5, 6}]],
      Lookup[ArcheProjection[ArcheDisplacementBundle[g, 2]], Key[{6, 1}]]}],
  {6, 6, 6},
  TestID -> "InfraTangentBundle-projections-first-last-first"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {fib = ArcheDisplacementBundle[g, 2]},
    {Head[ArcheFiberedGraph[fib]], ArcheTotalSpace[ArcheFiberedGraph[fib]] === ArcheTotalSpace[fib],
      ArcheProjection[ArcheFiberedGraph[fib]] === ArcheProjection[fib],
      IsomorphicGraphQ[ArcheBaseSpace[ArcheFiberedGraph[fib]], g], IsomorphicGraphQ[ArcheBaseSpace[ArcheTangentBundle[g, 2]], g]}],
  {ArcheFiberedGraph, True, True, True, True},
  TestID -> "InfraFiberedGraph-of-a-construction-is-literal"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    Options[ArcheTotalSpace[#], VertexCoordinates] & /@
      {ArcheTangentBundle[g, 2], ArcheDisplacementBundle[g, 2], ArcheCotangentBundle[g, 2]}],
  ConstantArray[{VertexCoordinates -> Automatic}, 3],
  TestID -> "InfraTangentBundle-totals-do-not-store-layout"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {drawn = Graph[g, VertexCoordinates -> Table[{i, (-1)^i}, {i, VertexCount[g]}]]},
    Map[head |-> {ArcheTotalSpace[head[g, 2]] === ArcheTotalSpace[head[drawn, 2]],
        ArcheProjection[head[g, 2]] === ArcheProjection[head[drawn, 2]]},
      {ArcheTangentBundle, ArcheDisplacementBundle, ArcheCotangentBundle}]],
  ConstantArray[{True, True}, 3],
  TestID -> "InfraTangentBundle-structure-is-independent-of-base-layout"
]

VerificationTest[
  Table[With[{fib = head[g, 2]},
      {VertexCount[ArcheTotalSpace[fib]], EdgeCount[ArcheTotalSpace[fib]], ArcheProjection[fib]}],
    {g, {Graph[{}, {}], PathGraph[{1, 2}]}}, {head, {ArcheTangentBundle, ArcheDisplacementBundle, ArcheCotangentBundle}}],
  ConstantArray[{0, 0, <||>}, {2, 3}],
  TestID -> "InfraTangentBundle-empty-ray-and-displacement-sets"
]

VerificationTest[
  Table[{ArcheFibrationQ[head[g, 2]], ArcheFiberBundleQ[head[g, 2]]},
    {g, {GridGraph[{4, 4}], CycleGraph[8]}}, {head, {ArcheTangentBundle, ArcheCotangentBundle, ArcheDisplacementBundle}}],
  {{{True, False}, {True, False}, {True, False}}, {{True, True}, {True, True}, {True, True}}},
  TestID -> "InfraTangentBundle-fibration-everywhere-bundle-on-the-cycle"
]

(* ===== ArcheBundleMorphism ===== *)

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {tangent = ArcheTangentBundle[g, 2], displacement = ArcheDisplacementBundle[g, 2], tangent1 = ArcheTangentBundle[g, 1],
      cotangent = ArcheCotangentBundle[g, 2]},
    {ArcheBundleMorphismQ[tangent, displacement, ArcheBundleMorphism[tangent, displacement]],
      ArcheBundleMorphismQ[tangent, tangent1, ArcheBundleMorphism[tangent, tangent1]],
      ArcheBundleMorphismQ[tangent, displacement, ray |-> {First[ray], ray[[2]]}],
      ArcheBundleMorphismQ[tangent, cotangent, Reverse],
      ArcheBundleMorphismQ[cotangent, tangent, ArcheBundleMorphism[cotangent, tangent]]}],
  {True, True, False, True, True},
  TestID -> "InfraBundleMorphism-endpoint-truncation-reversal"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {ArcheBundleMorphism[ArcheTangentBundle[g, 2], ArcheTangentBundle[g, 2]], ArcheBundleMorphism[ArcheTangentBundle[g, 2], ArcheDisplacementBundle[g, 1]]}],
  With[{g = GridGraph[{4, 4}]},
    {ArcheBundleMorphism[ArcheTangentBundle[g, 2], ArcheTangentBundle[g, 2]], ArcheBundleMorphism[ArcheTangentBundle[g, 2], ArcheDisplacementBundle[g, 1]]}],
  TestID -> "InfraBundleMorphism-no-natural-map-stays-unevaluated"
]

VerificationTest[
  With[{g = GridGraph[{4, 4}]},
    {tangent = ArcheTangentBundle[g, 2]},
    {displacement = ArcheDisplacementBundle[ArcheBaseSpace[tangent], 2]},
    {ArcheBundleMorphismQ[tangent, displacement, ArcheBundleMorphism[tangent, displacement]],
      Head[ArcheBundleMorphism[tangent, ArcheDisplacementBundle[GridGraph[{4, 5}], 2]]]}],
  {True, ArcheBundleMorphism},
  TestID -> "InfraBundleMorphism-base-equal-not-identical"
]

(* ===== the Prototype example (the item's Acceptance) ===== *)

VerificationTest[
  With[
    {g = GridGraph[{4, 4}]},
    {tangent = ArcheTangentBundle[g, 2], displacement = ArcheDisplacementBundle[g, 2], tangent1 = ArcheTangentBundle[g, 1]},
    {endpoint = ArcheBundleMorphism[tangent, displacement], truncate = ArcheBundleMorphism[tangent, tangent1]},
    {up = ArcheSection @ AssociationMap[p |-> {p, p + 1, p + 2}, {1, 2, 5, 6, 9, 10, 13, 14}]},
    {conn = RandomArcheConnection[displacement, "NextVertexFunction" -> Identity]},
    {ArcheBundleMorphismQ[tangent, displacement, endpoint],
      ArcheBundleMorphismQ[tangent, tangent1, truncate],
      ArcheBundleMorphismQ[tangent, displacement, ray |-> {First @ ray, ray[[2]]}],
      ArcheContinuousSectionQ[tangent, up],
      ArcheContinuousSectionQ[displacement, ArcheSection[endpoint /@ First @ up]],
      VertexCount /@ {ArcheFiber[tangent, 6], ArcheFiber[displacement, 6]},
      IsomorphicGraphQ[ArcheBaseSpace @ ArcheFiberedGraph @ displacement, g],
      conn === {}}],
  {True, True, False, True, True, {10, 6}, True, True},
  TestID -> "InfraTangentBundle-prototype-acceptance"
]

VerificationTest[
  With[ { graph = CycleGraph[ 8 ] },
    Map[ head |-> With[ { model = head[ graph, 2 ] },
        { literal = ArcheFiberedGraph[ model ], legacy = ArcheFiberedGraph[ model ] },
        { Head[ literal ], Head[ legacy ], ArcheTotalSpace[ literal ] === ArcheTotalSpace[ model ],
          ArcheProjection[ literal ] === ArcheProjection[ model ],
          ArcheBaseSpace[ literal ] === ArcheBaseSpace[ model ],
          ArcheTotalSpace[ legacy ] === ArcheTotalSpace[ literal ] } ],
      { ArcheTangentBundle, ArcheCotangentBundle, ArcheDisplacementBundle } ] ],
  ConstantArray[ { ArcheFiberedGraph, ArcheFiberedGraph, True, True, True, True }, 3 ],
  TestID -> "InfraTangentBundle-canonical-readers-and-both-literal-materializers"
]

VerificationTest[
  With[ { graph = CycleGraph[ 8 ] },
    Table[ predicate[ head[ graph, 2 ] ],
      { head, { ArcheTangentBundle, ArcheCotangentBundle, ArcheDisplacementBundle } },
      { predicate, { ArcheFiberedGraphQ, ArcheEqualFiberSizesQ, ArcheIsomorphicFibersQ,
          ArcheAtMostOneEdgeLiftQ, ArcheUniqueEdgeLiftingQ, ArcheCoveringQ } } ] ],
  ConstantArray[ True, { 3, 6 } ],
  TestID -> "InfraTangentBundle-model-predicates-use-canonical-fibered-graphs"
]

EndTestSection[]
