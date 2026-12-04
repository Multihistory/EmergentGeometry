BeginTestSection[ "ArcheSection" ]

VerificationTest[
  ArcheSection[ x ],
  ArcheSection[ x ],
  TestID -> "InfraSection-head-is-inert"
]

VerificationTest[
  Head /@ { ArcheSectionQ[ foo, ArcheSection[ <| |> ] ], ArcheContinuousSectionQ[ foo, ArcheSection[ <| |> ] ],
    RandomArcheSection[ foo ] },
  { ArcheSectionQ, ArcheContinuousSectionQ, RandomArcheSection },
  TestID -> "InfraSection-not-a-fibration-stays-unevaluated"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], i |-> Mod[ i, 4, 1 ] ] },
    { ArcheSectionQ[ fib, ArcheSection[ <| 1 -> 5, 2 -> 6 |> ] ],
      ArcheSectionQ[ fib, ArcheSection[ <| 1 -> 2 |> ] ], ArcheSectionQ[ fib, ArcheSection[ <| 1 -> 9 |> ] ] } ],
  { True, False, False },
  TestID -> "InfraSectionQ-value-over-its-key"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], i |-> Mod[ i, 4, 1 ] ] },
    ArcheContinuousSectionQ[ fib, # ] & /@ {
      ArcheSection[ <| 1 -> 1, 2 -> 2, 3 -> 3 |> ], ArcheSection[ <| 1 -> 1, 2 -> 6 |> ],
      ArcheSection[ <| 1 -> 1, 3 -> 7 |> ], ArcheSection[ <| 1 -> 2 |> ], ArcheSection[ <| |> ] } ],
  { True, False, True, False, True },
  TestID -> "InfraContinuousSectionQ-partial-domain"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ PathGraph[ { 1, 2 } ], Identity ],
          good = ArcheSection[ <| 1 -> 1 |> ], bad = ArcheSection[ <| 1 -> 2 |> ] },
    { ArcheSectionQ[ fib, { good, ArcheSection[ <| |> ] } ], ArcheSectionQ[ fib, { good, bad } ],
      ArcheContinuousSectionQ[ fib, { good } ], ArcheSectionQ[ fib, { } ], ArcheContinuousSectionQ[ fib, { } ],
      ArcheSectionQ[ fib, { unknown } ] === ArcheSectionQ[ fib, unknown ] } ],
  { True, False, True, False, False, True },
  TestID -> "InfraSection-predicate-collections-are-nonempty-conjunctions"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { section = RandomArcheSection[ fib, "NextVertexFunction" -> Identity ] },
    { Head @ section, ArcheSectionQ[ fib, section ], Keys @ First @ section,
      RandomArcheSection[ fib, Automatic, "NextVertexFunction" -> Identity ] === section } ],
  { ArcheSection, True, { "a", "b" }, True },
  TestID -> "RandomInfraSection-default-and-Automatic-return-one-object"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { sections = RandomArcheSection[ fib, All ] },
    { Length @ sections, DuplicateFreeQ @ sections, ArcheSectionQ[ fib, sections ],
      Count[ ArcheContinuousSectionQ[ fib, # ] & /@ sections, True ] } ],
  { 4, True, True, 2 },
  TestID -> "RandomInfraSection-default-enumerates-set-theoretic-class"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { sections = RandomArcheSection[ fib, All, Properties -> { "Continuous" } ] },
    { Length @ sections, ArcheContinuousSectionQ[ fib, sections ] } ],
  { 2, True },
  TestID -> "RandomInfraSection-continuous-class"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ] } ],
      <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { RandomArcheSection[ fib, All, { Properties -> { "Continuous" } } ],
      RandomArcheSection[ fib, All, { { Properties -> { "Continuous" } }, { { "NextVertexFunction" -> Identity } } } ] } ],
  ConstantArray[ { ArcheSection[ <| "a" -> 1, "b" -> 3 |> ], ArcheSection[ <| "a" -> 2, "b" -> 4 |> ] }, 2 ],
  TestID -> "RandomInfraSection-explicit-count-accepts-option-lists"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ] } ],
      <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    Length /@ { RandomArcheSection[ fib, All, { Properties -> { }, Properties -> { "Continuous" } } ],
      RandomArcheSection[ fib, All, { Properties -> { "Continuous" }, Properties -> { } } ] } ],
  { 4, 2 },
  TestID -> "RandomInfraSection-option-list-uses-first-duplicate"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    Length /@ { RandomArcheSection[ fib, 2, "NextVertexFunction" -> Identity ],
      RandomArcheSection[ fib, UpTo[ 6 ], "NextVertexFunction" -> Identity ], RandomArcheSection[ fib, 5 ],
      RandomArcheSection[ fib, 0 ], RandomArcheSection[ fib, UpTo[ 0 ] ],
      RandomArcheSection[ fib, 3, Properties -> { "Continuous" } ] } ],
  { 2, 4, 0, 0, 0, 0 },
  TestID -> "RandomInfraSection-count-shapes-and-shortage"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4], UndirectedEdge[3, 5], UndirectedEdge[4, 6] } ],
            <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b", 5 -> "c", 6 -> "c" |> ] },
    { sections = RandomArcheSection[ fib, { "a", "c" }, All, Properties -> { "Continuous" } ] },
    { Length @ sections, ArcheContinuousSectionQ[ fib, sections ],
      AllTrue[ sections, Keys @ First @ # === { "a", "c" } & ] } ],
  { 4, True, True },
  TestID -> "RandomInfraSection-domain-means-induced-base-subgraph"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ],
          seed = ArcheSection[ <| "b" -> 4 |> ] },
    { arbitrary = RandomArcheSection[ fib, seed, All ],
      continuous = RandomArcheSection[ fib, seed, Properties -> { "Continuous" }, "NextVertexFunction" -> Identity ] },
    { Length @ arbitrary, AllTrue[ arbitrary, Lookup[ First @ #, "b" ] === 4 & ],
      continuous, ArcheContinuousSectionQ[ fib, continuous ] } ],
  { 2, True, ArcheSection[ <| "a" -> 2, "b" -> 4 |> ], True },
  TestID -> "RandomInfraSection-seed-fixed-values-and-uniform-property-default"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ],
          seed = ArcheSection[ <| "a" -> 1, "b" -> 4 |> ] },
    { ArcheSectionQ[ fib, seed ], ArcheContinuousSectionQ[ fib, seed ],
      RandomArcheSection[ fib, seed, "NextVertexFunction" -> Identity ],
      RandomArcheSection[ fib, seed, Properties -> { "Continuous" } ] } ],
  { True, False, ArcheSection[ <| "a" -> 1, "b" -> 4 |> ], { } },
  TestID -> "RandomInfraSection-discontinuous-valid-seed-has-no-continuous-extension"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4], UndirectedEdge[3, 5], UndirectedEdge[4, 6] } ],
            <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b", 5 -> "c", 6 -> "c" |> ],
          seed = ArcheSection[ <| "a" -> 1, "c" -> 6 |> ] },
    { ArcheContinuousSectionQ[ fib, seed ],
      RandomArcheSection[ fib, seed, Properties -> { "Continuous" } ],
      Length @ RandomArcheSection[ fib, seed, All ] } ],
  { True, { }, 2 },
  TestID -> "RandomInfraSection-nonextendible-continuous-seed"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ], { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ],
            <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b", 5 -> "c", 6 -> "c" |> ] },
    { sections = RandomArcheSection[ fib, ArcheSection[ <| "c" -> 6 |> ], All, Properties -> { "Continuous" } ] },
    { Length @ sections, ArcheContinuousSectionQ[ fib, sections ],
      AllTrue[ sections, Keys @ First @ # === { "a", "b", "c" } && Lookup[ First @ #, "c" ] === 6 & ] } ],
  { 2, True, True },
  TestID -> "RandomInfraSection-extends-across-disconnected-base-components"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ { }, { } ], <| |> ], empty = ArcheSection[ <| |> ] },
    { RandomArcheSection[ fib ], RandomArcheSection[ fib, All ],
      RandomArcheSection[ fib, All, Properties -> { "Continuous" } ], RandomArcheSection[ fib, 2 ],
      ArcheSectionQ[ fib, empty ], ArcheContinuousSectionQ[ fib, empty ] } ],
  { ArcheSection[ <| |> ], { ArcheSection[ <| |> ] }, { ArcheSection[ <| |> ] }, { }, True, True },
  TestID -> "RandomInfraSection-empty-base-has-one-empty-section"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ PathGraph[ { 1, 2 } ], Identity ] },
    { RandomArcheSection[ fib, { } ], RandomArcheSection[ fib, { }, All ],
      RandomArcheSection[ fib, { }, Properties -> { "Continuous" } ] } ],
  { ArcheSection[ <| |> ], { ArcheSection[ <| |> ] }, ArcheSection[ <| |> ] },
  TestID -> "RandomInfraSection-empty-domain-is-a-section-not-failure"
]

