---
Template: Symbol
Name: RandomArcheRegionNearest
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/RandomArcheRegionNearest
Keywords: [nearest point, projection, distance to a region, foot of perpendicular]
SeeAlso: [ArcheRegionNearest, FindClosestArchePoint, ArcheProjection, ArcheBall, RandomArchePoint]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[RandomArcheRegionNearest]()[*g*, *reg*, *p*]</code> gives a random vertex of the region *reg* nearest to *p* in *g*.

<code>[RandomArcheRegionNearest]()[*g*, *reg*, *p*, *n*]</code> gives a list of *n* distinct nearest vertices.

<code>[RandomArcheRegionNearest]()[*g*, [ArcheRegionNearest]()[*reg*, *p*]]</code> and <code>[RandomArcheRegionNearest]()[*g*, [ArcheRegionNearest]()[*reg*, *p*], *n*]</code> are the same with the request given as a token.

## Details & Options

The nearest vertices are *{v ∈ R : d(p, v) = d(p, R)}*, with *d(p, R) = min d(p, w)* over the vertices *w* of the region *R*. All minimizers are kept; on a graph there are usually several.

The region is a vertex, a vertex list, a density `<|v -> m, …|>`, a [Graph]() whose vertices are taken, or an object such as [ArcheBall]() or [ArcheSegment](). A vertex of density 0 is not in the region.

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
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {p = RandomArchePoint[g, ArcheShell[c, 6], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheBall[c, 2], RandomArcheRegionNearest[g, ArcheBall[c, 2], p, All], p}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

They are all at distance *6 − 2 = 4* from *p*:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomArchePoint[g, ArcheShell[c, 6], RandomSeeding -> 1]},
  GraphDistance[g, p, #] & /@ RandomArcheRegionNearest[g, ArcheBall[c, 2], p, All]]
```

## Scope

The nearest vertices of a segment, given as a token:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {seg = ArcheSegment[c, RandomArchePoint[g, ArcheShell[c, 5], RandomSeeding -> 1]]},
  {p = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 3]},
  ArcheSubstrateHighlight[g, {seg, RandomArcheRegionNearest[g, ArcheRegionNearest[seg, p], All], p}, ImageSize -> Medium]]
```

## Properties and Relations

For a ball the nearest vertices are where the circle of radius *r* meets the segment from *c* to *p*:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomArchePoint[g, ArcheShell[c, 6], RandomSeeding -> 1]},
  RandomArcheRegionNearest[g, ArcheBall[c, 2], p, All] ===
    Sort @ RandomArchePoint[g, ArcheIntersection[ArcheShell[c, 2], ArcheSegment[c, p]], All]]
```

## Possible Issues

A point of the region is its own unique nearest vertex:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {c, RandomArcheRegionNearest[g, ArcheBall[c, 2], c, All]}]
```
