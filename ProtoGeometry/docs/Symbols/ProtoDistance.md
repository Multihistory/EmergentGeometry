---
Template: Symbol
Name: ProtoDistance
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoDistance
Keywords: [distance, set distance, graph distance, region, ball, aggregation]
SeeAlso: [ProtoBall, ProtoShell, ProtoSegment, ProtoMeasurement, ProtoScene, GraphDistance]
RelatedGuides: [RiemannianProtoGeometry]
---

## Usage

<code>[ProtoDistance]()[*g*, *p*, *q*]</code> gives the distance in *g* between *p* and *q*: the least graph distance from a vertex of *p* to a vertex of *q*.

## Details & Options

For vertex sets *P* and *Q* the distance is *d(P, Q) = min d(p, q)* over *p* in *P* and *q* in *Q*. For two vertices it is [GraphDistance]().

*p* and *q* can be vertices, vertex lists, densities `<|v -> m, …|>` (the vertices with *m* ≠ 0), subgraphs, or regions such as [ProtoBall](), [ProtoShell]() and [ProtoSegment](). A list that is itself a vertex of *g* is read as that vertex.

It is not a metric on sets: *d(P, Q)* = 0 whenever *P* and *Q* meet, and the triangle inequality fails.

In any connected graph two balls are at distance *max(0, d(a, b) − r − s)*: a shortest path from *a* to *b* leaves the first ball at step *r* and enters the second *s* steps before *b*.

An empty set, or sets in different components, are at distance [Infinity](), whatever the aggregation.

`"Aggregation"` replaces the minimum by another function of the list of all pair distances:

| Option | Default | Values |
|---|---|---|
| `"Aggregation"` | [Min]() | [Max](), [Mean](), or any function of a list of distances |

In an [ProtoScene](), <code>[ProtoDistance]()[*p*, *q*]</code> is the distance on the graph the scene is solved on.

## Basic Examples

The distance between a ball of radius 2 about the centre and a ball of radius 1 about a vertex 6 away, on the square grid and on the square mesh. It is 6 − 2 − 1 = 3:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomProtoPoint[g, ProtoShell[a, 6], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoBall[a, 2], ProtoBall[b, 1], a, b},
      PlotLabel -> ProtoDistance[g, ProtoBall[a, 2], ProtoBall[b, 1]]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Between two vertices it is the graph distance:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, RandomSeeding -> 1]},
  {ProtoDistance[g, a, b], GraphDistance[g, a, b]}]
```

## Scope

The distance from a vertex to a segment is the distance to its nearest shortest path. Each vertex of the grid sized by its distance to the segment drawn:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {seg = ProtoSegment[a, RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 1]]},
  {distances = AssociationMap[v |-> ProtoDistance[g, v, seg], VertexList[g]]},
  ProtoSubstrateHighlight[g, {distances, seg}, ImageSize -> Medium]]
```

A density counts only the vertices of nonzero weight:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {ProtoDistance[g, <|a -> 1, 46 -> 1|>, 47], ProtoDistance[g, <|a -> 1, 46 -> 0|>, 47]}]
```

## Options

### Aggregation

The least, the greatest and the mean distance between two shells about the centre of the grid:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  Table[ProtoDistance[g, ProtoShell[a, 2], ProtoShell[a, 4], "Aggregation" -> f], {f, {Min, Max, Mean}}]]
```

## Properties and Relations

The distance between balls is *max(0, d(a, b) − r − s)*. On the mesh, for a vertex at distance 8 from the centre and all radii *r*, *s* ≤ 4:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Medium"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 8], RandomSeeding -> 1]},
  And @@ Flatten @ Table[ProtoDistance[g, ProtoBall[a, r], ProtoBall[b, s]] == Max[0, 8 - r - s], {r, 0, 4}, {s, 0, 4}]]
```

## Possible Issues

An empty set is at distance [Infinity]() from everything, also under `"Aggregation" -> Max`, where the maximum of no distances would be −[Infinity]():

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {ProtoDistance[g, {}, a], ProtoDistance[g, {}, a, "Aggregation" -> Max]}]
```

Vertices in different components are at distance [Infinity]():

```wl
ProtoDistance[GraphDisjointUnion[CycleGraph[3], CycleGraph[3]], 1, 4]
```
