---
Template: Symbol
Name: ProtoAtMostOneEdgeLiftQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoAtMostOneEdgeLiftQ
Keywords: [local injectivity, partial matching, edge lifting, lift multiplicity]
SeeAlso: [ProtoFibrationQ, ProtoUniqueEdgeLiftingQ, ProtoEdgeLiftMultiplicity, ProtoCoveringQ]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ProtoBundles]
---

## Usage

<code>[ProtoAtMostOneEdgeLiftQ]()[*fib*]</code> gives [True]() if every total vertex of the fibered graph *fib* has at most one neighbour over each neighbour of its base vertex.

## Details & Options

The condition is *|N(x) ∩ F(q)| ≤ 1* for every total vertex *x* over *p* and every base neighbour *q* of *p*, with *N(x)* the neighbours of *x* and *F(q)* the fiber over *q*.

Over every base edge the total edges then form a matching between the two fibers, possibly not perfect. Vertical edges, inside one fiber, do not count.

The projection is injective on the neighbours of *x* outside its fiber. Nothing is said about injectivity inside a fiber.

[ProtoFibrationQ]() asks for at least one lift. The two conditions together are [ProtoUniqueEdgeLiftingQ]().

A list of fibered graphs gives [True]() when every member satisfies the condition; the empty list gives [False]().

## Basic Examples

Random fibered graphs with two vertices in every fiber and at most one lift of each base edge, over the square grid and the square mesh. Some total vertices have no lift, so they are not fibrations:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]},
    {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
    {fib = RandomProtoFiberedGraph[g, Properties -> {"AtMostOneEdgeLift"}, "VerticalVertexCount" -> {2},
      RandomSeeding -> 1]},
    ProtoFiberedGraphHighlight[fib, {}, "BaseVertexCoordinates" -> xy,
      PlotLabel -> {ProtoAtMostOneEdgeLiftQ[fib], ProtoFibrationQ[fib]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The number of lifts over each base neighbour, counted over all total vertices of the first example. Every count is 0 or 1:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {fib = RandomProtoFiberedGraph[g, Properties -> {"AtMostOneEdgeLift"}, "VerticalVertexCount" -> {2},
    RandomSeeding -> 1]},
  Counts @ Catenate[Values /@ Values @ ProtoEdgeLiftMultiplicity[fib]]]
```

## Properties and Relations

A fibration with at most one lift has exactly one. On the catalogue entries over the cycle of length 8, the condition and [ProtoFibrationQ]() together give [ProtoUniqueEdgeLiftingQ]():

```wl
Table[
  With[{fib = ProtoFiberedSubstrate[name, "Small"]},
    {ProtoFibrationQ[fib], ProtoAtMostOneEdgeLiftQ[fib], ProtoUniqueEdgeLiftingQ[fib]}],
  {name, {"CycleProductBundle", "MoebiusLadderCover", "BranchedCycleFibration"}}]
```

Vertical edges do not count: the prism has a rung in every fiber and still has at most one lift.

```wl
With[{fib = ProtoFiberedSubstrate["CycleProductBundle", "Small"]},
  ProtoFiberedGraphHighlight[fib, PlotLabel -> ProtoAtMostOneEdgeLiftQ[fib], ImageSize -> Medium]]
```

The displacement bundle of the grid at scale 1 fails the condition. A pair {*p*, *v*} has 4 lifts over *v*, 2 over each base neighbour of *p* across the direction and 1 over the one behind *p*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {fib = ProtoDisplacementBundle[g, 1], v = First @ AdjacencyList[g, c]},
  {ProtoAtMostOneEdgeLiftQ[fib], v, ProtoEdgeLiftMultiplicity[fib][{c, v}]}]
```
