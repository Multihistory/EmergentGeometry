---
Template: Symbol
Name: ProtoPerpendicularBisector
Context: ProtoGeometry`
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoPerpendicularBisector
Keywords: [perpendicular bisector, equidistant locus, bisector, midpoint]
SeeAlso: [ProtoEquidistantSet, FindProtoEquidistantSet, ProtoMidpoint, ProtoMeasurement, ProtoRegionNearest, ProtoPlane]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoPerpendicularBisector]()[*p*, *q*]</code> is the perpendicular bisector of *p* and *q*: the vertices at equal distance from *p* and *q*.

## Details & Options

The bisector is *{v : d(p, v) = d(q, v) < ∞}*.

In the plane it is a line. On a graph it can be a line, a thick region or empty:

- In a bipartite graph, such as the square grid, *d(p, v) − d(q, v)* has the parity of *d(p, q)*, so at odd distance the bisector is empty.
- On the square grid, for *q* = *p* + (2, 0) it is the line *x* = 1 relative to *p*. For *q* = *p* + (*a*, *a*) it contains two whole quadrants, the bisector of the ℓ¹ norm.

The bisector need not separate *p* from *q*. [ProtoPlane]() is the family of separating sets.

[ProtoPerpendicularBisector]() is a symbolic object. [ProtoMeasurement]() reads its `"VertexDensity"`, 1 on every vertex of the bisector, its `"CountingMeasure"`, `"RiemannianMeasure"` and `"Subgraph"`. Its `"Cardinality"` is 1: the bisector is one vertex set, even when empty. <code>[ProtoMemberQ]()[*g*, *bisector*, *vs*]</code> tests whether *vs* is the whole bisector.

Equal anchors give their connected component. [ProtoEquidistantSet]() is the bisector of several points.

## Basic Examples

The bisector of the centre and a vertex at distance 2, on the triangular and the hexagonal tiling:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
    {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 2]},
    ProtoSubstrateHighlight[g, {ProtoPerpendicularBisector[p, q], p, q}]],
  {name, {"TriangularTilingGraph", "HexagonalTilingGraph"}}]
```

On the square grid the shape depends on the direction from *p* to *q*: a straight line, a staircase, two quadrants:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
  GraphicsRow @ Table[
    With[{q = First @ Keys @ Select[xy, # - xy[p] == offset &]},
      ProtoSubstrateHighlight[g, {ProtoPerpendicularBisector[p, q], p, q},
        PlotLabel -> ProtoMeasurement[g, ProtoPerpendicularBisector[p, q], "CountingMeasure"]]],
    {offset, {{2, 0}, {3, 1}, {2, 2}}}]]
```

## Scope

At odd distance on the square grid the bisector is empty:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  Table[ProtoMeasurement[g, ProtoPerpendicularBisector[p, RandomProtoPoint[g, ProtoShell[p, r], RandomSeeding -> 1]], "CountingMeasure"],
    {r, 1, 4}]]
```

Several properties at once. The bisector is one vertex set, so its cardinality is 1:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {bisector = ProtoPerpendicularBisector[p, RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]]},
  ProtoMeasurement[g, bisector, {"Cardinality", "CountingMeasure", "RiemannianMeasure"}]]
```

A random point of the bisector:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 4], RandomSeeding -> 1]},
  {x = RandomProtoPoint[g, ProtoPerpendicularBisector[p, q], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoPerpendicularBisector[p, q], p, q, x}, PlotLabel -> {GraphDistance[g, p, x], GraphDistance[g, q, x]},
    ImageSize -> Medium]]
```

## Properties and Relations

At even distance the [ProtoMidpoint]() is the part of the bisector inside the interval:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Medium"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 6], RandomSeeding -> 1]},
  {interval = Keys @ ProtoMeasurement[g, ProtoSegment[p, q], "VertexDensity"]},
  Intersection[Keys @ ProtoMeasurement[g, ProtoPerpendicularBisector[p, q], "VertexDensity"], interval] ==
    Keys @ ProtoMeasurement[g, ProtoMidpoint[p, q], "VertexDensity"]]
```

The equidistant set of three points is the intersection of two bisectors:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 4], RandomSeeding -> 1]}, {r = RandomProtoPoint[g, ProtoShell[p, 4], RandomSeeding -> 3]},
  Keys @ ProtoMeasurement[g, ProtoEquidistantSet[{p, q, r}], "VertexDensity"] ==
    Keys @ ProtoMeasurement[g, ProtoIntersection[ProtoPerpendicularBisector[p, q], ProtoPerpendicularBisector[q, r]], "VertexDensity"]]
```
