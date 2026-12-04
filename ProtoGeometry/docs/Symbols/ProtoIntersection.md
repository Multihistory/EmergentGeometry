---
Template: Symbol
Name: ProtoIntersection
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoIntersection
Keywords: [intersection, common vertices, density, symbolic object, Euclid I.1]
SeeAlso: [ProtoUnion, ProtoMeasurement, ProtoShell, ProtoPoint, RandomProtoPoint]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoIntersection]()[*g*, *s1*, *s2*, …]</code> gives the sorted list of the vertices of *g* common to all the vertex sets *sᵢ*.

<code>[ProtoIntersection]()[*obj1*, *obj2*]</code> is the intersection of two geometric objects, such as balls, shells and segments.

## Details & Options

The intersection is *S₁ ∩ S₂ ∩ …*. With a graph, each *sᵢ* is a vertex list, a density `<|v -> m, …|>` or a walk graph.

[ProtoIntersection]() of two objects is a symbolic object: [ProtoMeasurement]() evaluates it on a graph. Its vertex density is the product of the two densities on the common vertices, so on a vertex it counts the pairs of members, one of each object, that pass through it.

| Property | Value |
|---|---|
| `"VertexDensity"` | the product of the two densities on the common vertices |
| `"CountingMeasure"` | the number of common vertices |
| `"RiemannianMeasure"` | the number of common vertices all of whose neighbours are common |
| `"Subgraph"` | the subgraph induced on the common vertices |

It is a vertex set, not a family of paths: it has no `"Graph"`, `"Cardinality"` or `"Length"`.

In an [ProtoScene](), <code>[ProtoIntersection]()[*c1*, *c2*]</code> is the set of common points of two constructed objects, and <code>[ProtoPoint]()[[ProtoIntersection]()[*c1*, *c2*]]</code> picks one of them.

Corresponding notion in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Proposition I.1 | The two circles about the ends of a segment, through the other end, meet in the apex of an equilateral triangle. |

## Basic Examples

The circles of radius 4 about the centre *a* and about a point *b* at distance 4 meet in the apexes of the equilateral triangles on *ab*, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoShell[a, 4], ProtoShell[b, 4], ProtoIntersection[ProtoShell[a, 4], ProtoShell[b, 4]], {a, b}}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The common vertices of vertex lists:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, ProtoIntersection[g, {44, 45, 46}, {45, 46, 47}, {46, 47}]]
```

## Scope

The segment from *a* to *b* cut by the ball of radius 2 about *b*. The density is the number of shortest paths through each vertex, times 1:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  {cut = ProtoIntersection[ProtoSegment[a, b], ProtoBall[b, 2]]},
  ProtoSubstrateHighlight[g, {ProtoMeasurement[g, cut, "VertexDensity"], {a, b}}, PlotLabel -> ProtoMeasurement[g, cut, "VertexDensity"],
    ImageSize -> Medium]]
```

A density and a vertex list:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, ProtoIntersection[g, {45, 46, 47}, <|46 -> 2, 47 -> 1, 48 -> 3|>]]
```

## Properties and Relations

The density is a product. A segment met with its reverse has the squares of its counts:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  ProtoMeasurement[g, ProtoIntersection[ProtoSegment[a, b], ProtoSegment[b, a]], "VertexDensity"] ===
    (ProtoMeasurement[g, ProtoSegment[a, b], "VertexDensity"]^2)]
```

The support of the symbolic intersection is the intersection of the supports:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  Keys @ ProtoMeasurement[g, ProtoIntersection[ProtoShell[a, 4], ProtoShell[b, 4]], "VertexDensity"] ===
    ProtoIntersection[g, ProtoMeasurement[g, ProtoShell[a, 4], "VertexDensity"], ProtoMeasurement[g, ProtoShell[b, 4], "VertexDensity"]]]
```

## Possible Issues

With a graph the arguments are vertex sets. Geometric objects are not read, and the call stays unevaluated:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  Head @ ProtoIntersection[g, ProtoBall[a, 2], ProtoBall[a, 1]]]
```

A vertex that is not in *g* also leaves the call unevaluated. The corner 1 is not a vertex of the grid:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {VertexQ[g, 1], Head @ ProtoIntersection[g, {1, 2, 3}, {2, 3, 4}]}]
```
