---
Template: Symbol
Name: FindProtoEquidistantSet
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/FindProtoEquidistantSet
SeeAlso: [ProtoEquidistantSet, FindProtoBisectingHyperplane, ProtoPerpendicularBisector, ProtoMeasurement]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[FindProtoEquidistantSet]()[*g*, {*p1*, …, *pn*}]</code> gives the sorted list of the vertices at equal finite distance from all the points *pᵢ*.

<code>[FindProtoEquidistantSet]()[*g*, {*p1*, …, *pn*}, {*lo*, *hi*}]</code> gives the vertices *v* with *lo ≤ d(pᵢ, v) − d(pᵢ₊₁, v) ≤ hi* for each *i*.

## Details & Options

The equidistant set is *E(p₁, …, pₙ) = {v : d(p₁, v) = … = d(pₙ, v) < ∞}*. For a single point it is the set of vertices reachable from that point. For two points it is their bisector. For three points its vertices are metric circumcentres. A separating [ProtoCircle]() through the points also requires an admissible cycle.

In the plane three points not on a line have one circumcentre. On a graph there can be none or several, at different radii.

On a bipartite graph, such as the square grid, the set is empty when two of the points are at odd distance. The slab form thickens each bisector and catches the vertices next to the missing one.

[ProtoEquidistantSet]() is the same set as a symbolic object.

## Basic Examples

The equidistant set of three points of the circle of radius 4, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {FindProtoEquidistantSet[g, pts], pts}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

On the grid the only circumcentre is the centre. On the mesh there are three, at the radii 4, 3 and 5:

```wl
Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
    AssociationMap[v |-> GraphDistance[g, v, #] & /@ pts, FindProtoEquidistantSet[g, pts]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

For two points it is the bisector:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  FindProtoEquidistantSet[g, {a, b}] === FindProtoBisectingHyperplane[g, a, b]]
```

Three points of the grid at the distances 11, 9 and 6 have no circumcentre. The slab {−1, 1} has two vertices:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {pts = RandomProtoPoint[g, 3, RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {FindProtoEquidistantSet[g, pts, {-1, 1}], pts},
    PlotLabel -> {GraphDistance[g, ##] & @@@ Subsets[pts, {2}], FindProtoEquidistantSet[g, pts]}, ImageSize -> Medium]]
```

## Properties and Relations

It is the support of [ProtoEquidistantSet]():

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  FindProtoEquidistantSet[g, pts] === Keys @ ProtoMeasurement[g, ProtoEquidistantSet[pts], "VertexDensity"]]
```
