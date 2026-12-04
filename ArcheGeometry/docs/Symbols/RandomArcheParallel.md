---
Template: Symbol
Name: RandomArcheParallel
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/RandomArcheParallel
Keywords: [parallel, parallel postulate, Playfair, Euclid Postulate 5, level set, equidistant]
SeeAlso: [ArcheParallelQ, RandomArcheInfiniteLine, ArcheInfiniteLine, FindArchePerpendicular, ArcheInfiniteLineQ, FindArcheBisectingHyperplane]
RelatedGuides: [Experimental]
---

## Usage

<code>[RandomArcheParallel]()[*g*, *line*, *p*]</code> gives a random parallel to *line* through the vertex *p*, as a directed path graph.

<code>[RandomArcheParallel]()[*g*, *line*, *p*, *n*]</code> gives a list of *n* parallels.

<code>[RandomArcheParallel]()[*g*, *line*, *p*, All]</code> gives all parallels, as a list of directed acyclic graphs whose source-to-sink paths are the parallels.

## Details & Options

Let *L = {v : d(v, line) = d(p, line)}* be the level set of *p*. A parallel to *line* through *p* is a shortest path *(s, …, p, …, e)* of *g* with all its vertices in *L* that no neighbour of *s* or *e* in *L* prolongs. A parallel need not be a line of *g*: it is inextensible inside *L* only.

Through a vertex of a row of the square grid there is exactly one parallel to another row, and it is the row. Where the line bends, the level set bends with it, and the parallels are short and can be several. A vertex with no neighbour in *L* has no parallel.

The line can be a vertex list, a walk graph or a list of walk graphs.

The count *n* can be `n`, `UpTo[n]` or `All`. Fewer than *n* parallels give `{}`. A single directed acyclic graph is returned bare by `All`.

| Option | Default | Values |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | `Identity` takes the parallels in canonical order, `RandomSample` in random order; the class is the same |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

Corresponding notions in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Postulate 5 | Two lines falling on a line with interior angles less than two right angles meet on that side. |
| Euclid | Proposition I.31 | To draw through a point a line parallel to a given line. |
| Hilbert | IV (Playfair) | Through a point off a line there is at most one parallel. |

## Basic Examples

A line through the centre, the vertices at distance 2 from it, and a parallel through one of them:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
    {line = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
    {p = RandomArchePoint[g, ArcheShell[line, 2], RandomSeeding -> 1]},
    {par = RandomArcheParallel[g, line, p, RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheShell[line, 2], ArcheWalk[line], par, p}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Playfair on the square grid: through a vertex two rows above the middle row there is one parallel to it, and it is the row:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {vertexAt = AssociationThread[Round @ GraphEmbedding[g], VertexList[g]]},
  {row = vertexAt /@ Table[{x, 5}, {x, 10}], p = vertexAt[{5, 7}]},
  {parallels = RandomArcheParallel[g, row, p, UpTo[10], RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheWalk[row], parallels, p}, PlotLabel -> Length[parallels], ImageSize -> Medium]]
```

## Scope

Through some vertices of the mesh there are several parallels, drawn together and thicker where they share an edge. A count larger than their number gives `{}`:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
  {line = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
  {p = RandomArchePoint[g, ArcheShell[line, 2], RandomSeeding -> 7]},
  {parallels = RandomArcheParallel[g, line, p, UpTo[10], RandomSeeding -> 1]},
  {none = RandomArcheParallel[g, line, p, 4, RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheWalk[line], parallels, p}, PlotLabel -> {Length[parallels], none}, ImageSize -> Medium]]
```

A rim vertex of the grid at distance 2 from the line has no neighbour at that distance, and no parallel:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
  {line = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
  {p = RandomArchePoint[g, ArcheShell[line, 2], RandomSeeding -> 3]},
  ArcheSubstrateHighlight[g, {ArcheShell[line, 2], ArcheWalk[line], p},
    PlotLabel -> RandomArcheParallel[g, line, p, All], ImageSize -> Medium]]
```

## Options

### NextVertexFunction

The class is the same in canonical and in random order:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
  {line = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
  {p = RandomArchePoint[g, ArcheShell[line, 2], RandomSeeding -> 7]},
  SameQ @@ Table[Sort[VertexList /@ RandomArcheParallel[g, line, p, UpTo[100], "NextVertexFunction" -> f]],
    {f, {Identity, RandomSample}}]]
```

## Properties and Relations

A parallel is a shortest path, and every vertex of it is at the same distance from the line, so it is parallel to the line:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
  {line = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
  {p = RandomArchePoint[g, ArcheShell[line, 2], RandomSeeding -> 7]},
  {par = RandomArcheParallel[g, line, p, RandomSeeding -> 1]},
  {ArcheSegmentQ[g, par], ArcheParallelQ[g, par, line]}]
```

## Possible Issues

[ArcheParallelQ]() measures distances from its first argument only. The line is not at constant distance from its parallel, so the test fails in that order:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
  {line = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
  {p = RandomArchePoint[g, ArcheShell[line, 2], RandomSeeding -> 7]},
  {par = VertexList @ RandomArcheParallel[g, line, p, RandomSeeding -> 1]},
  {ArcheParallelQ[g, par, line], ArcheParallelQ[g, line, par]}]
```
