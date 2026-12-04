---
Template: Symbol
Name: ArcheFiberedGraph
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheFiberedGraph
Keywords: [fibered graph, total space, base, projection, fiber, symbolic object]
SeeAlso: [ArcheFiberedGraphQ, ArcheTotalSpace, ArcheBaseSpace, ArcheProjection, ArcheFiber, ArcheFibers, RandomArcheFiberedGraph, ArcheFibrationQ, ArcheFiberBundleQ]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheFiberedGraph]()[*total*, *proj*]</code> is the fibered graph with total graph *total* and projection *proj*, an association or a function on the vertices of *total*.

<code>[ArcheFiberedGraph]()[*model*]</code> gives the fibered graph of a construction such as <code>[ArcheDisplacementBundle]()[*g*, *r*]</code>, with its total graph computed.

## Details & Options

A fibered graph is a graph *E* with a map *π* on its vertices. The fiber over *p* is the induced subgraph on *F(p) = π⁻¹(p)*.

The base *B* is reconstructed, not given. Its vertices are the values of *π*, and *p ≠ q* are adjacent when some edge of *E* joins *F(p)* and *F(q)*.

An edge inside a fiber is vertical and collapses under *π*. An edge between two fibers is transverse.

No condition is imposed: fibers may have different sizes, and a vertex over *p* may have no neighbour over a neighbour of *p*. The predicates add the conditions:

| Predicate | Condition |
|---|---|
| [ArcheFibrationQ]() | every vertex over *p* has a neighbour over every neighbour of *p* |
| [ArcheUniqueEdgeLiftingQ]() | exactly one such neighbour |
| [ArcheCoveringQ]() | unique lifting and no vertical edges |
| [ArcheFiberBundleQ]() | isomorphic fibers, unique lifting, and the matchings preserve the fibers' edges |

[ArcheFiberedGraph]() is a symbolic object. The readers evaluate it:

| Reader | Value |
|---|---|
| [ArcheTotalSpace]() | the total graph *E* |
| [ArcheBaseSpace]() | the base *B* |
| [ArcheProjection]() | *π* as an association |
| [ArcheFiber]() | the fiber over one base vertex |
| [ArcheFibers]() | all fibers, as an association |

The total graph is finite, simple, undirected, unweighted and without edge tags. An association projection has a key for every vertex of *total*.

## Basic Examples

The cycle of length 8 wraps twice around its base, the cycle of length 4. The fiber over 1 is drawn:

```wl
With[{fib = ArcheFiberedGraph[CycleGraph[8], v |-> Mod[v, 4, 1]]},
  GraphicsRow[{ArcheFiberedGraphHighlight[fib, {ArcheFiber[fib, 1]}], ArcheBaseSpace[fib]}]]
```

The square grid projected to its columns. The fibers are the columns and the base is a path:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {fib = ArcheFiberedGraph[g, AssociationThread[VertexList[g], Round @ GraphEmbedding[g][[All, 1]]]]},
  GraphicsRow[{ArcheSubstrateHighlight[g, {ArcheFiber[fib, 5]}], ArcheBaseSpace[fib]}]]
```

## Scope

A projection can give fibers of different sizes and vertices without lifts. Over `"b"` there is one vertex; the vertex 1 over `"a"` and the vertices 5 and 6 over `"c"` have no neighbour over `"b"`:

```wl
With[{fib = ArcheFiberedGraph[PathGraph[Range[6]],
    <|1 -> "a", 2 -> "a", 3 -> "b", 4 -> "c", 5 -> "c", 6 -> "c"|>]},
  GraphicsRow[{ArcheFiberedGraphHighlight[fib, Method -> "HighlightFiber"], ArcheBaseSpace[fib]}]]
```

A construction gives the same fibers as its fibered graph:

```wl
With[{model = ArcheDisplacementBundle[GridGraph[{4, 4}], 1]}, {fib = ArcheFiberedGraph[model]},
  {Head[fib], ArcheFibers[fib] === ArcheFibers[model]}]
```

## Properties and Relations

The fibers partition the vertices of the total graph. The vertical edges are the edges of the fibers, here 72 of the 144 edges of the grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {fib = ArcheFiberedGraph[g, AssociationThread[VertexList[g], Round @ GraphEmbedding[g][[All, 1]]]]},
  {Total[VertexCount /@ ArcheFibers[fib]] == VertexCount[g], Total[EdgeCount /@ ArcheFibers[fib]],
   EdgeCount[g]}]
```

## Possible Issues

An association projection that misses a vertex is not a fibered graph. The readers stay unevaluated:

```wl
ArcheBaseSpace @ ArcheFiberedGraph[CycleGraph[4], <|1 -> "a", 2 -> "a", 3 -> "b"|>]
```
