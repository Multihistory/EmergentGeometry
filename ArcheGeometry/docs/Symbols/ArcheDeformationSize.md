---
Template: Symbol
Name: ArcheDeformationSize
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheDeformationSize
Keywords: [deformation, homotopy, walk distance, prefix, suffix, edit]
SeeAlso: [SelectArcheWalk, FindArcheHomotopy, RandomArcheSegment, ArcheWalk]
RelatedGuides: [ArcheTopology]
---

## Usage

<code>[ArcheDeformationSize]()[*ref*, *walk*]</code> gives the number of edges of the walk *ref* that *walk* replaces.

<code>[ArcheDeformationSize]()[*ref*, {*w1*, *w2*, …}]</code> gives the number for each walk *wi*.

## Details & Options

For *ref* with *m* edges, let *p* be the number of edges of the longest common prefix of *ref* and *walk*, and *s* the number of edges of the longest common suffix. The deformation size is *max(0, m − p − s)*: the edges of *ref* strictly between the part the two walks share at the start and the part they share at the end.

It counts edges of *ref*, not of *walk*, so it is not symmetric.

Walks can be vertex lists or walk graphs. There is no graph argument.

The size measures where two walks differ along *ref*, not how far apart they run: two walks that leave *ref* at the same place and rejoin it at the same place have the same size.

## Basic Examples

Two shortest paths from the centre to a point at distance 6. The label is how many edges of the first the second replaces:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {members = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 6], RandomSeeding -> 2], All]},
    ArcheSubstrateHighlight[g, {ArcheWalk[First @ members], ArcheWalk[Last @ members]},
      PlotLabel -> ArcheDeformationSize[First @ members, Last @ members]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

How many of the 20 shortest paths on the grid replace 0, 2, 3, … edges of the first one:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {members = RandomArcheSegment[g, c, RandomArchePoint[g, ArcheShell[c, 6], RandomSeeding -> 2], All]},
  KeySort @ Counts @ ArcheDeformationSize[First @ members, PathGraph[#, DirectedEdges -> True] & /@ members]]
```

## Properties and Relations

Replacing one vertex in the middle of a walk replaces the two edges at it:

```wl
ArcheDeformationSize[{1, 2, 3, 4, 5}, {1, 2, 7, 4, 5}]
```

The size is not symmetric. It counts the edges of the first walk:

```wl
{ArcheDeformationSize[{1, 2, 3, 4, 5}, {1, 9, 5}], ArcheDeformationSize[{1, 9, 5}, {1, 2, 3, 4, 5}]}
```
