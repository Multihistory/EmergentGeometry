---
Template: Symbol
Name: RandomProtoCircleThrough
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoCircleThrough
Keywords: [circle, circle through points, separating cycle, band]
SeeAlso: [ProtoCircleThrough, ProtoCircle, RandomProtoCircle, RandomProtoArc, ProtoMeasurement]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[RandomProtoCircleThrough]()[*g*, [ProtoCircleThrough]()[{*p1*, …, *pk*}, [ProtoCircle]()[*c*, {*r*, *s*}]]]</code> gives a random shortest circle about *c* in the band {*r*, *s*} through all the points *pᵢ*, as a cyclic vertex list.

<code>[RandomProtoCircleThrough]()[*g*, *token*, *n*]</code> gives a list of *n* distinct such circles.

<code>[RandomProtoCircleThrough]()[*g*, {*p1*, …, *pk*}, [ProtoCircle]()[*c*, {*r*, *s*}], *n*]</code> is the same with the points and the circle given separately.

<code>[RandomProtoCircleThrough]()[*carrier*, *n*]</code> draws from the graph *carrier* returned by <code>[ProtoMeasurement]()[*g*, *token*, "Graph"]</code>.

## Details & Options

With *W = {v : r ≤ d(c, v) ≤ s}*, a member is a simple cycle in *W* that contains every *pᵢ* and whose removal cuts *c* off from the vertices beyond *W*. Among these cycles the shortest are kept.

The points come first and the length second. So the circles through the points can be longer than the circles of <code>[ProtoCircle]()[*c*, {*r*, *s*}]</code>.

A point outside the band, or one with fewer than two neighbours in it, gives `{}`.

The draw is uniform over the circles. A circle is a vertex list *v₁, …, vₖ*, the edge *vₖv₁* closing it.

The count *n* can be `n`, `UpTo[n]` or `All`.

Options:

| Option | Default | Values |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | `Automatic` random; `Identity` the first circles in a fixed order |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

## Basic Examples

A circle through a vertex at distance 4 in the band {2, 4} of the square grid, and through a vertex of the circle of radius 3 of the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {band = If[name === "SquareGridGraph", {2, 4}, {3, 3}]},
    {p = RandomProtoPoint[g, ProtoShell[c, Last[band]], RandomSeeding -> 1]},
    {circle = RandomProtoCircleThrough[g, ProtoCircleThrough[{p}, ProtoCircle[c, band]], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoShell[c, band], ProtoWalk[Append[circle, First @ circle]], c, p}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The shortest circles of the grid band {2, 4} have length 16. None passes through that vertex; the shortest through it have length 18, and there are 32:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 1]},
  {Union[Length /@ RandomProtoCircle[g, ProtoCircle[c, {2, 4}], All]],
   ProtoMeasurement[g, ProtoCircleThrough[{p}, ProtoCircle[c, {2, 4}]], {"Cardinality", "Length"}]}]
```

Two of the circles through it:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 1]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {ProtoWalk[Append[circle, First @ circle]], c, p}],
    {circle, RandomProtoCircleThrough[g, ProtoCircleThrough[{p}, ProtoCircle[c, {2, 4}]], 2, RandomSeeding -> 1]}]]
```

## Scope

A circle through two points 8 apart. There are 16 such circles of length 18:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 1]},
  {q = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 4]},
  {token = ProtoCircleThrough[{p, q}, ProtoCircle[c, {2, 4}]]},
  {circle = RandomProtoCircleThrough[g, token, RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoWalk[Append[circle, First @ circle]], c, p, q},
    PlotLabel -> ProtoMeasurement[g, token, {"Cardinality", "Length"}], ImageSize -> Medium]]
```

The graph of the family can be saved and drawn from again:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 1]},
  {carrier = ProtoMeasurement[g, ProtoCircleThrough[{p}, ProtoCircle[c, {2, 4}]], "Graph"]},
  {Length @ RandomProtoCircleThrough[carrier, All], RandomProtoCircleThrough[carrier, RandomSeeding -> 1] ===
    RandomProtoCircleThrough[g, ProtoCircleThrough[{p}, ProtoCircle[c, {2, 4}]], RandomSeeding -> 1]}]
```

## Possible Issues

The centre is not in the band, so no circle passes through it:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  RandomProtoCircleThrough[g, ProtoCircleThrough[{c}, ProtoCircle[c, {2, 4}]]]]
```
