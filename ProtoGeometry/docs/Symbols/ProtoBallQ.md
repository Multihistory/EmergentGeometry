---
Template: Symbol
Name: ProtoBallQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoBallQ
Keywords: [ball, disk, metric ball, test, predicate]
SeeAlso: [ProtoBall, ProtoShellQ, ProtoCircleQ, ProtoEllipseQ, ProtoBallHull]
---

## Usage

<code>[ProtoBallQ]()[*g*, *s*]</code> gives `True` if the vertex set *s* is a closed ball of *g*, and `False` otherwise.

## Details & Options

The set *s* is a ball when *s = Bᵣ(c) = {v : d(c, v) ≤ r}* for some vertex *c* and radius *r*. The centre lies in the ball, so only the vertices of *s* are tried, each with *r* = the largest distance from it to *s*.

The set can be a vertex list or a density. A list of sets gives `True` when every set is a ball.

The empty set is not a ball. A single vertex is the ball of radius 0, and the whole graph is a ball about any vertex.

On the square grid, away from the rim, a ball is a square standing on a corner, so neither a rectangle nor the neighbourhood of an edge is a ball.

In an [ProtoScene](), <code>[ProtoBallQ]()[*s*]</code> tests *s* on the scene's graph.

## Basic Examples

The ball of radius 3 about the centre is a ball:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {ball = Keys @ ProtoMeasurement[g, ProtoBall[c, 3], "VertexDensity"]},
    ProtoSubstrateHighlight[g, {ball, c}, PlotLabel -> ProtoBallQ[g, ball]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The neighbourhood of radius 2 of an edge is not a ball:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {set = Keys @ ProtoMeasurement[g, ProtoBall[{c, First @ AdjacencyList[g, c]}, 2], "VertexDensity"]},
    ProtoSubstrateHighlight[g, {set, c, First @ AdjacencyList[g, c]}, PlotLabel -> ProtoBallQ[g, set]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

A density is read as its support:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  ProtoBallQ[g, ProtoMeasurement[g, ProtoBall[c, 2], "VertexDensity"]]]
```

## Properties and Relations

A single vertex and the whole graph are balls; a shell and the empty set are not:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {shell = Keys @ ProtoMeasurement[g, ProtoShell[c, 3], "VertexDensity"]},
  {ProtoBallQ[g, {c}], ProtoBallQ[g, VertexList[g]], ProtoBallQ[g, shell], ProtoBallQ[g, {}]}]
```

The interval of a segment, a rectangle on the grid, is not a ball:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {interval = Keys @ ProtoMeasurement[g, ProtoSegment[c, RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 1]], "VertexDensity"]},
  ProtoSubstrateHighlight[g, {interval}, PlotLabel -> ProtoBallQ[g, interval], ImageSize -> Medium]]
```
