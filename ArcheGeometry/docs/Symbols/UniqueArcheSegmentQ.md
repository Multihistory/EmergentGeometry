---
Template: Symbol
Name: UniqueArcheSegmentQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/UniqueArcheSegmentQ
Keywords: [unique shortest path, geodetic graph, segment, uniqueness, test]
SeeAlso: [ArcheSegment, ArcheMeasurement, RandomArcheSegment, MetricInterval, IntervalGraph]
---

## Usage

<code>[UniqueArcheSegmentQ]()[*g*, *u*, *v*]</code> gives `True` if there is exactly one shortest path from *u* to *v* in *g*.

<code>[UniqueArcheSegmentQ]()[*g*]</code> gives `True` if *g* is geodetic: every two vertices are joined by exactly one shortest path.

## Details & Options

The test is that the segment <code>[ArcheSegment]()[*u*, *v*]</code> has cardinality 1. In the plane every segment is unique; on a graph uniqueness is the exception.

On the square grid the shortest path from *u* to *v* is unique exactly when *u* and *v* lie on one row or one column; otherwise there are *C(a + b, a)* of them, with *a* and *b* the steps along the two axes.

Trees, complete graphs, odd cycles and the Petersen graph are geodetic. Even cycles and grids are not.

## Basic Examples

The vertices within distance 4 of the centre joined to it by a unique shortest path. On the grid they are the two axes:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {near = Keys @ ArcheMeasurement[g, ArcheBall[c, 4], "VertexDensity"]},
    {unique = Select[near, UniqueArcheSegmentQ[g, c, #] &]},
    ArcheSubstrateHighlight[g, {ArcheBall[c, 4], unique, c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Which small graphs are geodetic:

```wl
UniqueArcheSegmentQ /@ <|"C7" -> CycleGraph[7], "C6" -> CycleGraph[6], "Petersen" -> PetersenGraph[],
  "K5" -> CompleteGraph[5], "tree" -> KaryTree[10]|>
```

## Properties and Relations

The test is that the segment has cardinality 1:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  Table[{ArcheMeasurement[g, ArcheSegment[45, v], "Cardinality"], UniqueArcheSegmentQ[g, 45, v]},
    {v, {48, 57, 67}}]]
```
