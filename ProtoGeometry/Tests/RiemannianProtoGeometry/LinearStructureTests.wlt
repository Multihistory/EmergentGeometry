BeginTestSection["LinearStructure"]

(* ===== ProtoScalarProduct (Alexandrov, k = 0 default) ===== *)

VerificationTest[
  ProtoScalarProduct[PathGraph[Range[5]], 1, 3, 4],
  6,
  TestID -> "ProtoScalarProduct-path-Alexandrov-formula"
]

VerificationTest[
  Table[
    ProtoScalarProduct[PathGraph[Range[5]], 1, k, l] === (k - 1)(l - 1),
    {k, 1, 5}, {l, 1, 5}
  ] // Flatten // Apply[And],
  True,
  TestID -> "ProtoScalarProduct-path-Alexandrov-identity"
]

VerificationTest[
  ProtoScalarProduct[GridGraph[{4, 4}], 1, 2, 5],
  -1,
  TestID -> "ProtoScalarProduct-grid-Alexandrov-not-orthogonal"
]

VerificationTest[
  ProtoScalarProduct[PathGraph[Range[5]], 1, 3, 3],
  GraphDistance[PathGraph[Range[5]], 1, 3]^2,
  TestID -> "ProtoScalarProduct-norm-equals-distance-squared"
]

(* ===== ProtoScalarProduct (Alexandrov, curvature k != 0) ===== *)

(* k = 0 default agrees with explicit "Curvature" -> 0. *)
VerificationTest[
  ProtoScalarProduct[GridGraph[{4, 4}], 1, 2, 5,
    Method -> {"Alexandrov", "Curvature" -> 0}],
  -1,
  TestID -> "ProtoScalarProduct-Alexandrov-curvature-zero-matches-default"
]

(* Generic relation: ProtoComparisonAngle(k) = ArcCos[SP_k / (|u||v|)] for any k. *)
VerificationTest[
  With[ { g = CycleGraph[8], k = 1/4 },
    With[ { spk = ProtoScalarProduct[g, 1, 3, 7,
                    Method -> {"Alexandrov", "Curvature" -> k}],
            angK = ProtoComparisonAngle[ g, {3, 1, 7}, "Curvature" -> k ],
            a = GraphDistance[g, 1, 3], b = GraphDistance[g, 1, 7] },
      Simplify[ ArcCos[ spk / ( a b ) ] - angK ] === 0
    ] ],
  True,
  TestID -> "ProtoScalarProduct-Alexandrov-curvature-recovers-angle"
]

(* ===== ProtoScalarProduct (Parallelogram) ===== *)

VerificationTest[
  ProtoScalarProduct[PathGraph[Range[10]], 5, 7, 6, Method -> "Parallelogram"],
  2,
  TestID -> "ProtoScalarProduct-path-Parallelogram-matches-Alexandrov"
]

VerificationTest[
  Quiet @ ProtoScalarProduct[CycleGraph[6], 1, 2, 3, Method -> "Parallelogram"],
  { },
  TestID -> "ProtoScalarProduct-cycle-Parallelogram-no-negation"
]

VerificationTest[
  ProtoScalarProduct[PathGraph[Range[5]], 1, 2, 5, Method -> "Parallelogram"],
  { },
  TestID -> "ProtoScalarProduct-Parallelogram-no-realisation"
]

(* ===== FindProtoLinearCombination scaling: "Metric" ===== *)

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[10]], 1, {{2, 3}}],
  { 5 },
  TestID -> "FindProtoLinearCombination-scale-metric-integer"
]

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[10]], 1, {{1.7, 3}}, All, "ScaleMethod" -> "Metric"],
  { },
  TestID -> "FindProtoLinearCombination-scale-metric-real-empty"
]

(* ===== FindProtoLinearCombination scaling: "Line" ===== *)

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[10]], 1, {{1.7, 3}}, "ScaleMethod" -> "Line"],
  { 4 },
  TestID -> "FindProtoLinearCombination-scale-line-real"
]

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[10]], 1, {{2, 3}}, "ScaleMethod" -> "Line"],
  { 5 },
  TestID -> "FindProtoLinearCombination-scale-line-integer"
]

