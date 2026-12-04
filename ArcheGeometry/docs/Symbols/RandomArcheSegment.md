---
Template: Symbol
Name: RandomArcheSegment
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/RandomArcheSegment
Keywords: [segment, shortest path, random shortest path, Euclid Postulate 1]
SeeAlso: [ArcheSegment, IntervalGraph, RandomArcheInfiniteLine, ArcheMeasurement, UniqueArcheSegmentQ, MetricInterval]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[RandomArcheSegment]()[*g*, *p*, *q*]</code> gives a random shortest path from *p* to *q* in *g*, as a vertex list.

<code>[RandomArcheSegment]()[*g*, *p*, *q*, *n*]</code> gives a list of *n* distinct shortest paths from *p* to *q*.

<code>[RandomArcheSegment]()[*g*, [ArcheSegment]()[*p1*, …, *pk*]]</code> gives a random member of the segment or polyline: a shortest path from each point to the next, joined.

<code>[RandomArcheSegment]()[*g*, [ArcheSegment]()[*p1*, …, *pk*], *n*]</code> gives a list of *n* distinct members.

## Details & Options

A shortest path from *p* to *q* is a walk *p = v₀, v₁, …, vₖ = q* with *k = d(p, q)*. In the plane the segment is unique; on a graph there are usually many, and each is drawn with the same probability.

The count *n* can be `n`, `UpTo[n]` or `All`. A count above the number of shortest paths gives `{}`; `UpTo[n]` gives what there is.

Options:

| Option | Default | Values |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | `Automatic`: every shortest path equally likely; `RandomChoice`: each step uniform among the next vertices; `Identity`: the first paths in vertex order |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

`RandomChoice` picks a source uniformly and then chooses uniformly among the next vertices. A path through vertices with few onward choices can be more likely. For a bounded sample, each draw chooses among branches with at least one unused completion. With `Automatic` each remaining whole path has the same probability.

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
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheWalk[RandomArcheSegment[g, a, b, RandomSeeding -> 1]], a, b}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

`All` gives every shortest path. On the grid there are *C(5, 2) = 10*, as many as the cardinality of the segment:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]},
  {Length @ RandomArcheSegment[g, a, b, All], ArcheMeasurement[g, ArcheSegment[a, b], "Cardinality"]}]
```

Three distinct shortest paths on the triangular tiling:

```wl
With[{g = ArcheSubstrate["TriangularTilingGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 6]},
  GraphicsRow @ Table[ArcheSubstrateHighlight[g, {ArcheWalk[path], a, b}],
    {path, RandomArcheSegment[g, a, b, 3, RandomSeeding -> 1]}]]
```

## Scope

A member of the polyline from *a* through the centre to *b*:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 2]},
  {b = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 4]},
  ArcheSubstrateHighlight[g, {ArcheWalk[RandomArcheSegment[g, ArcheSegment[a, c, b], RandomSeeding -> 1]], a, c, b},
    ImageSize -> Medium]]
```

## Options

### NextVertexFunction

The frequencies of the 10 shortest paths in 1000 draws. `Automatic` draws them uniformly; `RandomChoice` favours some:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]}, {paths = RandomArcheSegment[g, a, b, All]},
  ListPlot[
    Table[Lookup[Counts @ Table[RandomArcheSegment[g, a, b, "NextVertexFunction" -> f, RandomSeeding -> k], {k, 1000}],
      paths, 0], {f, {Automatic, RandomChoice}}],
    Filling -> Axis, PlotRange -> {0, All}, PlotLegends -> {"Automatic", "RandomChoice"}]]
```

`Identity` gives the paths in a fixed order:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]},
  RandomArcheSegment[g, a, b, 3, "NextVertexFunction" -> Identity]]
```

## Properties and Relations

The shortest paths cover the metric interval of the endpoints:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 6]},
  Union @@ RandomArcheSegment[g, a, b, All] === Sort @ MetricInterval[g, a, b]]
```

## Possible Issues

A count above the number of shortest paths gives `{}`; `UpTo` gives all of them:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]},
  {RandomArcheSegment[g, a, b, 11, RandomSeeding -> 1], Length @ RandomArcheSegment[g, a, b, UpTo[11], RandomSeeding -> 1]}]
```

A third vertex after the endpoints is a count, not a corner: <code>[RandomArcheSegment]()[*g*, *a*, *c*, *b*]</code> with an integer *b* is *b* shortest paths from *a* to *c*. The polyline from *a* through *c* to *b* is <code>[RandomArcheSegment]()[*g*, [ArcheSegment]()[*a*, *c*, *b*]]</code>. With the vertex 3 as *b*, three paths from 23 to the centre, and one member of the polyline:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {RandomArcheSegment[g, 23, c, 3, RandomSeeding -> 1], RandomArcheSegment[g, ArcheSegment[23, c, 3], RandomSeeding -> 1]}]
```
