---
Template: Symbol
Name: RandomArcheCircleThrough
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/RandomArcheCircleThrough
Keywords: [circle, circle through points, separating cycle, band]
SeeAlso: [ArcheCircleThrough, ArcheCircle, RandomArcheCircle, RandomArcheArc, ArcheMeasurement]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[RandomArcheCircleThrough]()[*g*, [ArcheCircleThrough]()[{*p1*, …, *pk*}, [ArcheCircle]()[*c*, {*r*, *s*}]]]</code> gives a random shortest circle about *c* in the band {*r*, *s*} through all the points *pᵢ*, as a cyclic vertex list.

<code>[RandomArcheCircleThrough]()[*g*, *token*, *n*]</code> gives a list of *n* distinct such circles.

<code>[RandomArcheCircleThrough]()[*g*, {*p1*, …, *pk*}, [ArcheCircle]()[*c*, {*r*, *s*}], *n*]</code> is the same with the points and the circle given separately.

<code>[RandomArcheCircleThrough]()[*carrier*, *n*]</code> draws from the graph *carrier* returned by <code>[ArcheMeasurement]()[*g*, *token*, "Graph"]</code>.

## Details & Options

With *W = {v : r ≤ d(c, v) ≤ s}*, a member is a simple cycle in *W* that contains every *pᵢ* and whose removal cuts *c* off from the vertices beyond *W*. Among these cycles the shortest are kept.

The points come first and the length second. So the circles through the points can be longer than the circles of <code>[ArcheCircle]()[*c*, {*r*, *s*}]</code>.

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
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {band = If[name === "SquareGridGraph", {2, 4}, {3, 3}]},
    {p = RandomArchePoint[g, ArcheShell[c, Last[band]], RandomSeeding -> 1]},
    {circle = RandomArcheCircleThrough[g, ArcheCircleThrough[{p}, ArcheCircle[c, band]], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheShell[c, band], ArcheWalk[Append[circle, First @ circle]], c, p}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The shortest circles of the grid band {2, 4} have length 16. None passes through that vertex; the shortest through it have length 18, and there are 32:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1]},
  {Union[Length /@ RandomArcheCircle[g, ArcheCircle[c, {2, 4}], All]],
   ArcheMeasurement[g, ArcheCircleThrough[{p}, ArcheCircle[c, {2, 4}]], {"Cardinality", "Length"}]}]
```

Two of the circles through it:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1]},
  GraphicsRow @ Table[ArcheSubstrateHighlight[g, {ArcheWalk[Append[circle, First @ circle]], c, p}],
    {circle, RandomArcheCircleThrough[g, ArcheCircleThrough[{p}, ArcheCircle[c, {2, 4}]], 2, RandomSeeding -> 1]}]]
```

## Scope

A circle through two points 8 apart. There are 16 such circles of length 18:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1]},
  {q = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 4]},
  {token = ArcheCircleThrough[{p, q}, ArcheCircle[c, {2, 4}]]},
  {circle = RandomArcheCircleThrough[g, token, RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheWalk[Append[circle, First @ circle]], c, p, q},
    PlotLabel -> ArcheMeasurement[g, token, {"Cardinality", "Length"}], ImageSize -> Medium]]
```

The graph of the family can be saved and drawn from again:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {p = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1]},
  {carrier = ArcheMeasurement[g, ArcheCircleThrough[{p}, ArcheCircle[c, {2, 4}]], "Graph"]},
  {Length @ RandomArcheCircleThrough[carrier, All], RandomArcheCircleThrough[carrier, RandomSeeding -> 1] ===
    RandomArcheCircleThrough[g, ArcheCircleThrough[{p}, ArcheCircle[c, {2, 4}]], RandomSeeding -> 1]}]
```

## Possible Issues

The centre is not in the band, so no circle passes through it:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  RandomArcheCircleThrough[g, ArcheCircleThrough[{c}, ArcheCircle[c, {2, 4}]]]]
```
