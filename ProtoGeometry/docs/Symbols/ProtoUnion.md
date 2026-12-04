---
Template: Symbol
Name: ProtoUnion
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoUnion
Keywords: [union, region, vertex set, density, inclusion-exclusion]
SeeAlso: [ProtoIntersection, ProtoMeasurement, ProtoBall, RandomProtoPoint, ProtoScene]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoUnion]()[*obj1*, *obj2*, …]</code> is the union of the regions *obj1*, *obj2*, ….

<code>[ProtoUnion]()[*g*, *s1*, *s2*, …]</code> gives the sorted union of the vertex sets *s1*, *s2*, … of *g*.

## Details & Options

The union of the regions *A* and *B* is *A ∪ B = {v : v ∈ A or v ∈ B}*.

[ProtoUnion]() of objects such as [ProtoBall]() or [ProtoSegment]() is a symbolic object: [ProtoMeasurement]() evaluates it on a graph, [ProtoSubstrateHighlight]() draws it and [RandomProtoPoint]() draws points from it.

[ProtoMeasurement]() reads:

| Property | Value |
|---|---|
| `"VertexDensity"` | the sum of the vertex densities of the parts |
| `"EdgeDensity"` | the sum of the edge densities of the parts |
| `"Subgraph"` | the subgraph induced on the union |
| `"CountingMeasure"` | the number of vertices of the union |
| `"RiemannianMeasure"` | the number of vertices of the union all of whose neighbours lie in it |

The counting measure obeys inclusion–exclusion, *|A ∪ B| = |A| + |B| − |A ∩ B|*. The density of a union of balls is 2 on their intersection.

In <code>[ProtoUnion]()[*g*, *s1*, *s2*, …]</code> each *si* is a vertex list, a density `<|v -> m, …|>` or a [Graph]() whose vertices are taken.

In an [ProtoScene](), <code>[ProtoPoint]()[[ProtoUnion]()[*a*, *b*]]</code> is a point of either object.

## Basic Examples

The union of two balls of radius 3 whose centres are 4 apart, on the square grid and on the square mesh. The vertices the balls share are drawn larger:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoUnion[ProtoBall[a, 3], ProtoBall[b, 3]], a, b}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Inclusion–exclusion on the grid: the union has 41 = 25 + 24 − 8 vertices. The second ball meets the rim and has 24:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  {ballA = ProtoBall[a, 3], ballB = ProtoBall[b, 3]},
  ProtoMeasurement[g, #, "CountingMeasure"] & /@
    {ProtoUnion[ballA, ballB], ballA, ballB, ProtoIntersection[ballA, ballB]}]
```

The union of vertex lists:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, ProtoUnion[g, {2, 3, 4}, {4, 5}, <|12 -> 1|>]]
```

## Scope

The density of the union is the sum of the densities. It is 2 on the 8 vertices the balls share, drawn larger:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  {density = ProtoMeasurement[g, ProtoUnion[ProtoBall[a, 3], ProtoBall[b, 3]], "VertexDensity"]},
  ProtoSubstrateHighlight[g, {density}, PlotLabel -> Counts[Values[density]], ImageSize -> Medium]]
```

In a scene, a point of the union of two unit balls takes every vertex of either ball:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 2], RandomSeeding -> 1]},
  {scene = ProtoScene[{ballA, ballB, p},
    {ballA == ProtoBall[a, 1], ballB == ProtoBall[b, 1], p == ProtoPoint[ProtoUnion[ballA, ballB]]}]},
  Sort[ProtoSceneInstance[#, p] & /@ RandomProtoSceneInstance[scene, g, All]]]
```

## Properties and Relations

The points of a union are the vertices of its parts:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  Sort @ RandomProtoPoint[g, ProtoUnion[ProtoShell[a, 2], ProtoShell[b, 2]], All] ===
    ProtoUnion[g, RandomProtoPoint[g, ProtoShell[a, 2], All], RandomProtoPoint[g, ProtoShell[b, 2], All]]]
```

## Possible Issues

With a graph, every vertex must be a vertex of *g*; otherwise the call stays unevaluated. The corner 1 is not a vertex of the grid:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {VertexQ[g, 1], Head @ ProtoUnion[g, {1, 2}, {3}]}]
```