VerificationTest[
  With[ { left = { "left", 1 }, right = { "right", 2 } },
    { vertices = { { left, 1 }, { left, 2 }, { right, 1 }, { right, 2 } } },
    { fib = ArcheFiberedGraph[ Graph[ vertices, { UndirectedEdge[vertices[[ 1 ]], vertices[[ 3 ]]], UndirectedEdge[vertices[[ 2 ]], vertices[[ 4 ]]] } ],
        AssociationThread[ vertices, { left, left, right, right } ] ] },
    { seed = ArcheSection @ AssociationThread[ { left }, { vertices[[ 1 ]] } ] },
    { section = RandomArcheSection[ fib, seed, Properties -> { "Continuous" }, "NextVertexFunction" -> First ] },
    { ArcheContinuousSectionQ[ fib, section ], Keys @ First @ section,
      Lookup[ First @ section, Key @ right ] === vertices[[ 3 ]], Length @ RandomArcheSection[ fib, { left }, All ] } ],
  { True, { { "left", 1 }, { "right", 2 } }, True, 2 },
  TestID -> "InfraSection-literal-nested-list-vertices-and-base-labels"
]

VerificationTest[
  With[ { vertices = { Blank[ ], Alternatives[ "x", "y" ], "one", "two" },
          left = Blank[ Integer ], right = Alternatives[ "left", "right" ] },
    { fib = ArcheFiberedGraph[ Graph[ vertices, { UndirectedEdge[vertices[[ 1 ]], vertices[[ 3 ]]], UndirectedEdge[vertices[[ 2 ]], vertices[[ 4 ]]] } ],
        AssociationThread[ vertices, { left, left, right, right } ] ] },
    { sections = RandomArcheSection[ fib, All, Properties -> { "Continuous" } ] },
    { Length @ sections, ArcheContinuousSectionQ[ fib, sections ],
      ArcheSectionQ[ fib, ArcheSection @ AssociationThread[ { left }, { "absent" } ] ],
      ArcheContinuousSectionQ[ fib, RandomArcheSection[ fib, Properties -> { "Continuous" }, "NextVertexFunction" -> First ] ] } ],
  { 2, True, False, True },
  TestID -> "InfraSection-patternlike-labels-are-literal"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    Values @ First @ # & /@ RandomArcheSection[ fib, All, "NextVertexFunction" -> Reverse ] ],
  { { 2, 4 }, { 2, 3 }, { 1, 4 }, { 1, 3 } },
  TestID -> "RandomInfraSection-callback-orders-each-fiber"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    { RandomArcheSection[ fib, All, "NextVertexFunction" -> ( Take[ #, UpTo[ 1 ] ] & ) ],
      RandomArcheSection[ fib, All, "NextVertexFunction" -> ( { } & ) ] } ],
  { { ArcheSection[ <| "a" -> 1, "b" -> 3 |> ] }, { } },
  TestID -> "RandomInfraSection-pruning-retains-only-the-selected-tree"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    BlockRandom[
      { Length @ RandomArcheSection[ fib, UpTo[ 2 ], "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
        RandomArcheSection[ fib, 2, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ],
        Head @ RandomArcheSection[ fib, All, "NextVertexFunction" -> RandomChoice, RandomSeeding -> None ] }, RandomSeeding -> 7 ] ],
  { 1, { }, RandomArcheSection },
  TestID -> "RandomInfraSection-RandomChoice-is-one-route-and-refuses-All"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 8 ], { } ], i |-> Ceiling[ i / 2 ] ] },
    BlockRandom[ RandomArcheSection[ fib, RandomSeeding -> None ], RandomSeeding -> 37 ] ===
      BlockRandom[ RandomArcheSection[ fib, RandomSeeding -> None ], RandomSeeding -> 37 ] ],
  True,
  TestID -> "RandomInfraSection-ambient-seed-reproduces-selection"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 8 ], { } ], i |-> Ceiling[ i / 2 ] ] },
    BlockRandom[
      With[ { state = $RandomGeneratorState },
        RandomArcheSection[ fib, RandomSeeding -> None ]; $RandomGeneratorState =!= state ], RandomSeeding -> 37 ] ],
  True,
  TestID -> "RandomInfraSection-default-advances-ambient-random-state"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ], { } ], i |-> Ceiling[ i / 2 ] ] },
    BlockRandom[
      With[ { state = $RandomGeneratorState },
        RandomArcheSection[ fib, All, RandomSeeding -> None ];
        RandomArcheSection[ fib, "NextVertexFunction" -> Identity, RandomSeeding -> None ];
        RandomArcheSection[ fib, 0, RandomSeeding -> None ];
        $RandomGeneratorState === state ], RandomSeeding -> 37 ] ],
  True,
  TestID -> "RandomInfraSection-enumeration-Identity-and-zero-do-not-draw"
]

