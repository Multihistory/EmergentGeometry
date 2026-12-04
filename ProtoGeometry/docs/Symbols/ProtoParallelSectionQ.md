---
Template: Symbol
Name: ProtoParallelSectionQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoParallelSectionQ
Keywords: [parallel section, connection, parallel transport, horizontal section]
SeeAlso: [ProtoSection, ProtoSectionQ, ProtoContinuousSectionQ, ProtoConnection, ProtoConnectionQ, ProtoParallelTransport, RandomProtoSection]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ProtoBundles]
---

## Usage

<code>[ProtoParallelSectionQ]()[*fib*, *conn*, [ProtoSection]()[*s*]]</code> gives [True]() if *s* is a section that the connection *conn* transports along every base edge of its domain, and [False]() otherwise.

<code>[ProtoParallelSectionQ]()[*fib*, *conn*, {*sec₁*, *sec₂*, …}]</code> gives [True]() if every *secᵢ* is parallel.

## Details & Options

A section *s* is parallel when *τₚq(s(p)) = s(q)* for every base edge *pq* with both ends in its domain, where *τₚq* is the parallel transport of *conn* along *pq*. Equivalently, every edge *s(p)s(q)* belongs to *conn*.

A parallel section is continuous. A continuous section need not be parallel: it may use transverse edges the connection does not choose.

The horizontal lift of a path that visits each vertex once is a parallel section over the path. Around a closed walk a parallel section is fixed by the holonomy.

The connection must satisfy [ProtoConnectionQ](). Otherwise the call stays unevaluated. The empty section is parallel; an empty list gives [False]().

## Basic Examples

Fibers of two vertices over the 4 × 4 grid, joined completely, with a random connection. The lift of a path along two sides of the grid is a parallel section over the path:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{4, 4}], "VerticalVertexCount" -> {2}, "HorizontalEdgeCount" -> All,
    RandomSeeding -> 1]}, {conn = RandomProtoConnection[fib, RandomSeeding -> 1]},
  {path = {1, 2, 3, 4, 8, 12, 16}},
  {s = ProtoSection[AssociationThread[path, ProtoHorizontalLift[fib, conn, {1, 1}, path]]]},
  ProtoFiberedGraphHighlight[fib, {conn, s}, PlotLabel -> ProtoParallelSectionQ[fib, conn, s],
    ImageSize -> Medium]]
```

On these complete joins every section is continuous, but a random section is not parallel:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{4, 4}], "VerticalVertexCount" -> {2}, "HorizontalEdgeCount" -> All,
    RandomSeeding -> 1]}, {conn = RandomProtoConnection[fib, RandomSeeding -> 1]},
  {s = RandomProtoSection[fib, RandomSeeding -> 1]},
  {ProtoContinuousSectionQ[fib, s], ProtoParallelSectionQ[fib, conn, s]}]
```

## Properties and Relations

A covering has one connection, its transverse edges, so its continuous sections are parallel. The two sheets of the product double covering:

```wl
With[{fib = ProtoFiberedGraph[GraphProduct[GridGraph[{4, 4}], Graph[{1, 2}, {}], "Cartesian"], First]},
  {conn = RandomProtoConnection[fib, RandomSeeding -> 1]},
  ProtoParallelSectionQ[fib, conn, RandomProtoSection[fib, All, Properties -> {"Continuous"}]]]
```

A section over a square is parallel only if the transport around the square fixes its value. On a random double covering it exchanges the two values over 6, and the square has no continuous section, so no parallel one:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{4, 4}],
    Properties -> {"Covering"}, "VerticalVertexCount" -> {2}, RandomSeeding -> 1]},
  {conn = RandomProtoConnection[fib, RandomSeeding -> 1]},
  {ProtoParallelTransport[fib, conn, {6, 7, 11, 10, 6}],
   RandomProtoSection[fib, {6, 7, 11, 10}, All, Properties -> {"Continuous"}]}]
```
