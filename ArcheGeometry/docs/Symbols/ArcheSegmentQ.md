---
Template: Symbol
Name: ArcheSegmentQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheSegmentQ
Keywords: [segment, shortest path, predicate]
SeeAlso: [ArcheSegment, RandomArcheSegment, ArcheWalkQ, ArcheGeodesicQ, ArcheInfiniteLineQ, ArcheHalfLineQ, ArcheMemberQ]
RelatedGuides: [Experimental]
---

## Usage

<code>[ArcheSegmentQ]()[*g*, *walk*]</code> tests whether the vertex list *walk* is a shortest path of *g*.

<code>[ArcheSegmentQ]()[*g*, {*walk1*, *walk2*, …}]</code> tests whether every walk of the list is a shortest path.

<code>[ArcheSegmentQ]()[*g*, *dag*]</code> tests whether every source-to-sink path of the directed acyclic graph *dag* is a shortest path.

## Details & Options

A walk *(v₀, …, vₖ)* is a shortest path when consecutive vertices are adjacent and *k = d(v₀, vₖ)*.

A walk of one vertex gives `False`.

The predicate takes walks, not objects: <code>[ArcheSegmentQ]()[*g*, [ArcheSegment]()[*a*, *b*]]</code> stays unevaluated. To test whether a walk is a member of a given segment, use [ArcheMemberQ]().

A walk can be given as a path graph, and the graph of a segment, <code>[ArcheMeasurement]()[*g*, *seg*, "Graph"]</code>, is a DAG whose source-to-sink paths are its members.

Inside an [ArcheScene](), <code>[ArcheSegmentQ]()[*s*]</code> asserts that the object *s* is a shortest path of the scene's graph.

[ArcheGeodesicQ]() is the local version: every window of a given number of steps is a shortest path.

## Basic Examples

A shortest path from the centre to a vertex at distance 4, and a walk between the same two vertices through a vertex off the segment:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
    {x = RandomArchePoint[g, ArcheIntersection[ArcheShell[a, 3], ArcheShell[b, 3]], RandomSeeding -> 1]},
    {path = FindShortestPath[g, a, b], detour = Join[FindShortestPath[g, a, x], Rest @ FindShortestPath[g, x, b]]},
    ArcheSubstrateHighlight[g, {ArcheWalk[path], ArcheWalk[detour], a, b},
      PlotLabel -> {ArcheSegmentQ[g, path], ArcheSegmentQ[g, detour]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

All members of a segment, as a list of walks and as the graph of the segment:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]},
  {ArcheSegmentQ[g, RandomArcheSegment[g, a, b, All]], ArcheSegmentQ[g, ArcheMeasurement[g, ArcheSegment[a, b], "Graph"]]}]
```

## Properties and Relations

A walk that turns twice around a square on the grid is a geodesic at scale 2, every two steps being a shortest path, but it is not a shortest path between its ends:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {vertexAt = AssociationThread[Round @ GraphEmbedding[g], VertexList[g]]},
  {walk = vertexAt /@ {{5, 5}, {6, 5}, {7, 5}, {8, 5}, {8, 6}, {8, 7}, {8, 8}, {7, 8}, {6, 8}, {5, 8}}},
  ArcheSubstrateHighlight[g, {ArcheWalk[walk]}, PlotLabel -> {ArcheGeodesicQ[g, walk, 2], ArcheSegmentQ[g, walk]},
    ImageSize -> Medium]]
```

On the 6-cycle the walk halfway round is a shortest path; one step more is not:

```wl
{ArcheSegmentQ[CycleGraph[6], {1, 2, 3, 4}], ArcheSegmentQ[CycleGraph[6], {1, 2, 3, 4, 5}]}
```

## Possible Issues

A segment object is not a walk, and the call stays unevaluated. A single vertex is not a shortest path:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {ArcheSegmentQ[g, ArcheSegment[a, 46]], ArcheSegmentQ[g, {a}]}]
```