(* ===== FindProtoLinearCombination scaling: "Midpoint" ===== *)

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[9]], 1, {{1/2, 5}}, "ScaleMethod" -> "Midpoint"],
  { 3 },
  TestID -> "FindProtoLinearCombination-scale-midpoint-half"
]

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[9]], 1, {{1/4, 5}}, "ScaleMethod" -> "Midpoint"],
  { 2 },
  TestID -> "FindProtoLinearCombination-scale-midpoint-quarter"
]

(* ===== FindProtoLinearCombination scaling: Automatic dispatch ===== *)

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[9]], 1, {{1/2, 5}}],
  { 3 },
  TestID -> "FindProtoLinearCombination-scale-auto-dyadic"
]

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[10]], 1, {{2, 3}}],
  { 5 },
  TestID -> "FindProtoLinearCombination-scale-auto-integer"
]

(* ===== FindProtoLinearCombination sum: "Metric" ===== *)

VerificationTest[
  FindProtoLinearCombination[GridGraph[{4, 4}], 1, {{1, 2}, {1, 5}}],
  { 6 },
  TestID -> "FindProtoLinearCombination-sum-metric-grid-parallelogram"
]

VerificationTest[
  FindProtoLinearCombination[CycleGraph[4], 1, {{1, 2}, {1, 4}}],
  { 3 },
  TestID -> "FindProtoLinearCombination-sum-metric-C4-antipode"
]

VerificationTest[
  Sort[ FindProtoLinearCombination[
    Graph[{1 <-> 2, 1 <-> 3, 2 <-> 4, 2 <-> 5, 3 <-> 6, 3 <-> 7}],
    1, {{1, 2}, {1, 3}}, All
  ] ],
  {},
  TestID -> "FindProtoLinearCombination-sum-tree-no-parallelogram"
]

(* ===== FindProtoLinearCombination sum: "Parallel" ===== *)

VerificationTest[
  MemberQ[
    FindProtoLinearCombination[GridGraph[{4, 4}], 1, {{1, 2}, {1, 5}}, All, "SumMethod" -> "Parallel"],
    6
  ],
  True,
  TestID -> "FindProtoLinearCombination-sum-parallel-grid-includes-corner"
]

(* ===== FindProtoLinearCombination composition / edge cases ===== *)

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[10]], 5, {{-1, 8}}],
  { 2 },
  TestID -> "FindProtoLinearCombination-reflection-by-minus-one"
]

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[5]], 3, {}],
  { 3 },
  TestID -> "FindProtoLinearCombination-empty-terms"
]

VerificationTest[
  FindProtoLinearCombination[PathGraph[Range[5]], 3, {{0, 5}}],
  { 3 },
  TestID -> "FindProtoLinearCombination-zero-coefficient"
]










VerificationTest[
  ProtoScalarProduct[PathGraph[Range[7]], 4, 1, 7],
  -9,
  TestID -> "ProtoScalarProduct-path-straight-recovers-Schoenberg-value"
]

(* (3, 4, 5) Pythagorean triple of graph distances:
   d(1, 4) = 3, d(1, 8) = 4, d(4, 8) = 5 -- Alexandrov SP = (9 + 16 - 25)/2 = 0. *)
VerificationTest[
  ProtoScalarProduct[
    Graph[{1 <-> 2, 2 <-> 3, 3 <-> 4, 1 <-> 5, 5 <-> 6, 6 <-> 7, 7 <-> 8,
           4 <-> 9, 9 <-> 10, 10 <-> 11, 11 <-> 12, 12 <-> 8}],
    1, 4, 8],
  0,
  TestID -> "ProtoScalarProduct-Pythagorean-right-angle"
]

(* ArcCos[SP / (|u||v|)] recovers the ProtoComparisonAngle(k = 0) value. *)
VerificationTest[
  With[ { g = CycleGraph[8] },
    ArcCos[
      ProtoScalarProduct[g, 1, 3, 7] /
      ( GraphDistance[g, 1, 3] GraphDistance[g, 1, 7] )
    ] === ProtoComparisonAngle[ g, {3, 1, 7} ] ],
  True,
  TestID -> "ProtoScalarProduct-recovers-Alexandrov-angle"
]

















EndTestSection[]
