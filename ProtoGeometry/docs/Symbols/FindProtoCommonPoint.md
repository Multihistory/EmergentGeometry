---
Template: Symbol
Name: FindProtoCommonPoint
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/FindProtoCommonPoint
Keywords: [intersection, common point, meeting point, lines, Hilbert I.1]
SeeAlso: [FindProtoCommonLine, FindClosestProtoPoint, RandomProtoInfiniteLine, ProtoIntersection, ProtoIntersectQ]
---

## Usage

<code>[FindProtoCommonPoint]()[*g*, {*l1*, *l2*, …}]</code> gives the vertices that lie on every line *li*.

<code>[FindProtoCommonPoint]()[*g*, {*l1*, *l2*, …}, *n*]</code> gives *n* of them.

## Details & Options

The common points are the intersection *l₁ ∩ l₂ ∩ … ∩ lₖ* of the vertex sets, sorted.

A line can be a vertex list or a walk graph. A list of walks, such as the members of a segment, counts as the union of their vertices.

Two lines in the plane meet in at most one point. On a graph two lines can share a run of vertices, and they meet where they touch as well as where they cross.

The count *n* can be `n`, `UpTo[n]` or `All`, the default. Fewer than *n* common points give `{}`.

Corresponding notion in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Hilbert | I.1, I.2 | Two distinct lines have at most one point in common. Here they can share several. |

## Basic Examples

Two lines through the centre. On the grid they share two vertices, on the mesh only the centre:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {l1 = RandomProtoInfiniteLine[g, c, RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1], RandomSeeding -> 1],
     l2 = RandomProtoInfiniteLine[g, c, RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 2], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoWalk[l1], ProtoWalk[l2], FindProtoCommonPoint[g, {l1, l2}]},
      PlotLabel -> FindProtoCommonPoint[g, {l1, l2}]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The members of a segment, each its own entry: the common points are the vertices every shortest path passes through. On the grid they are the two endpoints:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {members = RandomProtoSegment[g, c, RandomProtoPoint[g, ProtoShell[c, 5], RandomSeeding -> 1], All]},
    ProtoSubstrateHighlight[g, {ProtoSegment[c, Last @ First @ members], FindProtoCommonPoint[g, members]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Possible Issues

A list of walks counts as one line, the union of its members. Each member must be its own entry to intersect them:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {members = RandomProtoSegment[g, c, RandomProtoPoint[g, ProtoShell[c, 5], RandomSeeding -> 1], All]},
  {Length @ FindProtoCommonPoint[g, {members}], FindProtoCommonPoint[g, members]}]
```
