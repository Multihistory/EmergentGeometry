---
Template: Symbol
Name: ArcheFiberedGraphQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheFiberedGraphQ
Keywords: [fibered graph, projection, predicate]
SeeAlso: [ArcheFiberedGraph, ArcheProjection, ArcheFibrationQ, ArcheEqualFiberSizesQ, ArcheFiberBundleQ]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheFiberedGraphQ]()[*fib*]</code> gives `True` if *fib* is a fibered graph: a total graph with a projection defined on all its vertices.

## Details & Options

A fibered graph is a graph *E* with a map *π* on its vertices. [ArcheFiberedGraphQ]() tests only that *π* is defined on every vertex of *E*.

The total graph must be finite, simple, undirected, unweighted and without edge tags. The projection is an association with one key for each vertex, or a function.

No further condition is tested. Fibers of different sizes, vertical edges and vertices without lifts are allowed; [ArcheFibrationQ]() and [ArcheFiberBundleQ]() test those.

Accepted heads:

| Head | Object |
|---|---|
| [ArcheFiberedGraph]() | a fibered graph |
| [ArcheTangentBundle](), [ArcheCotangentBundle](), [ArcheDisplacementBundle]() | a construction over a graph |

The empty graph with the empty projection is a fibered graph.

A list of objects gives `True` when every member is a fibered graph. The empty list gives `False`.

## Basic Examples

A fibered graph need not have lifts. The vertices 2 and 4 have no neighbour in the other fiber, so it is not a fibration:

```wl
With[{fib = ArcheFiberedGraph[Graph[Range[4], {1 <-> 3}], <|1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q"|>]},
  ArcheFiberedGraphHighlight[fib, PlotLabel -> {ArcheFiberedGraphQ[fib], ArcheFibrationQ[fib]},
    ImageSize -> Medium]]
```

Every entry of the catalogue is a fibered graph:

```wl
AllTrue[ArcheFiberedSubstrate[All], ArcheFiberedGraphQ @ ArcheFiberedSubstrate[#, "Small"] &]
```

## Scope

The square grid with the projection to its columns, and the tangent bundle of a grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {columns = AssociationThread[VertexList[g], Round @ GraphEmbedding[g][[All, 1]]]},
  {ArcheFiberedGraphQ[ArcheFiberedGraph[g, columns]],
   ArcheFiberedGraphQ[ArcheTangentBundle[GridGraph[{4, 4}], 2]]}]
```

## Possible Issues

A projection that misses a vertex, a directed total graph and an expression that is not a fibered graph leave the test unevaluated, not `False`:

```wl
{ArcheFiberedGraphQ @ ArcheFiberedGraph[CycleGraph[4], <|1 -> "a", 2 -> "a", 3 -> "b"|>],
 ArcheFiberedGraphQ @ ArcheFiberedGraph[Graph[{1 -> 2}], Identity], ArcheFiberedGraphQ[5]}
```
