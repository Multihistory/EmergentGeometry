---
Template: Symbol
Name: ArcheMemberQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheMemberQ
Keywords: [membership, member, segment, ray, line, circle, arc, region]
SeeAlso: [ArcheMeasurement, ArcheDeformation, FindArcheDeformation, RandomArcheSegment, ArcheSegment, ArcheSegmentQ, ArcheInfiniteLineQ, ArcheCircle]
RelatedGuides: [EuclideanArcheGeometry, ArcheTopology]
---

## Usage

<code>[ArcheMemberQ]()[*g*, *obj*, *path*]</code> gives `True` if the vertex list *path* is a member of the family *obj* on the graph *g*.

<code>[ArcheMemberQ]()[*g*, *reg*, *vs*]</code> gives `True` if the vertex list *vs* is the vertex set of the region *reg*.

<code>[ArcheMemberQ]()[*g*, *pt*, *v*]</code> gives `True` if the vertex *v* belongs to the point family *pt*.

## Details & Options

A family — [ArcheSegment](), [ArcheHalfLine](), [ArcheInfiniteLine](), [ArcheCircle](), [ArcheArc]() — has many members. *path* is a member exactly when it is a source-to-sink path of <code>[ArcheMeasurement]()[*g*, *obj*, "Graph"]</code>.

Members are oriented: a member of <code>[ArcheSegment]()[*p*, *q*]</code> runs from *p* to *q*. A member of a circle is a cyclic vertex list, its first vertex not repeated, and is recognised up to rotation and direction.

The members of [ArcheGeodesic]() are its simple geodesics that cannot be extended, those of [ArcheSphere]() its minimal separating sets, as [RandomArcheGeodesic]() and [RandomArcheSphere]() list them.

For [ArcheDeformation](), the complete vertex-list path must be simple, have the reference's ordered endpoints, stay inside its graph-distance tube, and satisfy the requested excess-length bounds. Membership is tested directly without constructing the counting graph. It does not certify a homotopy to the reference; [FindArcheDeformation]() searches for that additional certificate.

For [ArcheForwardDeformation](), the complete vertex-list walk must have the prescribed endpoints, stay in the reference tube, move forward through the distance shells, and satisfy the excess bound and first-arrival condition. The empty walk is not a member.

A region — [ArcheBall](), [ArcheShell](), [ArcheTube](), [ArcheCylinder](), [ArcheCone](), [ArcheQuadric](), [ArchePerpendicularBisector](), [ArcheEquidistantSet]() — has one member, its vertex set. The order and repetition of *vs* do not matter.

A point family — [ArcheMidpoint](), [ArcheRegionNearest]() — has vertices as members.

[ArcheSegmentQ]() and [ArcheInfiniteLineQ]() test a path against a class: is it some shortest path, some line. [ArcheMemberQ]() tests it against one object.

## Basic Examples

A shortest path from the centre to a vertex at distance 4 is a member of the segment; a detour through a third vertex is not:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]}, {x = RandomArchePoint[g, ArcheShell[a, 2], RandomSeeding -> 4]},
  {paths = {RandomArcheSegment[g, a, b, RandomSeeding -> 1], RandomArcheSegment[g, ArcheSegment[a, x, b], RandomSeeding -> 1]}},
  GraphicsRow @ Table[
    ArcheSubstrateHighlight[g, {ArcheSegment[a, b], ArcheWalk[path], a, b}, PlotLabel -> ArcheMemberQ[g, ArcheSegment[a, b], path]],
    {path, paths}]]
```

Members are oriented. The reversed path is a member of the segment from *b* to *a*:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  {path = RandomArcheSegment[g, a, b, RandomSeeding -> 1]},
  {ArcheMemberQ[g, ArcheSegment[a, b], Reverse @ path], ArcheMemberQ[g, ArcheSegment[b, a], Reverse @ path]}]
```

## Scope

A circle in the band of radii 3 and 4, and the same circle reversed and rotated, are both members:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {circle = RandomArcheCircle[g, ArcheCircle[c, {3, 4}], RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheWalk[Append[circle, First @ circle]], c},
    PlotLabel -> (ArcheMemberQ[g, ArcheCircle[c, {3, 4}], #] & /@ {circle, RotateLeft[Reverse @ circle, 3]}), ImageSize -> Medium]]
```

A half-line and a line drawn by their samplers are members:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 3], RandomSeeding -> 1]},
  {ArcheMemberQ[g, ArcheHalfLine[a, b], RandomArcheHalfLine[g, a, b, RandomSeeding -> 1]],
   ArcheMemberQ[g, ArcheInfiniteLine[a, b], RandomArcheInfiniteLine[g, a, b, RandomSeeding -> 1]]}]
```

A region has one member, its vertex set in any order. The tube of radius 1 about a vertex is the vertex and its neighbours:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  ArcheMemberQ[g, ArcheTube[c, 1], Reverse @ Prepend[AdjacencyList[g, c], c]]]
```

The ball of radius 2, the tube of radius 2 about its centre and the band of radii 0 to 2 are one region:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {ball = Keys @ ArcheMeasurement[g, ArcheBall[c, 2], "VertexDensity"]},
  ArcheMemberQ[g, #, ball] & /@ {ArcheBall[c, 2], ArcheTube[c, 2], ArcheShell[c, {0, 2}]}]
```

A sphere in the band of radii 1 and 2 on the grid. A member drawn by [RandomArcheSphere]() passes; the whole band separates the centre too, but it is not minimal:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {sphere = ArcheSphere[c, {1, 2}]}, {member = RandomArcheSphere[g, sphere, RandomSeeding -> 1]},
  {band = Keys @ ArcheMeasurement[g, ArcheShell[c, {1, 2}], "VertexDensity"]},
  ArcheSubstrateHighlight[g, {member, c}, PlotLabel -> (ArcheMemberQ[g, sphere, #] & /@ {member, band}), ImageSize -> Medium]]
```

## Properties and Relations

A shortest path is a segment, and a member of the segment between its ends, but not a member of the line through them: it can be prolonged:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  {path = RandomArcheSegment[g, a, b, RandomSeeding -> 1]},
  {ArcheSegmentQ[g, path], ArcheMemberQ[g, ArcheSegment[a, b], path], ArcheMemberQ[g, ArcheInfiniteLine[a, b], path]}]
```

Every member listed by [RandomArcheSegment]() passes the test:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Medium"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 7], RandomSeeding -> 1]},
  AllTrue[RandomArcheSegment[g, a, b, All], ArcheMemberQ[g, ArcheSegment[a, b], #] &]]
```
