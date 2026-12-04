Needs["ArcheGeometry`"]

emergentTriangleHero[] :=
  GraphicsRow[
    Table[
      With[
        {g = (SeedRandom[2]; ArcheSubstrate["SquareTilingGraph", size, "KeepCoordinates" -> False])},
        {abc = triangleCorners[g]},
        {ab = ArcheSegment[abc[[1]], abc[[2]]]},
        {bc = ArcheSegment[abc[[2]], abc[[3]]]},
        {ca = ArcheSegment[abc[[3]], abc[[1]]]},
        ArcheSubstrateHighlight[g, {ab, bc, ca, abc}, ImageSize -> 420]],
      {size, {"Small", "Medium", "Large"}}],
    ImageSize -> Full, Spacings -> 20]

triangleCorners[g_] :=
  With[
    {c = First @ GraphCenter @ g, d = GraphDistanceMatrix @ g},
    {radius = Floor[GraphRadius[g]/2]},
    {shell = Keys @ ArcheMeasurement[g, ArcheShell[c, radius], "VertexDensity"]},
    {row = end |-> d[[VertexIndex[g, end], VertexIndex[g, #] & /@ shell]]},
    {a = First @ shell},
    {b = SelectFirst[Reverse @ SortBy[shell, v |-> d[[VertexIndex[g, a], VertexIndex[g, v]]]],
      v |-> ArcheMeasurement[g, ArcheSegment[a, v], "Cardinality"] > 1]},
    {thirdCandidates = shell[[Reverse @ Ordering[MapThread[Min, {row @ a, row @ b}]]]]},
    {a, b, SelectFirst[thirdCandidates,
      v |-> ArcheMeasurement[g, ArcheSegment[a, v], "Cardinality"] > 1 &&
        ArcheMeasurement[g, ArcheSegment[b, v], "Cardinality"] > 1]}]
