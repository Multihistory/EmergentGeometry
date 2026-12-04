BeginTestSection["ArcheComparisonAngle"]

VerificationTest[
  ArcheComparisonAngle[ CompleteGraph[ 3 ], { 1, 2, 3 } ],
  Pi / 3,
  SameTest -> ( Abs[ N[ #1 ] - N[ #2 ] ] < 10^-10 & ),
  TestID -> "ArcheComparisonAngle-K3-Alexandrov-Pi-over-3"
]

VerificationTest[
  ArcheComparisonAngle[ PathGraph[ Range[ 3 ] ], { 1, 2, 3 } ],
  Pi,
  SameTest -> ( Abs[ N[ #1 ] - N[ #2 ] ] < 10^-10 & ),
  TestID -> "ArcheComparisonAngle-P3-Alexandrov-degenerate-Pi"
]

VerificationTest[
  N @ ArcheComparisonAngle[ CompleteGraph[ 3 ], { 1, 2, 3 } ],
  N[ Pi / 3 ],
  SameTest -> ( Abs[ #1 - #2 ] < 10^-10 & ),
  TestID -> "ArcheComparisonAngle-Alexandrov-Curvature0-matches-Euclidean"
]

EndTestSection[]
