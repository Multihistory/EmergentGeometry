Needs["ProtoGeometry`"]

emergentTriangleHero[] :=
  GraphicsRow[
    Table[
      With[
        {g = (SeedRandom[2]; ProtoSubstrate["SquareTilingGraph", size, "KeepCoordinates" -> False])},
        {abc = triangleCorners[g]},
        {ab = ProtoSegment[abc[[1]], abc[[2]]]},
        {bc = ProtoSegment[abc[[2]], abc[[3]]]},
        {ca = ProtoSegment[abc[[3]], abc[[1]]]},
        ProtoSubstrateHighlight[g, {ab, bc, ca, abc}, ImageSize -> 420]],
      {size, {"Small", "Medium", "Large"}}],
    ImageSize -> Full, Spacings -> 20]

triangleCorners[g_] :=
  With[
    {c = First @ GraphCenter @ g, d = GraphDistanceMatrix @ g},
    {radius = Floor[GraphRadius[g]/2]},
    {shell = Keys @ ProtoMeasurement[g, ProtoShell[c, radius], "VertexDensity"]},
    {row = end |-> d[[VertexIndex[g, end], VertexIndex[g, #] & /@ shell]]},
    {a = First @ shell},
    {b = SelectFirst[Reverse @ SortBy[shell, v |-> d[[VertexIndex[g, a], VertexIndex[g, v]]]],
      v |-> ProtoMeasurement[g, ProtoSegment[a, v], "Cardinality"] > 1]},
    {thirdCandidates = shell[[Reverse @ Ordering[MapThread[Min, {row @ a, row @ b}]]]]},
    {a, b, SelectFirst[thirdCandidates,
      v |-> ProtoMeasurement[g, ProtoSegment[a, v], "Cardinality"] > 1 &&
        ProtoMeasurement[g, ProtoSegment[b, v], "Cardinality"] > 1]}]
