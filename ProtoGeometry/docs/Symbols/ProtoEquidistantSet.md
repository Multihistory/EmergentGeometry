---
Template: Symbol
Name: ProtoEquidistantSet
Context: ProtoGeometry`
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoEquidistantSet
Keywords: [equidistant locus, bisector, circumcentre, symbolic object]
SeeAlso: [ProtoPerpendicularBisector, FindProtoEquidistantSet, ProtoMeasurement, ProtoMemberQ, ProtoPoint]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoEquidistantSet]()[{*p1*, …, *pn*}]</code> is the set of the vertices at equal finite distance from all the points *pᵢ*.

## Details & Options

The set is *E(p₁, …, pₙ) = {v : d(p₁, v) = … = d(pₙ, v) < ∞}*, the intersection of the bisectors of consecutive points. For two points it is [ProtoPerpendicularBisector](). For three points it is the set of the circumcentres, which on a graph can be empty or have several vertices.

One point gives its connected component, no point the whole graph. Repeated points do not change the set.

[ProtoEquidistantSet]() is a symbolic object: [ProtoMeasurement]() evaluates it on a graph, and [FindProtoEquidistantSet]() gives the same set as a list. It has one member, the set itself.

| Property | Value |
|---|---|
| `"VertexDensity"` | 1 on each vertex of the set |
| `"Cardinality"` | 1, also when the set is empty |
| `"CountingMeasure"` | the number of vertices |
| `"RiemannianMeasure"` | the number of vertices all of whose neighbours lie in the set |
| `"Subgraph"` | the subgraph induced on the set |

<code>[RandomProtoPoint]()[*g*, [ProtoPoint]()[*set*]]</code> draws a vertex of the set.

## Basic Examples

The circumcentres of three points of the circle of radius 4, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoEquidistantSet[pts], pts}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The set is one object; on the mesh it has three vertices, none of them interior:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  ProtoMeasurement[g, ProtoEquidistantSet[pts], {"Cardinality", "CountingMeasure", "RiemannianMeasure"}]]
```

## Scope

For two points it is the perpendicular bisector:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoEquidistantSet[{a, b}], {a, b}},
    PlotLabel -> (ProtoMeasurement[g, ProtoEquidistantSet[{a, b}], "VertexDensity"] ===
      ProtoMeasurement[g, ProtoPerpendicularBisector[a, b], "VertexDensity"]),
    ImageSize -> Medium]]
```

A random circumcentre:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  RandomProtoPoint[g, ProtoPoint[ProtoEquidistantSet[pts]], RandomSeeding -> 1]]
```

## Properties and Relations

[ProtoMemberQ]() is true only for the whole set:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  {set = FindProtoEquidistantSet[g, pts]},
  {ProtoMemberQ[g, ProtoEquidistantSet[pts], set], ProtoMemberQ[g, ProtoEquidistantSet[pts], Rest[set]]}]
```

## Possible Issues

An empty set still counts as one object. Three points of the grid at the distances 11, 9 and 6 have no circumcentre:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {pts = RandomProtoPoint[g, 3, RandomSeeding -> 1]},
  ProtoMeasurement[g, ProtoEquidistantSet[pts], {"Cardinality", "CountingMeasure"}]]
```
