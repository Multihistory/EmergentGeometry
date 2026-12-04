---
Template: Symbol
Name: ArcheDistance
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheDistance
Keywords: [distance, set distance, graph distance, region, ball, aggregation]
SeeAlso: [ArcheBall, ArcheShell, ArcheSegment, ArcheMeasurement, ArcheScene, GraphDistance]
RelatedGuides: [RiemannianArcheGeometry]
---

## Usage

<code>[ArcheDistance]()[*g*, *p*, *q*]</code> gives the distance in *g* between *p* and *q*: the least graph distance from a vertex of *p* to a vertex of *q*.

## Details & Options

For vertex sets *P* and *Q* the distance is *d(P, Q) = min d(p, q)* over *p* in *P* and *q* in *Q*. For two vertices it is [GraphDistance]().

*p* and *q* can be vertices, vertex lists, densities `<|v -> m, …|>` (the vertices with *m* ≠ 0), subgraphs, or regions such as [ArcheBall](), [ArcheShell]() and [ArcheSegment](). A list that is itself a vertex of *g* is read as that vertex.

It is not a metric on sets: *d(P, Q)* = 0 whenever *P* and *Q* meet, and the triangle inequality fails.

In any connected graph two balls are at distance *max(0, d(a, b) − r − s)*: a shortest path from *a* to *b* leaves the first ball at step *r* and enters the second *s* steps before *b*.

An empty set, or sets in different components, are at distance [Infinity](), whatever the aggregation.

`"Aggregation"` replaces the minimum by another function of the list of all pair distances:

| Option | Default | Values |
|---|---|---|
| `"Aggregation"` | [Min]() | [Max](), [Mean](), or any function of a list of distances |

In an [ArcheScene](), <code>[ArcheDistance]()[*p*, *q*]</code> is the distance on the graph the scene is solved on.

## Basic Examples

The distance between a ball of radius 2 about the centre and a ball of radius 1 about a vertex 6 away, on the square grid and on the square mesh. It is 6 − 2 − 1 = 3:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomArchePoint[g, ArcheShell[a, 6], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheBall[a, 2], ArcheBall[b, 1], a, b},
      PlotLabel -> ArcheDistance[g, ArcheBall[a, 2], ArcheBall[b, 1]]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Between two vertices it is the graph distance:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, RandomSeeding -> 1]},
  {ArcheDistance[g, a, b], GraphDistance[g, a, b]}]
```

## Scope

The distance from a vertex to a segment is the distance to its nearest shortest path. Each vertex of the grid sized by its distance to the segment drawn:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {seg = ArcheSegment[a, RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]]},
  {distances = AssociationMap[v |-> ArcheDistance[g, v, seg], VertexList[g]]},
  ArcheSubstrateHighlight[g, {distances, seg}, ImageSize -> Medium]]
```

A density counts only the vertices of nonzero weight:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {ArcheDistance[g, <|a -> 1, 46 -> 1|>, 47], ArcheDistance[g, <|a -> 1, 46 -> 0|>, 47]}]
```

## Options

### Aggregation

The least, the greatest and the mean distance between two shells about the centre of the grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  Table[ArcheDistance[g, ArcheShell[a, 2], ArcheShell[a, 4], "Aggregation" -> f], {f, {Min, Max, Mean}}]]
```

## Properties and Relations

The distance between balls is *max(0, d(a, b) − r − s)*. On the mesh, for a vertex at distance 8 from the centre and all radii *r*, *s* ≤ 4:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Medium"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 8], RandomSeeding -> 1]},
  And @@ Flatten @ Table[ArcheDistance[g, ArcheBall[a, r], ArcheBall[b, s]] == Max[0, 8 - r - s], {r, 0, 4}, {s, 0, 4}]]
```

## Possible Issues

An empty set is at distance [Infinity]() from everything, also under `"Aggregation" -> Max`, where the maximum of no distances would be −[Infinity]():

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {ArcheDistance[g, {}, a], ArcheDistance[g, {}, a, "Aggregation" -> Max]}]
```

Vertices in different components are at distance [Infinity]():

```wl
ArcheDistance[GraphDisjointUnion[CycleGraph[3], CycleGraph[3]], 1, 4]
```
