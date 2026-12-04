VerificationTest[
  BlockRandom[
    SeedRandom[ 419 ];
    With[
      { base = Graph[ { "a", { "b", 1 }, "c", point[ 0 ] },
          { UndirectedEdge[ "a", { "b", 1 } ], UndirectedEdge[ { "b", 1 }, "c" ] } ],
        predicates = <| "EqualFiberSizes" -> ArcheEqualFiberSizesQ, "IsomorphicFibers" -> ArcheIsomorphicFibersQ,
          "Fibration" -> ArcheFibrationQ, "AtMostOneEdgeLift" -> ArcheAtMostOneEdgeLiftQ,
          "UniqueEdgeLifting" -> ArcheUniqueEdgeLiftingQ, "FiberBundle" -> ArcheFiberBundleQ, "Covering" -> ArcheCoveringQ |> },
      Select[ Subsets[ Keys[ predicates ] ], properties |-> With[
        { fibered = RandomArcheFiberedGraph[ base, Properties -> properties, "VerticalVertexCount" -> { 2, 3 }, RandomSeeding -> None ] },
        ! TrueQ[ ArcheFiberedGraphQ[ fibered ] &&
          Sort[ VertexList @ ArcheBaseSpace[ fibered ] ] === Sort[ VertexList[ base ] ] &&
          Sort[ Sort /@ ( List @@@ EdgeList @ ArcheBaseSpace[ fibered ] ) ] ===
            Sort[ Sort /@ ( List @@@ EdgeList[ base ] ) ] &&
          AllTrue[ properties, Lookup[ predicates, # ][ fibered ] & ] ] ] ] ] ],
  { },
  TestID -> "all-property-combinations-preserve-literal-base-and-requested-laws"
]
