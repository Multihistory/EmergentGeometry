---
Template: Symbol
Name: ArcheRegionNearest
Context: ArcheGeometry`
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheRegionNearest
Keywords: [nearest point, metric projection, closest point, region, distance]
SeeAlso: [RandomArcheRegionNearest, ArcheMeasurement, ArcheDistance, ArcheBall, ArchePoint, RegionNearest]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheRegionNearest]()[*reg*, *p*]</code> is the set of vertices of the region *reg* nearest to the vertex *p*, with all ties.

## Details & Options

With *S* the support of *reg*, the set is *{v ∈ S : d(p, v) = d(p, S)}*, where *d(p, S) = min d(p, u)* over the *u* in *S* reachable from *p*. It is the graph analogue of [RegionNearest](), the metric projection of *p* onto *reg*.

In the plane the nearest point of a convex region is unique. On a graph it is not: on the square grid a whole side of a ball can be nearest.

If *p* lies in *reg*, the set is {*p*}. An empty or unreachable region gives the empty set.

The region can be a symbolic region ([ArcheBall](), [ArcheShell](), [ArcheSegment](), …), a vertex, a vertex list or an association of masses. The masses fix the support and do not weight the distance.

[ArcheRegionNearest]() is a symbolic object. [ArcheMeasurement]() reads its `"VertexDensity"`, 1 on every nearest vertex, its `"Cardinality"` and `"CountingMeasure"`, the number of nearest vertices, `"Subgraph"` and `"RiemannianMeasure"`. [RandomArcheRegionNearest]() draws a nearest vertex, and <code>[ArcheMemberQ]()[*g*, *nearest*, *v*]</code> tests one.

## Basic Examples

The vertices of the ball of radius 2 about the centre nearest to a vertex at distance 5:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {p = RandomArchePoint[g, ArcheShell[c, 5], RandomSeeding -> 3]},
    ArcheSubstrateHighlight[g, {ArcheBall[c, 2], ArcheRegionNearest[ArcheBall[c, 2], p], p}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

On the grid the nearest set depends on the direction. Straight out from a corner of the ball one vertex is nearest; facing a side, the whole side, three vertices:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
  GraphicsRow @ Table[
    With[{p = First @ Keys @ Select[xy, # - xy[c] == offset &]},
      ArcheSubstrateHighlight[g, {ArcheBall[c, 2], ArcheRegionNearest[ArcheBall[c, 2], p], p},
        PlotLabel -> ArcheMeasurement[g, ArcheRegionNearest[ArcheBall[c, 2], p], "Cardinality"]]],
    {offset, {{4, 0}, {3, 2}}}]]
```

## Scope

Every vertex of a shell is nearest to its centre:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  ArcheMeasurement[g, ArcheRegionNearest[ArcheShell[c, 3], c], "CountingMeasure"] == ArcheMeasurement[g, ArcheShell[c, 3], "CountingMeasure"]]
```

The vertices of a segment nearest to a vertex off it. Four of them tie:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {seg = ArcheSegment[a, RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]]},
  {p = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 4]},
  ArcheSubstrateHighlight[g, {seg, ArcheRegionNearest[seg, p], p}, PlotLabel -> ArcheMeasurement[g, ArcheRegionNearest[seg, p], "Cardinality"],
    ImageSize -> Medium]]
```

[RandomArcheRegionNearest]() draws one nearest vertex:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]}, {p = First @ Keys @ Select[xy, # - xy[c] == {3, 2} &]},
  {RandomArcheRegionNearest[g, ArcheRegionNearest[ArcheBall[c, 2], p], RandomSeeding -> 1],
   RandomArcheRegionNearest[g, ArcheRegionNearest[ArcheBall[c, 2], p], All]}]
```

## Properties and Relations

A vertex of the region is its own nearest vertex:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomArchePoint[g, ArcheBall[c, 2], RandomSeeding -> 1]},
  Keys @ ArcheMeasurement[g, ArcheRegionNearest[ArcheBall[c, 2], p], "VertexDensity"] == {p}]
```

The nearest vertices lie at the distance [ArcheDistance]() gives:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomArchePoint[g, ArcheShell[c, 5], RandomSeeding -> 1]},
  {nearest = Keys @ ArcheMeasurement[g, ArcheRegionNearest[ArcheBall[c, 2], p], "VertexDensity"]},
  Union[GraphDistance[g, p, #] & /@ nearest] == {ArcheDistance[g, ArcheBall[c, 2], p]}]
```
