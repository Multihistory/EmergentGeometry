---
Template: Symbol
Name: ArcheBundleMorphism
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheBundleMorphism
Keywords: [bundle morphism, endpoint map, truncation, reversal, natural map]
SeeAlso: [ArcheBundleMorphismQ, ArcheTangentBundle, ArcheCotangentBundle, ArcheDisplacementBundle, ArcheRays]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ExperimentalArcheBundles]
---

## Usage

<code>[ArcheBundleMorphism]()[*fib1*, *fib2*]</code> gives the natural map from the total vertices of *fib1* to those of *fib2*, a bundle morphism over the identity of the base.

## Details & Options

The natural maps between the bundles of one graph *g*:

| From | To | Map |
|---|---|---|
| <code>[ArcheTangentBundle]()[*g*, *r*]</code> | <code>[ArcheDisplacementBundle]()[*g*, *r*]</code> | a ray (*p*, …, *uᵣ*) to the pair {*p*, *uᵣ*} |
| <code>[ArcheTangentBundle]()[*g*, *r*]</code> | <code>[ArcheTangentBundle]()[*g*, *s*]</code>, 0 < *s* < *r* | a ray to its first *s* steps |
| <code>[ArcheTangentBundle]()[*g*, *r*]</code> | <code>[ArcheCotangentBundle]()[*g*, *r*]</code> | the reversal of a ray |
| <code>[ArcheCotangentBundle]()[*g*, *r*]</code> | <code>[ArcheTangentBundle]()[*g*, *r*]</code> | the reversal of a ray |

The result is a function on total vertices. Each map keeps the base point and sends adjacent rays to adjacent or equal total vertices, so it passes [ArcheBundleMorphismQ]().

The endpoint map is not injective: the rays from *p* to a vertex *v* at distance *r* are the shortest paths from *p* to *v*, and all go to {*p*, *v*}. The reversal is a bijection.

Both bundles must be built on the same graph, with the same vertices and edges. Any other pair of bundles leaves the call unevaluated.

## Basic Examples

The rays of length 2 at the centre sent to their endpoints. The size of a vertex is the number of rays that end there, the number of shortest paths from the centre:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {tangent = ArcheTangentBundle[g, 2], displacement = ArcheDisplacementBundle[g, 2]},
    {endpoint = ArcheBundleMorphism[tangent, displacement]},
    ArcheSubstrateHighlight[g, {Counts[Last /@ endpoint /@ VertexList @ ArcheFiber[tangent, c]], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The three maps applied to one ray from the centre of the grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {tangent = ArcheTangentBundle[g, 2], ray = First @ ArcheRays[g, c, 2]},
  {ray, Table[ArcheBundleMorphism[tangent, fib][ray],
    {fib, {ArcheDisplacementBundle[g, 2], ArcheTangentBundle[g, 1], ArcheCotangentBundle[g, 2]}}]}]
```

## Scope

The truncation to scale 1 sends the 12 rays of length 2 at the centre of the grid to the 4 steps from it, 3 rays to each:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {tangent = ArcheTangentBundle[g, 2]}, {truncate = ArcheBundleMorphism[tangent, ArcheTangentBundle[g, 1]]},
  {counts = Counts[Last /@ truncate /@ VertexList @ ArcheFiber[tangent, c]]},
  ArcheSubstrateHighlight[g, {counts, c}, PlotLabel -> counts, ImageSize -> Medium]]
```

## Properties and Relations

The three maps out of the tangent bundle are bundle morphisms:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {tangent = ArcheTangentBundle[g, 2]},
  Table[ArcheBundleMorphismQ[tangent, fib, ArcheBundleMorphism[tangent, fib]],
    {fib, {ArcheDisplacementBundle[g, 2], ArcheTangentBundle[g, 1], ArcheCotangentBundle[g, 2]}}]]
```

## Possible Issues

There is no natural map back from the displacement bundle, and none between bundles of different graphs:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"], h = ArcheSubstrate["SquareMeshGraph", "Small"]},
  Head /@ {ArcheBundleMorphism[ArcheDisplacementBundle[g, 2], ArcheTangentBundle[g, 2]],
    ArcheBundleMorphism[ArcheTangentBundle[g, 2], ArcheDisplacementBundle[h, 2]]}]
```
