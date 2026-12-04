---
Template: Symbol
Name: ArcheFiberBundleQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheFiberBundleQ
Keywords: [fiber bundle, graph bundle, Cartesian graph bundle, isomorphic fibers, covering, twist, predicate]
SeeAlso: [ArcheFiberedGraph, ArcheIsomorphicFibersQ, ArcheUniqueEdgeLiftingQ, ArcheCoveringQ, ArcheTrivialMonodromyQ, ArcheHolonomy, ArcheFibers]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheFiberBundleQ]()[*fib*]</code> gives `True` if *fib* is a fiber bundle: its fibers are copies of one graph, and over every base edge the transverse edges match the two fibers by a graph isomorphism.

## Details & Options

The conditions are:

| Condition | Test |
|---|---|
| all fibers isomorphic to one graph *F* | [ArcheIsomorphicFibersQ]() |
| at every vertex over *p*, exactly one lift of each base edge *pq* | [ArcheUniqueEdgeLiftingQ]() |
| the matching *F(p) → F(q)* maps the edges of *F(p)* onto the edges of *F(q)* | |

Over each base edge the bundle is then a product: the part over *pq* is the Cartesian product of the edge with *F*.

The product need not be global. Composing the matchings around a base cycle gives a permutation of a fiber, the holonomy, which [ArcheHolonomy]() computes; it can be nontrivial. The prism and the Moebius ladder are both bundles over a cycle with fiber an edge.

A bundle with fibers without edges is a covering ([ArcheCoveringQ]()). A covering whose base components carry different numbers of sheets is not a bundle, since its fibers are not all isomorphic.

The empty fibered graph is a bundle. A list of objects gives `True` when every member is a bundle; the empty list gives `False`.

## Basic Examples

The prism and the Moebius ladder over the cycle of length 8. Both are bundles with an edge as fiber. They differ only by a twist over one base edge, which [ArcheHolonomy]() detects:

```wl
GraphicsRow @ Table[
  With[{fib = ArcheFiberedSubstrate[name, "Small"]},
    ArcheFiberedGraphHighlight[fib, PlotLabel -> ArcheFiberBundleQ[fib]]],
  {name, {"CycleProductBundle", "MoebiusLadderCover"}}]
```

A random double covering of the square grid, drawn over the grid. Where two edges cross, the sheets are exchanged:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {fib = RandomArcheFiberedGraph[g, "VerticalVertexCount" -> {2}, Properties -> {"FiberBundle"},
    RandomSeeding -> 1]},
  ArcheFiberedGraphHighlight[fib, "BaseVertexCoordinates" -> GraphEmbedding[g],
    PlotLabel -> ArcheFiberBundleQ[fib], ImageSize -> Medium]]
```

## Scope

The products and the coverings of the catalogue are bundles, the branched fibrations are not:

```wl
Table[name -> ArcheFiberBundleQ @ ArcheFiberedSubstrate[name, "Small"],
  {name, Join @@ Lookup[ArcheFiberedSubstrate[], {"Trivial", "Covering", "NonBundle"}]}]
```

## Properties and Relations

Isomorphic fibers and unique lifting are not enough. Here the fiber is a path *a − b − c*, and the matching sends *a, b, c* to *a, c, b*, which breaks the edge *ab*:

```wl
With[{fib = ArcheFiberedGraph[Graph[{
    {"p", "a"} <-> {"p", "b"}, {"p", "b"} <-> {"p", "c"}, {"q", "a"} <-> {"q", "b"}, {"q", "b"} <-> {"q", "c"},
    {"p", "a"} <-> {"q", "a"}, {"p", "b"} <-> {"q", "c"}, {"p", "c"} <-> {"q", "b"}}], First]},
  ArcheFiberedGraphHighlight[fib, ImageSize -> Medium,
    PlotLabel -> {ArcheIsomorphicFibersQ[fib], ArcheUniqueEdgeLiftingQ[fib], ArcheFiberBundleQ[fib]}]]
```

## Possible Issues

The displacement bundles are fibrations but not bundles. Over the grid the fibers differ in size; over the triangular torus they agree, but a base edge has several lifts at a vertex:

```wl
Table[
  With[{fib = ArcheFiberedSubstrate[name, "Small"]},
    name -> {ArcheEqualFiberSizesQ[fib], ArcheUniqueEdgeLiftingQ[fib], ArcheFiberBundleQ[fib]}],
  {name, {"GridDisplacementBundle", "TriangularTorusDisplacementBundle"}}]
```
