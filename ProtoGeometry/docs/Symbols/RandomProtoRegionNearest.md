---
Template: Symbol
Name: RandomProtoRegionNearest
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoRegionNearest
Keywords: [nearest point, projection, distance to a region, foot of perpendicular]
SeeAlso: [ProtoRegionNearest, FindClosestProtoPoint, ProtoProjection, ProtoBall, RandomProtoPoint]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[RandomProtoRegionNearest]()[*g*, *reg*, *p*]</code> gives a random vertex of the region *reg* nearest to *p* in *g*.

<code>[RandomProtoRegionNearest]()[*g*, *reg*, *p*, *n*]</code> gives a list of *n* distinct nearest vertices.

<code>[RandomProtoRegionNearest]()[*g*, [ProtoRegionNearest]()[*reg*, *p*]]</code> and <code>[RandomProtoRegionNearest]()[*g*, [ProtoRegionNearest]()[*reg*, *p*], *n*]</code> are the same with the request given as a token.

## Details & Options

The nearest vertices are *{v ∈ R : d(p, v) = d(p, R)}*, with *d(p, R) = min d(p, w)* over the vertices *w* of the region *R*. All minimizers are kept; on a graph there are usually several.

The region is a vertex, a vertex list, a density `<|v -> m, …|>`, a [Graph]() whose vertices are taken, or an object such as [ProtoBall]() or [ProtoSegment](). A vertex of density 0 is not in the region.

For a ball *Bᵣ(c)* and *p* outside it, *d(p, Bᵣ(c)) = d(p, c) − r*, and the nearest vertices are the vertices at distance *r* from *c* on the shortest paths from *c* to *p*.

A point of the region is its own nearest vertex. An empty region, or one in another component, gives `{}`.

The draw is uniform over the nearest vertices. The count *n* can be `n`, `UpTo[n]` or `All`; `All` gives them in vertex order.

Options:

| Option | Default | Values |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | `Automatic` random; `Identity` the first vertices in vertex order |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

## Basic Examples

The vertices of the ball of radius 2 about the centre nearest to a vertex at distance 6, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {p = RandomProtoPoint[g, ProtoShell[c, 6], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoBall[c, 2], RandomProtoRegionNearest[g, ProtoBall[c, 2], p, All], p}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

They are all at distance *6 − 2 = 4* from *p*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 6], RandomSeeding -> 1]},
  GraphDistance[g, p, #] & /@ RandomProtoRegionNearest[g, ProtoBall[c, 2], p, All]]
```

## Scope

The nearest vertices of a segment, given as a token:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {seg = ProtoSegment[c, RandomProtoPoint[g, ProtoShell[c, 5], RandomSeeding -> 1]]},
  {p = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 3]},
  ProtoSubstrateHighlight[g, {seg, RandomProtoRegionNearest[g, ProtoRegionNearest[seg, p], All], p}, ImageSize -> Medium]]
```

## Properties and Relations

For a ball the nearest vertices are where the circle of radius *r* meets the segment from *c* to *p*:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 6], RandomSeeding -> 1]},
  RandomProtoRegionNearest[g, ProtoBall[c, 2], p, All] ===
    Sort @ RandomProtoPoint[g, ProtoIntersection[ProtoShell[c, 2], ProtoSegment[c, p]], All]]
```

## Possible Issues

A point of the region is its own unique nearest vertex:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {c, RandomProtoRegionNearest[g, ProtoBall[c, 2], c, All]}]
```
