VerificationTest[
  BlockRandom[
    SeedRandom[ 419 ];
    With[
      { base = Graph[ { "a", { "b", 1 }, "c", point[ 0 ] },
          { UndirectedEdge[ "a", { "b", 1 } ], UndirectedEdge[ { "b", 1 }, "c" ] } ],
        predicates = <| "EqualFiberSizes" -> ProtoEqualFiberSizesQ, "IsomorphicFibers" -> ProtoIsomorphicFibersQ,
          "Fibration" -> ProtoFibrationQ, "AtMostOneEdgeLift" -> ProtoAtMostOneEdgeLiftQ,
          "UniqueEdgeLifting" -> ProtoUniqueEdgeLiftingQ, "FiberBundle" -> ProtoFiberBundleQ, "Covering" -> ProtoCoveringQ |> },
      Select[ Subsets[ Keys[ predicates ] ], properties |-> With[
        { fibered = RandomProtoFiberedGraph[ base, Properties -> properties, "VerticalVertexCount" -> { 2, 3 }, RandomSeeding -> None ] },
        ! TrueQ[ ProtoFiberedGraphQ[ fibered ] &&
          Sort[ VertexList @ ProtoBaseSpace[ fibered ] ] === Sort[ VertexList[ base ] ] &&
          Sort[ Sort /@ ( List @@@ EdgeList @ ProtoBaseSpace[ fibered ] ) ] ===
            Sort[ Sort /@ ( List @@@ EdgeList[ base ] ) ] &&
          AllTrue[ properties, Lookup[ predicates, # ][ fibered ] & ] ] ] ] ] ],
  { },
  TestID -> "all-property-combinations-preserve-literal-base-and-requested-laws"
]
