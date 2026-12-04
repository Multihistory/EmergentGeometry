BeginTestSection[ "ProtoAngle" ]

VerificationTest[
  ProtoAngle[ CompleteGraph[ 4 ], { 2, 1, 3 } ],
  1,
  TestID -> "ProtoAngle-unit-radius-arc"
]

VerificationTest[
  ProtoAngle[ CycleGraph[ 5 ], { 1, 2, 3 }, "RadiusDelta" -> 1 ],
  3,
  TestID -> "ProtoAngle-band-permits-detour"
]

VerificationTest[
  ProtoAngle[ CycleGraph[ 12 ], { 4, 1, 10 }, "RadiusDelta" -> 3 ],
  6,
  TestID -> "ProtoAngle-arc-length-without-radius-normalization"
]

VerificationTest[
  ProtoAngle[ CycleGraph[ 6 ], { 1, 2, 3 } ],
  ProtoMeasurement[ CycleGraph[ 6 ], ProtoArc[ 2, { 1, 3 }, "RadiusDelta" -> 0 ], "Length" ],
  TestID -> "ProtoAngle-disconnected-thin-band-follows-arc-measurement"
]

EndTestSection[]
