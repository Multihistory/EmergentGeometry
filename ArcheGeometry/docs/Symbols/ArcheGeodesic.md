---
Template: Symbol
Name: ArcheGeodesic
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheGeodesic
Keywords: [geodesic, infra-scale, window graph, extension, germ, symbolic object]
SeeAlso: [RandomArcheGeodesic, ArcheGeodesicQ, ArcheMeasurement, ArcheHalfLine, ArcheInfiniteLine]
RelatedGuides: [RiemannianArcheGeometry]
---

## Usage

<code>[ArcheGeodesic]()[*germ*, *s*]</code> is the family of the geodesics at infra-scale *s* through the vertex list *germ* that are simple and cannot be extended.

## Details & Options

A walk is a geodesic at infra-scale *s* when every *s* + 1 consecutive vertices form a shortest path, as [ArcheGeodesicQ]() tests. A member of <code>[ArcheGeodesic]()[*germ*, *s*]</code> contains *germ*, visits no vertex twice, and cannot be prolonged at either end without breaking one of the two conditions.

The geodesic is the Riemannian geodesic seen by an observer who compares only points fewer than *s* + 1 steps apart. At scale 1 every walk qualifies; at scale [Infinity]() a member is a maximal shortest path through *germ*. The larger the scale, the straighter the members.

The germ must itself be a geodesic at scale *s*.

[ArcheGeodesic]() is a symbolic object: [RandomArcheGeodesic]() draws members, and [ArcheMeasurement]() gives its `"Graph"`. The other readings of [ArcheMeasurement]() are those of the family: `"Cardinality"` the number of members, `"Length"` their lengths, `"VertexDensity"` and `"EdgeDensity"` the number of members through each vertex and each directed edge. [ArcheMemberQ]() tests a member. At scale [Infinity]() the family is the line through the germ, <code>[ArcheInfiniteLine]()[*germ*]</code>, and the readings are computed on its atoms without listing the members; at a finite scale the members are listed.

The `"Graph"` is the window graph of the forward extensions of *germ*. A vertex is a window, the last *s* vertices of a walk or fewer at the start. A window *w₁*, …, *wₘ* has an arrow to the window that appends *v* when *d(w₁, v) = m*. The walks of *k* edges from the germ's window are the *k*-step geodesic extensions of *germ*, revisits included. At scale 1 the windows are vertices; at scale 2 they are directed edges. At scale [Infinity]() the graph is the part of the graph of <code>[ArcheHalfLine]()[*p*, *q*]</code> past *q*, with *p* and *q* the ends of the germ.

## Basic Examples

A member at scale 3 through an edge at the centre, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Medium", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {germ = {c, First @ AdjacencyList[g, c]}},
    {member = RandomArcheGeodesic[g, ArcheGeodesic[germ, 3], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheWalk[member], germ}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Members through the same edge of the grid at scales 2, 4 and [Infinity]():

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {germ = {c, First @ AdjacencyList[g, c]}},
    {member = RandomArcheGeodesic[g, ArcheGeodesic[germ, s], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheWalk[member], germ}, PlotLabel -> s]],
  {s, {2, 4, Infinity}}]
```

The window graph at scale [Infinity]() drawn on the grid, the germ at its root:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {germ = {c, First @ AdjacencyList[g, c]}},
  {windows = ArcheMeasurement[g, ArcheGeodesic[germ, Infinity], "Graph"]},
  ArcheSubstrateHighlight[g, {windows, ArcheWalk[germ]}, ImageSize -> Medium]]
```

## Scope

The family drawn whole, each edge as strong as the number of members through it. The geodesics at scale 4 through a shortest path of two edges from the centre of the mesh, and their number:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {germ = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 2], RandomSeeding -> 1], RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheGeodesic[germ, 4], ArcheWalk[germ]},
    PlotLabel -> Length @ RandomArcheGeodesic[g, ArcheGeodesic[germ, 4], All], ImageSize -> Medium]]
```

## Properties and Relations

The number of windows at scales 1, 2 and 3 on the grid: the vertices, the directed edges reached, and the windows of three vertices reached:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {germ = {c, First @ AdjacencyList[g, c]}},
  Table[VertexCount @ ArcheMeasurement[g, ArcheGeodesic[germ, s], "Graph"], {s, 1, 3}]]
```

The *k*-step extensions are the walks of *k* edges from the germ's window: the powers of the adjacency matrix count what [RandomArcheGeodesic]() lists. At scale 2 with *k* = 5:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {germ = {c, First @ AdjacencyList[g, c]}},
  {windows = ArcheMeasurement[g, ArcheGeodesic[germ, 2], "Graph"]},
  {start = UnitVector[VertexCount[windows], VertexIndex[windows, germ]]},
  {Total[start . MatrixPower[AdjacencyMatrix[windows], 5]], Length @ RandomArcheGeodesic[g, germ, 2, {5}, All]}]
```

At scale [Infinity]() the window graph is the part of the [ArcheHalfLine]() graph past the germ:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]}, {q = First @ AdjacencyList[g, c]},
  {ray = ArcheMeasurement[g, ArcheHalfLine[c, q], "Graph"]},
  Sort @ EdgeList @ ArcheMeasurement[g, ArcheGeodesic[{c, q}, Infinity], "Graph"] ===
    Sort @ EdgeList @ Subgraph[ray, VertexOutComponent[ray, q]]]
```

On the 6-cycle the members at scale 2 through an edge are the five Hamiltonian paths that hold it, so every vertex lies on all five:

```wl
ArcheMeasurement[CycleGraph[6], ArcheGeodesic[{1, 2}, 2], {"Cardinality", "Length", "VertexDensity"}]
```

At scale [Infinity]() the family through an edge of the grid is the line through it, with the same number of members and the same density:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {germ = {c, First @ AdjacencyList[g, c]}},
  ArcheMeasurement[g, ArcheGeodesic[germ, Infinity], {"Cardinality", "VertexDensity"}] ===
    ArcheMeasurement[g, ArcheInfiniteLine[germ], {"Cardinality", "VertexDensity"}]]
```

## Possible Issues

At a finite scale the readings other than `"Graph"` list every member. At small scales the members are nearly all simple walks through the germ, and their number grows exponentially with the size of the graph; at scale 1 on the Small grid the list takes more than a minute.

A germ that is not a geodesic at the scale has no members, and its graph stays unevaluated. Stepping back fails at scale 2:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {RandomArcheGeodesic[g, ArcheGeodesic[{45, 46, 45}, 2], RandomSeeding -> 1],
   Head @ ArcheMeasurement[g, ArcheGeodesic[{45, 46, 45}, 2], "Graph"]}]
```
