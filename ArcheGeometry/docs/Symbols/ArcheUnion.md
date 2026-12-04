---
Template: Symbol
Name: ArcheUnion
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheUnion
Keywords: [union, region, vertex set, density, inclusion-exclusion]
SeeAlso: [ArcheIntersection, ArcheMeasurement, ArcheBall, RandomArchePoint, ArcheScene]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheUnion]()[*obj1*, *obj2*, …]</code> is the union of the regions *obj1*, *obj2*, ….

<code>[ArcheUnion]()[*g*, *s1*, *s2*, …]</code> gives the sorted union of the vertex sets *s1*, *s2*, … of *g*.

## Details & Options

The union of the regions *A* and *B* is *A ∪ B = {v : v ∈ A or v ∈ B}*.

[ArcheUnion]() of objects such as [ArcheBall]() or [ArcheSegment]() is a symbolic object: [ArcheMeasurement]() evaluates it on a graph, [ArcheSubstrateHighlight]() draws it and [RandomArchePoint]() draws points from it.

[ArcheMeasurement]() reads:

| Property | Value |
|---|---|
| `"VertexDensity"` | the sum of the vertex densities of the parts |
| `"EdgeDensity"` | the sum of the edge densities of the parts |
| `"Subgraph"` | the subgraph induced on the union |
| `"CountingMeasure"` | the number of vertices of the union |
| `"RiemannianMeasure"` | the number of vertices of the union all of whose neighbours lie in it |

The counting measure obeys inclusion–exclusion, *|A ∪ B| = |A| + |B| − |A ∩ B|*. The density of a union of balls is 2 on their intersection.

In <code>[ArcheUnion]()[*g*, *s1*, *s2*, …]</code> each *si* is a vertex list, a density `<|v -> m, …|>` or a [Graph]() whose vertices are taken.

In an [ArcheScene](), <code>[ArchePoint]()[[ArcheUnion]()[*a*, *b*]]</code> is a point of either object.

## Basic Examples

The union of two balls of radius 3 whose centres are 4 apart, on the square grid and on the square mesh. The vertices the balls share are drawn larger:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheUnion[ArcheBall[a, 3], ArcheBall[b, 3]], a, b}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Inclusion–exclusion on the grid: the union has 41 = 25 + 24 − 8 vertices. The second ball meets the rim and has 24:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  {ballA = ArcheBall[a, 3], ballB = ArcheBall[b, 3]},
  ArcheMeasurement[g, #, "CountingMeasure"] & /@
    {ArcheUnion[ballA, ballB], ballA, ballB, ArcheIntersection[ballA, ballB]}]
```

The union of vertex lists:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, ArcheUnion[g, {2, 3, 4}, {4, 5}, <|12 -> 1|>]]
```

## Scope

The density of the union is the sum of the densities. It is 2 on the 8 vertices the balls share, drawn larger:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  {density = ArcheMeasurement[g, ArcheUnion[ArcheBall[a, 3], ArcheBall[b, 3]], "VertexDensity"]},
  ArcheSubstrateHighlight[g, {density}, PlotLabel -> Counts[Values[density]], ImageSize -> Medium]]
```

In a scene, a point of the union of two unit balls takes every vertex of either ball:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 2], RandomSeeding -> 1]},
  {scene = ArcheScene[{ballA, ballB, p},
    {ballA == ArcheBall[a, 1], ballB == ArcheBall[b, 1], p == ArchePoint[ArcheUnion[ballA, ballB]]}]},
  Sort[ArcheSceneInstance[#, p] & /@ RandomArcheSceneInstance[scene, g, All]]]
```

## Properties and Relations

The points of a union are the vertices of its parts:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  Sort @ RandomArchePoint[g, ArcheUnion[ArcheShell[a, 2], ArcheShell[b, 2]], All] ===
    ArcheUnion[g, RandomArchePoint[g, ArcheShell[a, 2], All], RandomArchePoint[g, ArcheShell[b, 2], All]]]
```

## Possible Issues

With a graph, every vertex must be a vertex of *g*; otherwise the call stays unevaluated. The corner 1 is not a vertex of the grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {VertexQ[g, 1], Head @ ArcheUnion[g, {1, 2}, {3}]}]
```
