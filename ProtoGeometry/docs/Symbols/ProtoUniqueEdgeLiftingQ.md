---
Template: Symbol
Name: ProtoUniqueEdgeLiftingQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoUniqueEdgeLiftingQ
Keywords: [unique edge lifting, perfect matching, local bijection]
SeeAlso: [ProtoFibrationQ, ProtoAtMostOneEdgeLiftQ, ProtoCoveringQ, ProtoFiberBundleQ, ProtoEdgeLiftMultiplicity]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ProtoBundles]
---

## Usage

<code>[ProtoUniqueEdgeLiftingQ]()[*fib*]</code> gives [True]() if every total vertex has exactly one neighbour over each base neighbour of its base vertex, and [False]() otherwise.

<code>[ProtoUniqueEdgeLiftingQ]()[{*fib₁*, *fib₂*, …}]</code> gives [True]() if every *fibᵢ* has unique edge lifting.

## Details & Options

The condition is: for every total vertex *x* over *p* and every base edge *pq* there is exactly one total edge *xy* with *y* over *q*. Equivalently, over every base edge *pq* the transverse edges are a perfect matching between the fibers *Fₚ* and *F_q*.

It is the conjunction of [ProtoFibrationQ]() (at least one lift) and [ProtoAtMostOneEdgeLiftQ]() (at most one lift). Then every base walk has exactly one lift from each start, as for a covering map.

Neighbouring fibers have equal size, so the fiber size is constant on each connected component of the base. Different components may have different sizes.

Vertical edges are allowed, and the matchings need not preserve them. [ProtoCoveringQ]() asks for no vertical edges, [ProtoFiberBundleQ]() for isomorphic fibers and matchings that preserve the fiber edges.

The empty fibered graph has unique edge lifting. An empty list gives [False]().

## Basic Examples

A random double covering of the 4 × 4 grid has unique edge lifting. A random fibered graph with fibers of the same size does not:

```wl
GraphicsRow @ Table[
  With[{fib = RandomProtoFiberedGraph[GridGraph[{4, 4}], Properties -> props, "VerticalVertexCount" -> {2},
      RandomSeeding -> 1]},
    ProtoFiberedGraphHighlight[fib, PlotLabel -> ProtoUniqueEdgeLiftingQ[fib]]],
  {props, {{"Covering"}, {}}}]
```

The number of neighbours of a total vertex over a base neighbour is always 1 for the covering, and 0, 1 or 2 for the random fibered graph:

```wl
Table[
  With[{fib = RandomProtoFiberedGraph[GridGraph[{4, 4}], Properties -> props, "VerticalVertexCount" -> {2},
      RandomSeeding -> 1]},
    Counts @ Catenate[Values /@ Values @ ProtoEdgeLiftMultiplicity[fib]]],
  {props, {{"Covering"}, {}}}]
```

## Scope

Vertical edges are allowed. The product of the grid with an edge has unique edge lifting and is a fiber bundle, but not a covering:

```wl
With[{fib = ProtoFiberedGraph[GraphProduct[GridGraph[{4, 4}], PathGraph[{1, 2}], "Cartesian"], First]},
  {ProtoUniqueEdgeLiftingQ[fib], ProtoFiberBundleQ[fib], ProtoCoveringQ[fib]}]
```

## Properties and Relations

The fiber size is constant on each component of the base. Two copies of a square, with fibers of 2 or 3 vertices:

```wl
With[{fib = RandomProtoFiberedGraph[GraphDisjointUnion[GridGraph[{2, 2}], GridGraph[{2, 2}]],
    Properties -> {"UniqueEdgeLifting"}, "VerticalVertexCount" -> {2, 3}, RandomSeeding -> 2]},
  {ProtoUniqueEdgeLiftingQ[fib], VertexCount /@ ProtoFibers[fib]}]
```

Unique edge lifting is lift existence together with lift uniqueness:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{4, 4}],
    Properties -> {"Covering"}, "VerticalVertexCount" -> {2}, RandomSeeding -> 1]},
  {ProtoFibrationQ[fib], ProtoAtMostOneEdgeLiftQ[fib], ProtoUniqueEdgeLiftingQ[fib]}]
```

The tangent bundle of the grid is a fibration without unique edge lifting: a ray has several neighbours over a base edge:

```wl
With[{fib = ProtoTangentBundle[GridGraph[{4, 4}], 2]},
  {ProtoFibrationQ[fib], ProtoUniqueEdgeLiftingQ[fib]}]
```
