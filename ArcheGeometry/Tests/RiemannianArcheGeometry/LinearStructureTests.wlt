BeginTestSection["LinearStructure"]

(* ===== ArcheScalarProduct (Alexandrov, k = 0 default) ===== *)

VerificationTest[
  ArcheScalarProduct[PathGraph[Range[5]], 1, 3, 4],
  6,
  TestID -> "ArcheScalarProduct-path-Alexandrov-formula"
]

VerificationTest[
  Table[
    ArcheScalarProduct[PathGraph[Range[5]], 1, k, l] === (k - 1)(l - 1),
    {k, 1, 5}, {l, 1, 5}
  ] // Flatten // Apply[And],
  True,
  TestID -> "ArcheScalarProduct-path-Alexandrov-identity"
]

VerificationTest[
  ArcheScalarProduct[GridGraph[{4, 4}], 1, 2, 5],
  -1,
  TestID -> "ArcheScalarProduct-grid-Alexandrov-not-orthogonal"
]

VerificationTest[
  ArcheScalarProduct[PathGraph[Range[5]], 1, 3, 3],
  GraphDistance[PathGraph[Range[5]], 1, 3]^2,
  TestID -> "ArcheScalarProduct-norm-equals-distance-squared"
]

(* ===== ArcheScalarProduct (Alexandrov, curvature k != 0) ===== *)

(* k = 0 default agrees with explicit "Curvature" -> 0. *)
VerificationTest[
  ArcheScalarProduct[GridGraph[{4, 4}], 1, 2, 5,
    Method -> {"Alexandrov", "Curvature" -> 0}],
  -1,
  TestID -> "ArcheScalarProduct-Alexandrov-curvature-zero-matches-default"
]

(* Generic relation: ArcheComparisonAngle(k) = ArcCos[SP_k / (|u||v|)] for any k. *)
VerificationTest[
  With[ { g = CycleGraph[8], k = 1/4 },
    With[ { spk = ArcheScalarProduct[g, 1, 3, 7,
                    Method -> {"Alexandrov", "Curvature" -> k}],
            angK = ArcheComparisonAngle[ g, {3, 1, 7}, "Curvature" -> k ],
            a = GraphDistance[g, 1, 3], b = GraphDistance[g, 1, 7] },
      Simplify[ ArcCos[ spk / ( a b ) ] - angK ] === 0
    ] ],
  True,
  TestID -> "ArcheScalarProduct-Alexandrov-curvature-recovers-angle"
]

(* ===== ArcheScalarProduct (Parallelogram) ===== *)

VerificationTest[
  ArcheScalarProduct[PathGraph[Range[10]], 5, 7, 6, Method -> "Parallelogram"],
  2,
  TestID -> "ArcheScalarProduct-path-Parallelogram-matches-Alexandrov"
]

VerificationTest[
  Quiet @ ArcheScalarProduct[CycleGraph[6], 1, 2, 3, Method -> "Parallelogram"],
  { },
  TestID -> "ArcheScalarProduct-cycle-Parallelogram-no-negation"
]

VerificationTest[
  ArcheScalarProduct[PathGraph[Range[5]], 1, 2, 5, Method -> "Parallelogram"],
  { },
  TestID -> "ArcheScalarProduct-Parallelogram-no-realisation"
]

(* ===== FindArcheLinearCombination scaling: "Metric" ===== *)

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[10]], 1, {{2, 3}}],
  { 5 },
  TestID -> "FindArcheLinearCombination-scale-metric-integer"
]

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[10]], 1, {{1.7, 3}}, All, "ScaleMethod" -> "Metric"],
  { },
  TestID -> "FindArcheLinearCombination-scale-metric-real-empty"
]

(* ===== FindArcheLinearCombination scaling: "Line" ===== *)

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[10]], 1, {{1.7, 3}}, "ScaleMethod" -> "Line"],
  { 4 },
  TestID -> "FindArcheLinearCombination-scale-line-real"
]

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[10]], 1, {{2, 3}}, "ScaleMethod" -> "Line"],
  { 5 },
  TestID -> "FindArcheLinearCombination-scale-line-integer"
]

