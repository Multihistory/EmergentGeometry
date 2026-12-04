---
Template: Symbol
Name: ProtoIsomorphicFibersQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoIsomorphicFibersQ
Keywords: [isomorphic fibers, common fiber graph, predicate]
SeeAlso: [ProtoEqualFiberSizesQ, ProtoFiberBundleQ, ProtoFibers, RandomProtoFiberedGraph]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ProtoBundles]
---

## Usage

<code>[ProtoIsomorphicFibersQ]()[*fib*]</code> gives [True]() if the fibers of *fib* are mutually isomorphic graphs, and [False]() otherwise.

<code>[ProtoIsomorphicFibersQ]()[{*fib₁*, *fib₂*, …}]</code> gives [True]() if every *fibᵢ* has isomorphic fibers.

## Details & Options

The condition is *Fₚ ≅ F_q* for all base vertices *p*, *q*, where *Fₚ* is the subgraph of the total graph induced on *π⁻¹(p)*. Every pair of fibers is compared, also over different connected components of the base.

The condition concerns the vertical edges only. It says nothing about the transverse edges: a fibered graph with isomorphic fibers need not be a fibration.

It is weaker than [ProtoFiberBundleQ](), which also asks for one transverse neighbour over every base edge and for matchings that preserve the fiber edges. It is stronger than [ProtoEqualFiberSizesQ]().

The empty fibered graph has isomorphic fibers. An empty list gives [False]().

## Basic Examples

Fibers of three vertices over the 3 × 3 grid: copies of one random graph, and independent random graphs:

```wl
GraphicsRow @ Table[
  With[{fib = RandomProtoFiberedGraph[GridGraph[{3, 3}], Properties -> props,
      "VerticalVertexCount" -> {3}, "VerticalEdgeCount" -> {1, 3}, "HorizontalEdgeCount" -> {1}, RandomSeeding -> 1]},
    ProtoFiberedGraphHighlight[fib, PlotLabel -> ProtoIsomorphicFibersQ[fib]]],
  {props, {{"IsomorphicFibers"}, {}}}]
```

Equal fiber sizes do not make the fibers isomorphic. The fibers below all have 3 vertices but different numbers of edges:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{3, 3}], "VerticalVertexCount" -> {3}, "VerticalEdgeCount" -> {0, 3},
    RandomSeeding -> 1]},
  {ProtoEqualFiberSizesQ[fib], ProtoIsomorphicFibersQ[fib], Values[EdgeCount /@ ProtoFibers[fib]]}]
```

## Properties and Relations

Isomorphic fibers with one transverse edge over each base edge do not form a fibration, nor a fiber bundle:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{3, 3}], Properties -> {"IsomorphicFibers"},
    "VerticalVertexCount" -> {3}, "VerticalEdgeCount" -> {2}, "HorizontalEdgeCount" -> {1}, RandomSeeding -> 1]},
  {ProtoIsomorphicFibersQ[fib], ProtoFibrationQ[fib], ProtoFiberBundleQ[fib]}]
```

The tangent bundle of a cycle has isomorphic fibers, that of a grid does not:

```wl
ProtoIsomorphicFibersQ[ProtoTangentBundle[#, 2]] & /@ {CycleGraph[8], GridGraph[{4, 4}]}
```
