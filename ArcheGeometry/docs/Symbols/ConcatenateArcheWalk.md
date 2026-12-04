---
Template: Symbol
Name: ConcatenateArcheWalk
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ConcatenateArcheWalk
Keywords: [concatenation, join, walk, path composition, polyline]
SeeAlso: [ArcheWalk, ArcheSegment, RandomArcheSegment, FindArchePolylineSubdivision, RandomArcheWalk]
RelatedGuides: [ArcheTopology]
---

## Usage

<code>[ConcatenateArcheWalk]()[*w1*, *w2*]</code> gives the walks that run along *w1* and then along *w2*.

<code>[ConcatenateArcheWalk]()[*w1*, *w2*, *n*]</code> gives *n* of them.

## Details & Options

The concatenation of walks *u = (u₁, …, uₖ)* and *w = (w₁, …, wₘ)* with *uₖ = w₁* is *u · w = (u₁, …, uₖ, w₂, …, wₘ)*. Walks that do not meet end to start give nothing.

Each argument can be one walk or a family: a vertex list, a walk graph, a list of vertex lists or a list of walk graphs. Every walk of the first family is joined to every walk of the second that starts where it ends. The result is a list of directed path graphs.

The concatenation of two shortest paths need not be a shortest path. Joining the members of two segments at a common point gives the members of the polyline through the three points.

The count *n* can be `n`, `UpTo[n]` or `All`, the default. Fewer than *n* walks give `{}`.

## Basic Examples

The members of the segment from *a* to the centre joined to those from the centre to *b*. They are the members of the polyline <code>[ArcheSegment]()[*a*, *c*, *b*]</code>, and the label compares the two counts:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 2], b = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 4]},
    {walks = ConcatenateArcheWalk[RandomArcheSegment[g, a, c, All], RandomArcheSegment[g, c, b, All]]},
    ArcheSubstrateHighlight[g, {walks, a, c, b},
      PlotLabel -> {Length[walks], ArcheMeasurement[g, ArcheSegment[a, c, b], "Cardinality"]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Two vertex lists that meet end to start, read back as a vertex sequence:

```wl
Last /@ VertexList[First @ ConcatenateArcheWalk[{1, 2, 3}, {3, 4, 5}]]
```

## Properties and Relations

The order matters. The second walk must start where the first ends:

```wl
{Length @ ConcatenateArcheWalk[{1, 2, 3}, {3, 4}], ConcatenateArcheWalk[{3, 4}, {1, 2, 3}]}
```

The members of a segment of length 3 joined to their reverses go out and come back, along walks of length 6:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {members = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1], All]},
  Union[EdgeCount /@ ConcatenateArcheWalk[members, Reverse /@ members]]]
```

## Possible Issues

A vertex of a resulting walk graph is a pair {*i*, *v*} of a position and a vertex, so a walk can come back to a vertex. There is no graph argument, and the walks are not checked against a graph:

```wl
VertexList @ First @ ConcatenateArcheWalk[{1, 2}, {2, 1}]
```
