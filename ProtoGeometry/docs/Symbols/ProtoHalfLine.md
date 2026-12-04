---
Template: Symbol
Name: ProtoHalfLine
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoHalfLine
Keywords: [ray, half-line, direction, pencil, symbolic object]
SeeAlso: [RayGraph, RandomProtoHalfLine, ProtoHalfLineQ, ProtoMeasurement, ProtoInfiniteLine, ProtoSegment]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoHalfLine]()[*p*, *q*]</code> is the ray from *p* through *q*: the family of all shortest paths from *p* through *q* that cannot be prolonged past their last vertex.

<code>[ProtoHalfLine]()[*p*, *p*]</code> is the pencil at *p*: every ray from *p*.

## Details & Options

A ray from *p* is a shortest path *(p = v₀, …, vₙ)* whose end has no neighbour *u* with *d(p, u) = n + 1*. The ray from *p* through *q* is the family of the rays from *p* that pass through *q*.

A vertex *e* lies on the ray when it lies between *p* and *q*, or beyond *q*: *d(p, e) = d(p, q) + d(q, e)*. On the square grid the part beyond *q* is a quadrant when *q* is off the axes of *p*, and a half-plane when *q* is on one.

A ray ends where *d(p, ·)* has a local maximum. Rays with different ends can have different lengths. The ends of the pencil at *p* are all the local maxima of *d(p, ·)*.

[ProtoHalfLine]() is a symbolic object: [ProtoMeasurement]() evaluates it on a graph, [RandomProtoHalfLine]() draws members and [ProtoHalfLineQ]() tests one. A member is a vertex list that begins at *p*.

[ProtoMeasurement]() reads:

| Property | Value |
|---|---|
| `"Graph"` | one DAG with source *p* whose source-to-sink paths are the rays, as [RayGraph]() |
| `"Cardinality"` | the number of rays |
| `"Length"` | the list of the lengths that occur |
| `"VertexDensity"` | the number of rays through each vertex |
| `"Faithful"` | `True` |

In an [ProtoScene](), <code>[ProtoHalfLine]()[*p*, *q*]</code> is the ray from the point *p* through the point *q*.

## Basic Examples

The ray from the centre through a vertex at distance 2, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
    {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoHalfLine[p, q], p, q}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Three rays on the grid, with their lengths:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  {members = RandomProtoHalfLine[g, ProtoHalfLine[p, q], 3, RandomSeeding -> 1]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {ProtoWalk[ray], p, q}, PlotLabel -> Length[ray] - 1], {ray, members}]]
```

The number of rays and the lengths that occur:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  ProtoMeasurement[g, ProtoHalfLine[p, q], {"Cardinality", "Length"}]]
```

## Scope

On the grid a ray along a row fills a half-plane beyond *q*, a diagonal ray a quadrant. The labels are the numbers of vertices covered:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {shell = Keys @ ProtoMeasurement[g, ProtoShell[p, 2], "VertexDensity"]},
  {row = SelectFirst[shell, Length[RandomProtoSegment[g, p, #, All]] == 1 &]},
  {diagonal = SelectFirst[shell, Length[RandomProtoSegment[g, p, #, All]] == 2 &]},
  GraphicsRow @ Table[
    ProtoSubstrateHighlight[g, {ProtoHalfLine[p, q], p, q}, PlotLabel -> ProtoMeasurement[g, ProtoHalfLine[p, q], "CountingMeasure"]],
    {q, {row, diagonal}}]]
```

The pencil at the centre, with its ends: the vertices with no neighbour farther from the centre.

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
    {dag = ProtoMeasurement[g, ProtoHalfLine[p, p], "Graph"]},
    ProtoSubstrateHighlight[g, {ProtoHalfLine[p, p], Select[VertexList[dag], VertexOutDegree[dag, #] == 0 &], p},
      PlotLabel -> ProtoMeasurement[g, ProtoHalfLine[p, p], "Cardinality"]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Properties and Relations

The support of the ray is the interval from *p* to *q* together with the vertices *e* beyond *q*, *d(p, e) = d(p, q) + d(q, e)*:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  {beyond = Select[VertexList[g], GraphDistance[g, p, #] == GraphDistance[g, p, q] + GraphDistance[g, q, #] &]},
  Sort[Keys @ ProtoMeasurement[g, ProtoHalfLine[p, q], "VertexDensity"]] ===
    Union[beyond, Keys @ ProtoMeasurement[g, ProtoSegment[p, q], "VertexDensity"]]]
```

Every member satisfies [ProtoHalfLineQ](), and the members are as many as the cardinality:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  {members = RandomProtoHalfLine[g, ProtoHalfLine[p, q], All]},
  {ProtoHalfLineQ[g, members], Length[members] == ProtoMeasurement[g, ProtoHalfLine[p, q], "Cardinality"]}]
```