VerificationTest[
  Module[ { visits = 0 },
    With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 48 ], { } ], i |-> Ceiling[ i / 2 ] ] },
      { section = RandomArcheSection[ fib, "NextVertexFunction" -> ( visits++; # & ) ] },
      ArcheSectionQ[ fib, section ] && Length @ First @ section === 24 && visits <= 48 ] ],
  True,
  TestID -> "RandomInfraSection-bounded-selection-does-not-enumerate-exponential-class"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ PathGraph[ { 1, 2 } ], Identity ] },
    Head /@ { RandomArcheSection[ fib, -1 ], Quiet[ RandomArcheSection[ fib, UpTo[ -1 ] ], UpTo::innf ],
      RandomArcheSection[ fib, Properties -> { "Smooth" } ], RandomArcheSection[ fib, "Seed" -> 1 ],
      RandomArcheSection[ fib, "NextVertexFunction" -> 17 ], RandomArcheSection[ fib, { 3 } ],
      RandomArcheSection[ fib, ArcheSection[ <| 1 -> 2 |> ] ], RandomArcheSection[ fib, ArcheSection[ { 1, 2 } ] ] } ],
  ConstantArray[ RandomArcheSection, 8 ],
  TestID -> "RandomInfraSection-unsupported-options-count-domain-and-seed-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { } ], <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ] },
    Head /@ { RandomArcheSection[ fib, "NextVertexFunction" -> ( { 99 } & ) ],
      RandomArcheSection[ fib, "NextVertexFunction" -> ( { First @ #, First @ # } & ) ],
      RandomArcheSection[ fib, "NextVertexFunction" -> unknownSelector ] } ],
  ConstantArray[ RandomArcheSection, 3 ],
  TestID -> "RandomInfraSection-invalid-callback-results-stay-unevaluated"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 4 ], { UndirectedEdge[1, 3], UndirectedEdge[1, 4], UndirectedEdge[2, 3], UndirectedEdge[2, 4] } ],
            <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b" |> ], connection = ArcheConnection[ { UndirectedEdge[1, 3], UndirectedEdge[2, 4] } ],
          parallel = ArcheSection[ <| "a" -> 1, "b" -> 3 |> ], transverse = ArcheSection[ <| "a" -> 1, "b" -> 4 |> ] },
    { ArcheContinuousSectionQ[ fib, transverse ], ArcheParallelSectionQ[ fib, connection, transverse ],
      ArcheParallelSectionQ[ fib, connection, parallel ], ArcheParallelSectionQ[ fib, connection, ArcheSection[ <| "a" -> 1 |> ] ],
      ArcheParallelSectionQ[ fib, connection, { parallel, ArcheSection[ <| |> ] } ], ArcheParallelSectionQ[ fib, connection, { } ] } ],
  { True, False, True, True, True, False },
  TestID -> "InfraParallelSectionQ-differs-from-ambient-continuity"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ { }, { } ], <| |> ] },
    ArcheParallelSectionQ[ fib, ArcheConnection[ { } ], ArcheSection[ <| |> ] ] ],
  True,
  TestID -> "InfraParallelSectionQ-empty-base-empty-section"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ PathGraph[ { 1, 2 } ], Identity ] },
    Head @ ArcheParallelSectionQ[ fib, ArcheConnection[ { } ], ArcheSection[ <| 1 -> 1, 2 -> 2 |> ] ] ],
  ArcheParallelSectionQ,
  TestID -> "InfraParallelSectionQ-requires-valid-complete-connection"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ GraphProduct[ CompleteGraph[ 3 ], CycleGraph[ 4 ], "Cartesian" ], Last ] },
    { sections = RandomArcheSection[ fib, All, Properties -> { "Continuous" } ] },
    { Length @ sections, ArcheContinuousSectionQ[ fib, sections ],
      Sort[ CountDistinct[ First /@ Values @ First @ # ] & /@ sections ] } ],
  { 3, True, { 1, 1, 1 } },
  TestID -> "RandomInfraSection-trivial-bundle-constant-sections"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CycleGraph[ 8 ], i |-> Mod[ i, 4, 1 ] ] },
    { RandomArcheSection[ fib, Properties -> { "Continuous" } ], RandomArcheSection[ fib, All, Properties -> { "Continuous" } ] } ],
  { { }, { } },
  TestID -> "InfraSection-connected-double-cover-has-no-continuous-section"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ Graph[ Range[ 6 ],
        { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ], UndirectedEdge[ 3, 5 ] } ],
      <| 1 -> "a", 2 -> "a", 3 -> "b", 4 -> "b", 5 -> "c", 6 -> "c" |> ] },
    { extensions = RandomArcheSection[ fib, ArcheSection[ <| "c" -> 5 |> ], All, Properties -> { "Continuous" } ] },
    { ArcheFibrationQ[ fib ], ArcheContinuousSectionQ[ fib, extensions ], extensions,
      RandomArcheSection[ fib, ArcheSection[ <| "a" -> 2 |> ], All, Properties -> { "Continuous" } ],
      Length @ RandomArcheSection[ fib, ArcheSection[ <| "c" -> 5 |> ], All ] } ],
  { False, True, { ArcheSection[ <| "a" -> 1, "b" -> 3, "c" -> 5 |> ] }, { }, 4 },
  TestID -> "InfraSection-general-fibered-graph-supports-sections-without-edge-lifting"
]

VerificationTest[
  With[ { fib = ArcheFiberedGraph[ CompleteGraph[ 4 ], <| 1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q" |> ],
      connection = ArcheConnection[ { UndirectedEdge[ 1, 3 ], UndirectedEdge[ 2, 4 ] } ] },
    { ArcheContinuousSectionQ[ fib, ArcheSection[ <| "p" -> 1, "q" -> 4 |> ] ],
      ArcheParallelSectionQ[ fib, connection, ArcheSection[ <| "p" -> 1, "q" -> 4 |> ] ],
      ArcheParallelSectionQ[ fib, connection, ArcheSection[ <| "p" -> 1, "q" -> 3 |> ] ] } ],
  { True, False, True },
  TestID -> "InfraParallelSection-general-fibered-graph-keeps-connection-relative-contract"
]

EndTestSection[ ]
