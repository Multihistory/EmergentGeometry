---
Template: Symbol
Name: ProtoSegmentQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoSegmentQ
Keywords: [segment, shortest path, predicate]
SeeAlso: [ProtoSegment, RandomProtoSegment, ProtoWalkQ, ProtoGeodesicQ, ProtoInfiniteLineQ, ProtoHalfLineQ, ProtoMemberQ]
RelatedGuides: [Experimental]
---

## Usage

<code>[ProtoSegmentQ]()[*g*, *walk*]</code> tests whether the vertex list *walk* is a shortest path of *g*.

<code>[ProtoSegmentQ]()[*g*, {*walk1*, *walk2*, …}]</code> tests whether every walk of the list is a shortest path.

<code>[ProtoSegmentQ]()[*g*, *dag*]</code> tests whether every source-to-sink path of the directed acyclic graph *dag* is a shortest path.

## Details & Options

A walk *(v₀, …, vₖ)* is a shortest path when consecutive vertices are adjacent and *k = d(v₀, vₖ)*.

A walk of one vertex gives `False`.

The predicate takes walks, not objects: <code>[ProtoSegmentQ]()[*g*, [ProtoSegment]()[*a*, *b*]]</code> stays unevaluated. To test whether a walk is a member of a given segment, use [ProtoMemberQ]().

A walk can be given as a path graph, and the graph of a segment, <code>[ProtoMeasurement]()[*g*, *seg*, "Graph"]</code>, is a DAG whose source-to-sink paths are its members.

Inside an [ProtoScene](), <code>[ProtoSegmentQ]()[*s*]</code> asserts that the object *s* is a shortest path of the scene's graph.

[ProtoGeodesicQ]() is the local version: every window of a given number of steps is a shortest path.

## Basic Examples

A shortest path from the centre to a vertex at distance 4, and a walk between the same two vertices through a vertex off the segment:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
    {x = RandomProtoPoint[g, ProtoIntersection[ProtoShell[a, 3], ProtoShell[b, 3]], RandomSeeding -> 1]},
    {path = FindShortestPath[g, a, b], detour = Join[FindShortestPath[g, a, x], Rest @ FindShortestPath[g, x, b]]},
    ProtoSubstrateHighlight[g, {ProtoWalk[path], ProtoWalk[detour], a, b},
      PlotLabel -> {ProtoSegmentQ[g, path], ProtoSegmentQ[g, detour]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

All members of a segment, as a list of walks and as the graph of the segment:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 5], RandomSeeding -> 1]},
  {ProtoSegmentQ[g, RandomProtoSegment[g, a, b, All]], ProtoSegmentQ[g, ProtoMeasurement[g, ProtoSegment[a, b], "Graph"]]}]
```

## Properties and Relations

A walk that turns twice around a square on the grid is a geodesic at scale 2, every two steps being a shortest path, but it is not a shortest path between its ends:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {vertexAt = AssociationThread[Round @ GraphEmbedding[g], VertexList[g]]},
  {walk = vertexAt /@ {{5, 5}, {6, 5}, {7, 5}, {8, 5}, {8, 6}, {8, 7}, {8, 8}, {7, 8}, {6, 8}, {5, 8}}},
  ProtoSubstrateHighlight[g, {ProtoWalk[walk]}, PlotLabel -> {ProtoGeodesicQ[g, walk, 2], ProtoSegmentQ[g, walk]},
    ImageSize -> Medium]]
```

On the 6-cycle the walk halfway round is a shortest path; one step more is not:

```wl
{ProtoSegmentQ[CycleGraph[6], {1, 2, 3, 4}], ProtoSegmentQ[CycleGraph[6], {1, 2, 3, 4, 5}]}
```

## Possible Issues

A segment object is not a walk, and the call stays unevaluated. A single vertex is not a shortest path:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {ProtoSegmentQ[g, ProtoSegment[a, 46]], ProtoSegmentQ[g, {a}]}]
```
