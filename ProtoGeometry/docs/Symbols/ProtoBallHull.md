---
Template: Symbol
Name: ProtoBallHull
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoBallHull
Keywords: [ball hull, Mazur hull, ball-convex, convex hull, region, symbolic object]
SeeAlso: [ProtoConvexHull, ProtoBall, ProtoTube, ProtoMeasurement, ProtoMemberQ]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoBallHull]()[*S*]</code> is the ball hull of the vertex set *S*: the intersection of all balls that contain *S*.

<code>[ProtoBallHull]()[*S*, *r*]</code> uses the balls of radius at most *r*, <code>[ProtoBallHull]()[*S*, {*r*}]</code> those of radius exactly *r*, and <code>[ProtoBallHull]()[*S*, {*r*, *s*}]</code> those of radius between *r* and *s*.

## Details & Options

The ball hull is *β(S) = ⋂ {Bᵨ(c) : S ⊆ Bᵨ(c)}*, over all centres *c* and the radii *ρ* allowed. When no allowed ball contains *S*, it is the whole graph.

A set equal to its ball hull is ball-convex. The ball hull is the smallest ball-convex set containing *S*.

On the square grid, away from the rim, the ball hull of *S* is the smallest box with sides at 45° containing *S*: the vertices whose *x + y* and *x − y* lie in the ranges these take on *S*. The convex hull is the box with sides parallel to the axes. Neither contains the other: the balls of the grid are not geodesically convex.

The ball hull of radius at most *r* shrinks as *r* grows. The ball hull of radius exactly *r* need not: large balls are blunt, and the hull grows back to the whole graph.

*S* is a vertex, a vertex list, a density, a subgraph, or a geometric object through its vertices.

[ProtoBallHull]() is a symbolic object: [ProtoMeasurement]() evaluates it on a graph. It has one member, the vertex set.

| Property | Value |
|---|---|
| `"VertexDensity"` | 1 on each vertex of the hull |
| `"Cardinality"` | 1 |
| `"CountingMeasure"` | the number of vertices |
| `"RiemannianMeasure"` | the number of vertices all of whose neighbours lie in the hull |
| `"Subgraph"` | the subgraph induced on the hull |

## Basic Examples

The ball hull of three points of the circle of radius 4, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoBallHull[pts], pts}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

On the grid the ball hull is a box at 45°, the convex hull a box along the axes. The labels are their numbers of vertices:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {hull, pts}, PlotLabel -> ProtoMeasurement[g, hull, "CountingMeasure"]],
    {hull, {ProtoBallHull[pts], ProtoConvexHull[pts]}}]]
```

## Scope

Balls of radius exactly 4, 6 and 8 on the mesh. The hull grows with the radius:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  GraphicsRow @ Table[
    ProtoSubstrateHighlight[g, {ProtoBallHull[pts, {r}], pts}, PlotLabel -> ProtoMeasurement[g, ProtoBallHull[pts, {r}], "CountingMeasure"]],
    {r, {4, 6, 8}}]]
```

Balls of radius at most *r* on the grid. No ball of radius 3 contains the points, so the hull is the whole graph; from radius 4 on it is the ball hull:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  Table[ProtoMeasurement[g, ProtoBallHull[pts, r], "CountingMeasure"], {r, 3, 8}]]
```

## Properties and Relations

The hull contains *S* and is its own hull:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  {hull = Keys @ ProtoMeasurement[g, ProtoBallHull[pts], "VertexDensity"]},
  {SubsetQ[hull, pts], Keys @ ProtoMeasurement[g, ProtoBallHull[hull], "VertexDensity"] === hull}]
```

On the grid it is the 45° box, read off the coordinates *x + y* and *x − y*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoBall[c, 6], 3, RandomSeeding -> 2]},
  {uw = AssociationThread[VertexList[g], ({{1, 1}, {1, -1}} . #) & /@ Round[GraphEmbedding[g]]]},
  {ranges = MinMax /@ Transpose[uw /@ pts]},
  Select[VertexList[g], And @@ MapThread[IntervalMemberQ[Interval[#2], #1] &, {uw[#], ranges}] &] ===
    Keys @ ProtoMeasurement[g, ProtoBallHull[pts], "VertexDensity"]]
```

On the grid neither hull contains the other:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  {ball = Keys @ ProtoMeasurement[g, ProtoBallHull[pts], "VertexDensity"]},
  {convex = Keys @ ProtoMeasurement[g, ProtoConvexHull[pts], "VertexDensity"]},
  {SubsetQ[ball, convex], SubsetQ[convex, ball]}]
```

A ball hull need not be geodesically convex. On the mesh its convex hull is larger:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {pts = RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1]},
  {hull = Keys @ ProtoMeasurement[g, ProtoBallHull[pts], "VertexDensity"]},
  {Length[hull], ProtoMeasurement[g, ProtoConvexHull[hull], "CountingMeasure"]}]
```
