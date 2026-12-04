BeginTestSection["ArcheShell"]

VerificationTest[
  ArcheMeasurement[GridGraph[{5, 5}], ArcheShell[13, 2], "VertexDensity"],
  <| 3 -> 1, 7 -> 1, 9 -> 1, 11 -> 1, 15 -> 1, 17 -> 1, 19 -> 1, 23 -> 1 |>,
  TestID -> "ArcheShell-level-set-r2"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ArcheMeasurement[ g, ArcheShell[13, {1, 2}], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheShell[13, {0, 0}], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheShell[13, {3, 2}], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheShell[13, 9], "VertexDensity" ] } ],
  { {3, 7, 8, 9, 11, 12, 14, 15, 17, 18, 19, 23}, {13}, {}, {} },
  TestID -> "ArcheShell-band-point-reversed-past-eccentricity"
]

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[Range[7]], ArcheShell[{1, 7}, 1], "VertexDensity" ],
  {2, 6},
  TestID -> "ArcheShell-of-a-vertex-set-is-a-level-set-of-the-set-distance"
]

VerificationTest[
  Keys @ ArcheMeasurement[GridGraph[{5, 5}], ArcheShell[13, 2], All],
  { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" },
  TestID -> "ArcheShell-All-seven-properties"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { ArcheMeasurement[g, ArcheShell[13, {1, 2}], "EdgeDensity"], ArcheMeasurement[g, ArcheShell[13, 2], { "Cardinality", "Faithful" }] } ],
  { <| UndirectedEdge[3, 8] -> 1, UndirectedEdge[7, 8] -> 1, UndirectedEdge[7, 12] -> 1, UndirectedEdge[8, 9] -> 1, UndirectedEdge[9, 14] -> 1,
       UndirectedEdge[11, 12] -> 1, UndirectedEdge[12, 17] -> 1, UndirectedEdge[14, 15] -> 1, UndirectedEdge[14, 19] -> 1,
       UndirectedEdge[17, 18] -> 1, UndirectedEdge[18, 19] -> 1, UndirectedEdge[18, 23] -> 1 |>,
    <| "Cardinality" -> 1, "Faithful" -> True |> },
  TestID -> "ArcheShell-edges-of-the-induced-subgraph"
]

(* |S_r| = 4r on the square grid away from the rim *)
VerificationTest[
  With[ { g = GridGraph[{11, 11}] },
    ArcheMeasurement[g, ArcheShell[61, #], "CountingMeasure"] & /@ Range[1, 5] ],
  4 Range[1, 5],
  TestID -> "ArcheShell-square-grid-counting-measure-4r"
]

(* the counting measure of the shells is the histogram of the distances from the centre *)
VerificationTest[
  Table[
    With[ { g = ArcheSubstrate[name, "Small"] },
      { c = First @ GraphCenter[g] },
      { profile = Values @ KeySort @ Counts @ GraphDistance[g, c] },
      ArcheMeasurement[g, ArcheShell[c, #], "CountingMeasure"] & /@ Range[0, Length[profile] - 1] === profile ],
    { name, { "SquareTilingGraph", "TriangularTilingGraph" } } ],
  { True, True },
  TestID -> "ArcheShell-counting-measure-is-the-distance-histogram"
]

(* every vertex of a shell S_r touches B_(r-1) or the far side, so its Riemannian measure is 0; a band {r - 1, r + 1}
   keeps its middle shell *)
VerificationTest[
  With[ { g = GridGraph[{9, 9}] },
    { Table[ArcheMeasurement[g, ArcheShell[41, r], "RiemannianMeasure"], { r, 0, 8 }],
      ArcheMeasurement[g, ArcheShell[41, {1, 3}], "RiemannianMeasure"] } ],
  { ConstantArray[0, 9], 8 },
  TestID -> "ArcheShell-Riemannian-measure-of-a-shell-is-zero"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ArcheMeasurement[ g, ArcheShell[ 13, 2 ], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheShell[ 13, {1, 2} ], "VertexDensity" ] } ===
      { Keys @ ArcheMeasurement[ g, ArcheShell[13, 2], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheShell[13, {1, 2}], "VertexDensity" ] } ],
  True,
  TestID -> "ArcheShell-is-the-level-set"
]

VerificationTest[
  Head @ ArcheSubstrateHighlight[GridGraph[{5, 5}], { ArcheShell[13, {1, 2}] }],
  Graph,
  TestID -> "ArcheShell-draws"
]

(* the one member of a shell or a band is its vertex set *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ArcheMemberQ[ g, ArcheShell[ 5, 1 ], { 8, 6, 4, 2 } ], ArcheMemberQ[ g, ArcheShell[ 5, 1 ], { 2, 4 } ],
      ArcheMemberQ[ g, ArcheShell[ 1, { 1, 2 } ], { 2, 3, 4, 5, 7 } ] } ],
  { True, False, True },
  TestID -> "ArcheMemberQ-shell-member-is-its-vertex-set"
]

EndTestSection[]
