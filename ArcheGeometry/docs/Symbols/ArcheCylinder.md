---
Template: Symbol
Name: ArcheCylinder
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheCylinder
Keywords: [cylinder, solid of revolution, region, symbolic object, volume, counting measure, Riemannian measure]
SeeAlso: [ArcheTube, ArcheCone, ArcheBall, ArcheMeasurement, ArcheSolidOfRevolution, ArcheInterior, ArcheBoundary]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheCylinder]()[*axis*, *r*]</code> is the cylinder of radius *r* about the walk *axis*: the vertices within *r* of the axis vertex they project to, with flat ends.

<code>[ArcheCylinder]()[*axis*, {*r*, *s*}]</code> is the shell of the cylinder: the vertices at distance between *r* and *s* from the axis vertex they project to.

## Details & Options

Let the axis be *a₁, …, aₙ*. A vertex *v* projects to the axis vertices nearest to it. The cylinder is *Z = {v : d(aᵢ, v) ≤ r for an axis vertex aᵢ nearest to v}*, the sliced tube <code>[ArcheTube]()[*axis*, *r*, Method -> "Sliced"]</code>.

The axis is prolonged straight past both ends, and the vertices nearer the prolongation than the axis are cut off. So the ends are flat. A closed axis has no ends.

The axis is a vertex list or a path or cycle graph, such as one shortest path drawn by [RandomArcheSegment]().

On the square grid, away from the rim, the cylinder of radius *r* about a straight axis of *n* edges is the (*n* + 1) × (2*r* + 1) rectangle. Its counting measure is *(n + 1)(2r + 1)* and its Riemannian measure *(n − 1)(2r − 1)* for *r ≥ 1*.

| Measure | Value |
|---|---|
| `"CountingMeasure"` | the number of vertices of the cylinder |
| `"RiemannianMeasure"` | the number of vertices of its [ArcheInterior](), those all of whose neighbours lie in the cylinder |

The cylinder of radius 0 is the axis. Its Riemannian measure is 0: a path in a grid is all boundary.

[ArcheCylinder]() is a symbolic object: [ArcheMeasurement]() evaluates it on a graph. It has one member, the vertex set.

| Option | Default | Values |
|---|---|---|
| [Method]() | `"Sliced"` | `"Sliced"`: flat ends; `"Balls"`: the union of the balls of radius *r* about the axis vertices, with round ends |

## Basic Examples

The cylinder of radius 1 about a shortest path of length 4, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {axis = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheCylinder[axis, 1], axis}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The interior drawn over the cylinder, with the two measures:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {axis = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1], RandomSeeding -> 1]},
    {cylinder = ArcheCylinder[axis, 1]},
    ArcheSubstrateHighlight[g, {cylinder, ArcheInterior[g, Keys @ ArcheMeasurement[g, cylinder, "VertexDensity"]]},
      PlotLabel -> ArcheMeasurement[g, cylinder, {"CountingMeasure", "RiemannianMeasure"}]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

The shell of radius 1 to 2 about the axis, without the axis itself:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {axis = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheCylinder[axis, {1, 2}], axis}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Options

### Method

Flat ends and round ends about a straight axis of the grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {q = SelectFirst[Keys @ ArcheMeasurement[g, ArcheShell[c, 4], "VertexDensity"], ArcheMeasurement[g, ArcheSegment[c, #], "Cardinality"] == 1 &]},
  {axis = First @ RandomArcheSegment[g, c, q, All]},
  GraphicsRow @ Table[
    ArcheSubstrateHighlight[g, {ArcheCylinder[axis, 2, Method -> m], axis},
      PlotLabel -> ArcheMeasurement[g, ArcheCylinder[axis, 2, Method -> m], "CountingMeasure"]],
    {m, {"Sliced", "Balls"}}]]
```

## Properties and Relations

About a straight axis of 4 edges on the grid, the counting measure is *5(2r + 1)* and the Riemannian measure *3(2r − 1)*; the round ends add *2r²*:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {q = SelectFirst[Keys @ ArcheMeasurement[g, ArcheShell[c, 4], "VertexDensity"], ArcheMeasurement[g, ArcheSegment[c, #], "Cardinality"] == 1 &]},
  {axis = First @ RandomArcheSegment[g, c, q, All]},
  Table[{ArcheMeasurement[g, ArcheCylinder[axis, r], "CountingMeasure"], 5 (2 r + 1),
    ArcheMeasurement[g, ArcheCylinder[axis, r], "RiemannianMeasure"], 3 (2 r - 1), ArcheMeasurement[g, ArcheCylinder[axis, r, Method -> "Balls"], "CountingMeasure"] - 5 (2 r + 1)}, {r, 1, 3}]]
```

The cylinder lies in the tube about its axis, and with round ends it is the tube:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {axis = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1], RandomSeeding -> 1]},
  {tube = Keys @ ArcheMeasurement[g, ArcheTube[axis, 2], "VertexDensity"]},
  {SubsetQ[tube, Keys @ ArcheMeasurement[g, ArcheCylinder[axis, 2], "VertexDensity"]],
   Keys @ ArcheMeasurement[g, ArcheCylinder[axis, 2, Method -> "Balls"], "VertexDensity"] === tube}]
```

It is the solid of revolution of the constant profile:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {axis = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1], RandomSeeding -> 1]},
  Keys @ ArcheMeasurement[g, ArcheCylinder[axis, 2], "VertexDensity"] ===
    Keys @ ArcheMeasurement[g, ArcheSolidOfRevolution[axis, ConstantArray[2, Length[axis]]], "VertexDensity"]]
```
