BeginTestSection["ArcheTube"]

(* ===== ArcheTube ===== *)

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    Table[ ArcheMeasurement[g, ArcheTube[13, s], "VertexDensity"] === ArcheMeasurement[g, ArcheBall[13, s], "VertexDensity"], { s, 0, 4 } ] ],
  ConstantArray[True, 5],
  TestID -> "ArcheTube-of-a-vertex-is-the-ball"
]

VerificationTest[
  With[ { g = GridGraph[{7, 7}], core = {9, 10, 11} },
    Table[ Keys @ ArcheMeasurement[ g, ArcheTube[core, {s, s}], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheShell[core, s], "VertexDensity" ], { s, 0, 4 } ] ],
  ConstantArray[True, 5],
  TestID -> "ArcheTube-band-r-r-is-the-shell"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ArcheMeasurement[ g, ArcheTube[{1, 2, 3}, 1], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheTube[{1, 2, 3}, {1, 2}], "VertexDensity" ] } ],
  { {1, 2, 3, 4, 6, 7, 8}, {4, 5, 6, 7, 8, 9, 11, 12, 13} },
  TestID -> "ArcheTube-of-a-vertex-list-and-its-band"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ArcheMeasurement[ g, ArcheTube[<| 1 -> 2, 25 -> 1 |>, 1], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheTube[RandomArcheSegment[g, 1, 3], 1], "VertexDensity" ] } ],
  { {1, 2, 6, 20, 24, 25}, {1, 2, 3, 4, 6, 7, 8} },
  TestID -> "ArcheTube-of-a-density-and-of-a-walk"
]

