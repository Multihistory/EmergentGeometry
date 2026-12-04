---
Template: Symbol
Name: ArcheConnection
Context: ArcheGeometry`
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheConnection
Keywords: [connection, perfect matching, horizontal edge, parallel transport, holonomy, horizontal leaf]
SeeAlso: [ArcheConnectionQ, RandomArcheConnection, ArcheHorizontalLift, ArcheParallelTransport, ArcheHolonomy, ArcheTrivialMonodromyQ]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheConnection]()[*edges*]</code> is a connection given by a list of total edges of a fibered graph: over every base edge they match the two fibers one to one.

## Details & Options

A connection on a fibered graph is a set *H* of total edges such that, over every base edge *{p, q}*, the edges of *H* between *F(p)* and *F(q)* form a perfect matching. It has no vertical edges.

A connection moves each vertex of *F(p)* to one vertex of *F(q)*: following *H* along a base walk gives [ArcheHorizontalLift](), [ArcheParallelTransport]() and, around a closed walk, [ArcheHolonomy]().

A connection exists only if adjacent fibers have the same size and the total edges between them contain a perfect matching. A fibered graph can have many connections; a covering has exactly one, all its edges.

The connected components of *H* are the horizontal leaves. The connection has trivial global monodromy, [ArcheTrivialMonodromyQ](), when every leaf meets every fiber at most once.

[ArcheConnection]() is a symbolic object: it carries no graph. [ArcheConnectionQ]() tests it against a fibered graph, [RandomArcheConnection]() draws one and [ArcheFiberedGraphHighlight]() draws it.

## Basic Examples

Two vertices over every vertex of the square grid, and all four total edges over every base edge. A connection takes two of them over each base edge:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
  {fib = RandomArcheFiberedGraph[g, "VerticalVertexCount" -> {2}, "HorizontalEdgeCount" -> All, RandomSeeding -> 1]},
  {conn = RandomArcheConnection[fib, RandomSeeding -> 1]},
  ArcheFiberedGraphHighlight[fib, {conn}, "BaseVertexCoordinates" -> xy, PlotLabel -> ArcheConnectionQ[fib, conn],
    ImageSize -> Medium]]
```

The holonomy around the four squares at the centre 45. Around the first two the transport exchanges the two vertices of the fiber:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {fib = RandomArcheFiberedGraph[g, "VerticalVertexCount" -> {2}, "HorizontalEdgeCount" -> All, RandomSeeding -> 1]},
  {conn = RandomArcheConnection[fib, RandomSeeding -> 1]},
  Table[ArcheHolonomy[fib, conn, square],
    {square, {{45, 46, 36, 35, 45}, {45, 35, 34, 44, 45}, {45, 44, 54, 55, 45}, {45, 55, 56, 46, 45}}}]]
```

So the connection is not flat: its edges form a single horizontal leaf, which meets every fiber twice:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {fib = RandomArcheFiberedGraph[g, "VerticalVertexCount" -> {2}, "HorizontalEdgeCount" -> All, RandomSeeding -> 1]},
  {conn = RandomArcheConnection[fib, RandomSeeding -> 1]},
  {leaves = ConnectedComponents @ Graph[VertexList @ ArcheTotalSpace[fib], First @ conn]},
  {Length[leaves], ArcheTrivialMonodromyQ[fib, conn]}]
```

## Properties and Relations

With two vertices in every fiber and all total edges, each base edge carries two matchings. Over the cycle of length 4 there are 2⁴ = 16 connections, and the 8 with an even number of crossings are flat:

```wl
With[{fib = RandomArcheFiberedGraph[CycleGraph[4], "VerticalVertexCount" -> {2}, "HorizontalEdgeCount" -> All,
    RandomSeeding -> 1]},
  {all = RandomArcheConnection[fib, All]},
  {Length[all], Count[ArcheTrivialMonodromyQ[fib, #] & /@ all, True]}]
```

A covering has one connection, the set of all its edges:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {fib = RandomArcheFiberedGraph[g, Properties -> {"Covering"}, "VerticalVertexCount" -> {2}, RandomSeeding -> 1]},
  {all = RandomArcheConnection[fib, All]},
  {Length[all], Sort @ First @ First[all] === Sort @ EdgeList @ ArcheTotalSpace[fib]}]
```

## Possible Issues

The displacement bundle of the grid has fibers with 4 vertices inside and 1 at the rim, so it has no connection:

```wl
RandomArcheConnection[ArcheDisplacementBundle[ArcheSubstrate["SquareGridGraph", "Small"], 1], All]
```
