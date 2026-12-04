---
Template: Symbol
Name: ProtoInfiniteLineQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoInfiniteLineQ
Keywords: [line, inextensible shortest path, predicate]
SeeAlso: [RandomProtoInfiniteLine, ProtoInfiniteLine, ProtoSegmentQ, ProtoHalfLineQ]
RelatedGuides: [Experimental]
---

## Usage

<code>[ProtoInfiniteLineQ]()[*g*, *walk*]</code> tests whether the vertex list *walk* is a line in *g*: a shortest path that no neighbour of either end prolongs.

<code>[ProtoInfiniteLineQ]()[*g*, {*walk₁*, *walk₂*, …}]</code> tests every walk of a list.

## Details & Options

A line *v₀, …, vₖ* is a shortest path, *k = d(v₀, vₖ)*, such that no neighbour of *v₀* lies at distance *k* + 1 from *vₖ* and no neighbour of *vₖ* at distance *k* + 1 from *v₀*.

A line is a [ProtoHalfLineQ]() ray from either end. It need not reach the rim of the graph: it ends where no neighbour is farther from the other end.

A list of fewer than two vertices is not a line. A walk graph, such as a directed path graph from [FindProtoPerpendicular](), is read as its walks. The test takes a line itself, not the head [ProtoInfiniteLine]()[*p*, *q*], which names the family of lines through *p* and *q*; membership in that family is [ProtoMemberQ]()[*g*, [ProtoInfiniteLine]()[*p*, *q*], *walk*].

## Basic Examples

A line through the centre and a vertex at distance 2, and the same walk without its last vertex, which can be prolonged:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {q = RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1]},
    {line = RandomProtoInfiniteLine[g, c, q, RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {line, c},
      PlotLabel -> {ProtoInfiniteLineQ[g, line], ProtoInfiniteLineQ[g, Most @ line]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

On the 6-cycle the lines are the shortest paths to the opposite vertex:

```wl
{ProtoInfiniteLineQ[CycleGraph[6], {1, 2, 3, 4}], ProtoInfiniteLineQ[CycleGraph[6], {1, 2, 3}]}
```

## Scope

A list of walks is tested as a whole. All lines through the centre and a vertex at distance 2 on the mesh:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {lines = RandomProtoInfiniteLine[g, c, RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1], All]},
  {Length[lines], ProtoInfiniteLineQ[g, lines]}]
```

A directed path graph is read as its walk:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {line = RandomProtoInfiniteLine[g, c, RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1], RandomSeeding -> 1]},
  ProtoInfiniteLineQ[g, PathGraph[line, DirectedEdges -> True]]]
```

## Properties and Relations

A row of the square grid runs from rim to rim and is a line; a piece of it is not:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {y = AssociationThread[VertexList[g], GraphEmbedding[g][[All, 2]]]}, {row = Select[VertexList[g], y[#] == y[c] &]},
  ProtoSubstrateHighlight[g, {row}, PlotLabel -> {ProtoInfiniteLineQ[g, row], ProtoInfiniteLineQ[g, Take[row, 5]]},
    ImageSize -> Medium]]
```

A line through *p* and *q* is a member of the family [ProtoInfiniteLine]()[*p*, *q*]; the same walk without its last vertex is not:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1]},
  {line = RandomProtoInfiniteLine[g, c, q, RandomSeeding -> 1]},
  {ProtoMemberQ[g, ProtoInfiniteLine[c, q], line], ProtoMemberQ[g, ProtoInfiniteLine[c, q], Most @ line]}]
```
