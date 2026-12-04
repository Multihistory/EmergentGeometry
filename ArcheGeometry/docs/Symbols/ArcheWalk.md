---
Template: Symbol
Name: ArcheWalk
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheWalk
Keywords: [walk, path, closed walk, curve, orientation, scene]
SeeAlso: [ArcheWalkQ, RandomArcheWalk, WalkSingularities, ArcheSubstrateHighlight, ArcheScene, ArcheSegment]
RelatedGuides: [ArcheTopology]
---

## Usage

<code>[ArcheWalk]()[{*v1*, …, *vk*}]</code> is the walk *v1*, …, *vk*, drawn by [ArcheSubstrateHighlight]() as an oriented curve.

<code>[ArcheWalk]()[*p1*, …, *pk*]</code> is, in an [ArcheScene](), the walk through the points *p1*, …, *pk* in this order.

## Details & Options

A walk is a vertex sequence with each vertex adjacent to the next; vertices and edges may repeat. It is closed when it ends where it starts. [ArcheWalkQ]() tests the condition.

[ArcheSubstrateHighlight]() draws <code>[ArcheWalk]()[{*v1*, …, *vk*}]</code> along its edges, an edge run more than once the stronger. An [Arrowheads]() directive in its style, <code>[ArcheWalk]()[…] -> [Arrowheads]()[[Automatic]()]</code>, marks its direction.

In a scene, <code>[ArcheWalk]()[*p1*, …, *pk*]</code> is literal: its one realisation is the vertex list of the points, when consecutive points are adjacent, and there is none otherwise. Unlike [ArcheSegment](), it does not join the points by shortest paths.

The `"VertexDensity"` of a walk in [ArcheMeasurement]() is its number of visits to each vertex, in both spellings; a vertex sequence that is not a walk of the graph has none.

A walk returned by [RandomArcheWalk]() or [RandomArcheGeodesic]() is a [Graph](): a directed path on the position pairs {*i*, *v*}, a closed walk a directed cycle on them. `Last /@ VertexList[w]` gives its vertex sequence.

## Basic Examples

A closed walk round a square of side 2, with its direction:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  ArcheSubstrateHighlight[g, {ArcheWalk[{45, 46, 47, 57, 67, 66, 65, 55, 45}] -> Arrowheads[Automatic], 45},
    ImageSize -> Medium]]
```

In a scene: a point at distance 1 from the centre, a point at distance 2, and the walk through the three. Only adjacent points give a walk, so there are 12 instances on the grid, and each first step is shared by three of them:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, pC, w}, {pA == ArchePoint[c], pB == ArchePoint[ArcheShell[pA, 1]],
     pC == ArchePoint[ArcheShell[pA, 2]], w == ArcheWalk[pA, pB, pC]}]},
  {walks = ArcheSceneInstance[#, w] & /@ RandomArcheSceneInstance[scene, g, All]},
  ArcheSubstrateHighlight[g, {ArcheWalk /@ walks, c}, PlotLabel -> Length[walks], ImageSize -> Medium]]
```

## Scope

A self-avoiding walk of 6 edges on the mesh, returned as a walk graph, and its vertex sequence:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {walk = RandomArcheWalk[g, c, {6}, Properties -> {"Simple"}, RandomSeeding -> 1]},
  {seq = Last /@ VertexList[walk]},
  ArcheSubstrateHighlight[g, {ArcheWalk[seq], c}, PlotLabel -> seq, ImageSize -> Medium]]
```

## Possible Issues

In a scene the points must be adjacent. Two vertices at distance 2 have no walk between them:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {scene = ArcheScene[{pA, pB, w}, {pA == ArchePoint[45], pB == ArchePoint[47], w == ArcheWalk[pA, pB]}]},
  RandomArcheSceneInstance[scene, g, All]]
```
