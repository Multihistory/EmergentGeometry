BeginTestSection["ArcheFiberedSubstrate"]

(* ===== the roster ===== *)

VerificationTest[
  {Keys @ ArcheFiberedSubstrate[], Length /@ Values @ ArcheFiberedSubstrate[], Length @ ArcheFiberedSubstrate[All], DuplicateFreeQ @ ArcheFiberedSubstrate[All]},
  {{"Trivial", "Covering", "Tangent", "Displacement", "NonBundle"}, {2, 3, 4, 4, 2}, 15, True},
  TestID -> "InfraFiberedSubstrate-roster"
]

VerificationTest[
  {ArcheFiberedSubstrate["CycleDoubleCover"] === ArcheFiberedSubstrate["CycleDoubleCover", "Medium"],
    ArcheFiberedSubstrate["GridTangentBundle"] === ArcheFiberedSubstrate["GridTangentBundle", "Medium"]},
  {True, True},
  TestID -> "InfraFiberedSubstrate-default-size-is-medium"
]

VerificationTest[
  Head /@ ( ArcheFiberedSubstrate[ #, "Small" ] & /@ ArcheFiberedSubstrate[ All ] ),
  Join[ ConstantArray[ ArcheFiberedGraph, 5 ], ConstantArray[ ArcheTangentBundle, 4 ],
    ConstantArray[ ArcheDisplacementBundle, 4 ], ConstantArray[ ArcheFiberedGraph, 2 ] ],
  TestID -> "InfraFiberedSubstrate-heads"
]

VerificationTest[
  VertexCount @ ArcheTotalSpace @ ArcheFiberedSubstrate[#, "Small"] & /@ ArcheFiberedSubstrate[All],
  {16, 48, 16, 16, 72, 104, 648, 24, 660, 48, 216, 24, 240, 12, 24},
  TestID -> "InfraFiberedSubstrate-small-total-vertex-counts"
]

(* ===== the bases ===== *)

VerificationTest[
  {ArcheFiberedSubstrate["GridTangentBundle", "Small"] === ArcheTangentBundle[GridGraph[{4, 4}], 2],
    ArcheFiberedSubstrate["OctahedronDisplacementBundle", "Large"] === ArcheDisplacementBundle[EdgeDelete[CompleteGraph[6], {UndirectedEdge[1, 4], UndirectedEdge[2, 5], UndirectedEdge[3, 6]}], 1],
    VertexList @ First @ ArcheFiberedSubstrate["TriangularTorusDisplacementBundle", "Small"] === VertexList @ TorusTessellation[{6, 6}, "Triangular"]},
  {True, True, True},
  TestID -> "InfraFiberedSubstrate-bundle-bases"
]

VerificationTest[
  IsomorphicGraphQ @@@ {
    {ArcheBaseSpace @ ArcheFiberedSubstrate["CycleProductBundle", "Small"], CycleGraph[8]},
    {ArcheBaseSpace @ ArcheFiberedSubstrate["GridProductBundle", "Small"], GridGraph[{4, 4}]},
    {ArcheBaseSpace @ ArcheFiberedSubstrate["TriangularTorusDoubleCover", "Small"], TorusTessellation[{6, 6}, "Triangular"]},
    {ArcheBaseSpace @ ArcheFiberedSubstrate["BranchedGridFibration", "Small"], GridGraph[{4, 4}]}},
  {True, True, True, True},
  TestID -> "InfraFiberedSubstrate-literal-bases"
]

VerificationTest[
  {IsomorphicGraphQ[ArcheBaseSpace @ ArcheFiberedSubstrate["MoebiusLadderCover", 5], CycleGraph[5]],
    ArcheFiberedSubstrate["SphereMeshTangentBundle", 0.5] === ArcheFiberedSubstrate["SphereMeshTangentBundle", "Small"]},
  {True, True},
  TestID -> "InfraFiberedSubstrate-raw-size"
]

(* ===== the total graphs: the twist is visible in the total graph ===== *)

VerificationTest[
  {IsomorphicGraphQ[ArcheTotalSpace @ ArcheFiberedSubstrate["CycleDoubleCover", "Small"], CycleGraph[16]],
    IsomorphicGraphQ[ArcheTotalSpace @ ArcheFiberedSubstrate["MoebiusLadderCover", "Small"], CirculantGraph[16, {1, 8}]],
    IsomorphicGraphQ[ArcheTotalSpace @ ArcheFiberedSubstrate["CycleProductBundle", "Small"], GraphProduct[CycleGraph[8], PathGraph[{1, 2}], "Cartesian"]],
    IsomorphicGraphQ[ArcheTotalSpace @ ArcheFiberedSubstrate["CycleProductBundle", "Small"], ArcheTotalSpace @ ArcheFiberedSubstrate["MoebiusLadderCover", "Small"]],
    IsomorphicGraphQ[ArcheTotalSpace @ ArcheFiberedSubstrate["TriangularTorusDoubleCover", "Small"], TorusTessellation[{12, 6}, "Triangular"]]},
  {True, True, True, False, True},
  TestID -> "InfraFiberedSubstrate-covers-and-products"
]

VerificationTest[
  Union[Length /@ Values @ GroupBy[Values @ ArcheProjection @ ArcheFiberedSubstrate[#, "Small"], Identity]] & /@ {"BranchedCycleFibration", "BranchedGridFibration"},
  {{1, 2}, {1, 2}},
  TestID -> "InfraFiberedSubstrate-branched-fiber-sizes"
]

(* ===== the classification ===== *)

VerificationTest[
  Union @ Flatten @ Table[ArcheFibrationQ @ ArcheFiberedSubstrate[name, size], {name, ArcheFiberedSubstrate[All]}, {size, {"Small", "Medium", "Large"}}],
  {True},
  TestID -> "InfraFiberedSubstrate-every-entry-is-a-fibration",
  TimeConstraint -> 300
]

VerificationTest[
  Union @ Flatten @ Table[ArcheFiberBundleQ @ ArcheFiberedSubstrate[name, size],
    {name, Join[ArcheFiberedSubstrate[]["Trivial"], ArcheFiberedSubstrate[]["Covering"]]}, {size, {"Small", "Medium", "Large"}}],
  {True},
  TestID -> "InfraFiberedSubstrate-trivial-and-covering-are-bundles"
]

VerificationTest[
  Union @ Flatten @ Table[ArcheFiberBundleQ @ ArcheFiberedSubstrate[name, size], {name, ArcheFiberedSubstrate[]["NonBundle"]}, {size, {"Small", "Medium", "Large"}}],
  {False},
  TestID -> "InfraFiberedSubstrate-non-bundles"
]

(* Measured: no tangent or displacement entry passes ArcheFiberBundleQ. Over the grid and the sphere mesh the fibers differ; over the
   torus and the octahedron they agree, but a ray has several lifts over a base edge, where ArcheFiberBundleQ asks for exactly one *)

VerificationTest[
  Table[ArcheFiberBundleQ @ ArcheFiberedSubstrate[name, "Small"], {name, Join[ArcheFiberedSubstrate[]["Tangent"], ArcheFiberedSubstrate[]["Displacement"]]}],
  ConstantArray[False, 8],
  TestID -> "InfraFiberedSubstrate-tangent-and-displacement-are-not-bundles"
]

(* ===== structure and presentation ===== *)

VerificationTest[
  Union[Options[ArcheTotalSpace @ ArcheFiberedSubstrate[#, "Small"], VertexCoordinates] & /@ ArcheFiberedSubstrate[All]],
  {{VertexCoordinates -> Automatic}},
  TestID -> "InfraFiberedSubstrate-totals-do-not-store-layout"
]

VerificationTest[
  With[{fib = ArcheFiberedSubstrate["CycleDoubleCover", "Small"]},
    {Sort[VertexList[ArcheFiber[fib, 1]]], EdgeCount[ArcheFiber[fib, 1]],
      Lookup[ArcheProjection[fib], Key[{1, 2}]],
      EdgeQ[ArcheTotalSpace[fib], UndirectedEdge[{8, 1}, {1, 2}]],
      EdgeQ[ArcheTotalSpace[fib], UndirectedEdge[{8, 1}, {1, 1}]]}],
  {{{1, 1}, {1, 2}}, 0, 1, True, False},
  TestID -> "InfraFiberedSubstrate-cover-fibers-and-twist"
]

EndTestSection[]
