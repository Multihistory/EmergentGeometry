---
Template: Symbol
Name: ArcheEquidistantSet
Context: ArcheGeometry`
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheEquidistantSet
Keywords: [equidistant locus, bisector, circumcentre, symbolic object]
SeeAlso: [ArchePerpendicularBisector, FindArcheEquidistantSet, ArcheMeasurement, ArcheMemberQ, ArchePoint]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheEquidistantSet]()[{*p1*, …, *pn*}]</code> is the set of the vertices at equal finite distance from all the points *pᵢ*.

## Details & Options

The set is *E(p₁, …, pₙ) = {v : d(p₁, v) = … = d(pₙ, v) < ∞}*, the intersection of the bisectors of consecutive points. For two points it is [ArchePerpendicularBisector](). For three points it is the set of the circumcentres, which on a graph can be empty or have several vertices.

One point gives its connected component, no point the whole graph. Repeated points do not change the set.

[ArcheEquidistantSet]() is a symbolic object: [ArcheMeasurement]() evaluates it on a graph, and [FindArcheEquidistantSet]() gives the same set as a list. It has one member, the set itself.

| Property | Value |
|---|---|
| `"VertexDensity"` | 1 on each vertex of the set |
| `"Cardinality"` | 1, also when the set is empty |
| `"CountingMeasure"` | the number of vertices |
| `"RiemannianMeasure"` | the number of vertices all of whose neighbours lie in the set |
| `"Subgraph"` | the subgraph induced on the set |

<code>[RandomArchePoint]()[*g*, [ArchePoint]()[*set*]]</code> draws a vertex of the set.

## Basic Examples

The circumcentres of three points of the circle of radius 4, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {pts = RandomArchePoint[g, ArcheShell[c, 4], 3, RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheEquidistantSet[pts], pts}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The set is one object; on the mesh it has three vertices, none of them interior:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomArchePoint[g, ArcheShell[c, 4], 3, RandomSeeding -> 1]},
  ArcheMeasurement[g, ArcheEquidistantSet[pts], {"Cardinality", "CountingMeasure", "RiemannianMeasure"}]]
```

## Scope

For two points it is the perpendicular bisector:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheEquidistantSet[{a, b}], {a, b}},
    PlotLabel -> (ArcheMeasurement[g, ArcheEquidistantSet[{a, b}], "VertexDensity"] ===
      ArcheMeasurement[g, ArchePerpendicularBisector[a, b], "VertexDensity"]),
    ImageSize -> Medium]]
```

A random circumcentre:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomArchePoint[g, ArcheShell[c, 4], 3, RandomSeeding -> 1]},
  RandomArchePoint[g, ArchePoint[ArcheEquidistantSet[pts]], RandomSeeding -> 1]]
```

## Properties and Relations

[ArcheMemberQ]() is true only for the whole set:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomArchePoint[g, ArcheShell[c, 4], 3, RandomSeeding -> 1]},
  {set = FindArcheEquidistantSet[g, pts]},
  {ArcheMemberQ[g, ArcheEquidistantSet[pts], set], ArcheMemberQ[g, ArcheEquidistantSet[pts], Rest[set]]}]
```

## Possible Issues

An empty set still counts as one object. Three points of the grid at the distances 11, 9 and 6 have no circumcentre:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {pts = RandomArchePoint[g, 3, RandomSeeding -> 1]},
  ArcheMeasurement[g, ArcheEquidistantSet[pts], {"Cardinality", "CountingMeasure"}]]
```