(* ===== FindArcheLinearCombination scaling: "Midpoint" ===== *)

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[9]], 1, {{1/2, 5}}, "ScaleMethod" -> "Midpoint"],
  { 3 },
  TestID -> "FindArcheLinearCombination-scale-midpoint-half"
]

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[9]], 1, {{1/4, 5}}, "ScaleMethod" -> "Midpoint"],
  { 2 },
  TestID -> "FindArcheLinearCombination-scale-midpoint-quarter"
]

(* ===== FindArcheLinearCombination scaling: Automatic dispatch ===== *)

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[9]], 1, {{1/2, 5}}],
  { 3 },
  TestID -> "FindArcheLinearCombination-scale-auto-dyadic"
]

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[10]], 1, {{2, 3}}],
  { 5 },
  TestID -> "FindArcheLinearCombination-scale-auto-integer"
]

(* ===== FindArcheLinearCombination sum: "Metric" ===== *)

VerificationTest[
  FindArcheLinearCombination[GridGraph[{4, 4}], 1, {{1, 2}, {1, 5}}],
  { 6 },
  TestID -> "FindArcheLinearCombination-sum-metric-grid-parallelogram"
]

VerificationTest[
  FindArcheLinearCombination[CycleGraph[4], 1, {{1, 2}, {1, 4}}],
  { 3 },
  TestID -> "FindArcheLinearCombination-sum-metric-C4-antipode"
]

VerificationTest[
  Sort[ FindArcheLinearCombination[
    Graph[{1 <-> 2, 1 <-> 3, 2 <-> 4, 2 <-> 5, 3 <-> 6, 3 <-> 7}],
    1, {{1, 2}, {1, 3}}, All
  ] ],
  {},
  TestID -> "FindArcheLinearCombination-sum-tree-no-parallelogram"
]

(* ===== FindArcheLinearCombination sum: "Parallel" ===== *)

VerificationTest[
  MemberQ[
    FindArcheLinearCombination[GridGraph[{4, 4}], 1, {{1, 2}, {1, 5}}, All, "SumMethod" -> "Parallel"],
    6
  ],
  True,
  TestID -> "FindArcheLinearCombination-sum-parallel-grid-includes-corner"
]

(* ===== FindArcheLinearCombination composition / edge cases ===== *)

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[10]], 5, {{-1, 8}}],
  { 2 },
  TestID -> "FindArcheLinearCombination-reflection-by-minus-one"
]

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[5]], 3, {}],
  { 3 },
  TestID -> "FindArcheLinearCombination-empty-terms"
]

VerificationTest[
  FindArcheLinearCombination[PathGraph[Range[5]], 3, {{0, 5}}],
  { 3 },
  TestID -> "FindArcheLinearCombination-zero-coefficient"
]










VerificationTest[
  ArcheScalarProduct[PathGraph[Range[7]], 4, 1, 7],
  -9,
  TestID -> "ArcheScalarProduct-path-straight-recovers-Schoenberg-value"
]

(* (3, 4, 5) Pythagorean triple of graph distances:
   d(1, 4) = 3, d(1, 8) = 4, d(4, 8) = 5 -- Alexandrov SP = (9 + 16 - 25)/2 = 0. *)
VerificationTest[
  ArcheScalarProduct[
    Graph[{1 <-> 2, 2 <-> 3, 3 <-> 4, 1 <-> 5, 5 <-> 6, 6 <-> 7, 7 <-> 8,
           4 <-> 9, 9 <-> 10, 10 <-> 11, 11 <-> 12, 12 <-> 8}],
    1, 4, 8],
  0,
  TestID -> "ArcheScalarProduct-Pythagorean-right-angle"
]

(* ArcCos[SP / (|u||v|)] recovers the ArcheComparisonAngle(k = 0) value. *)
VerificationTest[
  With[ { g = CycleGraph[8] },
    ArcCos[
      ArcheScalarProduct[g, 1, 3, 7] /
      ( GraphDistance[g, 1, 3] GraphDistance[g, 1, 7] )
    ] === ArcheComparisonAngle[ g, {3, 1, 7} ] ],
  True,
  TestID -> "ArcheScalarProduct-recovers-Alexandrov-angle"
]

















EndTestSection[]
