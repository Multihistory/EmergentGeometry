---
Template: Symbol
Name: ArcheFibers
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheFibers
Keywords: [fibers, preimages, fiber sizes, fibered graph]
SeeAlso: [ArcheFiber, ArcheFiberedGraph, ArcheProjection, ArcheBaseSpace, ArcheEqualFiberSizesQ, ArcheFiberBundleQ]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheFibers]()[*fib*]</code> gives the association <|*p* -> *F(p)*, …|> of the fibers of *fib* over every base vertex *p*.

## Details & Options

The fiber *F(p)* is the subgraph of the total graph induced on *π⁻¹(p)*, as given by [ArcheFiber]().

The fibers partition the vertices of the total graph, so their sizes add up to its vertex count.

`VertexCount /@ ArcheFibers[fib]` is the fiber size as a function on the base. All sizes are equal exactly when [ArcheEqualFiberSizesQ]() is `True`.

For <code>[ArcheDisplacementBundle]()[*g*, *r*]</code> the fiber over *p* has one vertex for each vertex at distance *r* from *p*. On the square grid, away from the rim, that is *4r*.

## Basic Examples

The fiber sizes of the displacement bundle at *r* = 3, drawn on the base. On the grid they are 12 away from the rim:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]},
    ArcheSubstrateHighlight[g, {VertexCount /@ ArcheFibers[ArcheDisplacementBundle[g, 3]]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A branched fibration over the 4 × 4 grid, each fiber in its own colour: one vertex over one colour class of the grid, an edge over the other:

```wl
With[{fib = ArcheFiberedSubstrate["BranchedGridFibration", "Small"]},
  ArcheFiberedGraphHighlight[fib, Values @ ArcheFibers[fib], ImageSize -> Medium]]
```

## Scope

The fiber sizes of the branched fibration form a checkerboard on the base:

```wl
With[{fib = ArcheFiberedSubstrate["BranchedGridFibration", "Small"]},
  ArcheSubstrateHighlight[GridGraph[{4, 4}], {VertexCount /@ ArcheFibers[fib]}, ImageSize -> Medium]]
```

## Properties and Relations

The sizes of the fibers add up to the number of vertices of the total graph:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {fib = ArcheDisplacementBundle[g, 3]},
  {Total[VertexCount /@ ArcheFibers[fib]], VertexCount @ ArcheTotalSpace[fib]}]
```

The keys are the vertices of the base:

```wl
With[{fib = ArcheFiberedSubstrate["BranchedGridFibration", "Small"]},
  Sort @ Keys @ ArcheFibers[fib] === Sort @ VertexList @ ArcheBaseSpace[fib]]
```
