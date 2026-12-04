---
Template: Symbol
Name: ProtoWalkQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoWalkQ
Keywords: [walk, path, closed walk, adjacency, test]
SeeAlso: [ProtoWalk, RandomProtoWalk, ProtoGeodesicQ, ProtoSegmentQ, ProtoImmersedQ, WalkSingularities]
RelatedGuides: [ProtoTopology]
---

## Usage

<code>[ProtoWalkQ]()[*g*, *walk*]</code> gives `True` if *walk* is a walk in *g*: each vertex adjacent to the next.

## Details & Options

A walk is a vertex sequence *v₀*, *v₁*, …, *vₖ* with *k ≥ 1* and *vᵢ₋₁vᵢ* an edge of *g* for every *i*. Vertices and edges may repeat.

*walk* is a vertex list, a walk graph as [RandomProtoWalk]() returns, a list of walk graphs, a directed acyclic graph, or a cycle graph. A cycle graph is a closed walk and is read round the cycle. A directed acyclic graph passes when every path from a source to a sink passes.

A single vertex is not a walk.

In an [ProtoScene](), `ProtoWalkQ[w]` is the assertion that *w* is a walk.

## Basic Examples

A step back is allowed; a jump is not:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {ProtoWalkQ[g, {45, 46, 45}], ProtoWalkQ[g, {45, 47}]}]
```

A random walk of 8 edges from the centre, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {walk = RandomProtoWalk[g, c, {8}, RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {walk, c}, PlotLabel -> ProtoWalkQ[g, walk]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

The graph of a segment passes, since every path from its source to its sink is a walk:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  ProtoWalkQ[g, ProtoMeasurement[g, ProtoSegment[45, 67], "Graph"]]]
```

As an assertion in a scene. The second point is any neighbour of the first, 4 on the grid:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB}, {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoWalkQ[{pA, pB}]}]},
  {ends = ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[scene, g, All]},
  ProtoSubstrateHighlight[g, {ends, c}, PlotLabel -> Length[ends], ImageSize -> Medium]]
```

## Possible Issues

A single vertex is not a walk:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, ProtoWalkQ[g, {45}]]
```
