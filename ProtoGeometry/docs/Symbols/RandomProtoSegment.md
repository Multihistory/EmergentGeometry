---
Template: Symbol
Name: RandomProtoSegment
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoSegment
Keywords: [segment, shortest path, random shortest path, Euclid Postulate 1]
SeeAlso: [ProtoSegment, IntervalGraph, RandomProtoInfiniteLine, ProtoMeasurement, UniqueProtoSegmentQ, MetricInterval]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[RandomProtoSegment]()[*g*, *p*, *q*]</code> gives a random shortest path from *p* to *q* in *g*, as a vertex list.

<code>[RandomProtoSegment]()[*g*, *p*, *q*, *n*]</code> gives a list of *n* distinct shortest paths from *p* to *q*.

<code>[RandomProtoSegment]()[*g*, [ProtoSegment]()[*p1*, …, *pk*]]</code> gives a random member of the segment or polyline: a shortest path from each point to the next, joined.

<code>[RandomProtoSegment]()[*g*, [ProtoSegment]()[*p1*, …, *pk*], *n*]</code> gives a list of *n* distinct members.

## Details & Options

A shortest path from *p* to *q* is a walk *p = v₀, v₁, …, vₖ = q* with *k = d(p, q)*. In the plane the segment is unique; on a graph there are usually many, and each is drawn with the same probability.

The count *n* can be `n`, `UpTo[n]` or `All`. A count above the number of shortest paths gives `{}`; `UpTo[n]` gives what there is.

Options:

| Option | Default | Values |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | `Automatic`: every shortest path equally likely; `RandomChoice`: each step uniform among the next vertices; `Identity`: the first paths in vertex order |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

`RandomChoice` picks a source uniformly and then chooses uniformly among the next vertices.
A path through vertices with few onward choices can be more likely.
For a bounded sample, each draw chooses among branches with at least one unused completion.
With `Automatic` each remaining whole path has the same probability.

For a closed polyline with vertex waypoints, a single `Identity` draw seeks a walk whose sides share no undirected edge.
Omitting the count and giving `Automatic` as the count make the same request.
If no such walk is found, the draw returns the first member in vertex order, or `{}` for an empty family.
An explicit integer count, `UpTo[n]` or `All` with `Identity` lists members in vertex order, allowing repeated edges.

Corresponding notions in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Postulate 1 | To draw a straight line from any point to any point. |
| Hilbert | I.1, I.2 | Two points determine one and only one line. Here there are many shortest paths. |
| Tarski | A4, segment construction | A point can be laid off at a given distance along a segment. |
| Birkhoff | Ruler postulate | A segment is a closed coordinate interval; here every shortest path is one. |

## Basic Examples

A random shortest path from the centre to a vertex at distance 5, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoWalk[RandomProtoSegment[g, a, b, RandomSeeding -> 1]], a, b}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

`All` gives every shortest path. On the grid there are *C(5, 2) = 10*, as many as the cardinality of the segment:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 1]},
  {Length @ RandomProtoSegment[g, a, b, All], ProtoMeasurement[g, ProtoSegment[a, b], "Cardinality"]}]
```

Three distinct shortest paths on the triangular tiling:

```wl
With[{g = ProtoSubstrate["TriangularTilingGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 6]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {ProtoWalk[path], a, b}],
    {path, RandomProtoSegment[g, a, b, 3, RandomSeeding -> 1]}]]
```

## Scope

A member of the polyline from *a* through the centre to *b*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {a = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 2]},
  {b = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 4]},
  ProtoSubstrateHighlight[g, {ProtoWalk[RandomProtoSegment[g, ProtoSegment[a, c, b], RandomSeeding -> 1]], a, c, b},
    ImageSize -> Medium]]
```

## Options

### NextVertexFunction

The frequencies of the 10 shortest paths in 1000 draws. `Automatic` draws them uniformly; `RandomChoice` favours some:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 1]}, {paths = RandomProtoSegment[g, a, b, All]},
  ListPlot[
    Table[Lookup[Counts @ Table[RandomProtoSegment[g, a, b, "NextVertexFunction" -> f, RandomSeeding -> k], {k, 1000}],
      paths, 0], {f, {Automatic, RandomChoice}}],
    Filling -> Axis, PlotRange -> {0, All}, PlotLegends -> {"Automatic", "RandomChoice"}]]
```

`Identity` gives the paths in a fixed order:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 1]},
  RandomProtoSegment[g, a, b, 3, "NextVertexFunction" -> Identity]]
```

## Properties and Relations

The shortest paths cover the metric interval of the endpoints:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 6]},
  Union @@ RandomProtoSegment[g, a, b, All] === Sort @ MetricInterval[g, a, b]]
```

## Possible Issues

A count above the number of shortest paths gives `{}`; `UpTo` gives all of them:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 1]},
  {RandomProtoSegment[g, a, b, 11, RandomSeeding -> 1], Length @ RandomProtoSegment[g, a, b, UpTo[11], RandomSeeding -> 1]}]
```

A third vertex after the endpoints is a count, not a corner: <code>[RandomProtoSegment]()[*g*, *a*, *c*, *b*]</code> with an integer *b* is *b* shortest paths from *a* to *c*. The polyline from *a* through *c* to *b* is <code>[RandomProtoSegment]()[*g*, [ProtoSegment]()[*a*, *c*, *b*]]</code>. With the vertex 3 as *b*, three paths from 23 to the centre, and one member of the polyline:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {RandomProtoSegment[g, 23, c, 3, RandomSeeding -> 1], RandomProtoSegment[g, ProtoSegment[23, c, 3], RandomSeeding -> 1]}]
```
