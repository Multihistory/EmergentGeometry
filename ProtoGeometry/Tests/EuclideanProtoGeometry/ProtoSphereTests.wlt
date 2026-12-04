BeginTestSection["ProtoSphere"]

(* the band B = { v != c : r <= d(c, v) <= s }; T separates when every path from c to { v : d(c, v) > s } meets T *)
sphereBand[ g_, c_, { r_, s_ } ] := Select[ DeleteCases[ VertexList[ g ], c ], r <= GraphDistance[ g, c, # ] <= s & ]

sphereSeparatesQ[ g_, c_, s_, t_ ] := AllTrue[ VertexComponent[ VertexDelete[ g, t ], c ], GraphDistance[ g, c, # ] <= s & ]

(* the brute-force oracle: the inclusion-minimal members of the subsets of B that separate (and are connected) *)
sphereOracle[ g_, c_, band_, connected_ ] :=
  With[ { admissible = Select[ Subsets[ sphereBand[ g, c, band ] ],
      t |-> ( ! connected || ConnectedGraphQ @ Subgraph[ g, t ] ) && sphereSeparatesQ[ g, c, Last @ band, t ] ] },
    Sort[ Sort /@ Fold[ { minimal, t } |-> If[ AnyTrue[ minimal, SubsetQ[ t, # ] & ], minimal, Append[ minimal, t ] ], { }, admissible ] ] ]

$sphereCases := {
  { GridGraph[ { 5, 5 } ], 13, { { 1, 1 }, { 1, 2 }, { 2, 2 }, { 2, 3 } } },
  { GridGraph[ { 5, 5 } ], 7, { { 1, 2 }, { 2, 3 } } },
  { PetersenGraph[ ], 1, { { 1, 1 }, { 1, 2 }, { 2, 2 } } },
  { ProtoSubstrate[ "SquareMeshGraph", "Small" ], 5, { { 1, 1 }, { 2, 2 } } },
  { IndexGraph @ GraphProduct[ CycleGraph[ 3 ], CycleGraph[ 3 ], "Cartesian" ], 1, { { 1, 1 }, { 1, 2 } } } }

(* ===== The walls: Properties -> {"Separating", "Connected"} ===== *)

VerificationTest[
  Flatten @ Table[ With[ { g = case[[ 1 ]], c = case[[ 2 ]] },
      RandomProtoSphere[ g, c, band, All ] === sphereOracle[ g, c, band, True ] ], { case, $sphereCases }, { band, case[[ 3 ]] } ],
  ConstantArray[ True, 13 ],
  TestID -> "RandomProtoSphere-All-is-every-wall-of-the-band"
]

VerificationTest[
  Flatten @ Table[ With[ { g = case[[ 1 ]], c = case[[ 2 ]] },
      RandomProtoSphere[ g, c, band, All, Properties -> { "Separating" } ] === sphereOracle[ g, c, band, False ] ],
    { case, $sphereCases }, { band, case[[ 3 ]] } ],
  ConstantArray[ True, 13 ],
  TestID -> "RandomProtoSphere-Separating-All-is-every-minimal-separator"
]

(* the 3 x 3 torus: about 1 the shell of radius 1 is two edges, not connected; the band {1, 2} is everything, so the empty set separates *)
VerificationTest[
  With[ { g = IndexGraph @ GraphProduct[ CycleGraph[ 3 ], CycleGraph[ 3 ], "Cartesian" ] },
    { RandomProtoSphere[ g, 1, 1, All ], RandomProtoSphere[ g, 1, { 1, 2 }, All ], Length @ RandomProtoSphere[ g, 1, 1, All, Properties -> { "Separating" } ] } ],
  { { }, { { } }, 1 },
  TestID -> "RandomProtoSphere-3x3-torus"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { walls = Join[ RandomProtoSphere[ g, 13, { 1, 2 }, All ], RandomProtoSphere[ g, 13, { 2, 3 }, All ] ] },
    AllTrue[ Range[ 30 ], s |-> MemberQ[ walls, RandomProtoSphere[ g, 13, { 1, 2 }, RandomSeeding -> s ] ] &&
      MemberQ[ walls, RandomProtoSphere[ g, 13, { 2, 3 }, RandomSeeding -> s ] ] ] ],
  True,
  TestID -> "RandomProtoSphere-every-greedy-draw-is-a-wall"
]

VerificationTest[
  With[ { g = PetersenGraph[ ], m = ProtoSubstrate[ "SquareMeshGraph", "Small" ] },
    { AllTrue[ RandomProtoSphere[ g, 1, { 1, 2 }, UpTo[ 5 ], RandomSeeding -> 3 ], MemberQ[ sphereOracle[ g, 1, { 1, 2 }, True ], # ] & ],
      AllTrue[ RandomProtoSphere[ m, 5, 2, UpTo[ 5 ], RandomSeeding -> 3 ], MemberQ[ sphereOracle[ m, 5, { 2, 2 }, True ], # ] & ] } ],
  { True, True },
  TestID -> "RandomProtoSphere-greedy-draws-on-Petersen-and-mesh-are-walls"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareGridGraph", "Small" ] },
    { draws = RandomProtoSphere[ g, 45, { 3, 4 }, 4, RandomSeeding -> 1 ] },
    { Length @ draws, DuplicateFreeQ @ draws,
      Sort @ RandomProtoSphere[ GridGraph[ { 5, 5 } ], 13, { 1, 2 }, UpTo[ 100 ], RandomSeeding -> 1 ] === RandomProtoSphere[ GridGraph[ { 5, 5 } ], 13, { 1, 2 }, All ],
      RandomProtoSphere[ GridGraph[ { 5, 5 } ], 13, { 1, 2 }, 5 ] } ],
  { 4, True, True, { } },
  TestID -> "RandomProtoSphere-a-count-gives-distinct-walls"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareGridGraph", "Small" ] },
    { RandomProtoSphere[ g, 45, { 2, 3 }, RandomSeeding -> 7 ] === RandomProtoSphere[ g, 45, { 2, 3 }, RandomSeeding -> 7 ],
      RandomProtoSphere[ g, 45, { 2, 3 }, 3, RandomSeeding -> "a" ] === RandomProtoSphere[ g, 45, { 2, 3 }, 3, RandomSeeding -> "a" ],
      Length @ DeleteDuplicates @ Table[ RandomProtoSphere[ g, 45, { 3, 4 }, RandomSeeding -> s ], { s, 10 } ] > 1 } ],
  { True, True, True },
  TestID -> "RandomProtoSphere-seeded-reproducible-and-varies"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareGridGraph", "Small" ] },
    { wall = RandomProtoSphere[ g, 45, { 2, 3 }, "NextVertexFunction" -> Identity ] },
    { ends = Pick[ wall, VertexDegree[ Subgraph[ g, wall ], # ] & /@ wall, 1 ] },
    { Length @ wall, ConnectedGraphQ @ Subgraph[ g, wall ],
      PathGraphQ @ Subgraph[ g, wall ] && GraphDistance[ g, First @ ends, Last @ ends ] == 2, sphereSeparatesQ[ g, 45, 3, wall ],
      SubsetQ[ sphereBand[ g, 45, { 2, 3 } ], wall ], ProtoMemberQ[ g, ProtoSphere[ 45, { 2, 3 } ], wall ] } ],
  { 15, True, True, True, True, True },
  TestID -> "RandomProtoSphere-Small-grid-band-2-3-is-a-15-vertex-zigzag-loop"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { first = RandomProtoSphere[ g, 6, { 1, 2 }, "NextVertexFunction" -> Identity ] },
    { first === RandomProtoSphere[ g, 6, { 1, 2 }, "NextVertexFunction" -> Identity, RandomSeeding -> 99 ],
      { first } === RandomProtoSphere[ g, 6, { 1, 2 }, 1, "NextVertexFunction" -> Identity ],
      MemberQ[ RandomProtoSphere[ g, 6, { 1, 2 }, All ], first ] } ],
  { True, True, True },
  TestID -> "RandomProtoSphere-Identity-is-deterministic"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], props = Properties -> { "Separating", "Connected" } },
    RandomProtoSphere[ g, 6, { 1, 2 }, All, props ] === RandomProtoSphere[ g, 6, { 1, 2 }, All, props, "NextVertexFunction" -> RandomSample ] ],
  True,
  TestID -> "RandomProtoSphere-All-is-the-class-in-any-order"
]

VerificationTest[
  Table[ With[ { g = ProtoSubstrate[ name, size ] }, { c = First @ GraphCenter[ g ] },
      First @ AbsoluteTiming[ RandomProtoSphere[ g, c, { 3, 4 }, RandomSeeding -> 1 ] ] < 1 ],
    { name, { "SquareGridGraph", "SquareMeshGraph" } }, { size, { "Small", "Medium" } } ],
  { { True, True }, { True, True } },
  TestID -> "RandomProtoSphere-one-draw-is-quick"
]

VerificationTest[
  Length @ RandomProtoSphere[ GridGraph[ { 4, 4 } ], 6, { 1, 2 }, All,
    Properties -> { "Separating" }, "NextVertexFunction" -> ( RandomSample[ #, UpTo[ 1 ] ] & ) ] >= 1,
  True,
  TestID -> "RandomProtoSphere-one-branch-per-node-runs"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "SquareGridGraph", "Small" ] },
    { RandomProtoSphere[ g, 45, 3, RandomSeeding -> 1 ], Length @ RandomProtoSphere[ g, 45, 3, Properties -> { "Separating" }, RandomSeeding -> 1 ] } ],
  { { }, 12 },
  TestID -> "RandomProtoSphere-grid-shell-separates-but-is-no-wall"
]

(* ===== The head: a family read through the exhaustive search ===== *)

(* T is a wall iff it lies in the band, is connected and separates, and no vertex can leave it with both kept *)
sphereWallQ[ g_, c_, band_, t_ ] :=
  With[ { okQ = u |-> ConnectedGraphQ @ Subgraph[ g, u ] && sphereSeparatesQ[ g, c, Last @ band, u ] },
    SubsetQ[ sphereBand[ g, c, band ], t ] && okQ[ t ] && NoneTrue[ t, v |-> okQ[ DeleteCases[ t, v ] ] ] ]

VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { members = RandomProtoSphere[ g, ProtoSphere[ 25, { 2, 3 } ], All ] },
    { Length @ members, AllTrue[ members, t |-> sphereWallQ[ g, 25, { 2, 3 }, t ] ] } ],
  { 12, True },
  TestID -> "ProtoSphere-7x7-members-are-walls"
]

VerificationTest[
  With[ { g = ProtoSubstrate[ "HexagonalTilingGraph", "Small" ] },
    { c = First @ GraphCenter[ g ] },
    { members = RandomProtoSphere[ g, ProtoSphere[ c, { 2, 4 } ], UpTo[ 3 ] ] },
    { Length @ members, AllTrue[ members, t |-> sphereWallQ[ g, c, { 2, 4 }, t ] ] } ],
  { 3, True },
  TestID -> "ProtoSphere-hexagonal-members-are-walls"
]

(* on the thin torus C3 x C12 the band {2, 3} has one piece on each side of the centre, so no connected subset of it separates *)
VerificationTest[
  With[ { g = IndexGraph @ GraphProduct[ CycleGraph[ 3 ], CycleGraph[ 12 ], "Cartesian" ] },
    { RandomProtoSphere[ g, 1, { 2, 3 }, All ], RandomProtoSphere[ g, ProtoSphere[ 1, { 2, 3 } ] ],
      ProtoMeasurement[ g, ProtoSphere[ 1, { 2, 3 } ], { "Cardinality", "VertexDensity" } ] } ],
  { { }, { }, <| "Cardinality" -> 0, "VertexDensity" -> <| |> |> },
  TestID -> "ProtoSphere-wrapped-torus-band-is-empty"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { members = RandomProtoSphere[ g, 13, { 1, 2 }, All ] },
    { ProtoMeasurement[ g, ProtoSphere[ 13, { 1, 2 } ], "Cardinality" ] === Length @ members,
      ProtoMeasurement[ g, ProtoSphere[ 13, { 1, 2 } ], "VertexDensity" ] === KeySort @ Counts @ Catenate @ members,
      Total @ ProtoMeasurement[ g, ProtoSphere[ 13, { 1, 2 } ], "EdgeDensity" ] === Total[ EdgeCount @ Subgraph[ g, # ] & /@ members ],
      ProtoMeasurement[ g, ProtoSphere[ 13, { 1, 2 } ], "CountingMeasure" ] === Length @ Union @ Catenate @ members } ],
  { True, True, True, True },
  TestID -> "ProtoSphere-5x5-family-cardinality-and-densities"
]

VerificationTest[
  Replace[
    With[ { g = GridGraph[ { 5, 5 } ] },
    { Keys @ ProtoMeasurement[ g, ProtoSphere[ 13, { 1, 2 } ], All ],
      ProtoMeasurement[ g, ProtoSphere[ 13, { 1, 2 } ], "Faithful" ] } ],
    HoldPattern[ ProtoMeasurement[ _Graph, _, "Faithful" ] ] :> Missing[ "NotCertified" ], { 0, Infinity } ],
  { { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" },
    Missing[ "NotCertified" ] },
  TestID -> "ProtoSphere-All-seven-properties-not-faithful"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { ProtoMeasurement[ g, ProtoSphere[ 13, { 1, 2 } ], "Graph" ], ProtoMeasurement[ g, ProtoSphere[ 13, { 1, 2 } ], "Length" ] } ],
  { ProtoMeasurement[ GridGraph[ { 5, 5 } ], ProtoSphere[ 13, { 1, 2 } ], "Graph" ],
    ProtoMeasurement[ GridGraph[ { 5, 5 } ], ProtoSphere[ 13, { 1, 2 } ], "Length" ] },
  TestID -> "ProtoSphere-Graph-and-Length-stay-unevaluated"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { BlockRandom[ RandomProtoSphere[ g, ProtoSphere[ 13, { 1, 2 } ], RandomSeeding -> None ], RandomSeeding -> 1 ] ===
        BlockRandom[ RandomProtoSphere[ g, 13, { 1, 2 }, RandomSeeding -> None ], RandomSeeding -> 1 ],
      RandomProtoSphere[ g, ProtoSphere[ 13, { 1, 2 } ], All, RandomSeeding -> None ] === RandomProtoSphere[ g, 13, { 1, 2 }, All, RandomSeeding -> None ],
      SubsetQ[ RandomProtoSphere[ g, 13, { 1, 2 }, All, RandomSeeding -> None ], BlockRandom[ RandomProtoSphere[ g, ProtoSphere[ 13, { 1, 2 } ], 3, RandomSeeding -> None ], RandomSeeding -> 1 ] ],
      Sort @ RandomProtoSphere[ g, ProtoSphere[ 13, { 1, 2 } ], All, "NextVertexFunction" -> Identity, RandomSeeding -> None ] ===
        Sort @ RandomProtoSphere[ g, 13, { 1, 2 }, All, RandomSeeding -> None ] } ],
  { True, True, True, True },
  TestID -> "ProtoSphere-representative-translates-the-sampler-options"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    RandomProtoSphere[ g, 13, 2, All, Properties -> { } ] === { Keys @ ProtoMeasurement[ g, ProtoShell[ 13, 2 ], "VertexDensity" ] } ],
  True,
  TestID -> "RandomProtoSphere-without-Properties-is-the-level-set"
]

VerificationTest[
  Head @ ProtoSubstrateHighlight[ GridGraph[ { 5, 5 } ], { ProtoSphere[ 13, { 1, 2 } ], RandomProtoSphere[ GridGraph[ { 5, 5 } ], ProtoSphere[ 13, { 1, 2 } ] ] } ],
  Graph,
  TestID -> "ProtoSphere-draws"
]

(* the members of a sphere are its walls; the whole band separates but is not minimal, a disconnected separator is no member *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { AllTrue[ RandomProtoSphere[ g, ProtoSphere[ 13, { 1, 2 } ], All ], ProtoMemberQ[ g, ProtoSphere[ 13, { 1, 2 } ], # ] & ],
      ProtoMemberQ[ g, ProtoSphere[ 13, { 1, 2 } ], Reverse @ { 8, 9, 12, 14, 17, 18, 19 } ],
      ProtoMemberQ[ g, ProtoSphere[ 13, { 1, 2 } ], Keys @ ProtoMeasurement[ g, ProtoShell[ 13, { 1, 2 } ], "VertexDensity" ] ],
      ProtoMemberQ[ g, ProtoSphere[ 13, 1 ], { 8, 12, 14, 18 } ] } ],
  { True, True, False, False },
  TestID -> "ProtoMemberQ-sphere-members-are-its-walls"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort @ Select[ Subsets[ sphereBand[ g, 13, { 1, 2 } ], { 6, 8 } ], ProtoMemberQ[ g, ProtoSphere[ 13, { 1, 2 } ], # ] & ] ===
      Sort @ Select[ RandomProtoSphere[ g, 13, { 1, 2 }, All ], 6 <= Length[ # ] <= 8 & ] ],
  True,
  TestID -> "ProtoMemberQ-sphere-agrees-with-the-family"
]

EndTestSection[]
