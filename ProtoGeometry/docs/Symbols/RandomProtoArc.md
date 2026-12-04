---
Template: Symbol
Name: RandomProtoArc
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoArc
Keywords: [arc, circle, band, shortest path in a band]
SeeAlso: [ProtoArc, ArcGraph, RandomProtoCircle, ProtoCircle, ProtoShell]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[RandomProtoArc]()[*g*, [ProtoArc]()[*c*, {*p*, *q*}]]</code> gives a random arc about *c* from *p* to *q* in *g*, as a vertex list.

<code>[RandomProtoArc]()[*g*, [ProtoArc]()[*c*, {*p*}]]</code> gives a random circle about *c* through *p*.

<code>[RandomProtoArc]()[*g*, [ProtoArc]()[*c*, {*p1*, …, *pk*}]]</code> gives a random member of the polyline of arcs from each point to the next.

<code>[RandomProtoArc]()[*g*, *arc*, *n*]</code> gives a list of *n* distinct members of *arc*.

<code>[RandomProtoArc]()[*g*, *c*, {*p*, *q*}]</code> and <code>[RandomProtoArc]()[*g*, *c*, {*p*, *q*}, *n*]</code> are the same with the centre and the points given directly.

## Details & Options

With *r = d(c, p)*, an arc from *p* to *q* is a shortest path from *p* to *q* in the subgraph induced on the band *W = {v : r ≤ d(c, v) ≤ r + δ}*. The closed arc <code>[ProtoArc]()[*c*, {*p*}]</code> is the family of the circles of the band through *p*, as in [RandomProtoCircle]().

On the square grid no two vertices of one shell are adjacent, so δ = 0 gives no arc. With δ = 1 the arc between opposite points of the circle of radius *r* has length *4r*, half the circle.

There is no arc when *q* is not in the band or the band does not connect *p* to *q*. Then the result is `{}`.

The draw is uniform over the arcs.

Options:

| Option | Default | Values |
|---|---|---|
| `"RadiusDelta"` | `0` | *δ* for the band {*r*, *r* + *δ*}; {*δᵢₙ*, *δₒᵤₜ*} for {*r* − *δᵢₙ*, *r* + *δₒᵤₜ*} |
| `"NextVertexFunction"` | `Automatic` | `Automatic` random; `Identity` the first arcs in vertex order |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

`"RadiusDelta"` goes inside the [ProtoArc]() token, or after the points in the direct form.

## Basic Examples

An arc between two points of the circle of radius 3, in the band {3, 4}, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {pq = RandomProtoPoint[g, ProtoShell[c, 3], 2, "PairwiseDistance" -> 6, RandomSeeding -> 3]},
    {arc = RandomProtoArc[g, ProtoArc[c, pq, "RadiusDelta" -> 1], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoShell[c, {3, 4}], ProtoWalk[arc], c, Sequence @@ pq}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

On the grid the two points are opposite. The two arcs go round either side, each of length 12, half of the circle of length 24:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pq = RandomProtoPoint[g, ProtoShell[c, 3], 2, "PairwiseDistance" -> 6, RandomSeeding -> 3]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {ProtoWalk[arc], c, Sequence @@ pq}, PlotLabel -> Length[arc] - 1],
    {arc, RandomProtoArc[g, ProtoArc[c, pq, "RadiusDelta" -> 1], All]}]]
```

The closed arc through a point of the mesh is the circle of radius 3 through it:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
  {circle = RandomProtoArc[g, ProtoArc[c, {p}], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoWalk[Append[circle, First @ circle]], c, p}, ImageSize -> Medium]]
```

## Options

### RadiusDelta

A wider band allows more arcs of the same length. The number of arcs and their length on the mesh, for *δ* = 0 and 1:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {pq = RandomProtoPoint[g, ProtoShell[c, 3], 2, "PairwiseDistance" -> 6, RandomSeeding -> 1]},
  Table[δ -> {Length @ RandomProtoArc[g, ProtoArc[c, pq, "RadiusDelta" -> δ], All],
    ProtoMeasurement[g, ProtoArc[c, pq, "RadiusDelta" -> δ], "Length"]}, {δ, {0, 1}}]]
```

## Properties and Relations

The arcs are as many as the cardinality of the arc, and none is shorter than the distance of its ends:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {pq = RandomProtoPoint[g, ProtoShell[c, 3], 2, "PairwiseDistance" -> 6, RandomSeeding -> 1]},
  {arcs = RandomProtoArc[g, ProtoArc[c, pq, "RadiusDelta" -> 1], All]},
  {Length[arcs] == ProtoMeasurement[g, ProtoArc[c, pq, "RadiusDelta" -> 1], "Cardinality"],
   Union[Length /@ arcs] - 1, GraphDistance[g, Sequence @@ pq]}]
```

## Possible Issues

On the grid the bare shell has no edges, and the arc of `"RadiusDelta" -> 0` is empty:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {pq = RandomProtoPoint[g, ProtoShell[c, 3], 2, "PairwiseDistance" -> 6, RandomSeeding -> 3]},
  RandomProtoArc[g, ProtoArc[c, pq], RandomSeeding -> 1]]
```
