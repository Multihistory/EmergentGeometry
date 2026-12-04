---
Template: Symbol
Name: ProtoFibers
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoFibers
Keywords: [fibers, preimages, fiber sizes, fibered graph]
SeeAlso: [ProtoFiber, ProtoFiberedGraph, ProtoProjection, ProtoBaseSpace, ProtoEqualFiberSizesQ, ProtoFiberBundleQ]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ProtoBundles]
---

## Usage

<code>[ProtoFibers]()[*fib*]</code> gives the association <|*p* -> *F(p)*, …|> of the fibers of *fib* over every base vertex *p*.

## Details & Options

The fiber *F(p)* is the subgraph of the total graph induced on *π⁻¹(p)*, as given by [ProtoFiber]().

The fibers partition the vertices of the total graph, so their sizes add up to its vertex count.

`VertexCount /@ ProtoFibers[fib]` is the fiber size as a function on the base. All sizes are equal exactly when [ProtoEqualFiberSizesQ]() is `True`.

For <code>[ProtoDisplacementBundle]()[*g*, *r*]</code> the fiber over *p* has one vertex for each vertex at distance *r* from *p*. On the square grid, away from the rim, that is *4r*.

## Basic Examples

The fiber sizes of the displacement bundle at *r* = 3, drawn on the base. On the grid they are 12 away from the rim:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]},
    ProtoSubstrateHighlight[g, {VertexCount /@ ProtoFibers[ProtoDisplacementBundle[g, 3]]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A branched fibration over the 4 × 4 grid, each fiber in its own colour: one vertex over one colour class of the grid, an edge over the other:

```wl
With[{fib = ProtoFiberedSubstrate["BranchedGridFibration", "Small"]},
  ProtoFiberedGraphHighlight[fib, Values @ ProtoFibers[fib], ImageSize -> Medium]]
```

## Scope

The fiber sizes of the branched fibration form a checkerboard on the base:

```wl
With[{fib = ProtoFiberedSubstrate["BranchedGridFibration", "Small"]},
  ProtoSubstrateHighlight[GridGraph[{4, 4}], {VertexCount /@ ProtoFibers[fib]}, ImageSize -> Medium]]
```

## Properties and Relations

The sizes of the fibers add up to the number of vertices of the total graph:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {fib = ProtoDisplacementBundle[g, 3]},
  {Total[VertexCount /@ ProtoFibers[fib]], VertexCount @ ProtoTotalSpace[fib]}]
```

The keys are the vertices of the base:

```wl
With[{fib = ProtoFiberedSubstrate["BranchedGridFibration", "Small"]},
  Sort @ Keys @ ProtoFibers[fib] === Sort @ VertexList @ ProtoBaseSpace[fib]]
```
