---
Template: Symbol
Name: FindClosestProtoPoint
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/FindClosestProtoPoint
Keywords: [closest point, foot, projection, distance to a line, nearest vertex]
SeeAlso: [FindProtoPerpendicular, FindProtoCommonPoint, RandomProtoInfiniteLine, ProtoRegionNearest, ProtoDistance]
---

## Usage

<code>[FindClosestProtoPoint]()[*g*, *line*, *p*]</code> gives the vertices of *line* closest to the point *p*.

<code>[FindClosestProtoPoint]()[*g*, *line*, *p*, *n*]</code> gives *n* of them.

## Details & Options

The closest vertices are the feet *{v ∈ l : d(p, v) = d(p, l)}*, with *d(p, l) = min d(p, v)* over the vertices *v* of the line *l*.

A line can be a vertex list, a walk graph, or a list of vertex lists or walk graphs. A list of walks gives the feet on each of them, pooled.

The point can be a vertex or a region. A region gives the feet of each of its vertices, pooled.

In the plane the foot of a point on a line is unique. On a graph there can be several, all at the same distance.

The count *n* can be `n`, `UpTo[n]` or `All`, the default. Fewer than *n* feet give `{}`.

## Basic Examples

A line through the centre and a point at distance 3 from the centre. The label is the distance from the point to each foot; on the mesh there are two feet:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {line = RandomProtoInfiniteLine[g, c, RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1], RandomSeeding -> 1],
     p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 3]},
    {feet = FindClosestProtoPoint[g, line, p]},
    ProtoSubstrateHighlight[g, {ProtoWalk[line], p, feet}, PlotLabel -> (GraphDistance[g, p, #] & /@ feet)]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A point on the line is its own foot:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {line = RandomProtoInfiniteLine[g, c, RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1], RandomSeeding -> 1]},
  FindClosestProtoPoint[g, line, c] == {c}]
```

## Scope

The members of a segment as walk graphs. Each member has its own feet at its own distance, and the result pools them. The label is the set of those distances:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[c, 5], RandomSeeding -> 1], p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
  {members = PathGraph[#, DirectedEdges -> True] & /@ RandomProtoSegment[g, c, b, All]},
  {feet = FindClosestProtoPoint[g, members, p]},
  ProtoSubstrateHighlight[g, {members, p, feet}, PlotLabel -> Union[GraphDistance[g, p, #] & /@ feet], ImageSize -> Medium]]
```

The same members as vertex lists give the same feet:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[c, 5], RandomSeeding -> 1], p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
  {members = RandomProtoSegment[g, c, b, All]},
  FindClosestProtoPoint[g, members, p] == FindClosestProtoPoint[g, PathGraph[#, DirectedEdges -> True] & /@ members, p]]
```
