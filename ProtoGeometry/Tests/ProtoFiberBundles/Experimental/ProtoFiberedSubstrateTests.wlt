BeginTestSection["ProtoFiberedSubstrate"]

(* ===== the roster ===== *)

VerificationTest[
  {Keys @ ProtoFiberedSubstrate[], Length /@ Values @ ProtoFiberedSubstrate[], Length @ ProtoFiberedSubstrate[All], DuplicateFreeQ @ ProtoFiberedSubstrate[All]},
  {{"Trivial", "Covering", "Tangent", "Displacement", "NonBundle"}, {2, 3, 4, 4, 2}, 15, True},
  TestID -> "ProtoFiberedSubstrate-roster"
]

VerificationTest[
  {ProtoFiberedSubstrate["CycleDoubleCover"] === ProtoFiberedSubstrate["CycleDoubleCover", "Medium"],
    ProtoFiberedSubstrate["GridTangentBundle"] === ProtoFiberedSubstrate["GridTangentBundle", "Medium"]},
  {True, True},
  TestID -> "ProtoFiberedSubstrate-default-size-is-medium"
]

VerificationTest[
  Head /@ ( ProtoFiberedSubstrate[ #, "Small" ] & /@ ProtoFiberedSubstrate[ All ] ),
  Join[ ConstantArray[ ProtoFiberedGraph, 5 ], ConstantArray[ ProtoTangentBundle, 4 ],
    ConstantArray[ ProtoDisplacementBundle, 4 ], ConstantArray[ ProtoFiberedGraph, 2 ] ],
  TestID -> "ProtoFiberedSubstrate-heads"
]

VerificationTest[
  VertexCount @ ProtoTotalSpace @ ProtoFiberedSubstrate[#, "Small"] & /@ ProtoFiberedSubstrate[All],
  {16, 48, 16, 16, 72, 104, 648, 24, 660, 48, 216, 24, 240, 12, 24},
  TestID -> "ProtoFiberedSubstrate-small-total-vertex-counts"
]

(* ===== the bases ===== *)

VerificationTest[
  {ProtoFiberedSubstrate["GridTangentBundle", "Small"] === ProtoTangentBundle[GridGraph[{4, 4}], 2],
    ProtoFiberedSubstrate["OctahedronDisplacementBundle", "Large"] === ProtoDisplacementBundle[EdgeDelete[CompleteGraph[6], {UndirectedEdge[1, 4], UndirectedEdge[2, 5], UndirectedEdge[3, 6]}], 1],
    VertexList @ First @ ProtoFiberedSubstrate["TriangularTorusDisplacementBundle", "Small"] === VertexList @ TorusTessellation[{6, 6}, "Triangular"]},
  {True, True, True},
  TestID -> "ProtoFiberedSubstrate-bundle-bases"
]

VerificationTest[
  IsomorphicGraphQ @@@ {
    {ProtoBaseSpace @ ProtoFiberedSubstrate["CycleProductBundle", "Small"], CycleGraph[8]},
    {ProtoBaseSpace @ ProtoFiberedSubstrate["GridProductBundle", "Small"], GridGraph[{4, 4}]},
    {ProtoBaseSpace @ ProtoFiberedSubstrate["TriangularTorusDoubleCover", "Small"], TorusTessellation[{6, 6}, "Triangular"]},
    {ProtoBaseSpace @ ProtoFiberedSubstrate["BranchedGridFibration", "Small"], GridGraph[{4, 4}]}},
  {True, True, True, True},
  TestID -> "ProtoFiberedSubstrate-literal-bases"
]

VerificationTest[
  {IsomorphicGraphQ[ProtoBaseSpace @ ProtoFiberedSubstrate["MoebiusLadderCover", 5], CycleGraph[5]],
    ProtoFiberedSubstrate["SphereMeshTangentBundle", 0.5] === ProtoFiberedSubstrate["SphereMeshTangentBundle", "Small"]},
  {True, True},
  TestID -> "ProtoFiberedSubstrate-raw-size"
]

(* ===== the total graphs: the twist is visible in the total graph ===== *)

VerificationTest[
  {IsomorphicGraphQ[ProtoTotalSpace @ ProtoFiberedSubstrate["CycleDoubleCover", "Small"], CycleGraph[16]],
    IsomorphicGraphQ[ProtoTotalSpace @ ProtoFiberedSubstrate["MoebiusLadderCover", "Small"], CirculantGraph[16, {1, 8}]],
    IsomorphicGraphQ[ProtoTotalSpace @ ProtoFiberedSubstrate["CycleProductBundle", "Small"], GraphProduct[CycleGraph[8], PathGraph[{1, 2}], "Cartesian"]],
    IsomorphicGraphQ[ProtoTotalSpace @ ProtoFiberedSubstrate["CycleProductBundle", "Small"], ProtoTotalSpace @ ProtoFiberedSubstrate["MoebiusLadderCover", "Small"]],
    IsomorphicGraphQ[ProtoTotalSpace @ ProtoFiberedSubstrate["TriangularTorusDoubleCover", "Small"], TorusTessellation[{12, 6}, "Triangular"]]},
  {True, True, True, False, True},
  TestID -> "ProtoFiberedSubstrate-covers-and-products"
]

VerificationTest[
  Union[Length /@ Values @ GroupBy[Values @ ProtoProjection @ ProtoFiberedSubstrate[#, "Small"], Identity]] & /@ {"BranchedCycleFibration", "BranchedGridFibration"},
  {{1, 2}, {1, 2}},
  TestID -> "ProtoFiberedSubstrate-branched-fiber-sizes"
]

(* ===== the classification ===== *)

VerificationTest[
  Union @ Flatten @ Table[ProtoFibrationQ @ ProtoFiberedSubstrate[name, size], {name, ProtoFiberedSubstrate[All]}, {size, {"Small", "Medium", "Large"}}],
  {True},
  TestID -> "ProtoFiberedSubstrate-every-entry-is-a-fibration",
  TimeConstraint -> 300
]

VerificationTest[
  Union @ Flatten @ Table[ProtoFiberBundleQ @ ProtoFiberedSubstrate[name, size],
    {name, Join[ProtoFiberedSubstrate[]["Trivial"], ProtoFiberedSubstrate[]["Covering"]]}, {size, {"Small", "Medium", "Large"}}],
  {True},
  TestID -> "ProtoFiberedSubstrate-trivial-and-covering-are-bundles"
]

VerificationTest[
  Union @ Flatten @ Table[ProtoFiberBundleQ @ ProtoFiberedSubstrate[name, size], {name, ProtoFiberedSubstrate[]["NonBundle"]}, {size, {"Small", "Medium", "Large"}}],
  {False},
  TestID -> "ProtoFiberedSubstrate-non-bundles"
]

(* Measured: no tangent or displacement entry passes ProtoFiberBundleQ. Over the grid and the sphere mesh the fibers differ; over the
   torus and the octahedron they agree, but a ray has several lifts over a base edge, where ProtoFiberBundleQ asks for exactly one *)

VerificationTest[
  Table[ProtoFiberBundleQ @ ProtoFiberedSubstrate[name, "Small"], {name, Join[ProtoFiberedSubstrate[]["Tangent"], ProtoFiberedSubstrate[]["Displacement"]]}],
  ConstantArray[False, 8],
  TestID -> "ProtoFiberedSubstrate-tangent-and-displacement-are-not-bundles"
]

(* ===== structure and presentation ===== *)

VerificationTest[
  Union[Options[ProtoTotalSpace @ ProtoFiberedSubstrate[#, "Small"], VertexCoordinates] & /@ ProtoFiberedSubstrate[All]],
  {{VertexCoordinates -> Automatic}},
  TestID -> "ProtoFiberedSubstrate-totals-do-not-store-layout"
]

VerificationTest[
  With[{fib = ProtoFiberedSubstrate["CycleDoubleCover", "Small"]},
    {Sort[VertexList[ProtoFiber[fib, 1]]], EdgeCount[ProtoFiber[fib, 1]],
      Lookup[ProtoProjection[fib], Key[{1, 2}]],
      EdgeQ[ProtoTotalSpace[fib], UndirectedEdge[{8, 1}, {1, 2}]],
      EdgeQ[ProtoTotalSpace[fib], UndirectedEdge[{8, 1}, {1, 1}]]}],
  {{{1, 1}, {1, 2}}, 0, 1, True, False},
  TestID -> "ProtoFiberedSubstrate-cover-fibers-and-twist"
]

EndTestSection[]
