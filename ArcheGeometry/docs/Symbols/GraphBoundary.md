---
Template: Symbol
Name: GraphBoundary
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/GraphBoundary
Keywords: [vertex boundary, inner boundary, interior, neighbourhood, closure space, shell]
SeeAlso: [GraphInterior, ArcheBoundary, GraphExteriorBoundary, TopologicalBoundary]
RelatedGuides: [Experimental]
---

## Usage

<code>[GraphBoundary]()[*g*, *s*]</code> gives the vertices of the vertex list *s* that have a neighbour in *g* outside *s*.

<code>[GraphBoundary]()[*g*, *h*]</code> gives the vertices of the subgraph *h* that have an edge in *g* which is not an edge of *h*.

## Details & Options

The inner boundary of a vertex set *S* is *∂S = {v ∈ S : some neighbour of v lies outside S}*. It lies in *S*, and *S* ∖ *∂S* is the [GraphInterior]().

A subgraph *h* is read with its own edges. For an induced subgraph this is the boundary of its vertex set; a sparser subgraph has more boundary.

The boundary of the ball of radius *r* is the shell of radius *r*. The outer boundary of *S*, the vertices outside *S* next to it, is the boundary of the complement.

The boundary is one-sided. The [TopologicalBoundary]() of the ball topology lies on both sides of a set. [ArcheBoundary]() with its default method gives the boundary of the vertex set, sorted.

## Basic Examples

The ball of radius 3 about the centre, its boundary drawn over it. The boundary is the shell of radius 3:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {ball = Keys @ ArcheMeasurement[g, ArcheBall[c, 3], "VertexDensity"]},
    {shell = Keys @ ArcheMeasurement[g, ArcheShell[c, 3], "VertexDensity"]},
    ArcheSubstrateHighlight[g, {ball, GraphBoundary[g, ball]},
      PlotLabel -> (Sort @ GraphBoundary[g, ball] === Sort[shell])]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A set with a hole has a boundary on both sides. The ring of the vertices at distance 2 to 4:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {ring = Keys @ ArcheMeasurement[g, ArcheBall[c, {2, 4}], "VertexDensity"]},
    ArcheSubstrateHighlight[g, {ring, GraphBoundary[g, ring]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

A subgraph counts only its own edges. The spray of radius 2 about the centre of the mesh has the vertices of the ball of radius 2 but none of the edges inside a shell. It has 19 boundary vertices, the ball 12:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {spray = SprayGraph[g, c, "AxisLength" -> 2]},
  GraphicsRow @ Table[ArcheSubstrateHighlight[g, {h, GraphBoundary[g, h]}, PlotLabel -> Length @ GraphBoundary[g, h]],
    {h, {spray, VertexList[spray]}}]]
```

## Properties and Relations

The outer boundary of a set is the boundary of its complement. For the ball of radius 3 it is the shell of radius 4, drawn outside the inner boundary:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {ball = Keys @ ArcheMeasurement[g, ArcheBall[c, 3], "VertexDensity"]},
    ArcheSubstrateHighlight[g, {GraphBoundary[g, ball], GraphBoundary[g, Complement[VertexList[g], ball]]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

[ArcheBoundary]() gives the same vertices, sorted:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {ball = Keys @ ArcheMeasurement[g, ArcheBall[c, 4], "VertexDensity"]},
  ArcheBoundary[g, ball] === Sort @ GraphBoundary[g, ball]]
```

## Possible Issues

The whole vertex set has no boundary: no vertex has a neighbour outside the graph. The rim of the substrate is [GraphExteriorBoundary]():

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  ArcheSubstrateHighlight[g, {GraphExteriorBoundary[g]}, PlotLabel -> GraphBoundary[g, VertexList[g]],
    ImageSize -> Medium]]
```
