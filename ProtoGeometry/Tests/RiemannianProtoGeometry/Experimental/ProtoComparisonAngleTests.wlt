BeginTestSection["ProtoComparisonAngle"]

VerificationTest[
  ProtoComparisonAngle[ CompleteGraph[ 3 ], { 1, 2, 3 } ],
  Pi / 3,
  SameTest -> ( Abs[ N[ #1 ] - N[ #2 ] ] < 10^-10 & ),
  TestID -> "ProtoComparisonAngle-K3-Alexandrov-Pi-over-3"
]

VerificationTest[
  ProtoComparisonAngle[ PathGraph[ Range[ 3 ] ], { 1, 2, 3 } ],
  Pi,
  SameTest -> ( Abs[ N[ #1 ] - N[ #2 ] ] < 10^-10 & ),
  TestID -> "ProtoComparisonAngle-P3-Alexandrov-degenerate-Pi"
]

VerificationTest[
  N @ ProtoComparisonAngle[ CompleteGraph[ 3 ], { 1, 2, 3 } ],
  N[ Pi / 3 ],
  SameTest -> ( Abs[ #1 - #2 ] < 10^-10 & ),
  TestID -> "ProtoComparisonAngle-Alexandrov-Curvature0-matches-Euclidean"
]

EndTestSection[]
