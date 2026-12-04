BeginTestSection[ "ProtoSection" ]

VerificationTest[
  ProtoSection[ x ],
  ProtoSection[ x ],
  TestID -> "ProtoSection-head-is-inert"
]

VerificationTest[
  Head /@ { ProtoSectionQ[ foo, ProtoSection[ <| |> ] ], ProtoContinuousSectionQ[ foo, ProtoSection[ <| |> ] ],
    RandomProtoSection[ foo ] },
  { ProtoSectionQ, ProtoContinuousSectionQ, RandomProtoSection },
  TestID -> "ProtoSection-not-a-fibration-stays-unevaluated"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], i |-> Mod[ i, 4, 1 ] ] },
    { ProtoSectionQ[ fib, ProtoSection[ <| 1 -> 5, 2 -> 6 |> ] ],
      ProtoSectionQ[ fib, ProtoSection[ <| 1 -> 2 |> ] ], ProtoSectionQ[ fib, ProtoSection[ <| 1 -> 9 |> ] ] } ],
  { True, False, False },
  TestID -> "ProtoSectionQ-value-over-its-key"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], i |-> Mod[ i, 4, 1 ] ] },
    ProtoContinuousSectionQ[ fib, # ] & /@ {
      ProtoSection[ <| 1 -> 1, 2 -> 2, 3 -> 3 |> ], ProtoSection[ <| 1 -> 1, 2 -> 6 |> ],
      ProtoSection[ <| 1 -> 1, 3 -> 7 |> ], ProtoSection[ <| 1 -> 2 |> ], ProtoSection[ <| |> ] } ],
  { True, False, True, False, True },
  TestID -> "ProtoContinuousSectionQ-partial-domain"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ PathGraph[ { 1, 2 } ], Identity ],
          good = ProtoSection[ <| 1 -> 1 |> ], bad = ProtoSection[ <| 1 -> 2 |> ] },
    { ProtoSectionQ[ fib, { good, ProtoSection[ <| |> ] } ], ProtoSectionQ[ fib, { good, bad } ],
      ProtoContinuousSectionQ[ fib, { good } ], ProtoSectionQ[ fib, { } ], ProtoContinuousSectionQ[ fib, { } ],
      ProtoSectionQ[ fib, { unknown } ] === ProtoSectionQ[ fib, unknown ] } ],
  { True, False, True, False, False, True },
  TestID -> "ProtoSection-predicate-collections-are-nonempty-conjunctions"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { section = RandomProtoSection[ fib, "NextVertexFunction" -> Identity ] },
    { Head @ section, ProtoSectionQ[ fib, section ], Keys @ First @ section,
      RandomProtoSection[ fib, Automatic, "NextVertexFunction" -> Identity ] === section } ],
  { ProtoSection, True, { "a", "b" }, True },
  TestID -> "RandomProtoSection-default-and-Automatic-return-one-object"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { sections = RandomProtoSection[ fib, All ] },
    { Length @ sections, DuplicateFreeQ @ sections, ProtoSectionQ[ fib, sections ],
      Count[ ProtoContinuousSectionQ[ fib, # ] & /@ sections, True ] } ],
  { 4, True, True, 2 },
  TestID -> "RandomProtoSection-default-enumerates-set-theoretic-class"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { sections = RandomProtoSection[ fib, All, Properties -> { "Continuous" } ] },
    { Length @ sections, ProtoContinuousSectionQ[ fib, sections ] } ],
  { 2, True },
  TestID -> "RandomProtoSection-continuous-class"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ] } ],
      <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { RandomProtoSection[ fib, All, { Properties -> { "Continuous" } } ],
      RandomProtoSection[ fib, All, { { Properties -> { "Continuous" } }, { { "NextVertexFunction" -> Identity } } } ] } ],
  ConstantArray[ { ProtoSection[ <| "a" -> 1, "b" -> 3 |> ], ProtoSection[ <| "a" -> 2, "b" -> 4 |> ] }, 2 ],
  TestID -> "RandomProtoSection-explicit-count-accepts-option-lists"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ] } ],
      <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    Length /@ { RandomProtoSection[ fib, All, { Properties -> { }, Properties -> { "Continuous" } } ],
      RandomProtoSection[ fib, All, { Properties -> { "Continuous" }, Properties -> { } } ] } ],
  { 4, 2 },
  TestID -> "RandomProtoSection-option-list-uses-first-duplicate"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    Length /@ { RandomProtoSection[ fib, 2, "NextVertexFunction" -> Identity ],
      RandomProtoSection[ fib, UpTo[ 6 ], "NextVertexFunction" -> Identity ], RandomProtoSection[ fib, 5 ],
      RandomProtoSection[ fib, 0 ], RandomProtoSection[ fib, UpTo[ 0 ] ],
      RandomProtoSection[ fib, 3, Properties -> { "Continuous" } ] } ],
  { 2, 4, 0, 0, 0, 0 },
  TestID -> "RandomProtoSection-count-shapes-and-shortage"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4], UndirectedEdge[3, 5], UndirectedEdge[4, 6] } ],
            <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b", 5 -> "c", 6 -> "c" |> ] },
    { sections = RandomProtoSection[ fib, { "a", "c" }, All, Properties -> { "Continuous" } ] },
    { Length @ sections, ProtoContinuousSectionQ[ fib, sections ],
      AllTrue[ sections, Keys @ First @ # === { "a", "c" } & ] } ],
  { 4, True, True },
  TestID -> "RandomProtoSection-domain-means-induced-base-subgraph"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ],
          seed = ProtoSection[ <| "b" -> 4 |> ] },
    { arbitrary = RandomProtoSection[ fib, seed, All ],
      continuous = RandomProtoSection[ fib, seed, Properties -> { "Continuous" }, "NextVertexFunction" -> Identity ] },
    { Length @ arbitrary, AllTrue[ arbitrary, Lookup[ First @ #, "b" ] === 4 & ],
      continuous, ProtoContinuousSectionQ[ fib, continuous ] } ],
  { 2, True, ProtoSection[ <| "a" -> 2, "b" -> 4 |> ], True },
  TestID -> "RandomProtoSection-seed-fixed-values-and-uniform-property-default"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ],
          seed = ProtoSection[ <| "a" -> 1, "b" -> 4 |> ] },
    { ProtoSectionQ[ fib, seed ], ProtoContinuousSectionQ[ fib, seed ],
      RandomProtoSection[ fib, seed, "NextVertexFunction" -> Identity ],
      RandomProtoSection[ fib, seed, Properties -> { "Continuous" } ] } ],
  { True, False, ProtoSection[ <| "a" -> 1, "b" -> 4 |> ], { } },
  TestID -> "RandomProtoSection-discontinuous-valid-seed-has-no-continuous-extension"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4], UndirectedEdge[3, 5], UndirectedEdge[4, 6] } ],
            <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b", 5 -> "c", 6 -> "c" |> ],
          seed = ProtoSection[ <| "a" -> 1, "c" -> 6 |> ] },
    { ProtoContinuousSectionQ[ fib, seed ],
      RandomProtoSection[ fib, seed, Properties -> { "Continuous" } ],
      Length @ RandomProtoSection[ fib, seed, All ] } ],
  { True, { }, 2 },
  TestID -> "RandomProtoSection-nonextendible-continuous-seed"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ],
            <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b", 5 -> "c", 6 -> "c" |> ] },
    { sections = RandomProtoSection[ fib, ProtoSection[ <| "c" -> 6 |> ], All, Properties -> { "Continuous" } ] },
    { Length @ sections, ProtoContinuousSectionQ[ fib, sections ],
      AllTrue[ sections, Keys @ First @ # === { "a", "b", "c" } && Lookup[ First @ #, "c" ] === 6 & ] } ],
  { 2, True, True },
  TestID -> "RandomProtoSection-extends-across-disconnected-base-components"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ { }, { } ], <| |> ], empty = ProtoSection[ <| |> ] },
    { RandomProtoSection[ fib ], RandomProtoSection[ fib, All ],
      RandomProtoSection[ fib, All, Properties -> { "Continuous" } ], RandomProtoSection[ fib, 2 ],
      ProtoSectionQ[ fib, empty ], ProtoContinuousSectionQ[ fib, empty ] } ],
  { ProtoSection[ <| |> ], { ProtoSection[ <| |> ] }, { ProtoSection[ <| |> ] }, { }, True, True },
  TestID -> "RandomProtoSection-empty-base-has-one-empty-section"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ PathGraph[ { 1, 2 } ], Identity ] },
    { RandomProtoSection[ fib, { } ], RandomProtoSection[ fib, { }, All ],
      RandomProtoSection[ fib, { }, Properties -> { "Continuous" } ] } ],
  { ProtoSection[ <| |> ], { ProtoSection[ <| |> ] }, ProtoSection[ <| |> ] },
  TestID -> "RandomProtoSection-empty-domain-is-a-section-not-failure"
]

