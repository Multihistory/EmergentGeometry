---
Template: Symbol
Name: ArcheIntersection
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheIntersection
Keywords: [intersection, common vertices, density, symbolic object, Euclid I.1]
SeeAlso: [ArcheUnion, ArcheMeasurement, ArcheShell, ArchePoint, RandomArchePoint]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheIntersection]()[*g*, *s1*, *s2*, …]</code> gives the sorted list of the vertices of *g* common to all the vertex sets *sᵢ*.

<code>[ArcheIntersection]()[*obj1*, *obj2*]</code> is the intersection of two geometric objects, such as balls, shells and segments.

## Details & Options

The intersection is *S₁ ∩ S₂ ∩ …*. With a graph, each *sᵢ* is a vertex list, a density `<|v -> m, …|>` or a walk graph.

[ArcheIntersection]() of two objects is a symbolic object: [ArcheMeasurement]() evaluates it on a graph. Its vertex density is the product of the two densities on the common vertices, so on a vertex it counts the pairs of members, one of each object, that pass through it.

| Property | Value |
|---|---|
| `"VertexDensity"` | the product of the two densities on the common vertices |
| `"CountingMeasure"` | the number of common vertices |
| `"RiemannianMeasure"` | the number of common vertices all of whose neighbours are common |
| `"Subgraph"` | the subgraph induced on the common vertices |

It is a vertex set, not a family of paths: it has no `"Graph"`, `"Cardinality"` or `"Length"`.

In an [ArcheScene](), <code>[ArcheIntersection]()[*c1*, *c2*]</code> is the set of common points of two constructed objects, and <code>[ArchePoint]()[[ArcheIntersection]()[*c1*, *c2*]]</code> picks one of them.

Corresponding notion in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Proposition I.1 | The two circles about the ends of a segment, through the other end, meet in the apex of an equilateral triangle. |

## Basic Examples

The circles of radius 4 about the centre *a* and about a point *b* at distance 4 meet in the apexes of the equilateral triangles on *ab*, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheShell[a, 4], ArcheShell[b, 4], ArcheIntersection[ArcheShell[a, 4], ArcheShell[b, 4]], {a, b}}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The common vertices of vertex lists:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, ArcheIntersection[g, {44, 45, 46}, {45, 46, 47}, {46, 47}]]
```

## Scope

The segment from *a* to *b* cut by the ball of radius 2 about *b*. The density is the number of shortest paths through each vertex, times 1:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  {cut = ArcheIntersection[ArcheSegment[a, b], ArcheBall[b, 2]]},
  ArcheSubstrateHighlight[g, {ArcheMeasurement[g, cut, "VertexDensity"], {a, b}}, PlotLabel -> ArcheMeasurement[g, cut, "VertexDensity"],
    ImageSize -> Medium]]
```

A density and a vertex list:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, ArcheIntersection[g, {45, 46, 47}, <|46 -> 2, 47 -> 1, 48 -> 3|>]]
```

## Properties and Relations

The density is a product. A segment met with its reverse has the squares of its counts:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  ArcheMeasurement[g, ArcheIntersection[ArcheSegment[a, b], ArcheSegment[b, a]], "VertexDensity"] ===
    (ArcheMeasurement[g, ArcheSegment[a, b], "VertexDensity"]^2)]
```

The support of the symbolic intersection is the intersection of the supports:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  Keys @ ArcheMeasurement[g, ArcheIntersection[ArcheShell[a, 4], ArcheShell[b, 4]], "VertexDensity"] ===
    ArcheIntersection[g, ArcheMeasurement[g, ArcheShell[a, 4], "VertexDensity"], ArcheMeasurement[g, ArcheShell[b, 4], "VertexDensity"]]]
```

## Possible Issues

With a graph the arguments are vertex sets. Geometric objects are not read, and the call stays unevaluated:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  Head @ ArcheIntersection[g, ArcheBall[a, 2], ArcheBall[a, 1]]]
```

A vertex that is not in *g* also leaves the call unevaluated. The corner 1 is not a vertex of the grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {VertexQ[g, 1], Head @ ArcheIntersection[g, {1, 2, 3}, {2, 3, 4}]}]
```
