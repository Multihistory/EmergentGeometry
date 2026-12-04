---
Template: Symbol
Name: ArcheCotangentBundle
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheCotangentBundle
Keywords: [cotangent bundle, covector, reversed ray, scale]
SeeAlso: [ArcheTangentBundle, ArcheRays, ArcheBundleMorphism, ArcheCanonicalOneForm, ArcheTotalSpace]
RelatedGuides: [ArcheFiberBundles, ArcheAnalysis]
RelatedTutorials: [ExperimentalArcheBundles]
---

## Usage

<code>[ArcheCotangentBundle]()[*g*, *r*]</code> is the cotangent bundle of the graph *g* at scale *r*: its total vertices are the rays of length *r* arriving at a vertex, projected to their last vertex.

## Details & Options

A ray of length *r* from *p* is a walk *(p, u₁, …, uᵣ)* with *d(p, uᵢ) = i*, as [ArcheRays]() gives. A covector at *p* is the reversed walk *(uᵣ, …, u₁, p)*, a ray arriving at *p*.

Two covectors are adjacent iff at every position their vertices are equal or adjacent, the rule of [ArcheTangentBundle]().

As a graph the total space is the total space of [ArcheTangentBundle]() with every ray reversed. Only the projection differs: to the last vertex instead of the first.

The fiber over *p* has as many vertices as the tangent fiber over *p*: the number of shortest paths from *p* to the sphere *Sᵣ(p)*. On the square grid away from the rim that is 4 (2ʳ − 1).

[ArcheCotangentBundle]() is a symbolic object, read by [ArcheTotalSpace](), [ArcheProjection](), [ArcheFiber]() and the structural tests.

## Basic Examples

The covectors at the centre at scale 2, the rays of length 2 arriving there:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {rays = VertexList @ ArcheFiber[ArcheCotangentBundle[g, 2], c]},
    ArcheSubstrateHighlight[g, Append[ArcheWalk /@ rays, c], PlotLabel -> Length[rays]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The covectors at the centre are the reversed rays leaving it:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  Sort[Reverse /@ VertexList @ ArcheFiber[ArcheCotangentBundle[g, 2], c]] === Sort @ ArcheRays[g, c, 2]]
```

## Scope

The fiber sizes at the centre for the scales 1 to 4 on the grid, 4 (2ʳ − 1):

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  Table[VertexCount @ ArcheFiber[ArcheCotangentBundle[g, r], c], {r, 4}]]
```

## Properties and Relations

The reversal of rays is a bundle morphism both ways between the tangent and the cotangent bundle:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {tangent = ArcheTangentBundle[g, 2], cotangent = ArcheCotangentBundle[g, 2]},
  {ArcheBundleMorphismQ[tangent, cotangent, Reverse], ArcheBundleMorphismQ[cotangent, tangent, Reverse]}]
```

The two total graphs differ only by the reversal of their vertices:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]},
  {tangent = ArcheTotalSpace @ ArcheTangentBundle[g, 2], cotangent = ArcheTotalSpace @ ArcheCotangentBundle[g, 2]},
  {Sort[Reverse /@ VertexList[tangent]] === Sort @ VertexList[cotangent],
    Sort[Sort /@ Map[Reverse, EdgeList[tangent], {2}]] === Sort[Sort /@ EdgeList[cotangent]]}]
```
