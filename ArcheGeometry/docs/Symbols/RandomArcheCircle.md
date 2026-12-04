---
Template: Symbol
Name: RandomArcheCircle
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/RandomArcheCircle
Keywords: [circle, cycle, separating cycle, band, circumference]
SeeAlso: [ArcheCircle, ArcheCircleQ, ArcheShell, RandomArcheArc, RandomArcheCircleThrough]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[RandomArcheCircle]()[*g*, [ArcheCircle]()[*c*, *r*]]</code> gives a random circle of radius *r* about *c* in *g*, as a cyclic vertex list.

<code>[RandomArcheCircle]()[*g*, [ArcheCircle]()[*c*, {*r*, *s*}]]</code> gives a random circle in the band of radii *r* to *s*.

<code>[RandomArcheCircle]()[*g*, [ArcheCircle]()[*c*, *r*], *n*]</code> gives a list of *n* distinct circles.

<code>[RandomArcheCircle]()[*g*, *c*, *r*]</code> and <code>[RandomArcheCircle]()[*g*, *c*, *r*, *n*]</code> are the same with the centre and the radius given directly.

## Details & Options

A circle in the band *W = {v : r ≤ d(c, v) ≤ s}* is a shortest cycle of the subgraph induced on *W* that separates *c* from the vertices beyond *s*. The radius *r* is the band {*r*, *r*}.

A shell can have no edges. On the square grid, which is bipartite, a circle of one radius does not exist. The band {*r*, *r* + 1} has exactly one circle, of length *8r*. In the plane the circumference is *2πr*; *8* is the perimeter of the ℓ¹ unit circle.

A circle is returned as a vertex list *v₁, …, vₖ*, the edge *vₖv₁* closing it. The draw is uniform over the circles of the band.

The count *n* can be `n`, `UpTo[n]` or `All`. A count above the number of circles gives `{}`.

Options:

| Option | Default | Values |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | `Automatic` random; `Identity` the first circles in vertex order |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

## Basic Examples

A circle in the band of radii 3 to 4 about the centre, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {circle = RandomArcheCircle[g, ArcheCircle[c, {3, 4}], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheShell[c, {3, 4}], ArcheWalk[Append[circle, First @ circle]], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

On the grid the circle of the band {*r*, *r* + 1} is unique and has length *8r*:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium"]}, {c = First @ GraphCenter[g]},
  Table[Length /@ RandomArcheCircle[g, ArcheCircle[c, {r, r + 1}], All], {r, 1, 5}]]
```

The mesh has circles of one radius. The circle of radius 3 has 21 vertices:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {circle = RandomArcheCircle[g, c, 3, RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheWalk[Append[circle, First @ circle]], c}, PlotLabel -> Length[circle],
    ImageSize -> Medium]]
```

## Scope

The band {3, 4} of the mesh has 14 circles, all of length 21. Three of them:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  GraphicsRow @ Table[ArcheSubstrateHighlight[g, {ArcheWalk[Append[circle, First @ circle]], c}],
    {circle, RandomArcheCircle[g, ArcheCircle[c, {3, 4}], 3, RandomSeeding -> 1]}]]
```

## Properties and Relations

Removing a circle cuts the centre off from the vertices beyond the band. The farthest vertex left with the centre is at distance 3:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {circle = RandomArcheCircle[g, ArcheCircle[c, {3, 4}], RandomSeeding -> 1]},
  Max[GraphDistance[g, c, #] & /@ VertexComponent[VertexDelete[g, circle], c]]]
```

A circle of one radius is a cycle on a shell, and [ArcheCircleQ]() holds:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  ArcheCircleQ[g, RandomArcheCircle[g, c, 3, RandomSeeding -> 1]]]
```

## Possible Issues

The grid has no circle of one radius: the shell has no edges.

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {RandomArcheCircle[g, c, 3], EdgeCount @ Subgraph[g, RandomArchePoint[g, ArcheShell[c, 3], All]]}]
```
