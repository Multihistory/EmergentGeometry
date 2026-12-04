---
Template: Symbol
Name: ProtoDeformationSize
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoDeformationSize
Keywords: [deformation, homotopy, walk distance, prefix, suffix, edit]
SeeAlso: [SelectProtoWalk, FindProtoHomotopy, RandomProtoSegment, ProtoWalk]
RelatedGuides: [ProtoTopology]
---

## Usage

<code>[ProtoDeformationSize]()[*ref*, *walk*]</code> gives the number of edges of the walk *ref* that *walk* replaces.

<code>[ProtoDeformationSize]()[*ref*, {*w1*, *w2*, …}]</code> gives the number for each walk *wi*.

## Details & Options

For *ref* with *m* edges, let *p* be the number of edges of the longest common prefix of *ref* and *walk*, and *s* the number of edges of the longest common suffix. The deformation size is *max(0, m − p − s)*: the edges of *ref* strictly between the part the two walks share at the start and the part they share at the end.

It counts edges of *ref*, not of *walk*, so it is not symmetric.

Walks can be vertex lists or walk graphs. There is no graph argument.

The size measures where two walks differ along *ref*, not how far apart they run: two walks that leave *ref* at the same place and rejoin it at the same place have the same size.

## Basic Examples

Two shortest paths from the centre to a point at distance 6. The label is how many edges of the first the second replaces:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {members = RandomProtoSegment[g, c, RandomProtoPoint[g, ProtoShell[c, 6], RandomSeeding -> 2], All]},
    ProtoSubstrateHighlight[g, {ProtoWalk[First @ members], ProtoWalk[Last @ members]},
      PlotLabel -> ProtoDeformationSize[First @ members, Last @ members]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

How many of the 20 shortest paths on the grid replace 0, 2, 3, … edges of the first one:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {members = RandomProtoSegment[g, c, RandomProtoPoint[g, ProtoShell[c, 6], RandomSeeding -> 2], All]},
  KeySort @ Counts @ ProtoDeformationSize[First @ members, PathGraph[#, DirectedEdges -> True] & /@ members]]
```

## Properties and Relations

Replacing one vertex in the middle of a walk replaces the two edges at it:

```wl
ProtoDeformationSize[{1, 2, 3, 4, 5}, {1, 2, 7, 4, 5}]
```

The size is not symmetric. It counts the edges of the first walk:

```wl
{ProtoDeformationSize[{1, 2, 3, 4, 5}, {1, 9, 5}], ProtoDeformationSize[{1, 9, 5}, {1, 2, 3, 4, 5}]}
```