VerificationTest[
  With[ { left = { "left", 1 }, right = { "right", 2 } },
    { vertices = { { left, 1 }, { left, 2 }, { right, 1 }, { right, 2 } } },
    { fib = ProtoFiberedGraph[ Graph[ vertices, { UndirectedEdge[vertices[[ 1 ]], vertices[[ 3 ]]], UndirectedEdge[vertices[[ 2 ]], vertices[[ 4 ]]] } ],
        AssociationThread[ vertices, { left, left, right, right } ] ] },
    { seed = ProtoSection @ AssociationThread[ { left }, { vertices[[ 1 ]] } ] },
    { section = RandomProtoSection[ fib, seed, Properties -> { "Continuous" }, "NextVertexFunction" -> First ] },
    { ProtoContinuousSectionQ[ fib, section ], Keys @ First @ section,
      Lookup[ First @ section, Key @ right ] === vertices[[ 3 ]], Length @ RandomProtoSection[ fib, { left }, All ] } ],
  { True, { { "left", 1 }, { "right", 2 } }, True, 2 },
  TestID -> "ProtoSection-literal-nested-list-vertices-and-base-labels"
]

VerificationTest[
  With[ { vertices = { Blank[ ], Alternatives[ "x", "y" ], "one", "two" },
          left = Blank[ Integer ], right = Alternatives[ "left", "right" ] },
    { fib = ProtoFiberedGraph[ Graph[ vertices, { UndirectedEdge[vertices[[ 1 ]], vertices[[ 3 ]]], UndirectedEdge[vertices[[ 2 ]], vertices[[ 4 ]]] } ],
        AssociationThread[ vertices, { left, left, right, right } ] ] },
    { sections = RandomProtoSection[ fib, All, Properties -> { "Continuous" } ] },
    { Length @ sections, ProtoContinuousSectionQ[ fib, sections ],
      ProtoSectionQ[ fib, ProtoSection @ AssociationThread[ { left }, { "absent" } ] ],
      ProtoContinuousSectionQ[ fib, RandomProtoSection[ fib, Properties -> { "Continuous" }, "NextVertexFunction" -> First ] ] } ],
  { 2, True, False, True },
  TestID -> "ProtoSection-patternlike-labels-are-literal"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    Values @ First @ # & /@ RandomProtoSection[ fib, All, "NextVertexFunction" -> Reverse ] ],
  { { 2, 4 }, { 2, 3 }, { 1, 4 }, { 1, 3 } },
  TestID -> "RandomProtoSection-callback-orders-each-fiber"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { RandomProtoSection[ fib, All, "NextVertexFunction" -> ( Take[ #, UpTo[ 1 ] ] & ) ],
      RandomProtoSection[ fib, All, "NextVertexFunction" -> ( { } & ) ] } ],
  { { ProtoSection[ <| "a" -> 1, "b" -> 3 |> ] }, { } },
  TestID -> "RandomProtoSection-pruning-retains-only-the-selected-tree"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    BlockRandom[
      { Length @ RandomProtoSection[ fib, UpTo[ 2 ], "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
        RandomProtoSection[ fib, 2, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
        Head @ RandomProtoSection[ fib, All, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ] }, RandomSeeding -> 7 ] ],
  { 1, { }, RandomProtoSection },
  TestID -> "RandomProtoSection-RandomChoice-is-one-route-and-refuses-All"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 8 ], { } ], i |-> Ceiling[ i / 2 ] ] },
    BlockRandom[ RandomProtoSection[ fib, RandomSeeding -> None ], RandomSeeding -> 37 ] ===
      BlockRandom[ RandomProtoSection[ fib, RandomSeeding -> None ], RandomSeeding -> 37 ] ],
  True,
  TestID -> "RandomProtoSection-ambient-seed-reproduces-selection"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 8 ], { } ], i |-> Ceiling[ i / 2 ] ] },
    BlockRandom[
      With[ { state = $RandomGeneratorState },
        RandomProtoSection[ fib, RandomSeeding -> None ]; $RandomGeneratorState =!= state ], RandomSeeding -> 37 ] ],
  True,
  TestID -> "RandomProtoSection-default-advances-ambient-random-state"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ], { } ], i |-> Ceiling[ i / 2 ] ] },
    BlockRandom[
      With[ { state = $RandomGeneratorState },
        RandomProtoSection[ fib, All, RandomSeeding -> None ];
        RandomProtoSection[ fib, "NextVertexFunction" -> Identity, RandomSeeding -> None ];
        RandomProtoSection[ fib, 0, RandomSeeding -> None ];
        $RandomGeneratorState === state ], RandomSeeding -> 37 ] ],
  True,
  TestID -> "RandomProtoSection-enumeration-Identity-and-zero-do-not-draw"
]

