---
Template: Symbol
Name: ProtoFiberedGraphQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoFiberedGraphQ
Keywords: [fibered graph, projection, predicate]
SeeAlso: [ProtoFiberedGraph, ProtoProjection, ProtoFibrationQ, ProtoEqualFiberSizesQ, ProtoFiberBundleQ]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ProtoBundles]
---

## Usage

<code>[ProtoFiberedGraphQ]()[*fib*]</code> gives `True` if *fib* is a fibered graph: a total graph with a projection defined on all its vertices.

## Details & Options

A fibered graph is a graph *E* with a map *π* on its vertices. [ProtoFiberedGraphQ]() tests only that *π* is defined on every vertex of *E*.

The total graph must be finite, simple, undirected, unweighted and without edge tags. The projection is an association with one key for each vertex, or a function.

No further condition is tested. Fibers of different sizes, vertical edges and vertices without lifts are allowed; [ProtoFibrationQ]() and [ProtoFiberBundleQ]() test those.

Accepted heads:

| Head | Object |
|---|---|
| [ProtoFiberedGraph]() | a fibered graph |
| [ProtoTangentBundle](), [ProtoCotangentBundle](), [ProtoDisplacementBundle]() | a construction over a graph |

The empty graph with the empty projection is a fibered graph.

A list of objects gives `True` when every member is a fibered graph. The empty list gives `False`.

## Basic Examples

A fibered graph need not have lifts. The vertices 2 and 4 have no neighbour in the other fiber, so it is not a fibration:

```wl
With[{fib = ProtoFiberedGraph[Graph[Range[4], {1 <-> 3}], <|1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q"|>]},
  ProtoFiberedGraphHighlight[fib, PlotLabel -> {ProtoFiberedGraphQ[fib], ProtoFibrationQ[fib]},
    ImageSize -> Medium]]
```

Every entry of the catalogue is a fibered graph:

```wl
AllTrue[ProtoFiberedSubstrate[All], ProtoFiberedGraphQ @ ProtoFiberedSubstrate[#, "Small"] &]
```

## Scope

The square grid with the projection to its columns, and the tangent bundle of a grid:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {columns = AssociationThread[VertexList[g], Round @ GraphEmbedding[g][[All, 1]]]},
  {ProtoFiberedGraphQ[ProtoFiberedGraph[g, columns]],
   ProtoFiberedGraphQ[ProtoTangentBundle[GridGraph[{4, 4}], 2]]}]
```

## Possible Issues

A projection that misses a vertex, a directed total graph and an expression that is not a fibered graph leave the test unevaluated, not `False`:

```wl
{ProtoFiberedGraphQ @ ProtoFiberedGraph[CycleGraph[4], <|1 -> "a", 2 -> "a", 3 -> "b"|>],
 ProtoFiberedGraphQ @ ProtoFiberedGraph[Graph[{1 -> 2}], Identity], ProtoFiberedGraphQ[5]}
```
