---
Template: Symbol
Name: ArcheUniqueEdgeLiftingQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheUniqueEdgeLiftingQ
Keywords: [unique edge lifting, perfect matching, local bijection]
SeeAlso: [ArcheFibrationQ, ArcheAtMostOneEdgeLiftQ, ArcheCoveringQ, ArcheFiberBundleQ, ArcheEdgeLiftMultiplicity]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheUniqueEdgeLiftingQ]()[*fib*]</code> gives [True]() if every total vertex has exactly one neighbour over each base neighbour of its base vertex, and [False]() otherwise.

<code>[ArcheUniqueEdgeLiftingQ]()[{*fib₁*, *fib₂*, …}]</code> gives [True]() if every *fibᵢ* has unique edge lifting.

## Details & Options

The condition is: for every total vertex *x* over *p* and every base edge *pq* there is exactly one total edge *xy* with *y* over *q*. Equivalently, over every base edge *pq* the transverse edges are a perfect matching between the fibers *Fₚ* and *F_q*.

It is the conjunction of [ArcheFibrationQ]() (at least one lift) and [ArcheAtMostOneEdgeLiftQ]() (at most one lift). Then every base walk has exactly one lift from each start, as for a covering map.

Neighbouring fibers have equal size, so the fiber size is constant on each connected component of the base. Different components may have different sizes.

Vertical edges are allowed, and the matchings need not preserve them. [ArcheCoveringQ]() asks for no vertical edges, [ArcheFiberBundleQ]() for isomorphic fibers and matchings that preserve the fiber edges.

The empty fibered graph has unique edge lifting. An empty list gives [False]().

## Basic Examples

A random double covering of the 4 × 4 grid has unique edge lifting. A random fibered graph with fibers of the same size does not:

```wl
GraphicsRow @ Table[
  With[{fib = RandomArcheFiberedGraph[GridGraph[{4, 4}], Properties -> props, "VerticalVertexCount" -> {2},
      RandomSeeding -> 1]},
    ArcheFiberedGraphHighlight[fib, PlotLabel -> ArcheUniqueEdgeLiftingQ[fib]]],
  {props, {{"Covering"}, {}}}]
```

The number of neighbours of a total vertex over a base neighbour is always 1 for the covering, and 0, 1 or 2 for the random fibered graph:

```wl
Table[
  With[{fib = RandomArcheFiberedGraph[GridGraph[{4, 4}], Properties -> props, "VerticalVertexCount" -> {2},
      RandomSeeding -> 1]},
    Counts @ Catenate[Values /@ Values @ ArcheEdgeLiftMultiplicity[fib]]],
  {props, {{"Covering"}, {}}}]
```

## Scope

Vertical edges are allowed. The product of the grid with an edge has unique edge lifting and is a fiber bundle, but not a covering:

```wl
With[{fib = ArcheFiberedGraph[GraphProduct[GridGraph[{4, 4}], PathGraph[{1, 2}], "Cartesian"], First]},
  {ArcheUniqueEdgeLiftingQ[fib], ArcheFiberBundleQ[fib], ArcheCoveringQ[fib]}]
```

## Properties and Relations

The fiber size is constant on each component of the base. Two copies of a square, with fibers of 2 or 3 vertices:

```wl
With[{fib = RandomArcheFiberedGraph[GraphDisjointUnion[GridGraph[{2, 2}], GridGraph[{2, 2}]],
    Properties -> {"UniqueEdgeLifting"}, "VerticalVertexCount" -> {2, 3}, RandomSeeding -> 2]},
  {ArcheUniqueEdgeLiftingQ[fib], VertexCount /@ ArcheFibers[fib]}]
```

Unique edge lifting is lift existence together with lift uniqueness:

```wl
With[{fib = RandomArcheFiberedGraph[GridGraph[{4, 4}],
    Properties -> {"Covering"}, "VerticalVertexCount" -> {2}, RandomSeeding -> 1]},
  {ArcheFibrationQ[fib], ArcheAtMostOneEdgeLiftQ[fib], ArcheUniqueEdgeLiftingQ[fib]}]
```

The tangent bundle of the grid is a fibration without unique edge lifting: a ray has several neighbours over a base edge:

```wl
With[{fib = ArcheTangentBundle[GridGraph[{4, 4}], 2]},
  {ArcheFibrationQ[fib], ArcheUniqueEdgeLiftingQ[fib]}]
```
