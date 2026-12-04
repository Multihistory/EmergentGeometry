---
Template: Symbol
Name: ArcheBallQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheBallQ
Keywords: [ball, disk, metric ball, test, predicate]
SeeAlso: [ArcheBall, ArcheShellQ, ArcheCircleQ, ArcheEllipseQ, ArcheBallHull]
---

## Usage

<code>[ArcheBallQ]()[*g*, *s*]</code> gives `True` if the vertex set *s* is a closed ball of *g*, and `False` otherwise.

## Details & Options

The set *s* is a ball when *s = Bᵣ(c) = {v : d(c, v) ≤ r}* for some vertex *c* and radius *r*. The centre lies in the ball, so only the vertices of *s* are tried, each with *r* = the largest distance from it to *s*.

The set can be a vertex list or a density. A list of sets gives `True` when every set is a ball.

The empty set is not a ball. A single vertex is the ball of radius 0, and the whole graph is a ball about any vertex.

On the square grid, away from the rim, a ball is a square standing on a corner, so neither a rectangle nor the neighbourhood of an edge is a ball.

In an [ArcheScene](), <code>[ArcheBallQ]()[*s*]</code> tests *s* on the scene's graph.

## Basic Examples

The ball of radius 3 about the centre is a ball:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {ball = Keys @ ArcheMeasurement[g, ArcheBall[c, 3], "VertexDensity"]},
    ArcheSubstrateHighlight[g, {ball, c}, PlotLabel -> ArcheBallQ[g, ball]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The neighbourhood of radius 2 of an edge is not a ball:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {set = Keys @ ArcheMeasurement[g, ArcheBall[{c, First @ AdjacencyList[g, c]}, 2], "VertexDensity"]},
    ArcheSubstrateHighlight[g, {set, c, First @ AdjacencyList[g, c]}, PlotLabel -> ArcheBallQ[g, set]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

A density is read as its support:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  ArcheBallQ[g, ArcheMeasurement[g, ArcheBall[c, 2], "VertexDensity"]]]
```

## Properties and Relations

A single vertex and the whole graph are balls; a shell and the empty set are not:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {shell = Keys @ ArcheMeasurement[g, ArcheShell[c, 3], "VertexDensity"]},
  {ArcheBallQ[g, {c}], ArcheBallQ[g, VertexList[g]], ArcheBallQ[g, shell], ArcheBallQ[g, {}]}]
```

The interval of a segment, a rectangle on the grid, is not a ball:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {interval = Keys @ ArcheMeasurement[g, ArcheSegment[c, RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1]], "VertexDensity"]},
  ArcheSubstrateHighlight[g, {interval}, PlotLabel -> ArcheBallQ[g, interval], ImageSize -> Medium]]
```
