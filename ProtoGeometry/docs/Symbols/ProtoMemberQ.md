---
Template: Symbol
Name: ProtoMemberQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoMemberQ
Keywords: [membership, member, segment, ray, line, circle, arc, region]
SeeAlso: [ProtoMeasurement, ProtoDeformation, FindProtoDeformation, RandomProtoSegment, ProtoSegment, ProtoSegmentQ, ProtoInfiniteLineQ, ProtoCircle]
RelatedGuides: [EuclideanProtoGeometry, ProtoTopology]
---

## Usage

<code>[ProtoMemberQ]()[*g*, *obj*, *path*]</code> gives `True` if the vertex list *path* is a member of the family *obj* on the graph *g*.

<code>[ProtoMemberQ]()[*g*, *reg*, *vs*]</code> gives `True` if the vertex list *vs* is the vertex set of the region *reg*.

<code>[ProtoMemberQ]()[*g*, *pt*, *v*]</code> gives `True` if the vertex *v* belongs to the point family *pt*.

## Details & Options

A family — [ProtoSegment](), [ProtoHalfLine](), [ProtoInfiniteLine](), [ProtoCircle](), [ProtoArc]() — has many members. *path* is a member exactly when it is a source-to-sink path of <code>[ProtoMeasurement]()[*g*, *obj*, "Graph"]</code>.

Members are oriented: a member of <code>[ProtoSegment]()[*p*, *q*]</code> runs from *p* to *q*. A member of a circle is a cyclic vertex list, its first vertex not repeated, and is recognised up to rotation and direction.

The members of [ProtoGeodesic]() are its simple geodesics that cannot be extended, those of [ProtoSphere]() its minimal separating sets, as [RandomProtoGeodesic]() and [RandomProtoSphere]() list them.

For [ProtoDeformation](), the complete vertex-list path must be simple, have the reference's ordered endpoints, stay inside its graph-distance tube, and satisfy the requested excess-length bounds. Membership is tested directly without constructing the counting graph. It does not certify a homotopy to the reference; [FindProtoDeformation]() searches for that additional certificate.

For [ProtoForwardDeformation](), the complete vertex-list walk must have the prescribed endpoints, stay in the reference tube, move forward through the distance shells, and satisfy the excess bound and first-arrival condition. The empty walk is not a member.

A region — [ProtoBall](), [ProtoShell](), [ProtoTube](), [ProtoCylinder](), [ProtoCone](), [ProtoQuadric](), [ProtoPerpendicularBisector](), [ProtoEquidistantSet]() — has one member, its vertex set. The order and repetition of *vs* do not matter.

A point family — [ProtoMidpoint](), [ProtoRegionNearest]() — has vertices as members.

[ProtoSegmentQ]() and [ProtoInfiniteLineQ]() test a path against a class: is it some shortest path, some line. [ProtoMemberQ]() tests it against one object.

## Basic Examples

A shortest path from the centre to a vertex at distance 4 is a member of the segment; a detour through a third vertex is not:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]}, {x = RandomProtoPoint[g, ProtoShell[a, 2], RandomSeeding -> 4]},
  {paths = {RandomProtoSegment[g, a, b, RandomSeeding -> 1], RandomProtoSegment[g, ProtoSegment[a, x, b], RandomSeeding -> 1]}},
  GraphicsRow @ Table[
    ProtoSubstrateHighlight[g, {ProtoSegment[a, b], ProtoWalk[path], a, b}, PlotLabel -> ProtoMemberQ[g, ProtoSegment[a, b], path]],
    {path, paths}]]
```

Members are oriented. The reversed path is a member of the segment from *b* to *a*:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  {path = RandomProtoSegment[g, a, b, RandomSeeding -> 1]},
  {ProtoMemberQ[g, ProtoSegment[a, b], Reverse @ path], ProtoMemberQ[g, ProtoSegment[b, a], Reverse @ path]}]
```

## Scope

A circle in the band of radii 3 and 4, and the same circle reversed and rotated, are both members:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {circle = RandomProtoCircle[g, ProtoCircle[c, {3, 4}], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoWalk[Append[circle, First @ circle]], c},
    PlotLabel -> (ProtoMemberQ[g, ProtoCircle[c, {3, 4}], #] & /@ {circle, RotateLeft[Reverse @ circle, 3]}), ImageSize -> Medium]]
```

A half-line and a line drawn by their samplers are members:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 3], RandomSeeding -> 1]},
  {ProtoMemberQ[g, ProtoHalfLine[a, b], RandomProtoHalfLine[g, a, b, RandomSeeding -> 1]],
   ProtoMemberQ[g, ProtoInfiniteLine[a, b], RandomProtoInfiniteLine[g, a, b, RandomSeeding -> 1]]}]
```

A region has one member, its vertex set in any order. The tube of radius 1 about a vertex is the vertex and its neighbours:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  ProtoMemberQ[g, ProtoTube[c, 1], Reverse @ Prepend[AdjacencyList[g, c], c]]]
```

The ball of radius 2, the tube of radius 2 about its centre and the band of radii 0 to 2 are one region:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {ball = Keys @ ProtoMeasurement[g, ProtoBall[c, 2], "VertexDensity"]},
  ProtoMemberQ[g, #, ball] & /@ {ProtoBall[c, 2], ProtoTube[c, 2], ProtoShell[c, {0, 2}]}]
```

A sphere in the band of radii 1 and 2 on the grid. A member drawn by [RandomProtoSphere]() passes; the whole band separates the centre too, but it is not minimal:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {sphere = ProtoSphere[c, {1, 2}]}, {member = RandomProtoSphere[g, sphere, RandomSeeding -> 1]},
  {band = Keys @ ProtoMeasurement[g, ProtoShell[c, {1, 2}], "VertexDensity"]},
  ProtoSubstrateHighlight[g, {member, c}, PlotLabel -> (ProtoMemberQ[g, sphere, #] & /@ {member, band}), ImageSize -> Medium]]
```

## Properties and Relations

A shortest path is a segment, and a member of the segment between its ends, but not a member of the line through them: it can be prolonged:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  {path = RandomProtoSegment[g, a, b, RandomSeeding -> 1]},
  {ProtoSegmentQ[g, path], ProtoMemberQ[g, ProtoSegment[a, b], path], ProtoMemberQ[g, ProtoInfiniteLine[a, b], path]}]
```

Every member listed by [RandomProtoSegment]() passes the test:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Medium"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 7], RandomSeeding -> 1]},
  AllTrue[RandomProtoSegment[g, a, b, All], ProtoMemberQ[g, ProtoSegment[a, b], #] &]]
```
