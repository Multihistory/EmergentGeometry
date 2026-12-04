---
Template: Symbol
Name: ProtoCircleThrough
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoCircleThrough
Keywords: [circle, prescribed points, separating cycle, band]
SeeAlso: [ProtoCircle, ProtoArc, RandomProtoCircleThrough, ProtoMeasurement, ProtoMemberQ]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoCircleThrough]()[{*p1*, …, *pk*}, [ProtoCircle]()[*c*, {*r*, *s*}]]</code> is the family of the shortest circles around *c* in the band {*r*, *s*} that pass through every point *pᵢ*.

## Details & Options

Let *W = {v : r ≤ d(c, v) ≤ s}*. A member is a simple cycle in *W* that contains every *pᵢ* and whose removal cuts *c* off from every vertex beyond *W*. Among those cycles the shortest are kept, all of them.

The points come first and the length second. So the circles through the points can be longer than the circles of <code>[ProtoCircle]()[*c*, {*r*, *s*}]</code>, and when none of those passes through the points, filtering them gives nothing while [ProtoCircleThrough]() still has members.

The order and repetition of the points do not matter. The radii satisfy *1 ≤ r ≤ s*. A point outside the band gives the empty family: cardinality 0 and length `Infinity`.

[ProtoCircleThrough]() is a symbolic object: [ProtoMeasurement]() evaluates it on a graph and [RandomProtoCircleThrough]() draws members. A member is a cyclic vertex list; its first vertex is not repeated.

| Property | Value |
|---|---|
| `"Graph"` | a DAG whose source-to-sink paths are the circles |
| `"Faithful"` | `True` |
| `"Cardinality"` | the number of circles |
| `"Length"` | their common length |
| `"VertexDensity"` | the number of circles through each vertex |
| `"EdgeDensity"` | the number of circles through each edge |

## Basic Examples

The shortest circles of the band {1, 3} through a vertex at distance 3, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoCircleThrough[{p}, ProtoCircle[c, {1, 3}]], c, p}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

They are longer than the shortest circles of the band:

```wl
Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
    ProtoMeasurement[g, #, {"Cardinality", "Length"}] & /@ {ProtoCircleThrough[{p}, ProtoCircle[c, {1, 3}]], ProtoCircle[c, {1, 3}]}],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The two circles through the point on the grid:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {ProtoWalk[Append[circle, First @ circle]], c, p}],
    {circle, RandomProtoCircleThrough[g, ProtoCircleThrough[{p}, ProtoCircle[c, {1, 3}]], All]}]]
```

## Scope

Circles through two farthest points of the shell of radius 2 on the mesh, in the band {1, 2}:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pq = RandomProtoPoint[g, ProtoShell[c, 2], 2, "PairwiseDistance" -> "Max", RandomSeeding -> 1]},
  {circle = ProtoCircleThrough[pq, ProtoCircle[c, {1, 2}]]},
  ProtoSubstrateHighlight[g, {circle, c, pq}, PlotLabel -> ProtoMeasurement[g, circle, {"Cardinality", "Length"}], ImageSize -> Medium]]
```

The 7 circles of length 14 through a vertex at distance 3 on the mesh, in the band {2, 3}:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
  {circle = ProtoCircleThrough[{p}, ProtoCircle[c, {2, 3}]]},
  ProtoSubstrateHighlight[g, {circle, c, p}, PlotLabel -> ProtoMeasurement[g, circle, {"Cardinality", "Length"}], ImageSize -> Medium]]
```

A point outside the band gives the empty family:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 6], RandomSeeding -> 1]},
  ProtoMeasurement[g, ProtoCircleThrough[{p}, ProtoCircle[c, {1, 3}]], {"Cardinality", "Length"}]]
```

## Properties and Relations

No shortest circle of the band passes through the point, so filtering [ProtoCircle]() gives nothing:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
  {Select[RandomProtoCircle[g, ProtoCircle[c, {1, 3}], All], MemberQ[#, p] &],
   ProtoMeasurement[g, ProtoCircleThrough[{p}, ProtoCircle[c, {1, 3}]], "Cardinality"]}]
```

## Possible Issues

A point with only one neighbour in the band lies on no cycle. Of two farthest points of the shell of radius 3 on the grid, the first has one neighbour in the band {1, 3} and no circle, the second two neighbours and two circles:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pq = RandomProtoPoint[g, ProtoShell[c, 3], 2, "PairwiseDistance" -> "Max", RandomSeeding -> 1]},
  {band = Subgraph[g, Keys @ ProtoMeasurement[g, ProtoShell[c, {1, 3}], "VertexDensity"]]},
  {VertexDegree[band, #] & /@ pq, ProtoMeasurement[g, ProtoCircleThrough[{#}, ProtoCircle[c, {1, 3}]], "Cardinality"] & /@ pq}]
```
