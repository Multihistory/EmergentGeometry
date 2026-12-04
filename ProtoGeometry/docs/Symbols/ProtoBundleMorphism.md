---
Template: Symbol
Name: ProtoBundleMorphism
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoBundleMorphism
Keywords: [bundle morphism, endpoint map, truncation, reversal, natural map]
SeeAlso: [ProtoBundleMorphismQ, ProtoTangentBundle, ProtoCotangentBundle, ProtoDisplacementBundle, ProtoRays]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ExperimentalProtoBundles]
---

## Usage

<code>[ProtoBundleMorphism]()[*fib1*, *fib2*]</code> gives the natural map from the total vertices of *fib1* to those of *fib2*, a bundle morphism over the identity of the base.

## Details & Options

The natural maps between the bundles of one graph *g*:

| From | To | Map |
|---|---|---|
| <code>[ProtoTangentBundle]()[*g*, *r*]</code> | <code>[ProtoDisplacementBundle]()[*g*, *r*]</code> | a ray (*p*, …, *uᵣ*) to the pair {*p*, *uᵣ*} |
| <code>[ProtoTangentBundle]()[*g*, *r*]</code> | <code>[ProtoTangentBundle]()[*g*, *s*]</code>, 0 < *s* < *r* | a ray to its first *s* steps |
| <code>[ProtoTangentBundle]()[*g*, *r*]</code> | <code>[ProtoCotangentBundle]()[*g*, *r*]</code> | the reversal of a ray |
| <code>[ProtoCotangentBundle]()[*g*, *r*]</code> | <code>[ProtoTangentBundle]()[*g*, *r*]</code> | the reversal of a ray |

The result is a function on total vertices. Each map keeps the base point and sends adjacent rays to adjacent or equal total vertices, so it passes [ProtoBundleMorphismQ]().

The endpoint map is not injective: the rays from *p* to a vertex *v* at distance *r* are the shortest paths from *p* to *v*, and all go to {*p*, *v*}. The reversal is a bijection.

Both bundles must be built on the same graph, with the same vertices and edges. Any other pair of bundles leaves the call unevaluated.

## Basic Examples

The rays of length 2 at the centre sent to their endpoints. The size of a vertex is the number of rays that end there, the number of shortest paths from the centre:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {tangent = ProtoTangentBundle[g, 2], displacement = ProtoDisplacementBundle[g, 2]},
    {endpoint = ProtoBundleMorphism[tangent, displacement]},
    ProtoSubstrateHighlight[g, {Counts[Last /@ endpoint /@ VertexList @ ProtoFiber[tangent, c]], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The three maps applied to one ray from the centre of the grid:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {tangent = ProtoTangentBundle[g, 2], ray = First @ ProtoRays[g, c, 2]},
  {ray, Table[ProtoBundleMorphism[tangent, fib][ray],
    {fib, {ProtoDisplacementBundle[g, 2], ProtoTangentBundle[g, 1], ProtoCotangentBundle[g, 2]}}]}]
```

## Scope

The truncation to scale 1 sends the 12 rays of length 2 at the centre of the grid to the 4 steps from it, 3 rays to each:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {tangent = ProtoTangentBundle[g, 2]}, {truncate = ProtoBundleMorphism[tangent, ProtoTangentBundle[g, 1]]},
  {counts = Counts[Last /@ truncate /@ VertexList @ ProtoFiber[tangent, c]]},
  ProtoSubstrateHighlight[g, {counts, c}, PlotLabel -> counts, ImageSize -> Medium]]
```

## Properties and Relations

The three maps out of the tangent bundle are bundle morphisms:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {tangent = ProtoTangentBundle[g, 2]},
  Table[ProtoBundleMorphismQ[tangent, fib, ProtoBundleMorphism[tangent, fib]],
    {fib, {ProtoDisplacementBundle[g, 2], ProtoTangentBundle[g, 1], ProtoCotangentBundle[g, 2]}}]]
```

## Possible Issues

There is no natural map back from the displacement bundle, and none between bundles of different graphs:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"], h = ProtoSubstrate["SquareMeshGraph", "Small"]},
  Head /@ {ProtoBundleMorphism[ProtoDisplacementBundle[g, 2], ProtoTangentBundle[g, 2]],
    ProtoBundleMorphism[ProtoTangentBundle[g, 2], ProtoDisplacementBundle[h, 2]]}]
```