(* the tube of a segment head is the tube of the metric interval I(p, q) *)
VerificationTest[
  Table[
    With[ { g = ArcheSubstrate[name, "Small"] },
      { p = First @ GraphCenter[g] },
      { q = SelectFirst[ VertexList[g], v |-> GraphDistance[g, p, v] == 3 && Length @ RandomArcheSegment[g, p, v, All] > 1 ] },
      { near = Min /@ Transpose[ GraphDistance[g, #] & /@ MetricInterval[g, p, q] ] },
      Table[ ArcheMeasurement[g, ArcheTube[ArcheSegment[p, q], s], "CountingMeasure"], { s, 0, 3 } ] ===
        Table[ Count[ near, d_ /; d <= s ], { s, 0, 3 } ] ],
    { name, { "SquareTilingGraph", "TriangularTilingGraph" } } ],
  { True, True },
  TestID -> "ArcheTube-of-a-segment-counts-the-neighbourhood-of-the-interval"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ArcheMeasurement[ g, ArcheTube[{}, 2], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheTube[{1, 2}, {3, 2}], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheTube[1, {9, 10}], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheTube[1, Infinity], "VertexDensity" ] } ],
  { {}, {}, {}, Range[25] },
  TestID -> "ArcheTube-empty-core-reversed-band-past-eccentricity"
]

VerificationTest[
  Keys @ ArcheMeasurement[GridGraph[{5, 5}], ArcheTube[{12, 13, 14}, 1], All],
  { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" },
  TestID -> "ArcheTube-All-seven-properties"
]

VerificationTest[
  With[ { g = PathGraph[Range[7]] },
    { ArcheMeasurement[g, ArcheTube[{3, 4}, 1], { "VertexDensity", "EdgeDensity", "Cardinality", "Faithful", "CountingMeasure", "RiemannianMeasure" }],
      ArcheMeasurement[g, ArcheTube[{3, 4}, 1], "Length"] } ],
  { <| "VertexDensity" -> <| 2 -> 1, 3 -> 1, 4 -> 1, 5 -> 1 |>,
       "EdgeDensity" -> <| UndirectedEdge[2, 3] -> 1, UndirectedEdge[3, 4] -> 1, UndirectedEdge[4, 5] -> 1 |>,
       "Cardinality" -> 1, "Faithful" -> True, "CountingMeasure" -> 4, "RiemannianMeasure" -> 2 |>,
    ArcheMeasurement[PathGraph[Range[7]], ArcheTube[{3, 4}, 1], "Length"] },
  TestID -> "ArcheTube-small-clauses-and-no-Length"
]



VerificationTest[
  With[ { g = GridGraph[{9, 9}] },
    Table[ Keys @ ArcheMeasurement[ g, ArcheTube[c, p], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheTube[c, p, Method -> "Balls"], "VertexDensity" ],
      { c, { 41, {1, 2, 3}, <| 1 -> 2, 81 -> 1 |>, ArcheSegment[1, 41], RandomArcheSegment[g, 1, 41], {} } },
      { p, { 0, 1, 3, {1, 2}, {2, 2}, {3, 1}, Infinity } } ] ],
  ConstantArray[True, { 6, 7 }],
  TestID -> "ArcheTube-Balls-is-the-default-method"
]

(* a profile along the core is the union of the balls B(a_i, r_i); a list and a function of the position say the same *)
VerificationTest[
  With[ { g = GridGraph[{7, 7}], axis = {9, 10, 11, 12, 13} },
    { Keys @ ArcheMeasurement[ g, ArcheTube[axis, {0, 1, 2, 1, 0}], "VertexDensity" ] ===
        Union @@ MapThread[ Keys @ ArcheMeasurement[ g, ArcheBall[#1, #2], "VertexDensity" ] &, { axis, {0, 1, 2, 1, 0} } ],
      Keys @ ArcheMeasurement[ g, ArcheTube[axis, Range[0, 4]], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheTube[axis, # - 1 &], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[axis, Range[0, 4]], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[axis, # - 1 &], "VertexDensity" ] } ],
  { True, True, True },
  TestID -> "ArcheTube-profile-is-the-union-of-balls"
]

(* a band profile {r_i, r_i} is the level set min_i ( d(a_i, v) - r_i ) == 0 *)
VerificationTest[
  With[ { g = GridGraph[{7, 7}], axis = {9, 10, 11, 12, 13}, radii = {0, 1, 2, 1, 0} },
    Keys @ ArcheMeasurement[ g, ArcheTube[axis, { #, # } & /@ radii], "VertexDensity" ] ===
      Select[ VertexList @ g, v |-> Min[ MapThread[ GraphDistance[g, #1, v] - #2 &, { axis, radii } ] ] == 0 ] ],
  True,
  TestID -> "ArcheTube-band-profile-is-the-level-set"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    Head /@ { ArcheMeasurement[g, ArcheTube[<| 1 -> 1 |>, 1, Method -> "Sliced"], "VertexDensity"],
      ArcheMeasurement[g, ArcheTube[ArcheSegment[1, 5], 1, Method -> "Sliced"], "VertexDensity"],
      ArcheMeasurement[g, ArcheTube[{1, 2}, 1, Method -> "Rounded"], "VertexDensity"] } ],
  { ArcheMeasurement, ArcheMeasurement, ArcheMeasurement },
  TestID -> "ArcheTube-Sliced-needs-a-walk-and-an-unknown-method-stays-unevaluated"
]

(* ===== ArcheCylinder ===== *)

(* Along a row of the square grid the sliced cylinder is the rectangle of half-width r over the axis, with flat ends; the balls method adds
   the rounded ends.  The axis is prolonged straight on, so the end slices are full rows *)
VerificationTest[
  With[ { g = GridGraph[{9, 9}], at = { x, y } |-> 9 ( x - 1 ) + y },
    { axis = at[5, #] & /@ Range[3, 7] },
    { Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, 2], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, 2, Method -> "Balls"], "VertexDensity" ] } ===
      { Sort @ Flatten @ Table[ at[x, y], { x, 3, 7 }, { y, 3, 7 } ],
        Select[ VertexList @ g, v |-> Min[ GraphDistance[g, #, v] & /@ axis ] <= 2 ] } ],
  True,
  TestID -> "ArcheCylinder-grid-row-flat-and-rounded-ends"
]

(* on a path graph the perpendicular slab of an axis vertex is the vertex itself *)
VerificationTest[
  With[ { g = PathGraph[Range[9]], axis = {3, 4, 5, 6, 7} },
    { Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, 0], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, 1], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, {1, 2}], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, 1, Method -> "Balls"], "VertexDensity" ] } ],
  { {3, 4, 5, 6, 7}, {3, 4, 5, 6, 7}, {}, {2, 3, 4, 5, 6, 7, 8} },
  TestID -> "ArcheCylinder-PathGraph-is-the-axis"
]

(* a closed axis has no ends, so the slicing cuts nothing and a constant radius gives the tube *)
VerificationTest[
  With[ { g = GridGraph[{9, 9}], at = { x, y } |-> 9 ( x - 1 ) + y },
    { loop = at @@@ Join[ Table[ {3, y}, { y, 3, 6 } ], Table[ {x, 7}, { x, 3, 6 } ], Table[ {7, y}, { y, 7, 4, -1 } ],
        Table[ {x, 3}, { x, 7, 3, -1 } ] ] },
    Table[ Keys @ ArcheMeasurement[ g, ArcheCylinder[loop, r], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheTube[loop, r], "VertexDensity" ], { r, 0, 3 } ] ],
  ConstantArray[True, 4],
  TestID -> "ArcheCylinder-closed-axis-has-no-ends"
]

VerificationTest[
  With[ { g = GridGraph[{6, 6}], axis = {1, 2, 3, 4, 5, 6} },
    Table[
      { ArcheMeasurement[g, ArcheCylinder[axis, r, Method -> "Balls"], All] === ArcheMeasurement[g, ArcheTube[axis, r], All],
        Keys @ ArcheMeasurement[ g, ArcheCylinder[{15}, r], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheBall[15, r], "VertexDensity" ],
        Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, {1, r}], "VertexDensity" ] ===
          Complement[ Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, r], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, 0], "VertexDensity" ] ] },
      { r, 1, 3 } ] ],
  ConstantArray[True, { 3, 3 }],
  TestID -> "ArcheCylinder-balls-method-one-vertex-axis-and-band"
]

(* ===== ArcheCone ===== *)

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ArcheMeasurement[ g, ArcheCone[{1, 2, 3, 4, 5}, 0], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheCone[{21, 17, 13, 9, 5}, 0], "VertexDensity" ] } ],
  { {1, 2, 3, 4, 5}, {5, 9, 13, 17, 21} },
  TestID -> "ArcheCone-slope-0-is-the-axis"
]

(* the row of axis vertex i holds 2 (i - 1) + 1 vertices, the base row included *)
VerificationTest[
  With[ { g = GridGraph[{11, 11}] },
    KeySort @ Counts[ Mod[ Keys @ ArcheMeasurement[ g, ArcheCone[11 * 5 + Range[2, 7], 1], "VertexDensity" ] - 1, 11 ] + 1 ] ],
  <| 2 -> 1, 3 -> 3, 4 -> 5, 5 -> 7, 6 -> 9, 7 -> 11 |>,
  TestID -> "ArcheCone-slices-grow-by-the-slope"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}], axis = {6, 7, 8, 9, 10} },
    { Keys @ ArcheMeasurement[ g, ArcheCone[axis, 1], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[axis, Range[0, 4]], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheCone[Reverse @ axis, 1], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[axis, Range[4, 0, -1]], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheCone[axis, 1, Method -> "Balls"], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheTube[axis, Range[0, 4]], "VertexDensity" ] } ],
  { True, True, True },
  TestID -> "ArcheCone-is-the-linear-profile-either-apex"
]

(* d(v, a_i) <= slope (i - 1): radii 0, 0, 1, 1, 2 at slope 1/2; sliced on a path, the axis *)
VerificationTest[
  With[ { g = PathGraph[Range[9]] },
    { Keys @ ArcheMeasurement[ g, ArcheCone[{1, 2, 3, 4, 5}, 1/2], "VertexDensity" ], Keys @ ArcheMeasurement[ g, ArcheCone[{1, 2, 3, 4, 5}, 1/2, Method -> "Balls"], "VertexDensity" ],
      Keys @ ArcheMeasurement[ g, ArcheCone[{5, 6, 7, 8, 9}, 1/2, Method -> "Balls"], "VertexDensity" ] } ],
  { {1, 2, 3, 4, 5}, {1, 2, 3, 4, 5, 6, 7}, {5, 6, 7, 8, 9} },
  TestID -> "ArcheCone-half-slope-on-a-path"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    { Keys @ ArcheMeasurement[g, ArcheCone[{1, 2, 3}, 1], All], ArcheMeasurement[g, ArcheCone[{}, 1], "CountingMeasure"] } ],
  { { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph", "CountingMeasure", "RiemannianMeasure" }, 0 },
  TestID -> "ArcheCone-All-seven-properties-and-the-empty-axis"
]

(* ===== ArcheSolidOfRevolution ===== *)

VerificationTest[
  With[ { g = GridGraph[{7, 7}], axis = {9, 10, 11, 12, 13} },
    Table[ Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[axis, r], "VertexDensity" ] === Keys @ ArcheMeasurement[ g, ArcheCylinder[axis, r], "VertexDensity" ],
      { r, { 0, 1, 2, {1, 2}, {2, 2} } } ] ],
  ConstantArray[True, 5],
  TestID -> "ArcheSolidOfRevolution-constant-profile-is-the-cylinder"
]

(* the profile is read at the foot of the perpendicular, so a jump is a sharp step; the balls spread it to the neighbouring rows *)
VerificationTest[
  With[ { g = GridGraph[{11, 11}], axis = 11 * 5 + Range[2, 8], profile = {1, 1, 1, 3, 1, 1, 1} },
    KeySort @ Counts[ Mod[ ( Keys @ ArcheMeasurement[ g, #, "VertexDensity" ] ) - 1, 11 ] + 1 ] & /@
      { ArcheSolidOfRevolution[axis, profile], ArcheSolidOfRevolution[axis, profile, Method -> "Balls"] } ],
  { <| 2 -> 3, 3 -> 3, 4 -> 3, 5 -> 7, 6 -> 3, 7 -> 3, 8 -> 3 |>, <| 1 -> 1, 2 -> 3, 3 -> 3, 4 -> 5, 5 -> 7, 6 -> 5, 7 -> 3, 8 -> 3, 9 -> 1 |> },
  TestID -> "ArcheSolidOfRevolution-profile-read-at-the-foot"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}], axis = {1, 2, 3, 4, 5}, profile = {0, 1, 2, 1, 0} },
    { solid = Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[axis, profile], "VertexDensity" ] },
    { SubsetQ[ solid, Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[axis, { #, # } & /@ profile], "VertexDensity" ] ],
      solid === Union @@ Table[
        Keys @ ArcheMeasurement[ g, ArcheSolidOfRevolution[axis, { #, # } & /@ ( Min[ #, k ] & /@ profile )], "VertexDensity" ], { k, 0, 2 } ] } ],
  { True, True },
  TestID -> "ArcheSolidOfRevolution-solid-is-the-union-of-its-surfaces"
]

VerificationTest[
  { Keys @ ArcheMeasurement[ PetersenGraph[], ArcheSolidOfRevolution[{1}, {2, 2}], "VertexDensity" ] === Keys @ ArcheMeasurement[ PetersenGraph[], ArcheShell[1, 2], "VertexDensity" ],
    Keys @ ArcheMeasurement[ PathGraph[Range[5]], ArcheSolidOfRevolution[{3}, 100], "VertexDensity" ],
    Keys @ ArcheMeasurement[ PathGraph[Range[5]], ArcheSolidOfRevolution[{3}, {100, 100}], "VertexDensity" ] },
  { True, {1, 2, 3, 4, 5}, {} },
  TestID -> "ArcheSolidOfRevolution-one-vertex-axis-and-past-the-diameter"
]

(* ===== the solids together ===== *)

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    Table[ { ArcheMemberQ[g, s, ( Keys @ ArcheMeasurement[ g, s, "VertexDensity" ] )], ArcheMemberQ[g, s, {1, 2}] },
      { s, { ArcheTube[{1, 2}, 1], ArcheCylinder[{6, 7, 8}, 1], ArcheCone[{6, 7, 8}, 1], ArcheSolidOfRevolution[{6, 7, 8}, {1, 2, 1}] } } ] ],
  ConstantArray[{ True, False }, 4],
  TestID -> "ArcheMemberQ-on-the-solids"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    Head @ ArcheSubstrateHighlight[g, { ArcheTube[ArcheSegment[1, 13], 1], ArcheCylinder[{1, 2, 3}, 1], ArcheCone[{21, 22, 23, 24, 25}, 1],
      ArcheSolidOfRevolution[{11, 12, 13}, {1, 2, 1}] }] ],
  Graph,
  TestID -> "ArcheTube-ArcheCylinder-ArcheCone-ArcheSolidOfRevolution-draw"
]

VerificationTest[
  With[ { g = GridGraph[{5, 5}] },
    ArcheMeasurement[g, { ArcheTube[13, 1], ArcheCylinder[{1, 2}, 1], ArcheCone[{1, 2, 3}, 1] }, #] & /@
      { "CountingMeasure", "RiemannianMeasure" } ],
  { { 5, 4, 6 }, { 1, 1, 1 } },
  TestID -> "ArcheTube-ArcheCylinder-ArcheCone-measures-in-one-call"
]

VerificationTest[
  With[ { g = GridGraph[{4, 4}] },
    Map[ inst |-> inst[[ 1 ]][ t ],
      RandomArcheSceneInstance[ ArcheScene[ { t }, { t == # } ], g, All ] & /@
        { ArcheTube[{1, 2}, 1], ArcheCylinder[{1, 2}, 1], ArcheCone[{1, 2}, 1], ArcheSolidOfRevolution[{5, 6, 7, 8}, {0, 1, 1, 0}] }, { 2 } ] ],
  { { {1, 2, 3, 5, 6} }, { {1, 2, 5, 6} }, { {1, 2, 6} }, { {2, 3, 5, 6, 7, 8, 10, 11} } },
  TestID -> "ArcheTube-ArcheCylinder-ArcheCone-ArcheSolidOfRevolution-are-scene-constructors"
]



VerificationTest[
  With[ { graph = PathGraph[ { { 1, 0 }, { 2, 0 }, { 3, 0 } } ] },
    Keys @ ArcheMeasurement[ graph, ArcheTube[ { 2, 0 }, 1 ], "VertexDensity" ] ],
  { { 1, 0 }, { 2, 0 }, { 3, 0 } },
  TestID -> "tube-support-preserves-list-valued-vertex-labels"
]

VerificationTest[
  Keys @ ArcheMeasurement[ PathGraph[ Range[ 3 ] ], ArcheTube[ 2, { 10, 10 } ], "VertexDensity" ],
  {},
  TestID -> "empty-tube-support"
]

EndTestSection[]
