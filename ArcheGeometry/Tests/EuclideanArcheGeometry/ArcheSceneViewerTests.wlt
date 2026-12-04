(* Smoke tests: every Manipulate-based viewer constructs without throwing
   on a small grid graph. We do not exercise the interactive controls. *)

VerificationTest[
  FreeQ[ PointViewer[ GridGraph[ { 3, 3 } ] ], $Failed ],
  True,
  TestID -> "PointViewer-constructs"
]

VerificationTest[
  FreeQ[ SegmentViewer[ GridGraph[ { 3, 3 } ] ], $Failed ],
  True,
  TestID -> "SegmentViewer-constructs"
]

VerificationTest[
  FreeQ[ ShellViewer[ GridGraph[ { 3, 3 } ] ], $Failed ],
  True,
  TestID -> "ShellViewer-constructs"
]

VerificationTest[
  FreeQ[ CircleViewer[ GridGraph[ { 3, 3 } ] ], $Failed ],
  True,
  TestID -> "CircleViewer-constructs"
]

VerificationTest[
  With[ { g = PathGraph[ Range[ 5 ] ], scene = ArcheScene[ { p }, { p == ArchePoint[] } ] },
    FreeQ[ ArcheSceneViewer[ scene, g ], $Failed ]
  ],
  True,
  TestID -> "InfraSceneViewer-constructs"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ],
      scene = ArcheScene[ { a, b, s }, {
        ArcheSceneStep[ { a == ArchePoint[ ], b == ArchePoint[ ] }, "two points" ],
        ArcheSceneStep[ { s == ArcheSegment[ a, b ] }, "segment" ] } ] },
    FreeQ[ ArcheSceneViewer[ scene, g, <| a -> 1, b -> 16 |>, ImageSize -> 300 ], $Failed ]
  ],
  True,
  TestID -> "InfraSceneViewer-steps-init-constructs"
]
