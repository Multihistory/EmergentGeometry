---
Template: Symbol
Name: ProtoWalk
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoWalk
Keywords: [walk, path, closed walk, curve, orientation, scene]
SeeAlso: [ProtoWalkQ, RandomProtoWalk, WalkSingularities, ProtoSubstrateHighlight, ProtoScene, ProtoSegment]
RelatedGuides: [ProtoTopology]
---

## Usage

<code>[ProtoWalk]()[{*v1*, …, *vk*}]</code> is the walk *v1*, …, *vk*, drawn by [ProtoSubstrateHighlight]() as an oriented curve.

<code>[ProtoWalk]()[*p1*, …, *pk*]</code> is, in an [ProtoScene](), the walk through the points *p1*, …, *pk* in this order.

## Details & Options

A walk is a vertex sequence with each vertex adjacent to the next; vertices and edges may repeat. It is closed when it ends where it starts. [ProtoWalkQ]() tests the condition.

[ProtoSubstrateHighlight]() draws <code>[ProtoWalk]()[{*v1*, …, *vk*}]</code> along its edges, an edge run more than once the stronger. An [Arrowheads]() directive in its style, <code>[ProtoWalk]()[…] -> [Arrowheads]()[[Automatic]()]</code>, marks its direction.

In a scene, <code>[ProtoWalk]()[*p1*, …, *pk*]</code> is literal: its one realisation is the vertex list of the points, when consecutive points are adjacent, and there is none otherwise. Unlike [ProtoSegment](), it does not join the points by shortest paths.

The `"VertexDensity"` of a walk in [ProtoMeasurement]() is its number of visits to each vertex, in both spellings; a vertex sequence that is not a walk of the graph has none.

A walk returned by [RandomProtoWalk]() or [RandomProtoGeodesic]() is a [Graph](): a directed path on the position pairs {*i*, *v*}, a closed walk a directed cycle on them. `Last /@ VertexList[w]` gives its vertex sequence.

## Basic Examples

A closed walk round a square of side 2, with its direction:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  ProtoSubstrateHighlight[g, {ProtoWalk[{45, 46, 47, 57, 67, 66, 65, 55, 45}] -> Arrowheads[Automatic], 45},
    ImageSize -> Medium]]
```

In a scene: a point at distance 1 from the centre, a point at distance 2, and the walk through the three. Only adjacent points give a walk, so there are 12 instances on the grid, and each first step is shared by three of them:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, pC, w}, {pA == ProtoPoint[c], pB == ProtoPoint[ProtoShell[pA, 1]],
     pC == ProtoPoint[ProtoShell[pA, 2]], w == ProtoWalk[pA, pB, pC]}]},
  {walks = ProtoSceneInstance[#, w] & /@ RandomProtoSceneInstance[scene, g, All]},
  ProtoSubstrateHighlight[g, {ProtoWalk /@ walks, c}, PlotLabel -> Length[walks], ImageSize -> Medium]]
```

## Scope

A self-avoiding walk of 6 edges on the mesh, returned as a walk graph, and its vertex sequence:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {walk = RandomProtoWalk[g, c, {6}, Properties -> {"Simple"}, RandomSeeding -> 1]},
  {seq = Last /@ VertexList[walk]},
  ProtoSubstrateHighlight[g, {ProtoWalk[seq], c}, PlotLabel -> seq, ImageSize -> Medium]]
```

## Possible Issues

In a scene the points must be adjacent. Two vertices at distance 2 have no walk between them:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {scene = ProtoScene[{pA, pB, w}, {pA == ProtoPoint[45], pB == ProtoPoint[47], w == ProtoWalk[pA, pB]}]},
  RandomProtoSceneInstance[scene, g, All]]
```
