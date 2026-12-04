---
Template: Symbol
Name: ArcheContinuousSectionQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheContinuousSectionQ
Keywords: [continuous section, partial section, adjacency preservation, displacement, weak continuity]
SeeAlso: [ArcheSection, ArcheSectionQ, ArcheParallelSectionQ, RandomArcheSection, ArcheDisplacementBundle]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheContinuousSectionQ]()[*fib*, [ArcheSection]()[*s*]]</code> gives [True]() if *s* is a section of the fibered graph *fib* that sends every base edge between its keys to a total edge.

<code>[ArcheContinuousSectionQ]()[*fib*, {*sec1*, *sec2*, …}]</code> gives [True]() if every *secᵢ* is a continuous section.

## Details & Options

The section *s* is continuous when *s(p)* lies over *p* for every key *p*, as [ArcheSectionQ]() tests, and *{s(p), s(q)}* is a total edge for every base edge *{p, q}* with both ends keys of *s*.

A section may be partial. Only the base edges inside its domain are checked, and the empty section is continuous.

On the displacement bundle at scale 1 a section is a displacement *p ↦ v(p)* with *v(p)* adjacent to *p*. It is continuous iff *d(v(p), v(q)) ≤ 1* for every base edge *{p, q}*: neighbours move to equal or adjacent vertices.

Continuity uses only the total graph. [ArcheParallelSectionQ]() asks more: that a chosen connection carries *s(p)* to *s(q)*.

The empty list gives [False]().

## Basic Examples

A sheet of the trivial double cover of the square grid is continuous. Moving the value at the centre to the other sheet breaks continuity at its four edges:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
  {fib = ArcheFiberedGraph[GraphProduct[g, Graph[{1, 2}, {}], "Cartesian"], First]},
  {sections = Table[ArcheSection @ AssociationMap[p |-> {p, If[p == c, k, 1]}, VertexList[g]], {k, 2}]},
  GraphicsRow @ Table[
    ArcheFiberedGraphHighlight[fib, {s}, "BaseVertexCoordinates" -> xy, PlotLabel -> ArcheContinuousSectionQ[fib, s]],
    {s, sections}]]
```

A random continuous section of the displacement bundle of the grid, and a random section:

```wl
With[{fib = ArcheDisplacementBundle[ArcheSubstrate["SquareGridGraph", "Small"], 1]},
  {ArcheContinuousSectionQ[fib, RandomArcheSection[fib, Properties -> {"Continuous"}, RandomSeeding -> 1]],
    ArcheContinuousSectionQ[fib, RandomArcheSection[fib, RandomSeeding -> 1]]}]
```

## Scope

A list of sections is tested member by member. The two sheets of the trivial double cover:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {fib = ArcheFiberedGraph[GraphProduct[g, Graph[{1, 2}, {}], "Cartesian"], First]},
  ArcheContinuousSectionQ[fib, RandomArcheSection[fib, All, Properties -> {"Continuous"}]]]
```

## Properties and Relations

On the displacement bundle at scale 1, continuity is *d(v(p), v(q)) ≤ 1* on every base edge:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {fib = ArcheDisplacementBundle[g, 1]},
  {sections = {RandomArcheSection[fib, Properties -> {"Continuous"}, RandomSeeding -> 1],
    RandomArcheSection[fib, RandomSeeding -> 1]}},
  Table[{ArcheContinuousSectionQ[fib, s],
      AllTrue[EdgeList[g], e |-> GraphDistance[g, Last @ First[s][First @ e], Last @ First[s][Last @ e]] <= 1]},
    {s, sections}]]
```

## Possible Issues

A continuous partial section need not extend. On the connected double cover of the cycle of length 8, the first sheet over the vertices 1 to 7 is continuous, but no continuous section extends it, since both values over 8 break one of its two edges:

```wl
With[{fib = ArcheFiberedSubstrate["CycleDoubleCover", "Small"]},
  {part = ArcheSection @ AssociationMap[{#, 1} &, Range[7]]},
  {ArcheContinuousSectionQ[fib, part], RandomArcheSection[fib, part, Properties -> {"Continuous"}],
    ArcheContinuousSectionQ[fib, #] & /@ RandomArcheSection[fib, part, All]}]
```