VerificationTest[
  Module[ { visits = 0 },
    With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 48 ], { } ], i |-> Ceiling[ i / 2 ] ] },
      { section = RandomProtoSection[ fib, "NextVertexFunction" -> ( visits++; # & ) ] },
      ProtoSectionQ[ fib, section ] && Length @ First @ section === 24 && visits <= 48 ] ],
  True,
  TestID -> "RandomProtoSection-bounded-selection-does-not-enumerate-exponential-class"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ PathGraph[ { 1, 2 } ], Identity ] },
    Head /@ { RandomProtoSection[ fib, -1 ], Quiet[ RandomProtoSection[ fib, UpTo[ -1 ] ], UpTo::innf ],
      RandomProtoSection[ fib, Properties -> { "Smooth" } ], RandomProtoSection[ fib, "Seed" -> 1 ],
      RandomProtoSection[ fib, "NextVertexFunction" -> 17 ], RandomProtoSection[ fib, { 3 } ],
      RandomProtoSection[ fib, ProtoSection[ <| 1 -> 2 |> ] ], RandomProtoSection[ fib, ProtoSection[ { 1, 2 } ] ] } ],
  ConstantArray[ RandomProtoSection, 8 ],
  TestID -> "RandomProtoSection-unsupported-options-count-domain-and-seed-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    Head /@ { RandomProtoSection[ fib, "NextVertexFunction" -> ( { 99 } & ) ],
      RandomProtoSection[ fib, "NextVertexFunction" -> ( { First @ #, First @ # } & ) ],
      RandomProtoSection[ fib, "NextVertexFunction" -> unknownSelector ] } ],
  ConstantArray[ RandomProtoSection, 3 ],
  TestID -> "RandomProtoSection-invalid-callback-results-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[1, 4], UndirectedEdge[2, 3], UndirectedEdge[2, 4] } ],
            <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ], connection = ProtoConnection[ { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ],
          parallel = ProtoSection[ <| "a" -> 1, "b" -> 3 |> ], transverse = ProtoSection[ <| "a" -> 1, "b" -> 4 |> ] },
    { ProtoContinuousSectionQ[ fib, transverse ], ProtoParallelSectionQ[ fib, connection, transverse ],
      ProtoParallelSectionQ[ fib, connection, parallel ], ProtoParallelSectionQ[ fib, connection, ProtoSection[ <| "a" -> 1 |> ] ],
      ProtoParallelSectionQ[ fib, connection, { parallel, ProtoSection[ <| |> ] } ], ProtoParallelSectionQ[ fib, connection, { } ] } ],
  { True, False, True, True, True, False },
  TestID -> "ProtoParallelSectionQ-differs-from-ambient-continuity"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ { }, { } ], <| |> ] },
    ProtoParallelSectionQ[ fib, ProtoConnection[ { } ], ProtoSection[ <| |> ] ] ],
  True,
  TestID -> "ProtoParallelSectionQ-empty-base-empty-section"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ PathGraph[ { 1, 2 } ], Identity ] },
    Head @ ProtoParallelSectionQ[ fib, ProtoConnection[ { } ], ProtoSection[ <| 1 -> 1, 2 -> 2 |> ] ] ],
  ProtoParallelSectionQ,
  TestID -> "ProtoParallelSectionQ-requires-valid-complete-connection"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ GraphProduct[ CompleteGraph[ 3 ], CycleGraph[ 4 ], "Cartesian" ], Last ] },
    { sections = RandomProtoSection[ fib, All, Properties -> { "Continuous" } ] },
    { Length @ sections, ProtoContinuousSectionQ[ fib, sections ],
      Sort[ CountDistinct[ First /@ Values @ First @ # ] & /@ sections ] } ],
  { 3, True, { 1, 1, 1 } },
  TestID -> "RandomProtoSection-trivial-bundle-constant-sections"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CycleGraph[ 8 ], i |-> Mod[ i, 4, 1 ] ] },
    { RandomProtoSection[ fib, Properties -> { "Continuous" } ], RandomProtoSection[ fib, All, Properties -> { "Continuous" } ] } ],
  { { }, { } },
  TestID -> "ProtoSection-connected-double-cover-has-no-continuous-section"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ Graph[ Range[ 6 ],
        { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ], UndirectedEdge[ 3, 5 ] } ],
      <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b", 5 -> "c", 6 -> "c" |> ] },
    { extensions = RandomProtoSection[ fib, ProtoSection[ <| "c" -> 5 |> ], All, Properties -> { "Continuous" } ] },
    { ProtoFibrationQ[ fib ], ProtoContinuousSectionQ[ fib, extensions ], extensions,
      RandomProtoSection[ fib, ProtoSection[ <| "a" -> 2 |> ], All, Properties -> { "Continuous" } ],
      Length @ RandomProtoSection[ fib, ProtoSection[ <| "c" -> 5 |> ], All ] } ],
  { False, True, { ProtoSection[ <| "a" -> 1, "b" -> 3, "c" -> 5 |> ] }, { }, 4 },
  TestID -> "ProtoSection-general-fibered-graph-supports-sections-without-edge-lifting"
]

VerificationTest[
  With[ { fib = ProtoFiberedGraph[ CompleteGraph[ 4 ], <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ],
      connection = ProtoConnection[ { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ] } ] },
    { ProtoContinuousSectionQ[ fib, ProtoSection[ <| "p" -> 1, "q" -> 4 |> ] ],
      ProtoParallelSectionQ[ fib, connection, ProtoSection[ <| "p" -> 1, "q" -> 4 |> ] ],
      ProtoParallelSectionQ[ fib, connection, ProtoSection[ <| "p" -> 1, "q" -> 3 |> ] ] } ],
  { True, False, True },
  TestID -> "ProtoParallelSection-general-fibered-graph-keeps-connection-relative-contract"
]

EndTestSection[ ]
