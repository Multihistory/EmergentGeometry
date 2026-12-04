---
Template: Symbol
Name: ArcheFiber
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheFiber
Keywords: [fiber, preimage, fibered graph, vertical edges]
SeeAlso: [ArcheFibers, ArcheFiberedGraph, ArcheProjection, ArcheTotalSpace, ArcheBaseSpace, ArcheDisplacementBundle, ArcheTangentBundle]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheFiber]()[*fib*, *p*]</code> gives the fiber of *fib* over the base vertex *p*: the subgraph of the total graph induced on the vertices that project to *p*.

## Details & Options

The fiber is *F(p) = π⁻¹(p)*, with the edges of the total graph between its vertices. These are the vertical edges over *p*.

The fibers over different base vertices are disjoint, and together they hold every vertex of the total graph. [ArcheFibers]() gives them all.

The fibers of the constructions:

| Fibered graph | Fiber over *p* |
|---|---|
| <code>[ArcheDisplacementBundle]()[*g*, *r*]</code> | the pairs {*p*, *v*} with *d(p, v) = r*, one for each vertex of the sphere of radius *r* about *p* |
| <code>[ArcheTangentBundle]()[*g*, *r*]</code> | the rays {*p*, *u₁*, …, *uᵣ*} with *d(p, uᵢ) = i* |

On a base without triangles the fibers of the tangent bundle have no edges.

A *p* that is not a base vertex gives the empty graph.

## Basic Examples

The square grid projected to its columns. The fiber over 5 is the fifth column, a path:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {fib = ArcheFiberedGraph[g, AssociationThread[VertexList[g], Round @ GraphEmbedding[g][[All, 1]]]]},
  GraphicsRow[{ArcheSubstrateHighlight[g, {ArcheFiber[fib, 5]}], ArcheFiber[fib, 5]}]]
```

The product of the 4 × 4 grid with a triangle. Every fiber is a triangle:

```wl
With[{fib = ArcheFiberedSubstrate["GridProductBundle", "Small"]},
  GraphicsRow[{ArcheFiberedGraphHighlight[fib, {ArcheFiber[fib, 6]}], ArcheFiber[fib, 6]}]]
```

## Scope

The fiber of the displacement bundle over the centre is the circle of radius 3, drawn by the second vertices of its pairs:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    ArcheSubstrateHighlight[g, {Last /@ VertexList @ ArcheFiber[ArcheDisplacementBundle[g, 3], c], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The fiber of the tangent bundle of the 4 × 4 grid over 6: ten rays of length 2 and no edges:

```wl
With[{fiber = ArcheFiber[ArcheFiberedSubstrate["GridTangentBundle", "Small"], 6]},
  {VertexList[fiber], EdgeCount[fiber]}]
```

## Properties and Relations

[ArcheFibers]() gives every fiber at once:

```wl
With[{fib = ArcheFiberedSubstrate["GridProductBundle", "Small"]},
  ArcheFiber[fib, 6] === ArcheFibers[fib][6]]
```

## Possible Issues

Base vertices are compared exactly. Projected to unrounded coordinates, the columns are the reals `5.`, not the integer `5`:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {fib = ArcheFiberedGraph[g, AssociationThread[VertexList[g], GraphEmbedding[g][[All, 1]]]]},
  {VertexCount @ ArcheFiber[fib, 5], VertexCount @ ArcheFiber[fib, 5.]}]
```
