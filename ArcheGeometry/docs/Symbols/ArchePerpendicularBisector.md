---
Template: Symbol
Name: ArchePerpendicularBisector
Context: ArcheGeometry`
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArchePerpendicularBisector
Keywords: [perpendicular bisector, equidistant locus, bisector, midpoint]
SeeAlso: [ArcheEquidistantSet, FindArcheEquidistantSet, ArcheMidpoint, ArcheMeasurement, ArcheRegionNearest, ArchePlane]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArchePerpendicularBisector]()[*p*, *q*]</code> is the perpendicular bisector of *p* and *q*: the vertices at equal distance from *p* and *q*.

## Details & Options

The bisector is *{v : d(p, v) = d(q, v) < ∞}*.

In the plane it is a line. On a graph it can be a line, a thick region or empty:

- In a bipartite graph, such as the square grid, *d(p, v) − d(q, v)* has the parity of *d(p, q)*, so at odd distance the bisector is empty.
- On the square grid, for *q* = *p* + (2, 0) it is the line *x* = 1 relative to *p*. For *q* = *p* + (*a*, *a*) it contains two whole quadrants, the bisector of the ℓ¹ norm.

The bisector need not separate *p* from *q*. [ArchePlane]() is the family of separating sets.

[ArchePerpendicularBisector]() is a symbolic object. [ArcheMeasurement]() reads its `"VertexDensity"`, 1 on every vertex of the bisector, its `"CountingMeasure"`, `"RiemannianMeasure"` and `"Subgraph"`. Its `"Cardinality"` is 1: the bisector is one vertex set, even when empty. <code>[ArcheMemberQ]()[*g*, *bisector*, *vs*]</code> tests whether *vs* is the whole bisector.

Equal anchors give their connected component. [ArcheEquidistantSet]() is the bisector of several points.

## Basic Examples

The bisector of the centre and a vertex at distance 2, on the triangular and the hexagonal tiling:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
    {q = RandomArchePoint[g, ArcheShell[p, 2], RandomSeeding -> 2]},
    ArcheSubstrateHighlight[g, {ArchePerpendicularBisector[p, q], p, q}]],
  {name, {"TriangularTilingGraph", "HexagonalTilingGraph"}}]
```

On the square grid the shape depends on the direction from *p* to *q*: a straight line, a staircase, two quadrants:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
  GraphicsRow @ Table[
    With[{q = First @ Keys @ Select[xy, # - xy[p] == offset &]},
      ArcheSubstrateHighlight[g, {ArchePerpendicularBisector[p, q], p, q},
        PlotLabel -> ArcheMeasurement[g, ArchePerpendicularBisector[p, q], "CountingMeasure"]]],
    {offset, {{2, 0}, {3, 1}, {2, 2}}}]]
```

## Scope

At odd distance on the square grid the bisector is empty:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  Table[ArcheMeasurement[g, ArchePerpendicularBisector[p, RandomArchePoint[g, ArcheShell[p, r], RandomSeeding -> 1]], "CountingMeasure"],
    {r, 1, 4}]]
```

Several properties at once. The bisector is one vertex set, so its cardinality is 1:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {bisector = ArchePerpendicularBisector[p, RandomArchePoint[g, ArcheShell[p, 2], RandomSeeding -> 1]]},
  ArcheMeasurement[g, bisector, {"Cardinality", "CountingMeasure", "RiemannianMeasure"}]]
```

A random point of the bisector:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomArchePoint[g, ArcheShell[p, 4], RandomSeeding -> 1]},
  {x = RandomArchePoint[g, ArchePerpendicularBisector[p, q], RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArchePerpendicularBisector[p, q], p, q, x}, PlotLabel -> {GraphDistance[g, p, x], GraphDistance[g, q, x]},
    ImageSize -> Medium]]
```

## Properties and Relations

At even distance the [ArcheMidpoint]() is the part of the bisector inside the interval:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Medium"]}, {p = First @ GraphCenter[g]},
  {q = RandomArchePoint[g, ArcheShell[p, 6], RandomSeeding -> 1]},
  {interval = Keys @ ArcheMeasurement[g, ArcheSegment[p, q], "VertexDensity"]},
  Intersection[Keys @ ArcheMeasurement[g, ArchePerpendicularBisector[p, q], "VertexDensity"], interval] ==
    Keys @ ArcheMeasurement[g, ArcheMidpoint[p, q], "VertexDensity"]]
```

The equidistant set of three points is the intersection of two bisectors:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomArchePoint[g, ArcheShell[p, 4], RandomSeeding -> 1]}, {r = RandomArchePoint[g, ArcheShell[p, 4], RandomSeeding -> 3]},
  Keys @ ArcheMeasurement[g, ArcheEquidistantSet[{p, q, r}], "VertexDensity"] ==
    Keys @ ArcheMeasurement[g, ArcheIntersection[ArchePerpendicularBisector[p, q], ArchePerpendicularBisector[q, r]], "VertexDensity"]]
```
